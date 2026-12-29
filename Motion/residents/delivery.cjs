'use strict';
const {walk,standing}=require('./footfalls.cjs');
const {facing,delta,smooth}=require('./path.cjs');
const timing=require('./timing.cjs');
const {doorstep,towpath,canal,climb,descend,crossing}=require('./market.cjs');
const {fps}=timing, journey=[];
let position,full=true,count=0;

function append(action,clip){
  const segment={...clip,action,full,startFrame:count};
  journey.push(segment);
  count+=segment.frames;
  position=segment.end;
  return segment;
}
function walkTo(name,clip){
  if(Math.abs(delta(position.yaw,clip.start.yaw))>.001 ||
    position.point.some((v,i)=>v!==clip.start.point[i])) throw Error('Disconnected route at '+name);
  return append(name,clip);
}
function hold(seconds,action) {
  const anchor=standing(position);
  append(action,{end:position,frames:Math.round(seconds*fps),sample(u) {
    const reach=action==='offer'?smooth(u):action==='collect'?1-smooth(u):0;
    return {...anchor,reach};
  }});
}

// Every change of direction belongs to a walk. The final footprint of
// each walk is also the initial stance for the next one.
const forgeStep=timing.outward.length-3;
const out=walk([...doorstep,...towpath],timing.outward,
  {6:-.7,7:-1,8:-1,9:-.58,[forgeStep]:1,[forgeStep+1]:.7},-1);
position=out.start;
hold(.85,'collect');
hold(.53,'steady');
const outward=walkTo('outward',out);
const first=outward.startFrame+outward.beats[doorstep.length];
hold(.34,'settle');
hold(.86,'offer');
const delivery=count-first;
full=false;
hold(.86,'collect');
hold(1.05,'thanks');
walkTo('return',walk(canal,timing.returnTrip,{4:-1,5:-.8}));
hold(3.1,'river');
const up=walkTo('uphill',walk(climb,timing.uphill,{},-1));
const enter=(up.startFrame+up.beats[crossing.enter]-first)/fps;
hold(3.92,'view');
hold(1.37,'listen');
const riser=descend.length-7;
const down=walkTo('downhill',walk(descend,timing.downhill,
  {[riser]:.66,[riser+1]:1,[riser+2]:1,[riser+3]:.76}));
const leave=(down.startFrame+down.beats[crossing.leave]-first)/fps;
hold(1.72,'counter');
hold(.87,'offer');

function sample(frame) {
  const i=((frame+first)%count+count)%count;
  const clip=journey.find(s=>i<s.startFrame+s.frames);
  const u=(i-clip.startFrame)/clip.frames;
  const s=clip.sample(u);
  const depth=Math.sin(s.yaw),direction=facing(s.yaw);
  return {...s,direction,depth,across:Math.abs(Math.cos(s.yaw)),full:clip.full,action:clip.action,u};
}
module.exports={fps,journey,count,delivery,first,sample,bridge:{enter,leave}};
