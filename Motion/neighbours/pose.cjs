'use strict';
const fps=24;
const clips={stand:1,walk:24,turn:12,greet:24,pass:24,work:48,idle:48};
const stride=80;
const {sin,cos,PI}=Math;
function ease(t,a=0,b=1) {
  const x=Math.min(1,Math.max(0,(t-a)/(b-a)));
  return x*x*(3-2*x);
}
const beat=(t,a,b,c,d)=>ease(t,a,b)*(1-ease(t,c,d));
function pose(r,action,i) {
  if(action!=='stand'&&action!=='walk'&&(i===0||i===clips[action]-1)) {
    const ready=pose(r,'stand',0);
    if(action==='turn'&&i>0) ready.flip=-1;
    return ready;
  }
  const walk=action==='walk', turning=action==='turn';
  const t=i/(clips[action]-(walk?0:1)), cycle=t*2*PI;
  const job=action==='work'?t:0, hello=action==='greet'?t:0;
  const glance=action==='idle'?beat(t,.12,.34,.65,.89):0;
  const work=beat(job,.05,.42,.64,.97), greet=beat(hello,0,.4,.63,1);
  const handover=action==='pass'?t:0;
  const pass=beat(handover,0,.42,.58,1);
  const stow=beat(handover,0,.30,.70,1);
  const bow=beat(hello,.04,.36,.44,.94);
  const nod=beat(job,.06,.27,.43,.78);
  const turn=turning?ease(t):0, flip=turn>.5?-1:1;
  // Turn the eyes and chin first, then the shoulder and supporting feet.
  const yaw=turning?82*(1-2*ease(t,0,.81))*flip:82-33*greet-49*glance-14*work-6*pass;
  const side=Math.abs(cos(PI*turn)), front=sin(PI*turn);
  const eyes=Math.max(beat(job,.125,.166,.17,.22),beat(hello,.2,.26,.28,.37),
    beat(action==='idle'?t:0,.12,.16,.17,.22),beat(turn,.14,.24,.28,.39),beat(handover,.08,.14,.17,.24));
  const rise=walk?r.bounce*(.5-.5*cos(2*cycle-.62)):0;
  const swing=walk?cos(cycle-.32):0;
  const sway=walk?sin(cycle-.98):0;
  const lean=(r.bend+(walk?1+.54*cos(2*cycle-.16):0)+bow*3.8+nod*3+pass*7.66)*side;
  const dip=turning?2.6*sin(t*PI)**2:1.5*bow+.95*nod+pass*2.18;
  const hem=walk?sin(cycle-.54)*r.trail:0;
  const breath=walk?-.48*cos(2*cycle-.87):glance*.91+work*.53;
  return {r,t,walk,turning,turn,flip,front,side,job,hello,work,greet,glance,bow,nod,pass,stow,
    hip:-93-rise+dip,lean,hem,swing,sway,breath,
    // Signed yaw in the drawing's mirrored local frame.
    yaw,eyes,smile:.25+.7*greet+.39*work+.25*glance+.57*pass,
    pitch:side*(.2*nod+.22*bow-.11*glance+.16*pass+(walk?.024*sin(2*cycle-.81):0)),
    flutter:walk?sin(2*cycle-1.5):sin(2*PI*job)*work,
  };
}
module.exports={fps,clips,stride,ease,beat,pose};
