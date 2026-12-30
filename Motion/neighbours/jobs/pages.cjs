'use strict';
// Three short pages replace each other as the job progresses. Keep the
// same registration as a walking cel, with extra room ahead of the hands.
const {createCanvas}=require('@napi-rs/canvas');
const {join}=require('node:path');
const {writeFileSync}=require('node:fs');
const {pose,fps}=require('../pose.cjs');
const draw=require('../draw.cjs');
const cast=require('../cast.cjs');

const parts=['prepare','action','finish'];
const stations=['baker','fruit','tea','post','merchant'];
const roles=[...stations,'elder','child'];
const layout={width:176,height:216,pivot:56,foot:208,x:0,y:0};
const density=1.5, w=layout.width*density,h=layout.height*density;
const path=(key,part)=>join(__dirname,'..','Neighbour-'+key+'-'+part);
const pages=key=>stations.includes(key)?[...parts,'station']:parts;
function metadata(part) {
  const station=part==='station',columns=station?2:8,rows=station?1:6;
  const cells=Array.from({length:columns*rows},(_,i)=>i);
  return {...layout,columns,rows,clips:{[part]:{fps,cells}}};
}
function frame(c,key,part,k) {
  const r=cast[key];
  c.clearRect(0,0,w,h);
  c.save();
  c.scale(density,density);
  c.translate(layout.pivot,layout.foot);
  if(part==='station') {
    // Give the walker a real destination. Reuse the furniture on the
    // first and last drawings before arrival and on the way home.
    const p=pose(r,'stand',0);
    const hands=require('./'+key+'.cjs')(p,k===0?0:143);
    c.lineCap=c.lineJoin='round';
    c.translate(0,p.hip);
    hands.behind(c);
  } else draw(c,r,'craft',parts.indexOf(part)*48+k);
  c.restore();
}
function bake(key) {
  if(!roles.includes(key)) throw new Error('Unknown job '+key);
  for(const part of pages(key)) {
    const data=metadata(part),sheet=createCanvas(data.columns*w,data.rows*h);
    const cell=createCanvas(w,h), ctx=cell.getContext('2d'), out=sheet.getContext('2d');
    for(const k of data.clips[part].cells) {
      frame(ctx,key,part,k);
      out.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
    }
    const base=path(key,part);
    writeFileSync(base+'.png',sheet.toBuffer('image/png'));
    writeFileSync(base+'.json',JSON.stringify(data)+'\n');
  }
  console.log(key,'144 job frames',pages(key).length,'pages');
}
if(require.main===module) for(const key of process.argv.length>2?process.argv.slice(2):roles) bake(key);
module.exports={roles,parts,stations,path,pages,metadata,frame,w,h,bake};
