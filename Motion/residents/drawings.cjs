'use strict';
const {facing}=require('./path.cjs');
const tau=2*Math.PI;
const round=(v,step=1)=>Math.round(v/step)*step;
function direction(yaw,intervals){
  const axis=Math.asin(Math.sin(yaw));
  const angle=intervals?round(axis,Math.PI/intervals):axis;
  const depth=Math.sin(angle),across=Math.cos(angle);
  const view=depth<-.95?'away':depth<-.5?'back':depth>.95?'toward':depth>.5?'front':'profile';
  return {view,depth,across,direction:facing(yaw)};
}

function torso(s,rest=false){
  // Each stride gets continuous sleeve, basket and shoulder motion.
  // Only resting views, fabric at a standstill and facial details share bins.
  const walk=rest?0:s.walk;
  return {...direction(s.yaw,rest?36:0),full:s.full,walk,phase:walk?s.phase:0,
    adjust:rest?0:s.adjust,reach:rest?0:s.reach||0,breeze:rest?0:round(s.breeze,.1),
    twist:rest?0:s.twist,effort:walk?s.effort||0:0};
}

function face(s,rest=false){
  const gaze=rest?s.yaw:s.headYaw;
  // A quarter degree per view in motion lets the far cheek recede even
  // through a slow turn. The resting head is a single held drawing.
  return {...direction(gaze,rest?72:720),sway:rest?0:round(s.walk*Math.sin(tau*s.phase-.75),.125),
    smile:rest?0:round(s.smile,.1),blink:rest?0:round(s.blink,1/6),
    gaze:rest?0:round(s.gaze,.125),gazeY:rest?0:round(s.gazeY,.125)};
}
module.exports={torso,face};
