'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const cast=require('./cast.cjs');
const {books,booksFor,path,plan,frame,density,w,h,layout}=require('./bake.cjs');
const {pose,clips,stride,fps}=require('./pose.cjs');
const {step}=require('./legs.cjs');
const river=require('./fishing.cjs');
const carriage=require('./carriage.cjs');

// Measure the physical contact point on both shoes in a moving reference
// frame, including the roll from heel to toe between stored drawings.
function support(r) {
  assert.equal(stride,80);
  for(let n=0;n<=1000;n++) {
    const t=n/1000;
    let planted=false;
    for(const side of [1,-1]) {
      const phase=(t+.03+(side===1?0:.5))%1;
      if(phase>.56) continue;
      const {x,y,roll}=step({r,t,walk:true},side);
      const edge=roll<0?-7:15;
      const dx=x+edge*(Math.cos(roll)-1)-8*Math.sin(roll);
      const dy=y+edge*Math.sin(roll)+8*Math.cos(roll);
      assert(Math.abs(dx+stride*(phase-.28))<1e-6,'sliding sole');
      assert(Math.abs(dy)<1e-6,'lost support');
      planted=true;
    }
    assert(planted);
  }
  for(let i=10;i<=13;i++) {
    const p=pose(r,'pass',i);
    const {hand}=carriage(p).near;
    assert.equal(p.pass,1);
    assert.equal(hand.angle,-Math.PI/2);
    assert.equal(hand.x+8,48);
    assert(Math.abs(p.hip+hand.y+102)<1e-6);
  }
  const ready=pose(r,'stand',0);
  assert.deepEqual(pose(r,'turn',clips.turn-1),{...ready,flip:-1});
  for(const clip of ['greet','pass','work','idle']) {
    assert.deepEqual(pose(r,clip,clips[clip]-1),ready);
  }
}

// The rod and trout are drawn in a separate native layer. Ensure an
// arbitrary resumed cel places both the cane and the hands on the same grip.
function checkFishing({grips,clips}) {
  const stand=pose(cast.fisher,'stand',0), packed=carriage(stand);
  assert.equal(grips.length,117);
  assert.deepEqual(grips[clips.cast.cells[0]],{
    x:packed.near.hand.x,y:-stand.hip-packed.near.hand.y,angle:river.packed
  });
  assert.equal(clips.haul.cells.at(-1),clips.cast.cells[0]);
  assert.equal(clips.cast.cells.at(-1),clips.watch.cells[0]);
  assert.equal(clips.watch.cells[0],clips.haul.cells[0]);
  assert(grips[clips.cast.cells[20]].angle>Math.PI/2,'no backswing');
  for(const [action,{cells}] of Object.entries(clips)) {
    let previous;
    for(const [i,id] of cells.entries()) {
      const p=river.fishing(action,i),{near,far}=carriage(p);
      const {x,y,angle}=grips[id];
      assert.equal(near.hand.x,x);
      assert.equal(-p.hip-near.hand.y,y);
      if(p.rod.brace===1) {
        assert(Math.abs(far.hand.x-x-12.5*Math.cos(angle))<1e-6);
        assert(Math.abs(-p.hip-far.hand.y-y-12.5*Math.sin(angle))<1e-6);
      }
      for(const {shoulder,hand,side} of [near,far]) {
        assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,'overreaching');
        assert.deepEqual(step(p,side),step(stand,side));
      }
      if(previous) {
        assert(Math.hypot(x-previous.x,y-previous.y)<6,'grip jump');
        assert(Math.abs(angle-previous.angle)<.25,'rod jump');
      }
      previous=grips[id];
    }
  }
}

async function checkSheet(r,book) {
  const name=path(r,book), image=await loadImage(name+'.png');
  const data=JSON.parse(readFileSync(name+'.json','utf8'));
  const expected=plan(book);
  assert.deepEqual(data,expected.data,'Stale layout in '+name);
  if(book==='river') checkFishing(data);
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(image.width*image.height*4<=25*1024**2,'review per-page decoded footprint');
  const sheet=createCanvas(image.width,image.height),cell=createCanvas(w,h);
  sheet.getContext('2d').drawImage(image,0,0);
  const ctx=cell.getContext('2d'),pixels=sheet.data(),used=new Set();
  let count=0;
  for(const action of books[book]) {
    const clip=data.clips[action];
    assert.equal(clip.fps,fps);
    assert.equal(clip.cells.length,clips[action]||river.clips[action]);
    let previous=null,previousInk=0;
    for(const [i,id] of clip.cells.entries()) {
      const at=[r.key,book,action,i].join(' ');
      assert(Number.isInteger(id)&&id>=0&&id<expected.poses.length,at+' invalid index');
      used.add(id);
      const left=id%data.columns*w,top=Math.floor(id/data.columns)*h;
      frame(ctx,r,action,i);
      const fresh=cell.data();
      let edge=0,contact=0,diff=0,ink=0,change=0;
      for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
        const k=4*(y*w+x), q=4*((top+y)*image.width+left+x);
        for(let ch=0;ch<4;ch++) diff=Math.max(diff,Math.abs(pixels[q+ch]-fresh[k+ch]));
        ink+=fresh[k+3];
        if(previous) change+=Math.abs(previous[k+3]-fresh[k+3]);
        if(!fresh[k+3]) continue;
        if(x<4||y<4||x>=w-4||y>=h-4) edge++;
        if(y===layout.foot*density-1&&fresh[k+3]>=127) contact++;
      }
      assert.equal(edge,0,at+' ink too close to edge');
      assert(contact>0,at+' no sole contact');
      assert(diff<=2,at+' differs by '+diff+' premultiplied levels against fresh drawing');
      // An omitted layer or a turn that flashes between two drawings
      // can still match its source. Guard the visible silhouette as well.
      if(previous) {
        assert(Math.abs(ink/previousInk-1)<.12,at+' abrupt change in painted area');
        assert(change/ink<.35,at+' large jump in silhouette');
      }
      previous=Buffer.from(fresh);
      previousInk=ink;
      count++;
    }
  }
  assert.equal(used.size,expected.poses.length);
  return count;
}
async function check() {
  const roles=Object.keys(cast);
  assert.deepEqual(roles.sort(),['baker','child','elder','fisher','fruit','merchant','post','tea']);
  assert.equal(fps,24);
  assert.deepEqual([layout.width,layout.height,layout.pivot,layout.foot,density],[112,216,56,208,1.5]);
  let count=0;
  for(const r of Object.values(cast)) {
    support(r);
    for(const book of booksFor(r)) count+=await checkSheet(r,book);
  }
  count+=await require('./jobs/check.cjs')();
  console.log(roles.length,'neighbours and',count,'frames verified, including poses, supporting feet, continuity, margins and saved pixels');
}
if(require.main===module) check().catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
