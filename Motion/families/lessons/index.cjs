'use strict';
const {arm,sweep}=require('../acting.cjs');
const {elbow}=require('../../neighbours/arms.cjs');
const {ease}=require('../../neighbours/pose.cjs');
const {at}=require('../../neighbours/paint.cjs');
const crafts={
  florist:require('./florist.cjs'),carpenter:require('./carpenter.cjs'),
  doctor:require('./doctor.cjs'),teacher:require('./teacher.cjs'),
  clockmaker:require('./clockmaker.cjs'),musician:require('./musician.cjs'),
};

function grip(p,side,to,t) {
  const {hand,elbow:joint}=arm({...p,raise:null},side);
  const a=Math.atan2(joint.x-hand.x,hand.y-joint.y);
  const mix=(u,v)=>u+(v-u)*t;
  return elbow(p,side,{
    x:mix(hand.x,to.x,t)+4.4*Math.sin(Math.PI*t),
    y:mix(hand.y,to.y,t),
    angle:mix(a,to.angle??-1.42,t),
  });
}

// One demonstration travels with the owner, whether practising on the
// street or teaching a pupil. Everything folds back into the road pose.
function demonstration(p,i) {
  const craft=crafts[p.r.name];
  if(!craft) return;
  const t=sweep((i-1)/10)*sweep((34-i)/10);
  p.pitch+=.155*t;
  p.nod+=.72*t;
  p.open=0;
  const study=craft(p,i,t);
  const far=grip(p,-1,study.far,t),near=grip(p,1,study.near,t);
  const paint=(arm,draw)=>c=>{
    if(!draw) return;
    at(c,arm.hand,0,()=>{
      // Let each tool emerge at its actual grip under the cuff.
      const visible=ease(t,0,.74);
      c.globalAlpha*=visible;
      c.scale(.35+.65*visible,.35+.65*visible);
      draw(c);
    });
  };
  return {near,far,base:paint(far,study.base),tool:paint(near,study.tool)};
}
module.exports=demonstration;
