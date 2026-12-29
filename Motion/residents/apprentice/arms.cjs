'use strict';
const {armLength,shoulderRise,shoulderWidth}=require('./proportions.cjs');
const { shape, line, disk, bone } = require('./paint.cjs');
const {sleeveLight,tint,cloth}=require('./lighting.cjs');
const basket = require('./basket.cjs');
const {handoff,transfer,onPalm}=require('./handoff.cjs');
const ink='#303048',skinEdge='#733c39';

// A loose sleeve gathers at the rolled linen cuff. A wash of morning
// light runs over its shoulder, with a deep blue fold under the arm.
function sleeve(c,light) {
  const tone=tint(light);
  const blue=cloth(c,[-10,1,9,9],light,
    ['#91aac4','#5a82ab','#42679a','#2e4877','#222f51'],
    ['#4e6792','#375383','#263a63','#222d4a']);
  shape(c,'M-8 -2 C-6 -9 4 -9 7 -2 C11 2 8 9 10 13 Q12 18 8 22 Q4 25 -8 23 C-13 18 -9 15 -10 12 Q-11 6 -8 -2Z',
    blue,ink,1.11);
  shape(c,'M5 -3 Q10 0 8 10 Q7 14 1 16 L8 14 Q8 19 1 21 Q11 21 9 14 C6 7 11 1 5 -3Z',
    tone('#23375a','#1b294c'),null);
  shape(c,'M-8 5 Q-8 -5 -2 -5 Q-6 -1 -6 5 L-7 3Z M-9 12 Q-9 17 -4 19 Q-6 15 -9 12Z',
    tone('#c1d3d6','#7490ad'),null);
  shape(c,'M-7 -2 Q-4 -7 1 -6',null,tone('#ffe2a9','#a9b3bc'),.92);
  shape(c,'M-8 8 Q-7 12 -3 14 M-7 16 Q-4 19 2 19',null,'#4e759e',.9);
  const linen=cloth(c,[-9,19,9,23],light,
    ['#ffdd9f','#fffbe3','#ffedbf','#d6946b'],['#cb885e','#f8d69a','#ce906c']);
  shape(c,'M-9 19 Q-1 22 8 18 Q10 18 9 22 Q10 24 6 25 Q-3 28 -9 24 Q-11 21 -9 19Z',linen,'#64403f',.92);
  shape(c,'M-8 22 Q-2 25 8 21',null,'#347c78',.92);
  shape(c,'M-4 23 Q-6 21 -7 22 Q-6 24 -4 23 Q-3 21 -1 22 Q-2 24 -4 23Z','#a34e3b',null);
  disk(c,5.3,21.8,1.25,'#ffc869','#92613a',.58);
  disk(c,5.1,21.4,.58,'#fff6c3',null);
}

function arm(c,shoulder,elbow,hand,light,direction) {
  const tone=tint(light);
  bone(c,elbow,hand,h=>{
    c.scale(direction*.88,h/21);
    shape(c,'M-4.4 -1 C-5.5 7 -3 13 -3 22 L3 22 C2.5 15 5.6 7 4.4 -1Z',
      tone('#ffcf9e','#e7986d'),skinEdge,1);
    shape(c,'M-4 2 L4 2 Q5 8 2 16 L1 8 Q-3 8 -4 6Z',tone('#ed9869','#b65e4c'),null);
    shape(c,'M-3 7 Q-4 10 -2 17 Q-1 12 -3 7Z',tone('#fff1c4','#ffc283'),null);
  });
  bone(c,shoulder,elbow,h=>{
    c.scale(direction*.82,h/23);
    sleeve(c,light);
  });
}

// A forearm projecting into the lane foreshortens in the painting. Keep
// the same lengths in 3D as the carrying hand rises or the free arm swings.
function joint(from,length,angle,lateral,{across,depth}) {
  const forward=length*Math.sin(angle);
  return {
    x:from.x+forward*across-lateral*depth,
    y:from.y+length*Math.cos(angle)+.27*(forward*depth+lateral*across)
  };
}

function shoulder({side,advance,weight},hand) {
  return {x:-hand*shoulderWidth*.5*side-1.4*advance,
    y:-33-shoulderRise+1.35*hand*advance+.9*weight};
}

function fingers(c,wrist,angle,light,direction) {
  const tone=tint(light);
  c.save();
  c.translate(wrist.x,wrist.y);
  c.rotate(angle);
  c.scale(direction,1);
  shape(c,'M-3 -1 C-3.8 2 -4.2 5 -2 8 Q0 11 1 9 Q2 9.4 3 8 Q4.5 7 3 3 L2.8 -1.3',
    tone('#ffd7aa','#e99e78'),skinEdge,.96);
  shape(c,'M2 -1 Q5 1 5 5 Q4.3 6.8 3.2 5.5 L1 3',tone('#ffe2b2','#ecae7e'),skinEdge,.77);
  shape(c,'M-1.1 5.7 Q-.6 8 .9 9 M.8 5.2 Q1 6.4 2.4 8',null,'#b45e4d',.63);
  c.restore();
}

function freeArm(c,motion) {
  const {t,walk,direction,across,effort,reach,twist}=motion;
  const light=sleeveLight(-direction*across);
  // Her left arm follows the right leg. The elbow leads the wrist and
  // the fingertips finish changing direction after the forearm.
  const swing=walk*(.32+.06*Math.abs(effort));
  const lift=swing*Math.cos(t-.36)-.1-.2*reach;
  const bend=.29+.09*walk*Math.cos(t-.68)+.1*Math.max(0,effort)*walk;
  const lower=lift+bend+.067*walk*Math.sin(t-.42);
  const start=shoulder(motion,-direction);
  const elbow=joint(start,armLength*.536,lift,-direction*(3+1.5*Math.abs(twist)),motion);
  const wrist=joint(elbow,armLength*.464,lower,-direction*3,motion);
  if(reach>0){
    const move=handoff(motion);
    const {joint,hand}=transfer(elbow,wrist,start,move);
    arm(c,start,joint,hand,light,direction);
    fingers(c,hand,-1.57*move.catchUp,light,direction);
    onPalm(c,motion);
    return;
  }
  arm(c,start,elbow,wrist,light,direction);
  fingers(c,wrist,-across*(.75*lower+.13*walk*Math.sin(t-.6)),light,direction);
}

function deliveryArm(c,motion) {
  const {t,walk,reach,adjust,full,direction,depth,across,lean,twist}=motion;
  const start=shoulder(motion,direction);
  // The loaded basket stays close and level. On the return trip her elbow
  // opens, the grip hangs lower and the lighter wicker trails the hand.
  const stride=walk*(1-reach);
  const armAngle=(full ? .10 : -.03)-stride*(full ? .072 : .209)*Math.cos(t-.41)-.14*adjust;
  const wristAngle=(full ? 1.26 : .85)-stride*(full ? .046 : .155)*Math.cos(t-.67)+.37*adjust;
  const elbow=joint(start,armLength*.52,armAngle*(1-reach)-.21*reach,3*direction,motion);
  const grip=joint(elbow,armLength*.48,wristAngle*(1-reach)+1.12*reach,6*direction,motion);
  arm(c,start,elbow,grip,sleeveLight(direction*across),direction);
  const trail=(full ? .054 : .133)*stride*Math.cos(t-1.24);
  const tilt=across*(trail+.031*reach-.055*adjust)-.075*twist*depth;
  c.save();
  c.translate(grip.x,grip.y);
  c.rotate(tilt-lean);
  c.scale(direction*(.78+.22*across),1);
  basket(c,full && reach<.3);
  c.translate(-1.7*(1-adjust),0);
  c.rotate(.15*adjust);
  shape(c,'M-5 -3 Q-4 -6 -1 -5 Q5 -4 5 -1 Q5 3 2 3 Q1 4 -2 3 Q-6 3 -5 -3Z','#ffcd94',skinEdge,.98);
  for(let i=-2;i<=2;i+=2) line(c,i,2,i+.42,.52,.72,'#b25b45');
  line(c,2.6,-2,1.2-adjust,-1.7+adjust,2.2,'#ffe6b1');
  c.restore();
}
module.exports={freeArm,deliveryArm};
