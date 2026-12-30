'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {layout:base,h,density}=require('../neighbours/bake.cjs');
// Leave clearance beyond the nose for a swinging mallet and a broad brim.
const layout={...base,width:128},w=layout.width*density;
const {anchors}=require('../families/markers.cjs');
const {looks}=require('../stories/bake.cjs');
const draw=require('../stories/draw.cjs');
const {ready}=require('./pose.cjs');
const {books,plan:score}=require('./timing.cjs');
const acts={...require('./wood.cjs'),...require('./garden.cjs'),...require('./brass.cjs'),...require('./visit.cjs')};
const path=(name,part)=>join(__dirname,'Family-place-'+part+'-'+name);

function plan(part) {
  const {poses,clips}=score(part);
  const columns=Math.ceil(poses.length/12),rows=Math.ceil(poses.length/columns);
  return {poses,data:{...layout,columns,rows,clips,neck:[],palm:[]}};
}

function frame(c,r,{action,t,load}) {
  const pose=action==='seat'||action==='bend'?ready(r,t,action==='seat'):acts[action]?.(r,t,load);
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density); c.translate(layout.pivot,layout.foot);
  const body=draw(c,r,action,t,pose);
  c.restore();
  return body;
}

function bake(name,part) {
  const {data,poses}=plan(part);
  const atlas=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const ctx=atlas.getContext('2d'),c=cell.getContext('2d');
  for(const [k,pose] of poses.entries()) {
    const {neck,palm}=anchors(frame(c,looks[name],pose));
    data.neck.push(neck); data.palm.push(palm);
    ctx.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  writeFileSync(path(name,part)+'.png',atlas.toBuffer('image/png'));
  writeFileSync(path(name,part)+'.json',JSON.stringify(data)+'\n');
  console.log(name,part,poses.length,'drawings',atlas.width,atlas.height);
}
if(require.main===module) for(const name of process.argv.length>2?process.argv.slice(2):Object.keys(looks)) {
  for(const part of books(name)) bake(name,part);
}
module.exports={w,h,layout,density,frame,plan,path,bake,looks,books};
