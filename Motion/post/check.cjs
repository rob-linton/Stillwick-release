'use strict';
// Compare the full painted book to the editable drawings, including
// repeated exposures, grip registration and all four transparent edges.
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {w,h,layout,density}=require('../neighbours/bake.cjs');
const {anchors}=require('../families/markers.cjs');
const {looks,path,frame,plan}=require('./bake.cjs');

async function check(name,life) {
  const {poses,data}=plan(name,life),file=path(name,life);
  const atlas=await loadImage(file+'.png');
  assert.deepEqual([atlas.width,atlas.height],[data.columns*w,data.rows*h]);
  assert(Math.max(atlas.width,atlas.height)<=4096,'oversized texture');
  const paint=createCanvas(atlas.width,atlas.height).getContext('2d');
  paint.drawImage(atlas,0,0);
  const c=createCanvas(w,h).getContext('2d');
  for(const [n,pose] of poses.entries()) {
    const tag=[name,pose.action,n].join(' ');
    const body=frame(c,looks[name],pose);
    const {palm,neck}=anchors(body);
    data.palm.push(palm);
    data.neck.push(neck);
    for(const {hand,shoulder} of [body.near,body.far]) {
      assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,tag+' arm');
    }
    if(pose.action==='linked') {
      assert.deepEqual(palm,[layout.pivot+31,layout.foot-103.5],tag+' couple');
    }
    const {p}=body;
    if(p.knees) {
      for(const [leg,sign] of [[p.knees.near,1],[p.knees.far,-1]]) {
        assert(Math.abs(leg.ankle.x+p.shift-18*sign)<1e-5,tag+' seated slip');
        assert(Math.abs(leg.ankle.y+p.hip+8)<1e-5,tag+' seated lift');
      }
    }
    const cell=c.getImageData(0,0,w,h).data;
    const page=paint.getImageData(n%data.columns*w,Math.floor(n/data.columns)*h,w,h).data;
    let delta=0,support=0;
    for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
      const j=4*(y*w+x),a=cell[j+3];
      if(a&&(x<3||y<3||x>=w-3||y>=h-3)) assert.fail(tag+' margin');
      if(y===layout.foot*density-1&&a>=128) support++;
      for(let k=j;k<j+4;k++) delta=Math.max(delta,Math.abs(cell[k]-page[k]));
    }
    assert(support>0,tag+' feet');
    assert(delta<=2,tag+' stale illustration');
  }
  assert.deepEqual(JSON.parse(readFileSync(file+'.json')),data);
  for(const [clip,{cells}] of Object.entries(data.clips)) {
    if(cells.length<=24) continue;
    assert.equal(cells.length,192,clip);
    for(const i of [0,-1]) assert.equal(cells.at(i),data.clips.stand.cells[0],clip);
  }
  return poses.length;
}

async function main() {
  let count=0;
  for(const name of Object.keys(looks)) for(const life of [false,true]) count+=await check(name,life);
  console.log('Verified',count,'post and everyday drawings, wrists, margins and foot placement.');
}
main().catch(error=>{console.error(error);process.exitCode=1;});
