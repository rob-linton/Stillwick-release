'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {clips,fps}=require('./pose.cjs');
const draw=require('./draw.cjs');
const cast=require('./cast.cjs');

const layout={width:112,height:216,pivot:56,foot:208,x:0,y:0};
const density=1.5, w=layout.width*density,h=layout.height*density;
const books={road:['stand','walk','turn','greet','pass'],shop:['stand','work','idle','greet','pass']};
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
    const n=clips[action],cells=[];
    for(let i=0;i<n;i++) {
      if(action==='idle'&&(i<=5||i>=42)) cells.push(0);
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
  return {data:{...layout,columns,rows,clips:schedule},poses};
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
  for(const key of names) for(const book of Object.keys(books)) bake(cast[key],book);
}
module.exports={plan,books,path,frame,w,h,layout,density};
