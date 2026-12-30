'use strict';
const {local,rod,line,rivet,disk,lit,ink,dye}=require('../../neighbours/paint.cjs');
const {profile,ease}=require('../../residents/apprentice/profile.cjs');
const {beat}=require('../../neighbours/pose.cjs');
const {cos,sin}=Math;

// This is silent. Link a breath, an eye close and two small finger lifts
// to a single unbroken mouthpiece position, including during the nod.
module.exports=function musician(p,i,t) {
  const phrasing=beat(i,11,14,14,17)+.7*beat(i,16,20,21,24);
  p.pitch-=.27*t+.049*phrasing;
  p.voice*=1-t;
  p.eyes=Math.max(p.eyes,beat(i,15,17,20,24));
  const {r,yaw,pitch}=p;
  const mx=(profile(yaw).mouth-.54*ease(yaw,76,101))*r.head;
  const my=-6.1*r.head;
  const x=p.lean-.7+mx*cos(pitch)-my*sin(pitch);
  const y=-r.chin-p.breath+mx*sin(pitch)+my*cos(pitch);
  const a=.73-.105*phrasing;
  const support=d=>({x:x+d*cos(a)-3.5,y:y+d*sin(a)+3,angle:-1.31});
  const near=support(18),far=support(30);
  function tool(c) {
    local(c,x-near.x,y-near.y,a,()=>{
      rod(c,0,0,39,0,4.16,dye.gold[1]);
      line(c,3,-1,36,-1,.9,lit);
      for(const d of [0,4,34,38]) rod(c,d,-2,d,2,1,dye.russet[2]);
      for(const d of [10,16,22,29]) disk(c,d,0,1.45,ink,null);
      rivet(c,20,-2.7,1.47);
      rod(c,20,4,21,1-4.6*phrasing,2.1,'#ffbe81');
    });
  }
  return {near,far,tool};
};
