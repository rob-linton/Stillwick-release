'use strict';
const assert = require('node:assert/strict');
const {openSync,readSync,closeSync} = require('node:fs');
const {join} = require('node:path');
const layouts = require('../build/street/layout.cjs');
const {frame} = require('../build/street/pixels.cjs');
const place = require('../build/street/place.cjs');
const blend = require('../build/street/join.cjs');
const {stairForeground} = require('../effects/village/street-depth.cjs');

function checkLayouts() {
  for(const [panel,{section,master,rows}] of Object.entries(layouts)) {
    const file = openSync(join(__dirname,'../../Masters/Street',panel+'.png'),'r');
    const header = Buffer.alloc(24);
    try { assert.equal(readSync(file,header),header.length); } finally { closeSync(file); }
    const wing = panel==='East' || panel==='West';
    assert.deepEqual([header.readUInt32BE(16),header.readUInt32BE(20)],
      wing ? [6880,2880] : [6336,3968],panel+' check PNG and LFS');
    for(let row=0;row<rows;row++) {
      const first = section(row*5), last = section(row*5+4);
      assert.equal(first.left,0);
      assert.equal(last.left+last.w,master.width);
      if(row) {
        const above = section((row-1)*5);
        assert(above.top+above.h-first.top>=64,'No room for a vertical join');
      } else assert.equal(first.top,0);
      if(row===rows-1) assert.equal(first.top+first.h,master.height);
      for(let col=1;col<5;col++) {
        const before = section(row*5+col-1), next = section(row*5+col);
        assert(before.left+before.w-next.left>=64,'No room for a soft join');
      }
    }
  }
}

function checkBlend() {
  // Identical samples must survive either cut right through the corners.
  for(const vertical of [true,false]) {
    const a=frame(180,180), b=frame(vertical?180:120,vertical?120:180);
    for(let y=0;y<180;y++) for(let x=0;x<180;x++)
      a.data.set([x,y,7,255],4*(y*180+x));
    const expected = a.data.slice();
    for(let y=0;y<b.height;y++) for(let x=0;x<b.width;x++)
      b.data.set([vertical?x:x+60,vertical?y+60:y,7,255],4*(y*b.width+x));
    blend(a,b,60,60,vertical);
    assert(a.data.every((v,i)=>v===expected[i]),'Join changed aligned pixels');
  }
}

function checkMargins() {
  // If a generated paving stone sits lower than its guide, alignment must
  // not repeat the last row of the source over a whole strip of the street.
  const guide=frame(96,96), art=frame(96,96);
  for(let y=0;y<96;y++) for(let x=0;x<96;x++) {
    const p=4*(96*y+x);
    const wave=j=>Math.round(124+90*Math.sin(j*.29)+14*Math.sin(x*.14));
    guide.data.set([2*y,wave(y),40,255],p);
    art.data.set([2*y,wave(y-8),40,255],p);
  }
  const result=place(guide,art,{width:96,height:96,w:96,h:96,x:0,y:0,top:0,left:0,scaleX:1,scaleY:1,inset:0});
  const bottom = Array.from({length:9},(_,i)=>result.data[4*((87+i)*96+48)+1]);
  assert(new Set(bottom).size>=6,'Bottom stretched during registration');
}

function checkPaving() {
  // A false match to a shadow must not buckle either market's last course.
  for(const panel of ['Skygarden','Morning']) {
    const {section} = layouts[panel];
    assert.equal(section(15).paving,undefined,'Bakery received ground constraints');
    for(let i=16;i<=19;i++) {
      const box=section(i), w=box.width;
      const dx=new Float32Array(w*box.height).fill(9);
      const dy=new Float32Array(dx.length).fill(-6);
      box.paving.plane(box,dx,dy);
      box.paving.pin(box,dx,dy);
      assert.deepEqual([dx[0],dy[0]],[9,-6],'Paving moved its upper edge');
      assert.equal(dx[240*w+w-1],0,'Paving retained a sideways shift');
      const at=x=>dy[260*w+x];
      if(i===18) assert(at(300)-at(20)>14,'Last mortar line lost its anchor');
      else assert.equal(at(300),at(20));
    }
  }
}

function checkDepth(panel,scene) {
  const {layer} = stairForeground(panel,scene);
  const ctx = layer.getContext('2d');
  const alpha = (x,y)=>ctx.getImageData(x,y,1,1).data[3];
  assert.equal(alpha(200,75),0,'Resident should be visible');
  const post = panel==='East' ? [277,206] : [416,230];
  assert.equal(alpha(...post),255,'Stone should hide the resident');
}

function checkMasters() {
  checkLayouts();
  checkBlend();
  checkMargins();
  checkPaving();
  console.log('Four master sizes, coverage, joins, paving and edge registration passed');
}
module.exports = {checkMasters,checkDepth};
