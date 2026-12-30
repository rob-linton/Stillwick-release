'use strict';
const {writeFileSync}=require('node:fs');
const {createCanvas}=require('@napi-rs/canvas');
const {layout,w,h,density,path}=require('../bake.cjs');
const {fps}=require('../pose.cjs');
const cast=require('../cast.cjs');
const {manner}=require('./motion.cjs');
const draw=require('./draw.cjs');

const roles=Object.keys(manner);
const lengths={sit:36,sip:48,listen:36};
function plan() {
  const clips={},poses=[];
  for(const [action,n] of Object.entries(lengths)) {
    const cells=[];
    for(let i=0;i<n;i++) {
      if(action!=='sit'&&(i===0||i===n-1)) cells.push(clips.sit.cells.at(-1));
      else {
        cells.push(poses.length);
        poses.push({action,i});
      }
    }
    clips[action]={fps,cells};
  }
  clips.rise={fps,cells:clips.sit.cells.slice().reverse()};
  return {data:{...layout,columns:12,rows:10,clips},poses};
}
function frame(c,r,action,i) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density);
  c.translate(layout.pivot,layout.foot);
  draw(c,r,action,i);
  c.restore();
}
function bake(key) {
  const r=cast[key],{data,poses}=plan();
  const atlas=createCanvas(data.columns*w,data.rows*h),cell=createCanvas(w,h);
  const sheet=atlas.getContext('2d'),ctx=cell.getContext('2d');
  for(const [k,{action,i}] of poses.entries()) {
    frame(ctx,r,action,i);
    sheet.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  const name=path(r,'salon');
  writeFileSync(name+'.png',atlas.toBuffer('image/png'));
  writeFileSync(name+'.json',JSON.stringify(data)+'\n');
  console.log(key,'salon',poses.length,'drawings',atlas.width,atlas.height,
    (atlas.width*atlas.height*4/1024**2).toFixed(2),'MiB RGBA');
}
if(require.main===module) for(const key of roles) bake(key);
module.exports={frame,plan,roles};
