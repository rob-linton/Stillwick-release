'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const cast=require('../cast.cjs');
const road=require('../bake.cjs');
const {pose}=require('../pose.cjs');
const carriage=require('../carriage.cjs');
const {step}=require('../legs.cjs');
const {plan,frame}=require('./bake.cjs');
const {layout:{pivot,foot},w,h,density}=road;

function anatomy(at,{p,near,far},previous,action,i) {
  for(const arm of [near,far]) {
    const {hand,shoulder,side}=arm;
    assert.deepEqual(step(p,side),step(pose(p.r,'stand',0),side),at+' sliding shoe');
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<=59.4,at+' overextended arm');
    if(previous) {
      const prior=side===1?previous.near:previous.far;
      for(const joint of ['hand','elbow']) {
        const a=arm[joint],b=prior[joint];
        assert(Math.hypot(a.x-b.x,a.y-b.y)<11,at+' sudden '+joint+' jump');
      }
    }
  }
  if(action==='offer') {
    const pass=pose(p.r,'pass',i);
    assert.equal(p.hip,pass.hip);
    assert.deepEqual(near.hand,carriage(pass).near.hand,at+' gift left palm');
    if(i>=10&&i<=13) {
      assert.equal(near.hand.x+8,48);
      assert.equal(p.hip+near.hand.y,-102);
      assert.equal(near.hand.angle,-Math.PI/2);
    }
  }
}

function inspect(at,pixels,stride,left,top,fresh,previous) {
  let diff=0,ink=0,change=0;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const k=4*(y*w+x),q=4*((top+y)*stride+left+x),a=fresh[k+3];
    for(let ch=0;ch<4;ch++) diff=Math.max(diff,Math.abs(pixels[q+ch]-fresh[k+ch]));
    if(a&&(x<4||x>=w-4||y<4||y>=h-4)) assert.fail(at+' ink at edge '+x+','+y);
    ink+=a;
    if(previous) change+=Math.abs(previous.pixels[k+3]-a);
  }
  assert(diff<=2,at+' saved pixels differ by '+diff);
  for(const x of [-18,18]) {
    const sole=4*((foot*density-1)*w+(pivot+x)*density)+3;
    assert(fresh[sole]>127,at+' no contact under shoe '+x);
  }
  if(previous) {
    assert(Math.abs(ink/previous.ink-1)<.12,at+' abrupt change in painted area');
    assert(change/ink<.35,at+' large jump in silhouette');
  }
  return ink;
}

async function book(r) {
  const base=road.path(r,'social'),data=JSON.parse(readFileSync(base+'.json','utf8'));
  const {poses,data:expected}=plan();
  assert.deepEqual(data,expected,'Stale layout in '+base);
  assert.deepEqual([w,h,pivot,foot,density],[168,324,56,208,1.5]);
  const image=await loadImage(base+'.png');
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(image.width*image.height*4<=25*1024**2,'Review decoded footprint in '+base);
  const sheet=createCanvas(image.width,image.height),cell=createCanvas(w,h);
  sheet.getContext('2d').drawImage(image,0,0);
  const pixels=sheet.data(),c=cell.getContext('2d'),used=new Set();
  road.frame(c,r,'stand',0);
  const stand=Buffer.from(cell.data());
  let count=0;
  for(const [action,n] of Object.entries({wave:36,talk:48,watch:36,offer:24})) {
    const {cells,fps}=data.clips[action];
    assert.deepEqual([cells.length,fps],[n,24]);
    let previous,high=0,lean=0,blink=0,syllables=0;
    for(const [i,id] of cells.entries()) {
      const at=[r.key,action,i].join(' ');
      assert(Number.isInteger(id)&&id>=0&&id<poses.length,at+' invalid cell');
      used.add(id);
      const drawing=frame(c,r,action,i),fresh=cell.data();
      anatomy(at,drawing,previous,action,i);
      if(!i||i===n-1) assert(stand.equals(fresh),at+' join with road stand');
      const {p,near}=drawing;
      if(near.hand.y<-r.chin-8&&p.open>.9) high++;
      if(p.voice>.5&&previous.p.voice<=.5) syllables++;
      lean=Math.max(lean,p.lean-r.bend);
      blink=Math.max(blink,p.eyes);
      const left=id%data.columns*w,top=Math.floor(id/data.columns)*h;
      const ink=inspect(at,pixels,image.width,left,top,fresh,previous);
      previous={...drawing,pixels:Buffer.from(fresh),ink};
      count++;
    }
    assert(blink>.9,r.key+' '+action+' missing blink');
    if(action==='wave') assert(high>=8,r.key+' wave too low');
    if(action==='talk') assert(syllables>=3,r.key+' indistinct speech');
    else assert.equal(syllables,0);
    if(action==='watch') assert(lean>3,r.key+' missing attentive lean');
  }
  assert.equal(used.size,poses.length);
  return count;
}

async function check() {
  let count=0;
  for(const r of Object.values(cast)) count+=await book(r);
  assert.equal(count,1152);
  return count;
}
if(require.main===module) check().then(n=>console.log(n,'social frames verified'))
  .catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
