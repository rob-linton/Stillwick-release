'use strict';
const {local,pen,oval,rivet,flower,shape,lit,wash,dye}=require('../../neighbours/paint.cjs');
const {ease,beat}=require('../../neighbours/pose.cjs');

function spray(c,x,y,size,tone) {
  pen(c,'M0 5Q1 -9 '+x+' '+y,'#365d44',1.53);
  for(const side of [-1,1]) oval(c,x*.8+side*3.6,y+6,2.6,6,dye.moss[1],side*.72);
  flower(c,x,y,size,tone);
  rivet(c,x,y,size*.36);
}
module.exports=function florist(p,i) {
  const insert=ease(i,12,20),arc=beat(i,10,14,14,19);
  const nod=beat(i,15,20,20,24);
  p.pitch+=.11*nod;
  const far={x:30,y:-10-.51*nod};
  const near={x:15+12*insert,y:-23+8*insert-7*arc};
  function base(c) {
    local(c,4,0,-.05+.087*nod,()=>{
      spray(c,-7,-20,6.7,'#ff8b80');
      spray(c,10,-18,6.3,'#fe607b');
      spray(c,5,-26,6.3,lit);
      shape(c,'M-8 -12Q0 -7 10 -12L3 5L-2 5Z',wash(c,'ivory',9,-11));
      shape(c,'M1 -7L-5 -10L-7 -5L-2 -5L-6 7L0 3L3 6L4 -4L8 -7L7 -11Z',
        wash(c,'scarlet',8,-8));
      rivet(c,1,-6,2.25);
    });
  }
  function tool(c) {
    local(c,4,0,-.31+.67*insert,()=>spray(c,0,-16,7,'#ffce26'));
  }
  return {near,far,base,tool};
};
