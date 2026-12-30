'use strict';
const {ease,beat}=require('../pose.cjs');
const {rod,pen,local,shape,lit,ink,gradient}=require('../paint.cjs');
const {gold,hub}=require('../../effects/brass.cjs');
const {tray,loaf}=require('../bakery.cjs');
const carry=require('../carriage.cjs');
const {grip,level,mix,steam}=require('./kitchen.cjs');
const hearth=require('./hearth.cjs');

// Wind up the brass shutter, draw the hot peel, transfer one loaf to the
// waiting tray, and slide the peel back before collecting the order.
module.exports=function baker(p,i) {
  const load=beat(i,2,21,121,141), gripPeel=beat(i,22,40,109,121);
  const wind=ease(i,36,61), close=ease(i,107,120);
  const withdraw=beat(i,59,81,97,110), lift=beat(i,83,90,90,99);
  const transfer=ease(i,86,103);
  const angle=Math.PI*(.91+2*wind);
  const look=beat(i,29,40,69,89);
  const reach=beat(i,2,22,118,141);
  p.lean+=14*reach-12*withdraw+2.1*Math.sin(angle)*look;
  p.hip+=6.1*reach-4.8*withdraw-2*look;
  p.pitch+=.28*reach-.22*look-.16*lift;
  p.yaw-=12*load+15*lift;
  p.nod=reach-.93*look;
  p.smile+=.37*reach+.3*withdraw;
  p.eyes=Math.max(beat(i,19,21,22,25),beat(i,63,65,67,70),beat(i,115,117,118,121));
  p.breath=Math.sin(i*.14)*load*.87;
  p.hem=3.6*Math.sin(i*.16)*reach;
  p.sway=p.flutter=load*Math.sin(i*.14);
  const tx=mix(26,52,load), ty=mix(-105,-93,load)-beat(i,0,10,10,21)*5-4*beat(i,122,133,133,143);
  const pull=52-32*withdraw, wheel=beat(i,21,35,64,84);
  const crankX=51+7*Math.cos(angle), crankY=-137+7*Math.sin(angle);
  const bunX=mix(tx,pull+30,1-transfer),bunY=mix(ty-16,-133,1-transfer)-lift*5;
  const take=beat(i,61,81,105,121);
  const near=grip(p,1,mix(tx,pull,gripPeel),mix(ty+1.5,-123,gripPeel),-1.32+.47*gripPeel);
  const far=grip(p,-1,mix(mix(tx,crankX,wheel),pull+30,take*(1-transfer)),
    mix(mix(ty-8,crankY,wheel),bunY-2,take),-.6+.46*take);
  function setup(c) {
    hearth.carriage(c);
    hearth.oven(c,i,wind-close);
    rod(c,pull-4,-123,pull+43,-123,3.6,'#b96731');
    shape(c,'M'+(pull+12)+' -125h33v3h-30Z',gradient(c,63,0,101,0,gold),ink,.9);
    pen(c,'M'+(pull-3)+' -124h12',lit,1.1);
    if(i<86) loaf(c,bunX,bunY,0,1.08);
    hearth.shutter(c,wind-close);
    hub(c,51,-137,8.9);
    rod(c,51,-137,crankX,crankY,2.45,'#f9b555');
    hub(c,crankX,crankY,2.7);
    steam(c,102,-188,i,.7*beat(i,34,48,61,91),.41);
  }
  const behind=c=>level(c,p,setup);
  if(i===0||i===143) return {...carry(p),behind};
  return {near,far,behind,
    basket:c=>local(c,tx,ty-p.hip,0,()=>{
      // Set the top loaf farther back to free a space for the new one.
      const tuck=ease(i,19,29);
      if(tuck===1&&i<86) loaf(c,0,-8,.18,.97);
      tray(c);
      if(tuck<1) loaf(c,0,-16+8*tuck,.18,.97);
    }),
    offerItem:c=>level(c,p,()=>{
      if(i>=86) loaf(c,bunX,bunY,.18*transfer,mix(1.08,.97,transfer));
      steam(c,bunX,bunY-4,i,beat(i,65,78,109,137),.96);
    })};
};
