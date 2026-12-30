'use strict';
const {beat,ease}=require('../pose.cjs');
const {local,pen,lit}=require('../paint.cjs');
const {elbow}=require('../arms.cjs');
const carriage=require('../carriage.cjs');
const {pinwheel}=require('../street.cjs');
const carp=require('./carp.cjs');

// A folded festival kite in the free hand. Wind spins the pinwheel,
// takes the silk and tugs the child forward, then the child reels it in.
module.exports=function child(p,i) {
  if(!i||i===143) return carriage(p);
  const take=beat(i,0,17,124,143), unfurl=beat(i,14,37,110,130);
  const aloft=beat(i,36,62,87,113), gust=beat(i,49,71,76,91);
  const push=beat(i,17,35,37,55), catchKite=beat(i,90,111,115,132);
  const reach=push+catchKite, wind=beat(i,9,37,109,139);
  const crouch=beat(i,9,21,21,36)+beat(i,75,84,85,97)+beat(i,113,122,123,138);
  const spring=beat(i,25,36,36,48)+beat(i,98,109,110,123);
  p.hip+=5.1*crouch-1.54*spring+2.8*gust;
  p.lean+=5.1*unfurl+4.9*reach-10*gust+2.1*crouch;
  p.pitch=.38*beat(i,1,14,19,38)-.29*beat(i,36,59,80,104)+.37*beat(i,113,126,130,143);
  p.nod=.7*(take-aloft)-.6*gust;
  p.eyes=Math.max(beat(i,17,19,20,22),beat(i,49,51,52,54),beat(i,114,116,117,119));
  p.yaw-=16*take-12*reach+13*gust;
  p.smile+=.21*unfurl+.84*aloft+.34*reach;
  p.sway=wind*(.31*Math.sin(i*.22)+.9*gust);
  p.hem=wind*(2.3+1.48*Math.sin(i*.42))+2.9*spring;
  p.flutter=Math.sin(i*.25)*wind;
  p.breath=wind*(.56*Math.sin(i*.19)+.31);
  // The rotor comes to rest on the original four colours.
  p.job=(ease(i,8,67)+ease(i,53,141))*.6;
  const near={x:19.7-4*take+9*aloft+9*gust,y:-1+3*take-18*aloft-16*gust};
  const far={x:22.06+15*take+17*reach-8*gust,y:17-18*take-44*reach-8*aloft};
  const lean=.28+.056*p.sway;
  const spool={x:near.x+24*Math.sin(lean),y:near.y-24*Math.cos(lean)};
  // After release, the kite climbs independently of the lowering hand.
  // The second reach meets the hoop on the way down.
  const mouth=aloft>0
    ? {x:57+aloft*(5*Math.sin(i*.15)-4),y:-48+aloft*(-36+5*Math.sin(i*.16))}
    : {x:far.x+3,y:far.y-3};
  function fly(c) {
    if(take<=0) return;
    c.save();
    c.globalAlpha*=ease(i,10,18)*(1-ease(i,125,135));
    // Two short cords join the hoop to a single thread. Slack hangs
    // between the brass hub and the hoop before the first gust.
    const angle=.71*(1-unfurl)+.16*Math.sin(i*.26)*wind-.14*gust;
    const height=.27+.73*unfurl, width=.09+.91*unfurl;
    const knot={x:mouth.x-7*height,y:mouth.y+7*height};
    const path='M'+spool.x+' '+spool.y+'Q'+((spool.x+knot.x)/2-6*aloft)+' '+
      ((spool.y+knot.y)/2+21*(1-aloft))+' '+knot.x+' '+knot.y;
    pen(c,path,'#3d2431',1.63);
    pen(c,path,'#ffdf9c',.72);
    const cords='M'+(mouth.x+height*8*Math.sin(angle))+' '+(mouth.y-height*8*Math.cos(angle))+
      'L'+knot.x+' '+knot.y+'L'+(mouth.x-height*8*Math.sin(angle))+' '+(mouth.y+height*8*Math.cos(angle));
    pen(c,cords,'#451b25',1.31);
    pen(c,cords,lit,.54);
    local(c,mouth.x,mouth.y,angle,()=>{
      c.scale(width,height);
      carp(c,i,unfurl);
    });
    c.restore();
  }
  return {near:elbow(p,1,near),far:elbow(p,-1,far),offerItem:fly,
    implement:c=>local(c,near.x,near.y,0,()=>pinwheel(c,p))};
};
