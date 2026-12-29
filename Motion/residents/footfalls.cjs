'use strict';
const {path,clamp,smooth,lerp,blend,delta}=require('./path.cjs');
const {rhythm}=require('./timing.cjs');
const ease=(t,from,to)=>smooth(clamp((t-from)/(to-from)));
const arch=u=>Math.sin(Math.PI*u);

// A contact is fixed in the painting. The shoe can still roll from heel to
// sole to toe around that contact. Side +1 is her anatomical right.
function plant({point:[x,y,size],yaw},side) {
  const halfWidth=7.4*size/160;
  return {x:x-side*halfWidth*Math.sin(yaw),y:y+side*halfWidth*.38*Math.cos(yaw),
    size,yaw,lift:0,pitch:0,planted:true,side,flex:5};
}

function support(foot,t,depart,arrive){
  const absorb=arch(clamp(t/.49));
  const pitch=-.20*(1-ease(t,0,.17))*arrive+.29*ease(t,.63,1.1)*depart;
  return {...foot,pitch,flex:4+5*absorb*arrive+6*ease(t,.69,1)*depart};
}

function stride(a,b,t,depart,arrive,stair,bend){
  // The trailing foot pushes off while the new heel is taking her weight.
  const toeOff=.16;
  if(t<=toeOff){
    const roll=lerp(.29*ease(1,.63,1.1),.51,ease(t,0,toeOff));
    return {...a,pitch:roll*depart,flex:5+depart*(5+5*ease(t,0,toeOff))};
  }
  const u=clamp((t-toeOff)/(1-toeOff));
  // Spread the swing across the whole flight. With a delayed start even a
  // cubic ease can send the toe racing past the other leg in a few frames.
  const tX=smooth(u+.014*arch(2*u));
  const tY=smooth(clamp(u+stair*.25*arch(u)));
  const size=lerp(a.size,b.size,tX);
  // A bent trailing knee, low clearance as the foot passes, then a soft
  // heel-first landing. Ascending a tread needs clearance much earlier.
  const pitch=lerp(.51*depart,-.20*arrive,ease(u,.21,.86))+.18*arch(clamp(u/.54))*depart;
  const lift=bend.strength*(arch(u)**2*(6+8*(1-ease(u,.17,.58))+5*Math.abs(stair))+
    2.5*arch(clamp((u-.52)/.48))**2);
  const arc=arch(u)**2;
  const flex=lerp(5+10*depart,4+(1-arrive),u)+11.5*arc*(1.35-.9*u)*bend.strength;
  return {x:lerp(a.x,b.x,tX)+arc*bend.x,y:lerp(a.y,b.y,tY)+arc*bend.y-lift*size/160,size,
    yaw:blend(a.yaw,b.yaw,smooth(u)),pitch,lift,flex,side:a.side,planted:false};
}

function standing(pose) {
  return {...pose,feet:[-1,1].map(s=>plant(pose,s)),walk:0,phase:0};
}
function pair(a,b){return a.side<0?[a,b]:[b,a];}
function walk(points,durations,stairs={},lead=1) {
  const {last,at}=path(points), steps=last+1;
  if(steps!==durations.length) throw Error('Expected '+steps+' step timings, got '+durations.length);
  const {frames,beats,at:beat}=rhythm(durations);
  const start=at(0),end=at(last);
  const contacts=Array.from({length:steps},(_,i)=>plant(at(Math.min(last,i+1)),i%2===0?lead:-lead));
  const bends=contacts.map((to,i)=>{
    const middle=at(i),a=contacts[i-2]||plant(start,to.side);
    const dx=delta(i?at(i-1).yaw:start.yaw,middle.yaw);
    const dy=delta(middle.yaw,at(Math.min(last,i+1)).yaw);
    const curve=ease(Math.max(Math.abs(dx),Math.abs(dy)),.26,.87);
    // The outside foot follows the bend around the supporting shoe
    // instead of crossing it along the chord between landings.
    const pass=plant(middle,to.side);
    const x=-Math.sin(middle.yaw),y=Math.cos(middle.yaw);
    const arc=curve*(x*(pass.x-(a.x+to.x)/2)+y*(pass.y-(a.y+to.y)/2)/.38);
    return {x:arc*x,y:arc*y*.38,strength:1-.48*curve};
  });
  return {start,end,frames,beats,sample(u) {
    const time=beat(u), i=Math.min(steps-1,Math.floor(time)), t=time-i;
    const d=time<1?time*time/2:time>last?last-(steps-time)**2/2:time-.5;
    const strideSize=lerp(bends[Math.max(0,i-1)].strength,bends[i].strength,smooth(t));
    const intensity=ease(time,0,1.35)*ease(steps-time,0,1.35)*strideSize;
    const body=at(d+.009*intensity*Math.sin(2*Math.PI*t));
    const side=contacts[i].side;
    const stay=contacts[i-1]||plant(start,-side), from=contacts[i-2]||plant(start,side);
    const moving=stride(from,contacts[i],t,i>0?bends[i].strength:0,
      i===last?0:bends[i].strength,stairs[i]||0,bends[i]);
    const planted=support(stay,t,i===last?0:bends[i+1].strength,i>0?bends[i-1].strength:0);
    const effort=lerp(stairs[i-1]||0,stairs[i]||0,smooth(t));
    return {...body,walk:intensity,effort,phase:((time+(lead>0?1:0))*.5)%1,
      feet:pair(planted,moving),weight:-side*arch(t),step:t};
  }};
}
module.exports={walk,plant,standing};
