'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const road=require('../bake.cjs');
const {path,w,h,layout,density}=road;
const cast=require('../cast.cjs');
const {frame,plan,roles}=require('./bake.cjs');
const {performance,lips}=require('./motion.cjs');

function checkPose(r,action,i,at) {
  const p=action==='rise'?performance(r,'sit',35-i):performance(r,action,i);
  for(const side of ['near','far']) {
    const {ankle}=p.knees[side],{hand,shoulder}=p.hands[side];
    assert(Math.abs(ankle.y+p.hip+8)<1e-6&&ankle.roll===0,at+' raised heel');
    assert(Math.abs(ankle.x+p.shift-(side==='near'?18:-18))<1e-6,at+' sliding sole');
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,at+' overreaching');
  }
  const {x,y,angle}=p.cup;
  if(action==='sit'&&i>=18&&i<=20) {
    assert(Math.abs(x+p.shift-40)<1e-6&&Math.abs(y+p.hip+91)<1e-6,at+' cup off table');
  }
  if(action==='sip'&&i>=22&&i<=26) {
    const mouth=lips(p);
    assert(Math.hypot(x-9*Math.cos(angle)-mouth.x,y-9*Math.sin(angle)-mouth.y)<1e-6,
      at+' sip missed lips');
  }
  if(action==='listen') assert(y>-37&&y<-34,at+' raised cup while speaking');
  if(action==='listen'||action==='sip') {
    assert(p.chair===1&&p.serve===1&&p.hip===-55,at+' moved off cushion');
  }
}

async function sheet(r) {
  const file=path(r,'salon'),image=await loadImage(file+'.png');
  const data=JSON.parse(readFileSync(file+'.json','utf8')),{data:expected,poses}=plan();
  assert.deepEqual(data,expected,file+' metadata out of date');
  assert.deepEqual([image.width,image.height],[2016,3240]);
  assert(image.width*image.height*4<=25*1024**2);
  const atlas=createCanvas(image.width,image.height),cel=createCanvas(w,h);
  atlas.getContext('2d').drawImage(image,0,0);
  const pixels=atlas.data(),ctx=cel.getContext('2d'),seen=new Set();
  let count=0,previous,previousInk;
  road.frame(ctx,r,'stand',0);
  const stand=Buffer.from(cel.data());
  for(const [action,length] of Object.entries({sit:36,sip:48,listen:36,rise:36})) {
    const {fps,cells}=data.clips[action];
    assert.equal(fps,24);
    assert.equal(cells.length,length);
    for(const [i,id] of cells.entries()) {
      const at=[r.key,'salon',action,i].join(' ');
      assert(Number.isInteger(id)&&id>=0&&id<poses.length,at+' invalid index');
      seen.add(id);
      checkPose(r,action,i,at);
      frame(ctx,r,action,i);
      const fresh=cel.data();
      if(action==='sit'&&!i||action==='rise'&&i===35) assert(fresh.equals(stand),at+' stand mismatch');
      const left=id%data.columns*w,top=Math.floor(id/data.columns)*h;
      let edge=0,ink=0,contact=0,change=0,difference=0;
      for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
        const k=4*(y*w+x),q=4*((y+top)*image.width+x+left),alpha=fresh[k+3];
        for(let n=0;n<4;n++) difference=Math.max(difference,Math.abs(pixels[q+n]-fresh[k+n]));
        ink+=alpha;
        if(previous) change+=Math.abs(alpha-previous[k+3]);
        if(!alpha) continue;
        if(x<4||y<4||x>=w-4||y>=h-4) edge++;
        if(y===layout.foot*density-1&&alpha>=127) contact++;
      }
      assert.equal(edge,0,at+' ink too close to edge');
      assert(contact>0,at+' no sole contact');
      assert(difference<=2,at+' saved page differs from source by '+difference);
      if(previous) {
        assert(Math.abs(ink/previousInk-1)<.12,at+' abrupt change in painted area');
        assert(change/ink<.35,at+' large jump in silhouette');
      }
      previous=Buffer.from(fresh);
      previousInk=ink;
      count++;
    }
  }
  assert.equal(seen.size,116);
  return count;
}
async function check() {
  assert.deepEqual(roles.slice().sort(),['baker','elder','fisher','fruit','post','tea']);
  let n=0;
  for(const key of roles) n+=await sheet(cast[key]);
  console.log(roles.length,'tea guests and',n,'frames verified, including seated joins, cups, feet and saved pixels');
  return n;
}
if(require.main===module) check().catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
