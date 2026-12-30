'use strict';
const acting=require('../stories/acting.cjs');
const {performance,arm}=require('../families/acting.cjs');
const {elbow}=require('../neighbours/arms.cjs');
const {kneeAt}=require('../neighbours/legs.cjs');
const {grasp,ease,mix,beat,sin,PI}=require('../post/pose.cjs');
const {local}=require('../neighbours/paint.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');

// All contacts are in 200-unit figure coordinates measured from the soles.
// An older craftsperson reaches the same nail with a shorter stride.
function size(r) {
  if(['retired','grandad','elder'].includes(r.name)) return .91;
  if(['girl','child'].includes(r.name)) return .65;
  if(['maiden','youth'].includes(r.name)) return .855;
  return 1;
}

function bend(r,t,seat=false) {
  const {p}=acting(r,'sit',t*35);
  delete p.cup;
  delete p.chair;
  const d=p.depth;
  if(seat) {
    // A child's feet leave the ground as the seat takes the weight.
    p.hip-=d*53*(1/size(r)-1);
  } else {
    // A working crouch balances over the leading foot. Both boots stay
    // planted and the skirt follows the new knee rather than the shadow.
    p.shift*=.23;
    p.hip+=d*1.4;
    p.lean+=d*13;
    p.pitch+=d*.38;
    p.nod+=d*.74;
    p.yaw-=d*7;
  }
  for(const [leg,sign] of [[p.knees.near,1],[p.knees.far,-1]]) {
    const ankle=leg.ankle;
    ankle.x=18*sign-p.shift;
    if(!seat||size(r)>=.9) ankle.y=-8-p.hip;
    leg.knee=kneeAt(p,leg.a,ankle);
  }
  return p;
}

function resting(p) {
  const hand=side=>grasp(p,side,side>0?9:22,p.hip-24,-1.06,p.depth);
  return {p,near:hand(1),far:hand(-1)};
}
function ready(r,t,seat) {
  return resting(bend(r,t,seat));
}

// Ease out of the lap or coat pocket, never slide a hand with the canvas.
// The point [x,y] is the centre of the closed fingers, not the wrist.
function grip(p,side,[x,y,a=-1.45],amount) {
  const rest=(p.depth?resting(p)[side===1?'near':'far']:arm(p,side));
  const h=rest.hand, start=h.angle??Math.atan2(rest.elbow.x-h.x,h.y-rest.elbow.y);
  return elbow(p,side,{
    x:mix(h.x,x+4*sin(a)-(p.shift||0),amount),
    y:mix(h.y,y-4*Math.cos(a)-p.hip,amount)-3*sin(amount*PI),
    angle:mix(start,a,amount)
  });
}

function hold(p,load,front,back,draw) {
  const near=grip(p,1,front,load);
  const far=grip(p,-1,back,load);
  const tool=draw?c=>local(c,-(p.shift||0),-p.hip,0,()=>fade(c,load,()=>draw(c))):null;
  return {p,near,far,tool};
}

function work(r,high,t,load) {
  const p=high?performance(r,'stand',0):bend(r,1);
  const cycle=sin(2*PI*t);
  p.lean+=load*8;
  p.pitch+=load*(high?.19:.07);
  p.breath+=cycle*.7;
  p.hem+=1.2*cycle;
  p.nod+=.48*load;
  p.eyes=beat(t,.03,.12,.13,.22);
  p.sway+=.22*cycle;
  p.yaw-=7*load;
  return p;
}
module.exports={size,ready,hold,work,bend,grip,ease,mix,beat,sin,PI};
