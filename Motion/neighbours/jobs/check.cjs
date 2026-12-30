'use strict';
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const cast=require('../cast.cjs');
const {pose}=require('../pose.cjs');
const {step}=require('../legs.cjs');
const draw=require('../draw.cjs');
const {roles,parts,stations,pages,path,metadata,frame,w,h}=require('./pages.cjs');

const density=1.5, pivot=56, sole=208, ground=sole*density-1;

// Reconstruct the two instants when separate actor and furniture layers
// become one (and vice versa). All tools and both hands must stay in place.
function boundary(key,end) {
  const cell=createCanvas(w,h),c=cell.getContext('2d');
  if(stations.includes(key)) frame(c,key,'station',end);
  c.save();
  c.scale(density,density);
  c.translate(pivot,sole);
  draw(c,cast[key],'stand',0);
  c.restore();
  return Buffer.from(cell.data());
}

function support(key,i,at) {
  const rest=pose(cast[key],'stand',0),p={...rest};
  const {near,far}=require('./'+key+'.cjs')(p,i);
  for(const {shoulder,hand,side} of [near,far]) {
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<=59.4,at+' overextended arm');
    assert.deepEqual(step(p,side),step(rest,side),at+' sliding shoe');
  }
}

// Compare premultiplied pixels and retain one previous drawing across page
// boundaries so a discontinuity between two valid sheets is still caught.
function inspect(at,pixels,width,left,top,fresh,last,station) {
  let ink=0,jump=0,diff=0;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const k=4*(y*w+x),a=fresh[k+3],q=4*((top+y)*width+left+x);
    for(let j=0;j<4;j++) diff=Math.max(diff,Math.abs(pixels[q+j]-fresh[k+j]));
    if(a&&(x<4||y<4||x>=w-4||y>=h-4)) assert.fail(at+' ink at edge '+x+','+y);
    ink+=a;
    if(!station&&last.cell) jump+=Math.abs(last.cell[k+3]-a);
  }
  assert(diff<=2,at+' saved pixels differ by '+diff);
  assert(ink>0,at+' empty cell');
  if(station) return;
  for(const x of [-18,18]) {
    const solePixel=4*(ground*w+(pivot+x)*density)+3;
    assert(fresh[solePixel]>127,at+' no contact under shoe '+x);
  }
  if(last.cell) {
    assert(Math.abs(ink/last.ink-1)<.12,at+' abrupt change in painted area');
    assert(jump/ink<.35,at+' large jump in silhouette');
  }
  last.ink=ink;
  last.cell=Buffer.from(fresh);
}

async function checkPage(key,part,last) {
  const base=path(key,part),station=part==='station';
  const data=JSON.parse(readFileSync(base+'.json','utf8'));
  assert.deepEqual(data,metadata(part),'Stale layout in '+base);
  const {cells,fps}=data.clips[part];
  assert.deepEqual([data.pivot,data.foot,fps,cells.length],[pivot,sole,24,station?2:48]);
  const image=await loadImage(base+'.png');
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(image.width*image.height*4<=16*1024**2,'Review job page footprint in '+base);
  const sheet=createCanvas(image.width,image.height),cell=createCanvas(w,h);
  sheet.getContext('2d').drawImage(image,0,0);
  const pixels=sheet.data(),c=cell.getContext('2d');
  for(const [k,id] of cells.entries()) {
    const at=[key,part,k].join(' '),i=48*parts.indexOf(part)+k;
    frame(c,key,part,k);
    const fresh=cell.data();
    inspect(at,pixels,image.width,id%data.columns*w,Math.floor(id/data.columns)*h,fresh,last,station);
    if(stations.includes(key)) {
      // The strip beyond the toe belongs to the base of the workstation.
      const strip=fresh.subarray(4*(ground*w+145),4*(ground+1)*w);
      assert(strip.some((v,j)=>j%4===3&&v>127),at+' floating furniture');
      if(!last.base) last.base=Buffer.from(strip);
      assert(last.base.equals(strip),at+' moving furniture base');
    }
    if(station) continue;
    support(key,i,at);
    if(i===0||i===143) assert(boundary(key,i===0?0:1).equals(fresh),at+' join with standing pose');
  }
  return station?0:cells.length;
}

async function check() {
  let count=0;
  for(const key of roles) {
    const last={};
    for(const part of pages(key)) count+=await checkPage(key,part,last);
  }
  assert.equal(count,1008);
  return count;
}
if(require.main===module) check().then(n=>console.log(n,'job frames verified'))
  .catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
