'use strict';
const {ease,beat}=require('../pose.cjs');
const {elbow}=require('../arms.cjs');
const {local}=require('../paint.cjs');
const {pear,basket}=require('../bakery.cjs');
const tree=require('./orchard.cjs');
const carry=require('../carriage.cjs');

// Settle the green pear in the basket, reach for the ripe one, twist its
// stem free at half past, then cushion the landing and check the basket.
module.exports=function fruit(p,i) {
  const motion=beat(i,0,14,125,143),stretch=beat(i,19,54,71,101);
  const pull=beat(i,52,71,72,83),check=beat(i,83,104,117,139);
  const twist=beat(i,55,69,72,82);
  const release=i>=72, recoil=release?Math.sin((i-72)*.49)*Math.exp(-(i-72)/9):0;
  const wind=Math.sin(.13*i)*motion;
  const tip={x:58-4*pull,y:-157+9*pull-5*recoil};
  p.lean+=9*stretch+3*check;
  p.hip+=1.9*check-1.4*stretch;
  p.breath+=1.4*stretch+.42*wind;
  p.yaw-=10*check+6*stretch;
  p.pitch+=.19*beat(i,2,11,18,33)-.12*stretch+.24*check;
  p.eyes=Math.max(beat(i,10,13,14,17),beat(i,72,75,76,79),beat(i,119,122,123,126));
  p.smile+=.61*check;
  p.flutter=.55*wind-1.4*pull;
  p.hem+=2*wind;
  const load={x:26+4*check-4*stretch,y:-12+6*stretch+3*pull+2*check};
  const near=elbow(p,1,{x:load.x,y:load.y+1.5,angle:-1.32});
  const gather=beat(i,17,52,72,107);
  const rest=load.y-8-14*beat(i,78,90,94,112);
  const g={x:load.x+(tip.x-load.x)*gather+4*check,
           y:rest+(tip.y+7-p.hip-rest)*gather,angle:-.6-.44*stretch+.59*twist};
  // After release the hand takes the fruit down as the branch rebounds.
  if(release) {
    g.y=rest+(-141-p.hip-rest)*gather;
    g.x=load.x+(54-load.x)*gather+4*check;
  }
  const behind=c=>local(c,0,-p.hip,0,()=>tree(c,tip,.13*wind+.35*recoil,!release));
  if(i===0||i===143) return {...carry(p),behind};
  return {near,far:elbow(p,-1,g),behind,
    basket:c=>local(c,load.x,load.y,0,()=>basket(c)),
    offerItem(c) {
      const put=beat(i,0,18,122,143);
      pear(c,load.x-4*put,load.y-19+6*put,'moss');
      if(release) {
        const tuck=ease(i,104,120);
        local(c,g.x*(1-tuck)+(load.x+6)*tuck,(g.y-7)*(1-tuck)+(load.y-11)*tuck,.52*twist,()=>{
          c.globalAlpha*=1-tuck; pear(c,0,0,'gold');
        });
      }
    }};
};
