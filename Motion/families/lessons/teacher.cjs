'use strict';
const {shape,pen,local,wash,dye,ink,lit,rod}=require('../../neighbours/paint.cjs');
const {ease,beat}=require('../../neighbours/pose.cjs');
module.exports=function teacher(p,i) {
  const trace=ease(i,11,22),emphasis=beat(i,12,14,15,18)+beat(i,19,21,21,24);
  p.pitch+=.052*emphasis;
  const far={x:28,y:-12},near={x:11+13*trace,y:-26+3*emphasis};
  function base(c) {
    local(c,5,0,-.11,()=>{
      shape(c,'M-17 -20L0 -16L17 -20V-1L0 3L-17 -1Z',wash(c,'navy',14,-18));
      shape(c,'M-15 -23Q-5 -23 0 -18Q6 -23 15 -23L15 -4Q7 -4 0 1Q-8 -4 -15 -4Z',wash(c,'ivory',18,-22));
      pen(c,'M0 -18V1',ink,1.13);
      for(let d=0;d<4;d++) {
        pen(c,'M-12 '+(-18+3*d)+'l8 2m8 0l8 -2',dye.umber[1],.91);
      }
      pen(c,'M-7 -4L-7 4',dye.scarlet[1],1.88);
    });
  }
  function tool(c) {
    local(c,4,0,.13*emphasis,()=>{
      rod(c,-6,-9,10,-1,1.51,dye.umber[1]);
      shape(c,'M8 -3L15 1L8 -1Z',lit,ink,.63);
      shape(c,'M-4 -8Q-14 -9 -11 -21Q-3 -18 -4 -8Z',wash(c,'jade',6,-21),ink,.71);
      pen(c,'M-9 -18L-5 -9',lit,.82);
    });
  }
  return {near,far,base,tool};
};
