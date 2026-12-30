'use strict';
const {elbow}=require('./arms.cjs');
const {local,line,rod,rivet,lit,dye,ink}=require('./paint.cjs');
const {hub}=require('../effects/brass.cjs');
const {packed}=require('./fishing.cjs');

// The outer bamboo sections travel separately with the line at the river.
// Keep the reel, bindings and sleeves on this cel so the grip never slips.
function handle(c,{x,y,angle,spin=0},short) {
  local(c,x,y,-angle,()=>{
    if(short) {
      rod(c,14,0,52,0,1.7,'#cc8151');
      for(const u of [27,39,50]) line(c,u,-1.4,u,1.4,1.76,lit);
    }
    rod(c,-10,0,16,0,3.1,'#b75c2a');
    line(c,-8,-.87,14,-.87,.9,'#ffca67');
    for(const u of [-9,5,16]) {
      line(c,u-1,-1.7,u-1,1.7,1.7,dye.jade[2]);
      line(c,u,-1.7,u,1.7,1.4,lit);
    }
    rod(c,5,0,7,6,1.93,'#bf5e33');
    local(c,7,7,spin,()=>{
      hub(c,0,0,4.4);
      line(c,0,0,3,-2,1.21,ink);
      rivet(c,3,-2,1.5);
    });
  });
}

function fishingArms(p) {
  const {x,y,angle,brace}=p.rod;
  const grip={...p.rod,y:-y-p.hip};
  const far={x:15.18,y:13};
  far.x+=(x+12.5*Math.cos(angle)-far.x)*brace;
  far.y+=(grip.y-12.5*Math.sin(angle)-far.y)*brace;
  return {near:elbow(p,1,{x,y:grip.y}),far:elbow(p,-1,far),tackle:c=>handle(c,grip,false)};
}

function packedRod(c,p) {
  handle(c,{x:0,y:0,angle:packed+.15*p.front+.05*p.sway+.08*p.work,
    spin:Math.PI*2*p.work},true);
}
module.exports={fishingArms,packedRod};
