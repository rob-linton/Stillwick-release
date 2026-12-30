'use strict';
const {writeFileSync}=require('node:fs');
const {createCanvas}=require('@napi-rs/canvas');
const {layout,path,w,h,density}=require('../bake.cjs');
const {fps}=require('../pose.cjs');
const cast=require('../cast.cjs');
const {clips}=require('./acting.cjs');
const draw=require('./draw.cjs');

function frame(c,r,action,i) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density);
  c.translate(layout.pivot,layout.foot);
  const drawing=draw(c,r,action,i);
  c.restore();
  return drawing;
}

function plan() {
  // All entrances and exits are the same road stand. Listening is on
  // twos, leaving the wave, reply and exchange at full frame rate.
  const poses=[{action:'wave',i:0}],schedule={};
  for(const [action,n] of Object.entries(clips)) {
    const cells=[];
    for(let i=0;i<n;i++) {
      if(!i||i===n-1) cells.push(0);
      else if(action==='watch'&&i%2===0) cells.push(cells[i-1]);
      else {
        cells.push(poses.length);
        poses.push({action,i});
      }
    }
    schedule[action]={fps,cells};
  }
  const columns=12,rows=Math.ceil(poses.length/columns);
  return {data:{...layout,columns,rows,clips:schedule},poses};
}

function bake(key) {
  const r=cast[key],{data,poses}=plan();
  const page=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const atlas=page.getContext('2d'),c=cell.getContext('2d');
  for(const [k,{action,i}] of poses.entries()) {
    frame(c,r,action,i);
    atlas.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  const name=path(r,'social');
  writeFileSync(name+'.png',page.toBuffer('image/png'));
  writeFileSync(name+'.json',JSON.stringify(data)+'\n');
  console.log(key,'social',poses.length,'drawings',page.width,page.height,
    (page.width*page.height*4/1024**2).toFixed(2),'MiB RGBA');
}

if(require.main===module) {
  const keys=process.argv.length>2?process.argv.slice(2):Object.keys(cast);
  for(const key of keys) bake(key);
}
module.exports={plan,frame,bake};
