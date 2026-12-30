'use strict';
const {sin,cos,PI}=Math;
const {mix,ease,tau}=require('./motion.cjs');

// Authoring units are half a point. A walking cat plants the hind paw
// shortly before the forepaw on that side. The far pair offset by half a lap.
const distance=64;
const stance=.60;
function step(t,front,near) {
  const phase=(t+(front?.95:.18)+(near?0:.5))%1;
  const swing=Math.max(0,(phase-stance)/(1-stance));
  const x=(front?24:-17)+distance*(stance/2-phase+ease(swing,0,1));
  const lift=sin(PI*swing)**2;
  return {x,y:-8.4*lift-(near?0:3),lift,grounded:phase<=stance};
}

function skeleton(p) {
  const {travel:w,stride:t,breath:b,curl,head,side,alert,look,reach,lick,switchFeet}=p;
  const sway=sin(t*tau*2), wave=sin(t*tau);
  const arch=1-side*side;
  const hip={
    x:mix((-13-5*curl)*side,-21,w),
    y:mix(-20+curl-b*.5,-42+sway*1.5,w)
  };
  const chest={
    x:mix((6+5*curl-2*alert-2*reach)*side,17,w),
    y:mix(-44+26*curl-b-4*alert-2*arch,-40-1.7*sway,w)
  };
  const face={
    x:mix((5+12*curl+look*1.3-3*alert)*side+head*10,34+wave,w),
    y:mix(-70+47*curl-b*.74-7*alert+9*reach+5*lick-2*look,-54+cos(t*tau*2)*1.5,w)
  };
  function foot(front,near) {
    const moving=step(t,front,near);
    let x=front?(near?13:26):-3;
    let y=near?0:-3;
    if(front){
      // Lead with the inside paw. Both touch down before the next gesture.
      const fraction=near?ease(switchFeet,0,.59):ease(switchFeet,.41,1);
      x=mix(x,near?23:34,curl)*(1-2*fraction);
      y-=sin(fraction*PI)*6;
      if(near) {
        x=mix(x,9-3*lick,reach);
        y-=reach*(36-3*lick);
      }
    } else x*=side;
    const start=front?(near?.47:.26):(near?.2:0);
    const place=ease(w,start,start+.53);
    const lift=sin(PI*place)**2;
    return {x:mix(x,moving.x,place),y:mix(y,moving.y,place)-lift*5.75,
            lift:w*moving.lift+lift*.46};
  }
  return {hip,chest,face,front:foot(true,true),back:foot(false,true),
          farFront:foot(true,false),farBack:foot(false,false)};
}
module.exports={step,skeleton,distance};
