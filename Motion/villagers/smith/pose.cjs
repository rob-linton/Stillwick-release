'use strict';
// World coordinates relative to the anvil. The hand drives the hammer from
// its socket. At impact the lower face of the head is on the orange pin.
const fps=24;
const counts={rest:1,work:36,watch:36,greet:36,receive:60,
  stand:1,walk:24,turn:12,vacant:1,depart:36,arrive:36};
const point=(x,y)=>({x,y});
const mix=(a,b,k)=>a+(b-a)*k;
const blend=(a,b,k)=>point(mix(a.x,b.x,k),mix(a.y,b.y,k));
function step(t,a,b) {
  const k=Math.max(0,Math.min(1,(t-a)/(b-a)));
  return k*k*(3-2*k);
}
function pulse(t,a,b,c,d) {
  return step(t,a,b)*(1-step(t,c,d));
}
function rotated(hip,a) {
  const co=Math.cos(a),si=Math.sin(a);
  return (x,y)=>point(hip.x+x*co-y*si,hip.y+y*co+x*si);
}

// Solve two equal links in projection. Splay the near elbow towards the
// hearth and tuck the far elbow as the reaching arm straightens.
function elbow(shoulder,wrist,side) {
  const x=wrist.x-shoulder.x,y=wrist.y-shoulder.y;
  const length=Math.hypot(x,y);
  const push=side*Math.sqrt(Math.max(0,33*33-length*length/4))/Math.max(length,.01);
  return point(shoulder.x+x/2-y*push,shoulder.y+y/2+x*push);
}

function pose(action,t) {
  const work=action==='work',watch=action==='watch',greet=action==='greet',take=action==='receive';
  const look=(watch||greet)?pulse(t,0,8,28,36):0;
  const smile=greet?pulse(t,1,10,26,34):take?pulse(t,30,40,49,59):0;
  const nod=greet?pulse(t,6,13,14,20):0;
  const blink=work?pulse(t,20,22,22,25):greet?pulse(t,9,11,12,15):watch?pulse(t,22,24,25,27):take?pulse(t,32,34,35,38):0;
  // The smith rocks back before lifting, drops the shoulder slightly after
  // contact and lets the hammer bounce just once on its way down.
  const lift=work?pulse(t,2,16,16,22):0;
  const turn=work?pulse(t,4,18,18,22):0;
  const dip=work?pulse(t,17,23,23,35):0;
  const bounce=work?pulse(t,22,25,25,30):0;
  const bend=take?pulse(t,1,22,24,43):0;
  const carry=take && t>=24 && t<47;
  const fetch=take?pulse(t,4,24,24,46):0;
  const stow=take?pulse(t,32,46,48,60):0;
  const hip=point(10-32*bend+4*lift-3*dip+6*stow,8+4*stow+23*bend-1.6*lift+2*dip+1.5*nod);
  const angle=-.19+.15*lift-.08*dip-.55*bend+.055*look+.13*stow;
  const trunk=rotated(hip,angle);
  const head=trunk(-5,-57);
  const far=trunk(-17,-47),near=trunk(19,-47);
  const pitch=-.28+.37*look-.24*nod+.14*lift-.14*dip-.26*bend+.13*smile;
  const hammer=point(-27-31*lift-5*turn-14*Math.sin(Math.PI*lift),-9-47*lift-6*bounce);
  const swing=.055-1.43*turn-.11*bounce;
  // Put the end of the shaft flat on the ledge before letting go.
  const release=(greet||take)?pulse(t,0,5,take?53:30,take?60:36):0;
  const angleAtRest=swing-.235*release;
  hammer.y+=4.8*release; hammer.x+=5*release;
  let wrist=hammer,wave=0;
  if(greet) {
    wave=pulse(t,1,11,22,35);
    wrist=blend(hammer,point(-48+4*Math.sin(t*.53),-63-2*Math.cos(t*.6)),wave);
    wrist.x-=12*Math.sin(Math.PI*wave);
  }
  if(take) {
    wrist=blend(hammer,point(-90,67),fetch);
    wrist.x-=8*Math.sin(Math.PI*fetch);
    wrist.x+=47*stow;
    wrist.y-=12*Math.sin(Math.PI*fetch);
    wrist.y+=27*stow;
  }
  // The hammer grip projects towards the viewer near contact. The elbow
  // stays below the lifting shoulder as the upright forearm unfolds.
  const raised=Math.max(wave,lift);
  const laid=point(far.x-27-8*raised,far.y+27-16*raised);
  const reach=blend(laid,elbow(far,wrist,-1),pulse(t,7,19,47,57));
  const lead=take?reach:laid;
  const tool=point(39-16*bend,-11+2*dip+1.5*lift);
  const back=blend(point(near.x+27,near.y+24),elbow(near,tool,-1),bend);
  return {hip,angle,head,pitch,look,smile,blink,far,near,lead,back,wrist,
    hammer,swing:angleAtRest,tool,impact:work?t-22:-1,carry,take,greet,wave,bend,t};
}
module.exports={pose,counts,fps,point,blend,step,pulse};
