'use strict';
const {pose,beat,ease}=require('../neighbours/pose.cjs');
const {acting}=require('../neighbours/social/acting.cjs');
const {elbow}=require('../neighbours/arms.cjs');
const {PI,sin,atan2}=Math;
const clips={stand:1,walk:24,turn:12,wave:24,give:24,bow:24,mourn:36,teach:36};
const mix=(a,b,t)=>a+(b-a)*t;

function salute(r,action,i) {
  const p=pose(r,'stand',0);
  const solemn=action==='mourn';
  const t=i/(clips[action]/2-1);
  const tilt=ease(t,.06,1),down=ease(t,.23,1);
  p.eyes=ease(t,.35,.63);
  p.nod=tilt;
  p.yaw-=tilt*(solemn?21:6);
  p.smile+=tilt*(solemn?-1.24:.1);
  p.lean+=down*(solemn?6:14);
  p.hip+=down*(solemn?1.1:3.5);
  p.pitch=tilt*(solemn?.32:.36);
  p.breath=-tilt*(solemn?2:1.5);
  p.hem=-down*1.55;
  p.sway=sin(t*PI)*.22;
  p.honour=tilt;
  p.solemn=solemn;
  return p;
}
// Move at a steady pace through the middle of the arc. The eye and
// sleeve already have their own anticipation in the social performance.
function sweep(t) {
  if(t<=0) return 0;
  if(t>=1) return 1;
  if(t>.5) return 1-sweep(1-t);
  return t<.13?t*t/.2262:(t-.065)/.87;
}
function performance(r,action,i) {
  if(action==='stand'||action==='turn') return pose(r,action,i);
  if(action==='walk') {
    const p=pose(r,action,i);
    // Start the hair and coat close to their hanging rest position, so
    // the movement also reads on a single stride into a ceremony.
    p.sway=sin(2*PI*p.t+.12);
    p.hem=r.trail*sin(2*PI*p.t-.18);
    return p;
  }
  if(action==='bow'||action==='mourn') return salute(r,action,i);
  const [gesture,at]={give:['offer',i],wave:['wave',35*i/23],teach:['talk',47*i/35]}[action];
  const p=acting({...r,key:r.from},gesture,at);
  p.r=r;
  if(action==='give') p.eyes=beat(i,2,4,4.5,7);
  if(action==='wave'&&p.raise) {
    const amount=sweep(i/10.9)*sweep((23-i)/10.9);
    p.raise.amount=amount;
    p.raise.y+=r.from==='child'?6:2;
    p.open=beat(i,3,9,15,21);
  }
  if(action==='teach'&&p.raise) {
    p.raise.amount=sweep((i-1)/10)*sweep((34-i)/9);
    p.open*=p.raise.amount;
  }
  return p;
}

// Counter-swing the hands from the planted foot, fold the arms in slightly
// as the shoulders turn and lead the gesture with the elbow.
function arm(p,side) {
  const {r,front,lean,sway}=p;
  // Let the arms settle partway through the backswing at a stop.
  const swing=-side*(p.walk?.87*p.swing:.44*(1-front));
  const x=(5+2*sway+r.reach*swing)*p.side+side*front*(r.width+5);
  const shoulder=lean+side*front*(r.width+1)-side*2*p.side;
  // A long, loose reach on the backswing. The elbow folds as the hand
  // comes forward. Keep both wrists just short of a straight arm.
  const distance=55.5-3.7*Math.max(0,swing)+.46*p.flutter;
  const y=-r.chin+16-p.breath+Math.sqrt(distance**2-(x-shoulder)**2);
  const resting=elbow(p,side,{x,y});
  if(side<0) return resting;
  let reach=p.raise;
  if(p.pass) reach={amount:p.pass,x:40,y:-102-p.hip,angle:-PI/2};
  if(p.honour) reach=p.solemn?
    {amount:p.honour,x:lean+11,y:-r.chin+25,angle:-PI+.44}:
    {amount:p.honour,x:lean+5,y:-4,angle:-.26};
  if(!reach) return resting;
  const t=reach.amount;
  const angle=atan2(resting.elbow.x-x,y-resting.elbow.y);
  return elbow(p,side,{
    x:mix(x,reach.x,t)+(p.pass?0:8*sin(PI*t)),
    y:mix(y,reach.y,t),
    angle:mix(angle,reach.angle,t**1.22),
  });
}
module.exports={clips,performance,arm,sweep};
