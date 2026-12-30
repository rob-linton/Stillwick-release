'use strict';
const {base,grasp,ease,beat}=require('./pose.cjs');
const {local}=require('../neighbours/paint.cjs');
const {letter}=require('./paper.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');

// Slot height is relative to the resting foot. The leading corner goes
// behind the lip before the wrist lets go, at the middle of the hour.
function post(r,t) {
  const p=base(r,t,7,.06);
  const extend=beat(t,.14,.55,.66,.96),push=ease(t,.42,.64);
  p.pitch+=.2*beat(t,0,.18,.19,.39)-.1*beat(t,.71,.85,.89,1);
  p.smile+=.5*beat(t,.59,.78,.85,1);
  p.lean+=3*beat(t,.45,.61,.63,.72);
  const x=26+9*extend,y=-100-10*extend;
  const near=grasp(p,1,x-3,y,-1.23,beat(t,0,.18,.67,.96));
  const tool=c=>local(c,0,-p.hip,0,()=>{
    c.beginPath(); c.rect(-50,-160,93,120); c.clip();
    fade(c,beat(t,.02,.19,.66,.72),()=>local(c,x+4+21*push,y,-.18*extend,
      ()=>{ c.scale(.82,1-.81*extend); letter(c,0,1); }));
  });
  return {p,near,far:grasp(p,-1,19,-101,-1.06,beat(t,0,.23,.47,.79)),tool};
}

function read(r,t) {
  const p=base(r,t,4,.16);
  const reach=beat(t,0,.26,.78,1),unfold=beat(t,.18,.39,.76,.89);
  const turn=beat(t,.43,.55,.61,.73);
  const surprise=beat(t,.59,.71,.74,.91);
  p.yaw-=14*turn;
  p.pitch+=.16*turn-.24*surprise;
  p.breath+=1.7*surprise;
  p.smile+=.83*surprise;
  p.voice=surprise*.99;
  p.eyes=Math.max(p.eyes,beat(t,.61,.68,.69,.73));
  const x=23+9*reach,y=-93-23*reach+6*turn;
  const near=grasp(p,1,x-12,y+3,-1.3,reach);
  const far=grasp(p,-1,x+6,y-2-unfold*4,-1.7,reach);
  return {p,near,far,tool:c=>fade(c,reach,()=>local(c,x,y-p.hip,-.24*reach+.11*turn,
    ()=>letter(c,unfold,1)))};
}

function sort(r,t) {
  const p=base(r,t,4,.2);
  const hold=beat(t,0,.23,.84,1),lift=beat(t,.19,.38,.52,.77);
  const right=ease(t,.43,.79);
  const x=26+11*right,y=-99-27*lift;
  p.lean+=2*right*hold;
  p.pitch-=.14*lift;
  p.glance=right*hold;
  const near=grasp(p,1,x-9,y+1,-1.34,hold);
  return {p,near,far:grasp(p,-1,30,-107,-1.6,hold),tool:c=>local(c,x,y-p.hip,
      -.35*lift+.2*right,()=>fade(c,beat(t,.14,.27,.76,.87),()=>{
        c.scale(.85,.97);letter(c,0,1);
      }))};
}
module.exports={post,read,sort};
