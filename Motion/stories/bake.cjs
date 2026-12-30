'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {layout,w,h,density}=require('../neighbours/bake.cjs');
const {anchors}=require('../families/markers.cjs');
const wardrobe=require('../families/wardrobe.cjs');
const cast=require('../neighbours/cast.cjs');
const draw=require('./draw.cjs');

const looks=Object.fromEntries(Object.entries(wardrobe).filter(([name,r])=>
  !r.carrier&&!['bride','groom'].includes(name)));
for(const [name,r] of Object.entries(cast)) if(!looks[name]) looks[name]={...r,name,from:name};
const path=name=>join(__dirname,'Family-story-'+name);

// Walk and linked walk are always on ones. Share the outward half of a
// bow or reach with its return and hold seated drawings on twos.
function plan() {
  const poses=[],clips={};
  function pose(action,i) {poses.push({action,i});return poses.length-1;}
  const list=(n,f)=>Array.from({length:n},(_,i)=>f(i));
  const expose=(key,cells)=>{clips[key]={fps:24,cells};};
  const idle=pose('stand',0);
  expose('stand',[idle]);
  for(const key of ['walk','linked']) expose(key,list(24,i=>pose(key,i)));
  expose('unlink',[...list(8,i=>pose('unlink',i)),idle]);
  expose('turn',[idle,...list(11,i=>pose('turn',i+1))]);
  expose('wave',[idle,...list(22,i=>pose('wave',i+1)),idle]);
  for(const key of ['give','bow','hug','lean']) {
    const half=[idle,...list(10,i=>pose(key,i+1))];
    expose(key,[...half,half.at(-1),half.at(-1),...half.slice().reverse()]);
  }
  const sit=[idle,...list(17,i=>pose('sit',2*i+2)),pose('sit',35)];
  expose('sit',list(36,i=>sit[Math.round(i/2)]));
  expose('rise',clips.sit.cells.slice().reverse());
  for(const [key,n] of [['sip',48],['listen',36]]) {
    const beats=[sit.at(-1),...list(n/2-1,i=>pose(key,i*2+1)),sit.at(-1)];
    expose(key,list(n,i=>beats[Math.round(i/2)]));
  }
  const columns=16,rows=Math.ceil(poses.length/columns);
  return {poses,data:{...layout,columns,rows,clips,neck:[],palm:[]}};
}

function frame(c,r,action,i) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density); c.translate(layout.pivot,layout.foot);
  const body=draw(c,r,action,i);
  c.restore();
  return body;
}

function bake(name) {
  const {data,poses}=plan();
  const atlas=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const ctx=atlas.getContext('2d'),c=cell.getContext('2d');
  for(const [k,{action,i}] of poses.entries()) {
    const {neck,palm}=anchors(frame(c,looks[name],action,i));
    data.neck.push(neck); data.palm.push(palm);
    ctx.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  writeFileSync(path(name)+'.png',atlas.toBuffer('image/png'));
  writeFileSync(path(name)+'.json',JSON.stringify(data)+'\n');
  console.log(name,poses.length,'drawings',atlas.width,atlas.height);
}
if(require.main===module) for(const name of process.argv.length>2?process.argv.slice(2):Object.keys(looks)) bake(name);
module.exports={frame,plan,path,bake,looks};
