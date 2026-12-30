'use strict';
const {shape,pen,local,rivet,rod,wash,dye,lit}=require('../../neighbours/paint.cjs');
const {ease,beat}=require('../../neighbours/pose.cjs');
module.exports=function carpenter(p,i) {
  // Two unequal taps seat a wooden peg. Register the peg top against
  // the cheek of the mallet at both points of impact.
  const tap=beat(i,11,14,14,18)+beat(i,18,21,21,24);
  const sink=2.2*ease(i,13,14)+3.2*ease(i,20,21);
  const a=.71+.67*tap;
  p.pitch+=.08*tap;
  const near={x:13,y:-35.5+sink-4.6*(1-tap),angle:-1.34-.42*(1-tap)};
  const far={x:27,y:-7};
  function base(c) {
    local(c,9,-24+sink,0,()=>{
      rod(c,0,1,0,13-sink,3.87,dye.gold[1]);
      rod(c,-3,0,3,0,1.21,lit);
    });
    shape(c,'M-10 -12L-4 -16H21L16 -11L16 -2H-10Z',wash(c,'russet',15,-14));
    shape(c,'M-10 -12L-4 -16H21L16 -11Z',wash(c,'gold',10,-15));
    pen(c,'M-6 -9Q2 -5 10 -9M8 -5L13 -7',lit,1.05);
    rivet(c,13,-8,1.57);
  }
  function tool(c) {
    local(c,4,0,a,()=>{
      rod(c,0,-22,0,5,3.28,dye.russet[0]);
      shape(c,'M-8 -25H8V-15H-8Z',wash(c,'umber',8,-24));
      for(const x of [-8,8]) rod(c,x,-25,x,-15,1.78,dye.gold[1]);
      rivet(c,0,-20,2.24);
    });
  }
  return {near,far,base,tool};
};
