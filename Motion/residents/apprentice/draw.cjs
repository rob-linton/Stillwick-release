'use strict';
const {hipHeight}=require('./proportions.cjs');
const upper=require('./upper.cjs');
const tau=2*Math.PI;

// Transfer the hips over the supporting foot. They sink after landing,
// then rise as the other leg passes. The head absorbs part of this motion.
function posture(s,rest=false) {
  if(rest) return {waist:-hipHeight,sway:0,bounce:0};
  const {phase,walk,depth,direction,full,weight=0,reach=0,shift=0,breath=0}=s;
  const cycle=phase*tau;
  const drop=(full?2.25:2.64)*Math.cos(2*cycle-.76)+.45*Math.cos(4*cycle-1.12);
  // Brace against the counter during the reach. Breathing and the
  // change in load must not lift the tray once it rests on the stool.
  const bounce=walk*drop+(1-walk)*(.48*breath*(1-reach)+.82*Math.abs(weight));
  const transfer=weight*(full?3.2:3.75)+.42*(full?1-reach:0)+shift*3;
  const drive=walk*(.36*Math.sin(2*cycle+.36)+.55*Math.sin(cycle)) + reach*2.9;
  const sway=drive*s.across-depth*transfer*direction;
  return {bounce,waist:-hipHeight+bounce+2.6*reach+weight*direction*s.across*.52,sway};
}

function shoulderPose(p) {
  const a=p.phase*tau;
  // Arm reversal follows foot strike by a small fraction of a stride.
  const swing=p.walk*(.94*Math.cos(a-.21)+.06*Math.cos(3*a-.25))*p.direction;
  return {...p,swing};
}

function draw(c,pose){
  c.save(); c.lineCap=c.lineJoin='round';
  upper(c,shoulderPose(pose));
  c.restore();
}

function joints(s,rest=false){
  const [x,y,size]=s.point, scale=size/160;
  const {sway,waist,bounce}=posture(s,rest);
  const shoulder=rest?{...s,walk:0,twist:0,reach:0,adjust:0}:s;
  const neck=upper.neck(shoulderPose(shoulder));
  const hip={x:x+sway*scale*s.direction,y:y+waist*scale};
  const chin={x:hip.x+neck.x*scale*s.direction,
    y:hip.y+(neck.y-.38*bounce)*scale};
  return {hip,chin};
}
module.exports={draw,posture,joints};
