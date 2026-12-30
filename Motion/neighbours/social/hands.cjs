'use strict';
const carriage=require('../carriage.cjs');
const {pose,beat}=require('../pose.cjs');
const {clips}=require('./acting.cjs');
const {elbow}=require('../arms.cjs');
const {PI,sin,atan2}=Math;
const mix=(from,to,t)=>from+(to-from)*t;

function lift(p,arm) {
  const {hand,elbow:joint}=arm,{amount,x,y,angle}=p.raise;
  const start=hand.angle??atan2(joint.x-hand.x,hand.y-joint.y);
  // Lead out around the carried object and let the fingers trail the arm.
  const arc=p.r.key==='post'?7:4;
  const raised=elbow(p,1,{
    x:mix(hand.x,x,amount)+arc*sin(PI*amount),
    y:mix(hand.y,y,amount),
    angle:mix(start,angle,amount**1.2),
  });
  const h=raised.hand,e=raised.elbow;
  const forearm=atan2(e.x-h.x,h.y-e.y);
  h.angle+=.48*sin(forearm-h.angle)*sin(PI*amount);
  return raised;
}

module.exports=function hands(p,action,i) {
  const arms=carriage(p);
  if(!p.support) return arms;
  if(arms.offerItem&&action!=='offer') {
    // Slide under the tray before lowering it to the hip. The tea
    // keeper has furthest to reach, from the handle down to the tray.
    const end=clips[action]-1;
    const rest=carriage({...p,pass:0,stow:0});
    const a=rest.far.hand,b=rest.near.hand,h=arms.far.hand;
    const shift=beat(i,0,5,end-6,end)-p.stow;
    arms.far=elbow(p,-1,{x:h.x+(b.x-a.x)*shift,y:h.y+(b.y-a.y)*shift,
      angle:h.angle+(b.angle-a.angle)*shift});
  } else if(arms.implement&&!arms.basket) {
    // A folded rod, map, letter or pinwheel starts in the near fist.
    // Bring the free hand to the shared grip before the near wrist rises.
    // In carriage both wrists converge to the same point as stow reaches 1.
    const rest=carriage({...p,pass:0,stow:0});
    const a=rest.near.hand,b=rest.far.hand,h=arms.far.hand;
    const join=(1-p.stow)*p.support;
    arms.far=elbow(p,-1,{x:h.x+(a.x-b.x)*join,y:h.y+(a.y-b.y)*join});
  }
  if(action==='offer') {
    // The native gift is registered on the original pass, including its
    // approach and departure. Secondary motion must not change that path.
    arms.near=elbow(p,1,carriage(pose(p.r,'pass',i)).near.hand);
  } else if(p.raise) arms.near=lift(p,arms.near);
  return arms;
};
