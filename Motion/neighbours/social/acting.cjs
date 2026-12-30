'use strict';
const {pose,ease,beat}=require('../pose.cjs');
const {sin,cos,PI}=Math;
const clips={wave:36,talk:48,watch:36,offer:24};

// Height of the salute above the chin, duration of one wave, preferred
// size of a gesture and the accents of a short, silent reply (in frames).
const manner={
  baker:   {height:17,period:12,scale:1.07,accents:[7,12,18,29,35]},
  fruit:   {height:18,period:10,scale:1.09,accents:[6,11,15,24,30,36]},
  post:    {height:20,period:11,scale:1.01,accents:[6,12,21,25,31,36]},
  fisher:  {height:15,period:15,scale:.87, accents:[9,16,22,33]},
  elder:   {height:12,period:17,scale:.72, accents:[11,18,29,36]},
  child:   {height:23,period:8, scale:1.24,accents:[5,9,14,18,24,29,34,39]},
  merchant:{height:14,period:14,scale:.86, accents:[8,15,24,31,38]},
  tea:     {height:13,period:13,scale:.8,  accents:[8,14,20,31,36]},
};

function blink(i,at) {
  return beat(i,at-2,at,at+.5,at+3);
}

// Accelerate out of the grip, coast as the elbow passes the chest, then
// slow into the greeting. A faster middle would whip the forearm round.
function lift(t) {
  if(t<=0) return 0;
  if(t>=1) return 1;
  if(t<.2) return t*t/.32;
  if(t>.8) return 1-(1-t)**2/.32;
  return (t-.1)/.8;
}

// Recognise someone, lift from the elbow, let the wrist follow the sweep.
// The second arc is a little smaller and slower than the first.
function wave(p,i,{height,period,scale}) {
  const smile=beat(i,0,8,27,35),up=lift((i-2)/11)*lift((33-i)/11);
  const high=beat(i,9,14,22,28),dip=beat(i,0,3,4,9)+.7*beat(i,24,28,29,34);
  const phase=(i-13)*2*PI/period-.52*ease(i,15,23);
  const swing=high*(1-.33*ease(i,16,24));
  p.lean+=scale*(2.9*dip-1.55*up);
  p.hip+=scale*(1.23*dip-.66*up);
  p.breath=.78*up;
  p.yaw-=21*smile;
  p.glance=.65*smile;
  p.eyes=blink(i,4);
  p.smile+=.82*smile;
  p.pitch=.1*dip-.088*up+.026*high*sin(phase-.5);
  p.stow=beat(i,2,10,26,34);
  p.open=beat(i,5,12,25,32);
  p.raise={
    amount:up,
    x:35.65+3.3*scale*swing*cos(phase),
    y:-p.r.chin-height+1.6*swing*sin(phase)+2.2*ease(i,17,26),
    angle:-PI+.49*scale*swing*cos(phase-.58)+.06,
  };
}

function talk(p,i,{accents,scale,period}) {
  const lead=accents[0], last=accents.at(-1);
  const speak=beat(i,1,lead,last,46),up=beat(i,3,lead+6,last,45);
  // An open invitation, one beat close to the heart, then a smaller reply.
  const first=beat(i,lead,lead+7,lead+9,lead+16);
  const second=beat(i,last-12,last-6,last-4,last+2);
  const out=first+.74*second;
  const nod=beat(i,lead+1,lead+5,lead+6,lead+12)+.73*beat(i,last-6,last-2,last,last+5);
  const child=p.r.key==='child';
  const reflect=p.r.key==='merchant'||p.r.key==='elder';
  const point=child?beat(i,18,23,26,32):0;
  const think=reflect?beat(i,lead+12,lead+16,lead+19,lead+24):0;
  p.lean+=scale*(1.24*speak+3.26*nod-.75*out);
  p.hip+=scale*(.96*nod-.45*speak);
  p.breath=beat(i,0,5,7,19)+.71*beat(i,18,24,25,34);
  p.yaw-=speak*13+out*5;
  p.glance=.86*speak;
  p.eyes=blink(i,last-9);
  p.smile+=.46*speak+.36*second;
  p.pitch=scale*(.152*nod-.068*speak-.049*second-.13*point+.08*think);
  p.stow=beat(i,2,10,37,46);
  p.open=beat(i,5,lead+5,last,44)*(.56+.33*out);
  p.raise={
    amount:up,
    x:23+scale*(10.8*out+1.5*nod)+5*point-4*think,
    y:-p.r.chin+18+6*nod-6.7*first+3.8*second-19*point-6*think,
    angle:-2.76+.83*out+.22*nod-.23*point-.44*think,
  };
  // Alternate broad vowels with smaller rounded ones. Leave the lips
  // closed between phrases and give each resident their own cadence.
  for(const [k,at] of accents.entries()) {
    const open=beat(i,at-period*.23,at,at+.4,at+period*.25);
    if(open>p.voice) {
      p.voice=open;
      p.round=k%3===1;
    }
  }
}

function watch(p,i,{period,scale}) {
  const attend=beat(i,0,11,23,35),agree=period+7;
  const nod=beat(i,agree-5,agree,agree+.5,agree+6);
  p.lean+=scale*(4.5*attend+1.33*nod);
  p.hip+=.5*attend+.55*nod;
  p.yaw-=10*attend;
  p.glance=.74*beat(i,0,5,26,35);
  p.breath=.64*beat(i,1,9,13,27);
  p.pitch=scale*(-.115*attend+.189*nod);
  p.nod=.45*nod-.29*attend;
  p.eyes=blink(i,2*Math.floor(agree/2)-.5);
  p.smile+=.25*attend+.38*beat(i,agree-4,agree+1,28,35);
}

function offer(p,i,{scale,period}) {
  // Keep the pass trajectory while the gaze goes from parcel to friend.
  const down=beat(i,0,5,8,14);
  const thanks=beat(i,10,15,16,23);
  p.glance+=p.pass*.58;
  p.nod=down;
  p.pitch=.22*down+.14*thanks-.032*p.pass;
  p.smile+=.32*thanks;
  p.yaw-=7*thanks;
  p.eyes=blink(i,14+(period-8)*.32);
  p.lean+=2*scale*thanks;
}

const gestures={wave,talk,watch,offer};
function acting(r,action,i) {
  const end=clips[action]-1;
  const p=action==='offer'?pose(r,'pass',i):pose(r,'stand',0);
  p.open=p.voice=p.support=0;
  if(!i||i===end) return p;
  const style=manner[r.key];
  // The quiet listening exposure lasts two frames, sampled at the centre.
  if(action==='watch') i+=i%2?.5:-.5;
  gestures[action](p,i,style);
  const t=i/end,wake=sin(PI*t)**2;
  p.sway=.31*wake*sin(4*PI*t-1.4);
  p.flutter=.36*wake*sin(4*PI*t-2.4);
  p.hem=.19*r.trail*wake*sin(4*PI*t-2.7);
  if(r.key==='child') p.job=.4*ease(t); // two revolutions of the pinwheel
  if(action!=='watch') p.support=beat(i,0,3,end-3,end);
  // A post carrier wearing the long sleeve keeps the envelope higher.
  if(r.key==='post') p.stow*=.67;
  return p;
}
module.exports={acting,clips};
