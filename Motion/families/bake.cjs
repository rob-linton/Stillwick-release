'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {w,h,layout,density}=require('../neighbours/bake.cjs');
const {fps}=require('../neighbours/pose.cjs');
const {clips}=require('./acting.cjs');
const looks=require('./wardrobe.cjs');
const draw=require('./draw.cjs');
const {anchors}=require('./markers.cjs');

const path=name=>join(__dirname,'Family-'+name);
function frame(c,r,action,i) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density);
  c.translate(layout.pivot,layout.foot);
  const drawing=draw(c,r,action,i);
  c.restore();
  return drawing;
}

function plan() {
  const schedule={},poses=[];
  for(const [action,n] of Object.entries(clips)) {
    const cells=[];
    for(let i=0;i<n;i++) {
      // The gift rests in both hands for four exposures. The quiet
      // salutes return along their outward arcs. Keep moving feet on ones.
      if(action!=='walk'&&poses.length&&(!i||i===n-1&&action!=='turn')) cells.push(0);
      else if(action==='give'&&i>10&&i<=13) cells.push(cells[10]);
      else if(['bow','mourn','give'].includes(action)&&i>=n/2) cells.push(cells[n-1-i]);
      else if(action==='mourn'&&i%2===0) cells.push(cells[i-1]);
      else if(action==='teach'&&(i===1||i===34)) cells.push(0);
      else {
        cells.push(poses.length);
        poses.push({action,i});
      }
    }
    schedule[action]={fps,cells};
  }
  const columns=12,rows=Math.ceil(poses.length/columns);
  return {data:{...layout,columns,rows,clips:schedule,neck:[],palm:[]},poses};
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
  console.log(name,poses.length,'drawings',atlas.width,atlas.height,
    (atlas.width*atlas.height*4/1024**2).toFixed(2),'MiB RGBA');
}
if(require.main===module) {
  const names=process.argv.length>2?process.argv.slice(2):Object.keys(looks);
  for(const name of names) bake(name);
  if(names.includes('successor')) require('./successor/pages.cjs').bake();
  require('./markers.cjs').bake();
}
module.exports={frame,plan,path,anchors,bake};
