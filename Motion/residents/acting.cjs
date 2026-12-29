'use strict';
const {clamp,smooth,radians,delta,facing}=require('./path.cjs');
const {sample,count,fps,delivery}=require('./delivery.cjs');
const tau=2*Math.PI;
const ramp=(x,a,b)=>smooth(clamp((x-a)/(b-a)));
const pulse=(x,a,b,c,d)=>ramp(x,a,b)*(1-ramp(x,c,d));

// Eyelids close quickly and open more slowly. A few blinks anticipate
// changes of attention. None are tied to a foot or the 45-second movie.
const blinks=[1.38,4.65,7.2,11.11,13.98,17.12,19.96,23.25,26.99,30.33,
  33.81,36.52,39.36,42.48,44.59,47.91,50.8,54.11,56.68,60.4,64.16,65.88,68.28,71.31];
function gestures(s,t) {
  const {action,u}=s;
  let nod=0,turn=0,smile=0,adjust=0,shift=0;
  if(action==='river'){
    // Lean over the water. A small start, a second look, a smile.
    const listen=pulse(u,0,.18,.71,1), follow=pulse(u,.38,.5,.63,.81);
    turn=radians(29*listen+10*follow);
    nod=.22*listen-.13*follow+.13*pulse(u,.55,.65,.72,.91);
    smile=pulse(u,.42,.59,.81,1);
    adjust=pulse(u,.45,.69,.78,.99);
    shift=.83*listen;
  }
  if(action==='view'){
    turn=radians(-24*pulse(u,0,.2,.33,.54)+29*pulse(u,.41,.68,.77,1));
    nod=.28*pulse(u,0,.22,.49,.79)-.1*pulse(u,.66,.77,.84,1);
    smile=pulse(u,.22,.35,.6,.92);
    shift=.8*Math.sin(tau*u);
  }
  if(action==='listen'){
    nod=-.11*Math.sin(Math.PI*u);
    adjust=pulse(u,0,.4,.64,1);
  }
  if(action==='counter'||action==='thanks'){
    const answer=pulse(u,.08,.29,.34,.63);
    nod=.19*answer-.06*Math.sin(Math.PI*u);
    turn=radians((action==='thanks'?22:-16)*Math.sin(Math.PI*u));
    smile=pulse(u,0,.19,.61,1);
    shift=.7*answer;
  }
  if(action==='steady') adjust=pulse(u,0,.31,.53,1)*.52;
  // Check the bread and the next tread before transferring weight.
  const basket=pulse(t,1.55,1.85,2.23,2.89);
  const beforeSeam=t-count/fps, forge=t-delivery/fps;
  const steps=pulse(forge,-3.59,-3.02,-2.14,-1.42)+pulse(forge,3.12,3.6,4.47,5)
    +pulse(beforeSeam,-15.36,-14.71,-12.98,-11.23)+pulse(beforeSeam,-4.16,-3.60,-2.08,-1.31);
  const greeting=pulse(forge,-1.49,-1.05,.45,1.15);
  nod+=basket*.23+steps*.18-.08*greeting+.17*(s.reach||0);
  adjust+=.8*basket+.45*steps;
  smile=Math.max(smile,.85*greeting);
  const blink=blinks.reduce((b,c)=>Math.max(b,pulse(t,c-.07,c,c+.034,c+.14)),0);
  return {nod,turn,smile,adjust,shift,blink};
}

// A small centred filter on the circular route lets her look round a
// bend before her shoulders follow. All of this runs in the authoring tool.
function performance(){
  const states=Array.from({length:count},(_,i)=>sample(i));
  const state=i=>states[(i+count)%count];
  function heading(i,radius){
    const ref=state(i).yaw;
    let deflection=0;
    for(let k=-radius;k<=radius;k++)
      deflection+=delta(ref,state(i+k).yaw)*(radius+1-Math.abs(k));
    return ref+deflection/((radius+1)**2);
  }
  return states.map((s,i)=>{
    const t=i/fps, g=gestures(s,t);
    const advance=delta(s.yaw,heading(i+12,11));
    const yaw=s.yaw+Math.max(-.81,Math.min(.81,advance))+g.turn;
    const gaze=Math.sin(delta(yaw,heading(i+21,9)));
    const breath=Math.sin(tau*i/count*16-.45)+.25*Math.sin(tau*i/count*33);
    const pitch=.014*Math.cos(tau*2*s.phase-1.25)*s.walk+g.nod+.014*breath;
    const twist=Math.sin(delta(s.yaw,heading(i+9,8)))*s.direction;
    // A river breeze catches the scarf while her feet are still.
    const breeze=(s.action==='river'||s.action==='view'||s.action==='listen')
      ? Math.sin(Math.PI*s.u)*(.69*Math.sin(4.5*t)+.31*Math.sin(8.5*t)) : 0;
    return {...s,...g,breath,twist,breeze,headYaw:yaw,pitch,
      gaze:Math.max(-1,Math.min(1,gaze*1.6*Math.sin(yaw)*-facing(yaw)+.27*Math.abs(Math.cos(yaw)))),
      gazeY:Math.max(-1,Math.min(1,3*g.nod))};
  });
}
module.exports={performance};
