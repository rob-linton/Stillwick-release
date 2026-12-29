'use strict';
const {path}=require('./path.cjs');
const {bakery,smith,lookout,landing,crest,doorstep,towpath,canal,bend,bridge,home}=require('./market.cjs');

const fps=24;
const journey=[];
function hold(point,seconds,direction,view,full,action='wait') {
  journey.push({frames:Math.round(seconds*fps),action,sample(u) {
    const reach = action==='offer'?u:action==='collect'?1-u:0;
    const look = action==='watch'?.2*Math.sin(Math.PI*u):action==='glance'?-.19*Math.sin(Math.PI*u):0;
    const blink=seconds>1 && u>.43 && u<.43+.13/seconds ? 1 : 0;
    return {point,direction,view,full,reach,look,blink};
  }});
}
function walk(points,dir,full,speed=1) {
  const route=path(points);
  const ease=.34; // Accelerate over a fraction of the first and last stride.
  const span=route.length+ease;
  const ramp=t=>t<ease?t*t/(2*ease):t-ease/2;
  journey.push({frames:Math.round(span*fps*1.08/speed),action:'walk',sample(u) {
    const t=span*u;
    const distance=t<span/2 ? ramp(t) : route.length-ramp(span-t);
    const point=route.at(distance), before=route.at(distance-.15), after=route.at(distance+.15);
    const dy=after[1]-before[1], dx=(after[0]-before[0])*dir;
    const view=dx<.46*Math.abs(dy) && dy<0 ? 'away' :
      Math.abs(dy)>.52*dx ? (dy>0?'front':'back') : 'profile';
    const amount=Math.min(1,t/ease,(span-t)/ease);
    return {point,direction:dir,view,full,walk:amount,phase:(distance+.25)%1};
  }});
}

// A delivery, an unhurried detour to the bridge, then back for another load.
hold(bakery,.75,-1,'profile',true,'collect');
hold(bakery,.25,-1,'front',true);
hold(bakery,.25,1,'front',true);
walk([...doorstep,...towpath.slice(1)],1,true);
hold(smith,.7,1,'profile',true,'offer');
const handoff=journey.reduce((n,s)=>n+s.frames,0);
hold(smith,.85,1,'profile',false,'collect');
hold(smith,1.25,1,'profile',false,'glance');
hold(smith,.27,1,'front',false);
hold(smith,.27,-1,'front',false);
walk(canal,-1,false);
hold(lookout,.4,-1,'away',false);
hold(lookout,2.6,1,'profile',false,'watch');
hold(lookout,.45,1,'away',false);
walk(bend,-1,false,.91);
hold(landing,.45,1,'away',false);
walk(bridge,1,false,.91);
hold(crest,2.8,1,'front',false,'watch');
hold(crest,1.75,-1,'front',false,'glance');
walk([...bridge].reverse(),-1,false);
hold(landing,.35,-1,'front',false);
walk(bend.slice().reverse(),1,false);
hold(lookout,.6,1,'front',false);
walk(home,-1,false);
hold(bakery,1.85,-1,'profile',false,'glance');
hold(bakery,.8,-1,'profile',false,'offer');

const count=journey.reduce((n,s)=>n+s.frames,0);
// First-time viewers meet her just past the bakery lamp.
const first=5.5*fps, delivery=handoff-first;
function sample(frame) {
  let i=(frame+first)%count;
  for(const s of journey) {
    if(i<s.frames) return s.sample(i/s.frames);
    i-=s.frames;
  }
}
module.exports={fps,journey,count,delivery,sample};
