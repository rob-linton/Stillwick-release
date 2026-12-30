'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {clips,fps}=require('./pose.cjs');
const river=require('./fishing.cjs');
const draw=require('./draw.cjs');
const cast=require('./cast.cjs');

const layout={width:112,height:216,pivot:56,foot:208,x:0,y:0};
const density=1.5, w=layout.width*density,h=layout.height*density;
const books={road:['stand','walk','turn','greet','pass'],shop:['stand','work','idle','greet','pass']};
books.river=Object.keys(river.clips);
const booksFor=r=>Object.keys(books).filter(book=>book!=='river'||r.key==='fisher');
const path=(r,book)=>join(__dirname,'Neighbour-'+r.key+'-'+book);

function frame(c,r,action,i) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density);
  c.translate(layout.pivot,layout.foot);
  draw(c,r,action,i);
  c.restore();
}
function plan(book) {
  const schedule={},poses=[];
  for(const action of books[book]) {
    const n=clips[action]||river.clips[action],cells=[];
    for(let i=0;i<n;i++) {
      if(book==='river') {
        const shared=river.sharedCell(action,i,schedule,cells);
        cells.push(shared??poses.length);
        if(shared===undefined) poses.push({action,i});
      } else if(action==='idle'&&(i<=5||i>=42)) cells.push(0);
      else if(action==='idle'&&i>=17&&i<=30) cells.push(cells[16]);
      else if(action!=='walk'&&poses.length&&(i===0||i===n-1&&action!=='turn')) cells.push(0);
      else {
        cells.push(poses.length);
        poses.push({action,i});
      }
    }
    schedule[action]={fps,cells};
  }
  const columns=book==='road'?10:13,rows=Math.ceil(poses.length/columns);
  const data={...layout,columns,rows,clips:schedule};
  if(book==='river') data.grips=poses.map(({action,i})=>{
    const {x,y,angle}=river.fishing(action,i).rod;
    return {x,y,angle};
  });
  return {data,poses};
}
function bake(r,book) {
  const {data,poses}=plan(book);
  const atlas=createCanvas(data.columns*w,data.rows*h);
  const cel=createCanvas(w,h), c=cel.getContext('2d'), ctx=atlas.getContext('2d');
  for(const [k,{action,i}] of poses.entries()) {
    frame(c,r,action,i);
    ctx.drawImage(cel,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  const name=path(r,book);
  writeFileSync(name+'.png',atlas.toBuffer('image/png'));
  writeFileSync(name+'.json',JSON.stringify(data)+'\n');
  console.log(r.key,book,poses.length,'drawings',atlas.width,atlas.height,
    (atlas.width*atlas.height*4/1024**2).toFixed(2),'MiB RGBA');
}
if(require.main===module) {
  const names=process.argv.length>2?process.argv.slice(2):Object.keys(cast);
  const jobs=require('./jobs/pages.cjs');
  for(const key of names) {
    for(const book of booksFor(cast[key])) bake(cast[key],book);
    if(jobs.roles.includes(key)) jobs.bake(key);
  }
}
module.exports={plan,books,booksFor,path,frame,w,h,layout,density};
