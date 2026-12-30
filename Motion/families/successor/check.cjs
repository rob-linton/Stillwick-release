'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const street=require('../../neighbours/bake.cjs');
const {baker}=require('../../neighbours/cast.cjs');
const {lips}=require('../../neighbours/teaTime/motion.cjs');
const {anchors}=require('../markers.cjs');
const {inspect}=require('../inspect.cjs');
const {path,books,plan,frame}=require('./pages.cjs');
const json=name=>JSON.parse(readFileSync(name+'.json','utf8'));

function seated(at,p,action,i) {
  for(const {ankle} of [p.knees.near,p.knees.far]) {
    assert(Math.abs(ankle.y+p.hip+8)<1e-6&&ankle.roll===0,at+' raised heel');
    assert(Math.abs(Math.abs(ankle.x+p.shift)-18)<1e-6,at+' sliding sole');
  }
  if(action==='sip'&&i>=22&&i<=26) {
    const {x,y,angle}=p.cup,mouth=lips(p);
    assert(Math.hypot(x-9*Math.cos(angle)-mouth.x,y-9*Math.sin(angle)-mouth.y)<1e-6,
      at+' cup missed the mouth');
  }
}

async function pageCheck(page,ready) {
  const {data,poses}=plan(page),{neck,palm,...stored}=json(path(page));
  const w=data.width*street.density,h=data.height*street.density;
  assert.deepEqual(stored,json(street.path(baker,page)),page+' incompatible with original schedule');
  assert.deepEqual(stored,data,page+' stale schedule');
  assert.equal(neck.length,poses.length);
  if(page==='road'||page==='social') assert.equal(palm.length,poses.length);
  const image=await loadImage(path(page)+'.png');
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(image.width*image.height*4<=25*1024**2);
  const atlas=createCanvas(image.width,image.height),cell=createCanvas(w,h),c=cell.getContext('2d');
  atlas.getContext('2d').drawImage(image,0,0);
  const pixels=atlas.data();
  for(const [id,{action,i}] of poses.entries()) {
    const at=['Successor',page,action,i].join(' ');
    const model=frame(c,page,action,i),fresh=cell.data(),points=anchors(model);
    assert.deepEqual(neck[id],points.neck,at+' unregistered pin');
    if(palm) assert.deepEqual(palm[id],points.palm,at+' unregistered hand');
    for(const {hand,shoulder} of [model.near,model.far]) {
      assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,at+' overreach');
    }
    if(model.p.knees) seated(at,model.p,action,i);
    if(!id&&w===street.w) assert(fresh.equals(ready),at+' discontinuity at stand');
    const left=id%data.columns*w,top=Math.floor(id/data.columns)*h;
    inspect(at,pixels,image.width,left,top,fresh,w);
  }
  return poses.length;
}
async function check() {
  const stand=createCanvas(street.w,street.h);
  frame(stand.getContext('2d'),'road','stand',0);
  let count=0;
  for(const page of books) count+=await pageCheck(page,stand.data());
  console.log(books.length,'successor pages and',count,'drawings verified against bakery schedules');
}
if(require.main===module) check().catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
