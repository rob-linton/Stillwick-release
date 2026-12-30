'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {layout,w,h,density}=require('../neighbours/bake.cjs');
const {anchors}=require('../families/markers.cjs');
const {arm,performance}=require('../families/acting.cjs');
const {looks}=require('../stories/bake.cjs');
const draw=require('../stories/draw.cjs');
const score=require('./timing.cjs');
const desk=require('./desk.cjs');
const {grasp,ease}=require('./pose.cjs');
const acts={...require('./mail.cjs'),...require('./street.cjs'),...require('./garden.cjs')};
const path=(name,life)=>join(__dirname,'Family-post-'+(life?'life-':'mail-')+name);

function plan(name,life) {
  const child=['child','girl','youth','maiden'].includes(name);
  const {poses,clips}=score(child,life);
  const columns=Math.ceil(poses.length/12),rows=Math.ceil(poses.length/columns);
  return {poses,data:{...layout,columns,rows,clips,neck:[],palm:[]}};
}
function actionBody(r,key,t) {
  if(key==='linked'||key==='unlink') {
    const walk=key==='linked';
    const p=performance(r,walk?'walk':'stand',walk?t:0);
    const weight=walk?1:1-ease(t,0,8);
    p.smile+=.54*weight;
    const near=grasp(p,1,27,-103.5,-Math.PI/2,weight);
    return {p,near,far:arm(p,-1)};
  }
  if(['seat','pen','fold','book','turnPage'].includes(key)) return desk(r,key,t);
  return acts[key]?.(r,t);
}
function frame(c,r,{action,t}) {
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density); c.translate(layout.pivot,layout.foot);
  const body=draw(c,r,action,t,actionBody(r,action,t));
  c.restore();
  return body;
}
function bake(name,life) {
  const {data,poses}=plan(name,life);
  const atlas=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const ctx=atlas.getContext('2d'),c=cell.getContext('2d');
  for(const [k,pose] of poses.entries()) {
    const {neck,palm}=anchors(frame(c,looks[name],pose));
    data.neck.push(neck); data.palm.push(palm);
    ctx.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  writeFileSync(path(name,life)+'.png',atlas.toBuffer('image/png'));
  writeFileSync(path(name,life)+'.json',JSON.stringify(data)+'\n');
  console.log(name,poses.length,'drawings',atlas.width,atlas.height);
}
if(require.main===module) for(const name of process.argv.length>2?process.argv.slice(2):Object.keys(looks)) {
  for (const life of [false,true]) bake(name,life);
}
module.exports={frame,plan,path,bake,looks};
