'use strict';
const assert=require('node:assert/strict');
const {createCanvas}=require('@napi-rs/canvas');
const head=require('../residents/apprentice/head.cjs');
const {legLight,sleeveLight}=require('../residents/apprentice/lighting.cjs');
const {face}=require('../residents/drawings.cjs');
const {delta,radians}=require('../residents/path.cjs');
const {frames}=require('../residents/Delivery.json');

// Render either side of the centre line as seen on screen. A mirrored
// drawing can change a cheek, earring or hair part without moving the chin.
function portrait(direction,yaw) {
  const canvas=createCanvas(160,136),c=canvas.getContext('2d');
  c.fillStyle='#ddd'; c.fillRect(0,0,160,136);
  c.translate(80,120); c.scale(direction*2.5,2.5);
  head(c,{direction,across:Math.sin(yaw),depth:Math.cos(yaw),
    sway:.75,smile:.5,gaze:direction*.5});
  return canvas.data();
}

module.exports=function checkTurns(states) {
  for(const yaw of [radians(.125),radians(179.875)]) {
    const a=portrait(-1,yaw),b=portrait(1,yaw);
    let change=0;
    for(let i=0;i<a.length;i++) change+=Math.abs(a[i]-b[i]);
    // Sum colour differences in equivalent black-to-white pixels.
    assert(change/(3*255)<100,'Visible seam across head turn at '+yaw);
  }
  let reversals=0;
  for(const [i,s] of states.entries()){
    const last=states.at(i-1),p=face(s),q=face(last);
    const shown=Math.atan2(p.depth,p.direction*p.across);
    assert(Math.abs(delta(shown,s.headYaw))<=radians(.125)+1e-8,'Skipped head view at '+i);
    assert(Math.abs(p.direction*p.gaze-q.direction*q.gaze)<=.125,'Eyes flicked at '+i);

    // Follow the anatomical side as the near and far leg trade places.
    const a=Math.cos(last.yaw), b=Math.cos(s.yaw);
    const tone=v=>Math.round(12*legLight(v));
    if(s.direction!==last.direction){
      reversals++;
      assert.equal(tone(a),tone(b),'Leg lighting flashed at '+i);
    }
    assert(Math.abs(tone(a)-tone(b))<=1,'Leg shadow skipped a tone at '+i);
    for(const side of [-1,1])
      assert(Math.abs(sleeveLight(side*a)-sleeveLight(side*b))<.1,'Sleeve flashed at '+i);

    // Compare shoe spacing at a common scale on the long stretches.
    const f=frames[i];
    const path=(s.action==='outward'||s.action==='return') && f.x>634 && f.x<1140;
    const deck=f.y<630 && f.x>=758 && f.x<970;
    if(path||deck) assert(Math.abs(f.far.x-f.near.x)*160/f.size<45,'Overstride at '+i);
  }
  assert(reversals>=8,'Missing turn');
  console.log('Profile angles, gaze, lighting and step length verified over',reversals,'reversals');
};
