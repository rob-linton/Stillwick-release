'use strict';
const {ease,beat}=require('../neighbours/pose.cjs');
const {arm}=require('../families/acting.cjs');
const {elbow}=require('../neighbours/arms.cjs');
const {local}=require('../neighbours/paint.cjs');
const {sow,basket,wheat,sickle}=require('./fields.cjs');
const {mill,silk,stitch}=require('./workbench.cjs');
const {apron,counter,hammer,impact}=require('./repairs.cjs');
const {sin,cos,PI}=Math;

// The same bundle travels with the maker. Register the near wrist to the
// crank, ears of wheat or cloth before drawing the sleeve and thumb.
function acting(p,action,i) {
  const job=p.r.name;
  const t=action==='teach'?i/47:0;
  const hold=beat(t,0,.24,.77,1), ramp=ease(t,.24,.76);
  const stroke=sin(4*PI*ramp), roll=cos(4*PI*ramp);
  const miller=job==='miller', field=job==='sower'||job==='reaper';
  const dip=beat(t,.07,.31,.45,.67);
  p.pitch+=.22*hold+.09*dip;
  p.nod+=.53*hold;
  p.yaw-=11*hold;
  p.eyes=Math.max(p.eyes,beat(t,.07,.12,.13,.17));
  p.lean+=5*dip+2*hold;
  p.hip+=2.1*dip;
  p.sway+=.34*hold*stroke;
  p.hem+=1.3*hold*stroke;
  const farX=(23+(miller?3:0)+2*p.sway+7*hold)*p.side-p.front*10;
  const farY=-7-9*hold+1.6*p.sway;
  const far=elbow(p,-1,{x:farX,y:farY,angle:-1.13});
  let x=farX+2,y=farY-3;
  if(job==='sower') {
    const fling=beat(t,.29,.5,.57,.82);
    x=farX-7+26*fling;
    y=farY-7-14*fling+7*ease(t,.51,.69);
  } else if(job==='reaper') {
    x=farX+8-18*ease(t,.34,.55);
    y=farY-4+12*ease(t,.29,.52);
  } else if(job==='joiner') {
    const swing=impact(t);
    x=farX-10;
    y=farY-36+20*swing;
    p.pitch+=.07*swing;
  } else if(miller) {
    x=farX+11*roll;
    y=farY+11*stroke;
  } else {
    const pull=beat(t,.28,.4,.43,.54)+beat(t,.55,.68,.7,.8);
    x=farX+2-25*pull;
    y=farY-8-18*pull;
  }
  const rest=arm(p,1);
  const wrist=rest.hand;
  const a=Math.atan2(rest.elbow.x-wrist.x,wrist.y-rest.elbow.y);
  const reach=miller?.72+.28*hold:hold;
  const near=elbow(p,1,{x:wrist.x+(x-wrist.x)*reach,y:wrist.y+(y-wrist.y)*reach,
    angle:a+(-1.2-a)*reach});
  const base=c=>local(c,farX,farY,0,()=>{
    if(miller) mill(c,4*PI*ramp,hold>.93);
    else if(job==='joiner') counter(c);
    else if(job==='apron') apron(c);
    else if(!field) silk(c,job==='embroiderer',ramp);
    else if(job==='sower') basket(c);
    else wheat(c);
  });
  const tool=c=>{
    if(job==='sower') sow(c,near.hand,t);
    if(job==='reaper') local(c,near.hand.x,near.hand.y,0,()=>sickle(c,t*hold));
    if(job==='joiner') local(c,near.hand.x,near.hand.y,0,()=>hammer(c,hold));
    else if(!field&&!miller&&hold>0) {
      c.save();c.globalAlpha*=hold;
      stitch(c,near.hand,far.hand,t);
      c.restore();
    }
  };
  return {near,far,base,tool};
}
module.exports=acting;
