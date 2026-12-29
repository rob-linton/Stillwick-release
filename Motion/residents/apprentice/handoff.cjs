'use strict';
const {hipHeight,armLength}=require('./proportions.cjs');
const {clamp,smooth,lerp}=require('../path.cjs');
const {serving}=require('../bread.cjs');

const mix=(a,b,t)=>({x:lerp(a.x,b.x,t),y:lerp(a.y,b.y,t)});
const ease=(x,a,b)=>smooth(clamp((x-a)/(b-a)));

// The far hand slides under the paper tray, lifts it clear of the willow
// rim, then sets it down. The same gesture runs in reverse at the bakery.
function handoff({direction,reach,lean,full}) {
  const catchUp=ease(reach,0,.31), lift=ease(reach,.3,.94);
  const forge=direction>0;
  // The forge stool and bakery counter stay at their painted heights.
  const top=forge?{x:46.38,y:hipHeight-95.1}:{x:45,y:hipHeight-98};
  const tray=mix({x:20,y:6},top,lift);
  tray.y-=12*Math.sin(Math.PI*lift);
  const x=tray.x-13, y=tray.y+1;
  // Work back from the level tray to a wrist in the leaning coat's axes.
  const target={x:x*Math.cos(lean)+y*Math.sin(lean),y:y*Math.cos(lean)-x*Math.sin(lean)};
  return {tray,target,catchUp,lift,holding:full && reach>=.3};
}

function transfer(elbow,wrist,start,{target,catchUp}) {
  const hand=mix(wrist,target,catchUp);
  const x=hand.x-start.x, y=hand.y-start.y, d=Math.hypot(x,y);
  const bend=Math.sqrt(Math.max(0,(armLength/2)**2-(d/2)**2));
  const folded={x:start.x+.5*x-bend*y/d,y:start.y+.5*y+bend*x/d};
  return {joint:mix(elbow,folded,catchUp),hand};
}

function onPalm(c,motion) {
  const {tray,holding}=handoff(motion);
  if(!holding) return;
  c.save();
  c.rotate(-motion.lean);
  c.translate(tray.x,tray.y);
  c.scale(5/6,5/6);
  serving(c,false);
  c.restore();
}

module.exports={handoff,transfer,onPalm};
