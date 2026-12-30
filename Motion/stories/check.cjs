'use strict';
// Exercise the editable rig and the actual packaged pixels together. A
// cover drawing alone will miss grip drift or a toe lifting for one cel.
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {w,h,layout,density}=require('../neighbours/bake.cjs');
const {stride}=require('../neighbours/pose.cjs');
const {step}=require('../neighbours/legs.cjs');
const {anchors}=require('../families/markers.cjs');
const {looks,path,frame,plan}=require('./bake.cjs');

function registration(tag,body,action) {
  const {p,near,far}=body;
  for(const {hand,shoulder,side} of [near,far]) {
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,tag+' wrist beyond reach');
    if(!p.walk) continue;
    const phase=(p.t+.03+(side===1?0:.5))%1;
    if(phase>.56) continue;
    const {x,roll}=step(p,side);
    const edge=roll<0?-7:15;
    const sole=x+edge*(Math.cos(roll)-1)-8*Math.sin(roll);
    assert(Math.abs(sole+stride*(phase-.28))<1e-6,tag+' support drift');
  }
  if(p.knees) {
    for(const [joint,sign] of [[p.knees.near,1],[p.knees.far,-1]]) {
      assert(Math.abs(joint.ankle.x+p.shift-sign*18)<1e-6,tag+' foot slides on sitting');
      assert(Math.abs(joint.ankle.y+p.hip+8)<1e-6,tag+' foot lifts on sitting');
    }
  }
  const {palm}=anchors(body);
  const hand=[palm[0]-layout.pivot,palm[1]-layout.foot];
  if(action==='linked') {
    const young=['child','girl','youth','maiden'].includes(p.r.name);
    assert.deepEqual(hand,young?[39,-121]:[-28,-92],tag+' linked hand');
  }
}

function checkPixels(tag,rgba,left,top,width,fresh) {
  let support=0,delta=0;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const f=(y*w+x)*4,s=((top+y)*width+left+x)*4;
    const alpha=fresh[f+3];
    if(alpha && (x<3||x>=w-3||y<3||y>=h-3)) assert.fail(tag+' unsafe ink margin');
    for(let k=0;k<4;k++) delta=Math.max(delta,Math.abs(fresh[f+k]-rgba[s+k]));
    if(y===layout.foot*density-1&&alpha>=128) support++;
  }
  assert(support>0,tag+' no supporting foot');
  assert(delta<=2,tag+' stale illustration');
}

async function check(name) {
  const {poses,data}=plan(),file=path(name);
  const atlas=await loadImage(file+'.png');
  assert.deepEqual([atlas.width,atlas.height],[data.columns*w,data.rows*h]);
  const paint=createCanvas(atlas.width,atlas.height).getContext('2d');
  paint.drawImage(atlas,0,0);
  const rgba=paint.getImageData(0,0,atlas.width,atlas.height).data;
  const c=createCanvas(w,h).getContext('2d');
  for(const [n,{action,i}] of poses.entries()) {
    const tag=[name,action,i].join(' ');
    const body=frame(c,looks[name],action,i);
    const {palm,neck}=anchors(body);
    data.palm.push(palm);
    data.neck.push(neck);
    registration(tag,body,action);
    checkPixels(tag,rgba,n%data.columns*w,Math.floor(n/data.columns)*h,atlas.width,c.getImageData(0,0,w,h).data);
  }
  assert.deepEqual(JSON.parse(readFileSync(file+'.json')),data);
  const {sit,rise,sip,listen,give}=data.clips;
  assert.deepEqual(rise.cells,sit.cells.slice().reverse());
  for(const clip of [sip,listen]) {
    assert.equal(clip.cells[0],sit.cells.at(-1));
    assert.equal(clip.cells.at(-1),sit.cells.at(-1));
  }
  for(const cell of give.cells.slice(10,14)) assert.deepEqual(data.palm[cell],[layout.pivot+44,layout.foot-102]);
  return poses.length;
}

async function main() {
  let total=0;
  for(const name of Object.keys(looks)) total+=await check(name);
  console.log('Verified',total,'story drawings, margins, planted feet and moving hand contact.');
}
main().catch(error=>{console.error(error);process.exitCode=1;});
