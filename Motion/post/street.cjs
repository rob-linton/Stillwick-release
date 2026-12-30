'use strict';
const {base,grasp,ease,beat,PI}=require('./pose.cjs');
const {arm}=require('../families/acting.cjs');
const {shape,disk,pen,local,wash,lit,ink,flower}=require('../neighbours/paint.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');

function toss(r,t,feed) {
  const p=base(r,t,1,.14);
  const ready=beat(t,0,.22,.81,1),throwing=beat(t,.19,.43,.48,.82);
  const weight=beat(t,.12,.32,.39,.54);
  p.lean+=throwing*6; p.hip+=weight*4;
  p.yaw+=8*throwing;
  p.pitch+=.15*weight-(feed ? .16 : .61)*throwing;
  p.smile+=.8*throwing;
  p.open=throwing;
  p.hem+=4*weight;
  p.voice=throwing*.81;
  const x=19+21*throwing,y=-101-(feed?14:33)*throwing+10*weight;
  const near=grasp(p,1,x,y,-1.3-.6*throwing,ready);
  const far=grasp(p,-1,24,-90,-1.1,ready);
  const tool=c=>local(c,25,-98-p.hip,0,()=>fade(c,ready,()=>{
    if(feed) {
      shape(c,'M-12 0Q-8 -12 9 -3L12 9L-10 11Z',wash(c,'gold',8));
      pen(c,'M-4 -5L-1 -1M1 -6L5 -2','#9a562b',1.1);
    } else {
      // A stitched ball rises, then accelerates back to the child's palm.
      const lift=ease(t,.19,.39)*(1-ease(t,.63,.85));
      const flight=Math.min(1,Math.max(0,(t-.38)/.27));
      const x=7+11*lift,y=-13-24*lift-48*4*flight*(1-flight);
      local(c,x,y,2*PI*flight,()=>{
        disk(c,0,0,9.7,'#bf2545',ink,1);
        pen(c,'M-8 -4L-2 -1L2 -8M-3 8L-2 -1L8 4',lit,2);
        flower(c,-2,-1,3.91,'#ffba33');
      });
    }
  }));
  return {p,near,far,tool};
}

function attend(r,t,sky) {
  const p=base(r,t,1,0);
  const sight=beat(t,.02,.33,.61,1);
  p.yaw-=29*sight;
  p.lean-=4*sight;
  p.hip-=1.5*sight;
  p.pitch-=(sky ? .49 : .18)*sight;
  p.smile+=.88*sight;
  p.voice=sight*.48;
  p.glance=.55*sight;
  const x=sky?24:34, y=sky?-157:-122;
  const near=grasp(p,1,x,y,sky?-1.51:-1.98,beat(t,.12,.46,.71,.97));
  p.open=sight;
  return {p,near,far:arm(p,-1)};
}
module.exports={
  play:(r,t)=>toss(r,t,false),feed:(r,t)=>toss(r,t,true),
  look:(r,t)=>attend(r,t,true),shop:(r,t)=>attend(r,t,false)
};
