'use strict';
const {shape,pen,oval,local,wash,lit,dye,ink}=require('../../neighbours/paint.cjs');
const {ease,beat}=require('../../neighbours/pose.cjs');
module.exports=function doctor(p,i) {
  const squeeze=beat(i,9,13,14,19);
  const drip=ease(i,13,18),settle=beat(i,17,19,19,24);
  const far={x:35,y:-10-4*settle},near={x:34,y:-53+2.4*squeeze-4*settle};
  function base(c) {
    local(c,4,-4,0,()=>{
      shape(c,'M-4 -13V-18H4V-13Q11 -7 8 1Q0 7 -8 1Q-11 -7 -4 -13Z',
        wash(c,'azure',11,-16),ink,1.2);
      shape(c,'M-8 -6Q0 '+(-1-8*settle)+' 8 -7L7 0Q0 5 -7 0Z',
        wash(c,'jade',8,-8),null);
      pen(c,'M-5 -18H5M-4 -10Q-7 -7 -6 -5M1 0L5 -2',lit,1.42);
      pen(c,'M-3 -4H3M0 -7V-1',lit,1.94);
    });
  }
  function tool(c) {
    local(c,5,0,0,()=>{
      shape(c,'M-2 1V7L0 11L2 7V1Z',wash(c,'silver',3),ink,.85);
      oval(c,0,-4,4.25-.9*squeeze,6.9,ink);
      oval(c,0,-4,3.22-.9*squeeze,6,wash(c,'scarlet',4));
      if(i>=11&&i<=18) oval(c,0,11+10*drip,1.9,2.81,dye.jade[1]);
    });
  }
  return {near,far,base,tool};
};
