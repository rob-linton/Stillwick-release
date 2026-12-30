'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {anchors}=require('../families/markers.cjs');
const {size}=require('./pose.cjs');
const {w,h,layout,density,looks,books,path,frame,plan}=require('./bake.cjs');

function checkPose(tag,body,pose) {
  const {p,near,far}=body;
  for(const {hand,shoulder} of [near,far])
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,tag+' outstretched arm');
  if(!p.knees) return 0;
  const seat=['seat','chat','rest'].includes(pose.action);
  const raised=seat&&size(p.r)<.9 ? 53*(1/size(p.r)-1)*p.depth:0;
  for(const [leg,side] of [[p.knees.near,1],[p.knees.far,-1]]) {
    assert(Math.abs(leg.ankle.x+p.shift-18*side)<1e-5,tag+' sliding heel');
    assert(Math.abs(leg.ankle.y+p.hip+8+raised)<1e-5,tag+' lifting heel');
  }
  if(pose.action==='chat'||pose.action==='rest') {
    assert(!p.chair,tag+' extra stool');
    assert(Math.abs(-p.hip*size(p.r)-55)<1,tag+' seat');
  }
  return raised;
}

function checkPixels(tag,cell,atlas,col,row,raised) {
  let delta=0,support=0;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const n=4*(y*w+x),j=4*((row*h+y)*atlas.width+col*w+x);
    const alpha=cell[n+3];
    if(alpha&&(x<3||y<3||x>=w-3||y>=h-3)) assert.fail(tag+' unsafe margin');
    if(y===layout.foot*density-1&&alpha>=128) support++;
    for(let k=0;k<4;k++) delta=Math.max(delta,Math.abs(cell[n+k]-atlas.data[j+k]));
  }
  assert(raised>0||support>0,tag+' no support');
  assert(delta<=2,tag+' stale drawing');
}

async function check(name,part) {
  const {poses,data}=plan(part),file=path(name,part);
  const image=await loadImage(file+'.png');
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(Math.max(image.width,image.height)<=4096,'oversized texture');
  const paint=createCanvas(image.width,image.height).getContext('2d');
  paint.drawImage(image,0,0);
  const atlas=paint.getImageData(0,0,image.width,image.height);
  const c=createCanvas(w,h).getContext('2d');
  for(const [n,pose] of poses.entries()) {
    const tag=[name,pose.action,n].join(' ');
    const body=frame(c,looks[name],pose);
    const {palm,neck}=anchors(body);
    data.palm.push(palm);
    data.neck.push(neck);
    const raised=checkPose(tag,body,pose);
    checkPixels(tag,c.getImageData(0,0,w,h).data,atlas,n%data.columns,Math.floor(n/data.columns),raised);
  }
  assert.deepEqual(JSON.parse(readFileSync(file+'.json')),data);
  for(const [key,{cells}] of Object.entries(data.clips)) {
    if(cells.length<=24) continue;
    assert.equal(cells.length,192,key);
    for(const i of [0,-1]) assert.equal(cells.at(i),data.clips.stand.cells[0],key);
    if(key==='offerLight'||key==='takeLight') {
      for(const i of [95,96]) {
        const [x,y]=data.palm[cells[i]];
        assert.equal(x-layout.pivot,44,key+' hand');
        assert(Math.abs((layout.foot-y)*size(looks[name])-106)<.01,key+' handle');
      }
    }
    if(key==='drive'||key==='tack') {
      const [x,y]=data.palm[cells[96]];
      assert.equal(x-layout.pivot,key==='drive'?37:22,key+' mallet grip');
      assert(Math.abs((layout.foot-y-9)*size(looks[name])-(key==='drive'?53:110))<.01,key+' mallet height');
    }
  }
  return poses.length;
}

async function main() {
  let count=0;
  for(const name of process.argv.length>2?process.argv.slice(2):Object.keys(looks))
    for(const part of books(name)) count+=await check(name,part);
  console.log('Verified',count,'place drawings, lantern exchange, hammer contacts, margins, reach and support.');
}
main().catch(error=>{console.error(error);process.exitCode=1;});
