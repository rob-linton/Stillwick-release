'use strict';
const {ease,beat}=require('../pose.cjs');
const {elbow}=require('../arms.cjs');
const carriage=require('../carriage.cjs');
const {desk,wrist,reach}=require('./tradingDesk.cjs');
const {station,press,envelope}=require('./postOffice.cjs');

module.exports=function sortMail(p,i) {
  const read=beat(i,2,21,27,46), lean=beat(i,28,46,107,127);
  const down=beat(i,61,71,75,85), file=beat(i,82,99,108,119);
  const fetch=beat(i,110,121,127,142);
  p.lean+=-2*read+10*lean+3.4*down+6*file+6*fetch;
  p.hip+=2.5*lean+3*down-1.5*file+2.8*fetch;
  p.hem+=Math.sin(i*.19)*.8*lean-2*down+2*file;
  p.breath+=1.32*read+.65*Math.sin(i*.14)*lean-1.4*down;
  p.pitch+=.18*read+.21*lean+.1*down-.16*file+.23*fetch;
  p.yaw-=17*read+6*lean+13*fetch;
  p.glance=.7*read+.43*fetch;
  p.nod=.63*lean+.9*fetch;
  p.eyes=Math.max(beat(i,23,25,25,28),beat(i,69,71,72,76),beat(i,109,111,111,114));
  p.smile+=.59*file-.2*down;
  p.flutter+=.66*read+.63*Math.sin(i*.24)*lean+.7*fetch;

  // The cancellation press closes on the upper corner of the first
  // envelope. Feed it through the slot and take the next from the pile.
  const letter=reach(i,[
    [0,11.84,-3],[9,19,-16,.07],[21,35,-39,.26],[28,35,-38,.31],
    [44,50,-6,.13],[84,50,-6,.13],[94,53,-36,.03],[100,63,-36,.15],[110,94,-36,.15]
  ]);
  const next=reach(i,[[0,34,-6,.18],[123,34,-6,.18],[133,26,-18,-.08],[143,11.84,-3]]);
  const near=reach(i,[
    [0,11.84,-3],[9,18,-15],[21,31,-38],[28,31,-37],
    [44,41,-7],[84,41,-7],[94,44,-37],[100,54,-37],[108,64,-37],
    [117,43,-21],[123,34,-6],[133,25,-18],[143,11.84,-3]
  ]);
  const far=reach(i,[
    [0,20.34,8],[14,30,-26],[21,41,-37],[28,41,-36],
    [43,54,-10],[60,46,-72],[86,46,-72],[102,43,-16],[119,31,-10],[143,20.34,8]
  ]);
  far.y+=21*down;
  const flag=ease(i,105,116)+.052*beat(i,112,116,117,123);
  const behind=c=>desk(c,p,()=>{
    station(c,flag);
    press(c,down);
    if(i<123) envelope(c,next,false);
  });
  if(i===0||i===143) return {...carriage(p),behind};
  return {
    near:elbow(p,1,wrist(p,near)),far:elbow(p,-1,wrist(p,far)),
    behind,
    implement:c=>{
      // The paper overlaps the feed lip but disappears inside the case.
      c.save(); c.translate(0,-93-p.hip);
      if(i<111) {
        c.save(); c.beginPath(); c.rect(-30,-90,110,120); c.clip();
        envelope(c,letter,i>=72);
        c.restore();
      }
      if(i>=123) envelope(c,next,false);
      c.restore();
    }
  };
};
