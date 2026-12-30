'use strict';
const {performance,arm}=require('../families/acting.cjs');
const {ease}=require('../neighbours/pose.cjs');
const {elbow}=require('../neighbours/arms.cjs');
const {performance:tea}=require('../neighbours/teaTime/motion.cjs');
const {PI,sin,cos,atan2}=Math;
const mix=(a,b,t)=>a+(b-a)*t;

// Schoolchildren take more steps. Fix both grips relative to the sole
// plane throughout the cycle and let each elbow absorb its own bounce.
// The lane uses the same palm targets at every scale, even on an incline.
function link(p,i,release) {
  const child=['girl','child','maiden','youth'].includes(p.r.name);
  const weight=release?1-ease(i,0,8):1;
  const x=child?39:-28, y=child?-121:-92;
  const angle=child?-1.61:.81;
  p.glance=.36*weight;
  p.pitch+=weight*(child?-.13:.105);
  p.smile+=.45*weight;
  p.yaw-=(child?2:13)*weight;
  return aim(p,1,x+4*sin(angle),y-p.hip-4*cos(angle),angle,weight);
}

function aim(p,side,x,y,angle,w) {
  const ready=arm(p,side),h=ready.hand;
  const a=h.angle??atan2(ready.elbow.x-h.x,h.y-ready.elbow.y);
  return elbow(p,side,{x:mix(h.x,x,w),y:mix(h.y,y,w),angle:mix(a,angle,w)});
}

// The helper places a palm behind the other person's shoulder. The
// bereaved neighbour closes their eyes and leans into the embrace.
function touch(p,t,helper) {
  const close=ease(t,.07,1),eyes=ease(t,.18,.83);
  p.eyes=eyes;
  p.yaw-=(helper?10:42)*ease(t,0,.69);
  p.lean+=close*(helper?9:p.r.name==='fisher'?7:13);
  p.hip+=close*(helper?1.5:6.5);
  p.pitch=eyes*(helper?.19:.33);
  p.nod=eyes;
  p.smile-=eyes*(helper?.38:.9);
  p.breath=-close*1.8;
  p.sway=.19*sin(t*PI);
  const reach=ease(t,0,.91);
  const near=helper?aim(p,1,44,-40,-1.35,reach):aim(p,1,29,-23,-1.78,reach);
  const far=aim(p,-1,39,-30,-1.52,reach);
  return {p,near,far};
}

function sit(r,action,i) {
  // The salon rig solves contact between lips, porcelain rim and both
  // wrists. Retain the off-duty wardrobe and hands through the descent.
  const key=r.name==='girl'?'fruit':['fisher','fruit','baker','post','elder','tea'].includes(r.from)?r.from:'post';
  const p=tea({...r,key,bend:r.bend+(r.name==='girl'?3:0)},action,i);
  p.r=r;
  p.glaze=key;
  const {near,far}=p.hands;
  for(const a of [near,far]) {
    const rest=arm(p,a.side);
    const w=action==='sit'?ease(i,4,20):1;
    if(w===1) continue;
    const angle=atan2(rest.elbow.x-rest.hand.x,rest.hand.y-rest.elbow.y);
    Object.assign(a,elbow(p,a.side,{x:mix(rest.hand.x,a.hand.x,w),y:mix(rest.hand.y,a.hand.y,w),
      angle:mix(angle,a.hand.angle??angle,w)}));
  }
  p.voice=p.speaking;
  return {p,near,far};
}

function acting(r,action,i) {
  if(['sit','sip','listen'].includes(action)) return sit(r,action,i);
  const key={linked:'walk',unlink:'stand',hug:'stand',lean:'stand'}[action]||action;
  const p=performance(r,key,key==='stand'?0:i);
  if(action==='bow'&&r.name==='fisher') p.lean=4+(p.lean-4)*.58;
  if(action==='hug'||action==='lean') return touch(p,i/10,action==='hug');
  const near=action==='linked'||action==='unlink'?link(p,i,action==='unlink'):arm(p,1);
  return {p,near,far:arm(p,-1)};
}
module.exports=acting;
