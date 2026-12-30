'use strict';
const {join}=require('node:path');
const {writeFileSync}=require('node:fs');
const {createCanvas}=require('@napi-rs/canvas');
const street=require('../../neighbours/bake.cjs');
const social=require('../../neighbours/social/bake.cjs');
const salon=require('../../neighbours/teaTime/bake.cjs');
const jobs=require('../../neighbours/jobs/pages.cjs');
const {anchors}=require('../markers.cjs');
const draw=require('./draw.cjs');

const books=['road','shop',...jobs.parts,'social','salon'];
const path=page=>join(__dirname,'..','Successor-baker-'+page);

function plan(page) {
  if(page==='social') return social.plan();
  if(page==='salon') return salon.plan();
  if(!jobs.parts.includes(page)) return street.plan(page);
  const data=jobs.metadata(page);
  return {data,poses:data.clips[page].cells.map(i=>({action:page,i}))};
}
function frame(c,page,action,i) {
  const {density,layout}=street;
  const {w,h}=jobs.parts.includes(page)?jobs:street;
  c.clearRect(0,0,w,h);
  c.save(); c.scale(density,density); c.translate(layout.pivot,layout.foot);
  const drawing=draw(c,page,action,i);
  c.restore();
  return drawing;
}

function pageArt(page) {
  const {data,poses}=plan(page);
  const w=data.width*street.density,h=data.height*street.density;
  const atlas=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const ctx=atlas.getContext('2d'),c=cell.getContext('2d');
  data.neck=[];
  if(page==='road'||page==='social') data.palm=[];
  for(const [k,{action,i}] of poses.entries()) {
    const {neck,palm}=anchors(frame(c,page,action,i));
    data.neck.push(neck);
    data.palm?.push(palm);
    ctx.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
  }
  return {atlas,data,poses};
}
function bake() {
  for(const page of books) {
    const {atlas,data,poses}=pageArt(page);
    writeFileSync(path(page)+'.png',atlas.toBuffer('image/png'));
    writeFileSync(path(page)+'.json',JSON.stringify(data)+'\n');
    console.log('Successor',page,poses.length,'drawings',atlas.width,atlas.height);
  }
}
if(require.main===module) bake();
module.exports={path,plan,books,bake,pageArt,frame};
