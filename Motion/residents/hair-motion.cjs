'use strict';
const {fps}=require('./delivery.cjs');
const {face,torso}=require('./drawings.cjs');
const {joints}=require('./apprentice/draw.cjs');
const {attachment}=require('./apprentice/tie.cjs');

// Follow the actual drawn tie, including the leading head turn and the
// vertical motion the shoulders absorb on landing. Work in drawing units.
function anchor(s,rest=false) {
  const scale=s.point[2]/160;
  const heading=face(s,rest), body=torso(s,rest);
  const {hip,chin}=joints(s,rest);
  const pitch=rest?0:Math.round(s.pitch*Math.abs(Math.cos(s.headYaw))*10000)/10000;
  const tie=attachment(heading,chin,scale,pitch);
  const x=(tie.x-hip.x)/scale, y=(tie.y-hip.y)/scale;
  const t=2*Math.PI*s.phase, walk=body.walk;
  const forward=body.across*body.direction;
  const side=heading.across*heading.direction;
  // Let the scarf and hair catch the same air. A small lateral weight
  // shift becomes visible when the apprentice is walking away from us.
  const air=rest?0: -5.2*s.breeze + walk*(1.6*Math.sin(t-.35)*body.depth
    -forward*(2.6*Math.sin(2*t-.52)+.85*Math.cos(t)));
  return {tie,x,y,forward,side,air,walk,depth:body.depth,
    reach:body.reach,drop:(hip.y-s.point[1])/scale+90};
}

// Five freely bending sections and a lighter trailing wisp. Each follows
// its own damped spring in camera space. Only the tie is rigid. Keeping
// this simulation in the bake makes any point in the loop seekable.
function target(p,u) {
  const {side,forward,walk,x,air,depth,reach}=p;
  const shoulder=-(6.8*side+2.3*forward)*Math.sin(Math.PI*Math.min(1,u*1.35));
  const pull=-forward*(4.8+12*walk-6.8*reach);
  const drape=(-15.6*forward-x)*Math.min(1,u*2);
  return x+shoulder+drape+u*(pull+air+1.45*depth);
}

function pose(p,offsets,rest=false) {
  const {tie,x,y,forward,depth}=p;
  // Limit the angle between samples and keep the arc length constant.
  // Every additional inch of swing lifts the ends a little.
  const points=[{x:0,y:0}];
  for(const offset of offsets.slice(0,5)){
    const last=points.at(-1);
    const dx=11.4*Math.tanh((offset-x-last.x)/11.4);
    points.push({x:last.x+dx,y:last.y+Math.sqrt(12.6**2-dx**2)});
  }
  const tip=points.at(-1);
  const loose=4.8*Math.tanh((offsets[5]-offsets[4]+forward*(.9+1.6*p.walk))/4);
  // Pack along the chord. Core Animation interpolates its angle between
  // drawings while each strand can still flex within the frame.
  const angle=rest?0:-Math.atan2(tip.x,tip.y);
  const light=1.4*forward+1.5*Math.sin(2*angle)+.6*loose;
  return {tie,angle,points,loose,x,y,forward,depth,light};
}

function still(s){
  const p=anchor(s,true);
  return pose(p,Array.from({length:6},(_,j)=>target(p,(j+1)/5)),true);
}

function motion(states) {
  const path=states.map(s=>anchor(s));
  const nodes=Array.from({length:6},(_,j)=>({x:target(path[0],(j+1)/5),v:0}));
  const result=[];
  // Integrate the circular route once to settle the springs across the
  // mid-stride seam, then record the next lap.
  for(let lap=0;lap<2;lap++) for(const p of path) {
    for(const [j,n] of nodes.entries()) {
      const u=(j+1)/5, speed=33-19*u, damping=.79-.32*u;
      const goal=target(p,u) - p.forward*p.drop*.48*u;
      for(let k=0;k<3;k++) {
        const a=speed*speed*(goal-n.x)-2*speed*damping*n.v;
        n.v+=a/(3*fps);
        n.x+=n.v/(3*fps);
      }
    }
    if(lap) result.push(pose(p,nodes.map(n=>n.x)));
  }
  return result;
}
module.exports={motion,still};
