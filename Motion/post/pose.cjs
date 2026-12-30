'use strict';
const {arm,performance}=require('../families/acting.cjs');
const {elbow}=require('../neighbours/arms.cjs');
const {mix}=require('../neighbours/jobs/kitchen.cjs');
const {ease,beat}=require('../neighbours/pose.cjs');
const {sin,PI,atan2}=Math;

// Grip points in the painting, measured from the sole. Convert to the
// moving torso once. The writer can lean without moving the paper.
function grasp(p,side,x,y,angle=-1.2,t=1) {
  const rest=arm(p,side);
  const h=rest.hand;
  const a=h.angle??atan2(rest.elbow.x-h.x,h.y-rest.elbow.y);
  return elbow(p,side,{x:mix(h.x,x-(p.shift||0),t),y:mix(h.y,y-p.hip,t),angle:mix(a,angle,t)});
}

function incline(p,t,depth,tip) {
  p.lean+=depth*t;
  p.hip+=t*1.4;
  p.yaw-=10*t;
  p.nod+=.68*t;
  p.pitch+=tip*t;
  p.breath-=t;
  p.hem-=1.03*t;
  p.sway+=.19*t;
  return p;
}
function base(r,t,depth=5,tip=.22) {
  const p=incline(performance(r,'stand',0),beat(t,0,.33,.69,1),depth,tip);
  p.breath+=.9*sin(2*PI*t);
  p.eyes=beat(t,.05,.12,.13,.19);
  p.yaw-=12*beat(t,.01,.17,.18,.37);
  p.hem+=1.5*sin(PI*2*t);
  p.sway+=.26*sin(PI*2*t);
  return p;
}
module.exports={grasp,base,mix,ease,beat,sin,PI};
