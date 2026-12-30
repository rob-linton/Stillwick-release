'use strict';
const {ease,beat}=require('../pose.cjs');
const {elbow}=require('../arms.cjs');
const carriage=require('../carriage.cjs');
const {map}=require('../street.cjs');
const {rod,line,local,pen,lit}=require('../paint.cjs');
const {desk,wrist,reach}=require('./tradingDesk.cjs');
const {hooks,parcel,scale}=require('./balance.cjs');

// The iron weight tips the empty beam. Flour makes the beam recoil and
// the needle sweep past centre before the merchant can record the load.
function tilt(i) {
  const phase=Math.max(0,i-58);
  return .296*Math.exp(-.088*phase)*(Math.cos(.265*phase)+.332*Math.sin(.265*phase));
}

function manifest(c,book,open,marks) {
  local(c,book.x,book.y,book.angle,()=>{
    map(c,{sway:0,work:open});
    if(marks>0) {
      c.globalAlpha*=marks*open;
      pen(c,'M-3 -7L1 -4L6 -12','#893332',2);
    }
  });
}

function pencil(c,x,y,tilt) {
  local(c,x,y,tilt,()=>{
    rod(c,0,-11,0,6,2.01,'#d6492b');
    line(c,-.4,-10,-.4,-5,.68,lit);
    rod(c,0,6,0,8,.9,'#ffc990');
  });
}

module.exports=function weigh(p,i) {
  const read=beat(i,2,21,27,42), lift=beat(i,26,41,58,73);
  const balance=beat(i,43,62,79,98), note=beat(i,82,98,113,133);
  const reachOver=beat(i,23,37,75,89), action=beat(i,2,20,122,143);
  p.lean+=8.5*reachOver-2*read+1.7*balance+5*note;
  p.hip+=2.23*reachOver-1.72*lift+2*note;
  p.hem+=1.7*lift+.86*Math.sin(.19*i)*action;
  p.pitch+=.18*read+.3*reachOver-.23*lift-.15*balance+.27*note;
  p.yaw-=12*read+8*balance+20*note;
  p.breath+=.82*Math.sin(.12*i)*action+1.26*lift;
  p.flutter+=1.12*lift+.61*Math.sin(.15*i)*action;
  p.sway+=.84*balance-.6*note;
  p.smile+=.53*beat(i,68,80,116,137);
  p.eyes=Math.max(beat(i,15,17,18,21),beat(i,59,61,62,65),beat(i,115,117,118,121));
  p.glance=.7*note+.6*read;
  p.nod=.72*note+.46*read;

  const angle=tilt(i), hook=hooks(angle,-1);
  const book=reach(i,[
    [0,17.56,-5],[19,34,-28,.34],[29,34,-27,.36],[46,23,-14,.24],
    [73,23,-14,.24],[96,32,-21,.48],[118,32,-21,.48],[133,24,-9,.21],[143,17.56,-5]
  ]);
  const open=beat(i,4,19,118,139);
  const far=reach(i,[
    [0,17.76,12],[19,28,-24],[29,28,-23],[46,18,-11],
    [73,18,-11],[96,26,-17],[118,26,-17],[133,19,-6],[143,17.76,12]
  ]);
  const bag=reach(i,[
    [0,39,-24],[35,39,-24],[48,45,-49,-.21],[55,hook.x,-55,.025],[58,hook.x,hook.y+15]
  ]);
  const stylus=reach(i,[
    [0,50,-12,.24],[85,50,-12,.24],[96,35,-39,-.13],[100,31,-37,-.18],
    [105,34,-32,-.18],[111,44,-37,.18],[117,44,-37,.18],[127,50,-12,.24]
  ]);
  const near=reach(i,[
    [0,17.56,-5],[19,34,-28],[35,39,-24],[66,hook.x,hook.y+15],
    [76,43,-25],[85,50,-12],[127,50,-12],[143,17.56,-5]
  ]);
  const behind=c=>desk(c,p,()=>{
    scale(c,angle,i>=58);
    if(i<35) parcel(c,39,-24,0);
    if(i<85||i>=127) pencil(c,50,-12,.24);
    rod(c,45,-6,52,-6,3.1,'#207c78');
    line(c,45,-7,51,-7,.9,lit);
  });
  if(i===0||i===143) return {...carriage(p),behind};
  const grip=i>=35&&i<=66?bag:i>=85&&i<=127?stylus:near;
  return {
    near:elbow(p,1,wrist(p,grip)),far:elbow(p,-1,wrist(p,far)),
    behind,
    basket:c=>{if(i>=21&&i<=128) desk(c,p,()=>manifest(c,book,open,ease(i,100,111)));},
    implement:c=>desk(c,p,()=>{
      if(i<21||i>128) manifest(c,book,open,ease(i,100,111));
      if(i>=35&&i<58) parcel(c,bag.x,bag.y,bag.angle);
      if(i>=85&&i<127) pencil(c,stylus.x,stylus.y,stylus.angle);
    })
  };
};
