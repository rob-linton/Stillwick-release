'use strict';
const { foot, leg, ground } = require('./stride.cjs');
const { coat, kerchief } = require('./costume.cjs');
const { freeArm, deliveryArm } = require('./arms.cjs');
const { shape } = require('./paint.cjs');
const head = require('./head.cjs');

// Coordinates are in a 160-unit figure with the ground at y=0.
// Shoulder counter-rotation, a trailing tie and a steady load soften each stride.
module.exports = function draw(c,options) {
  const {view,phase=0,walk=0,blink=0,reach=0,look=0,full=false}=options;
  const back=view==='back'||view==='away';
  const across={profile:1,front:.56,back:.58,away:.13}[view];
  const depth=(back?-1:1)*Math.sqrt(1-across*across);
  const a=phase*Math.PI*2, swing=walk*Math.cos(a);
  const bounce=walk*1.65*Math.cos(2*a);
  const waist=-75+bounce+2*reach;
  const feet=[-1,1].map(side=>foot(phase,side,walk,across,depth));
  c.save(); c.lineCap=c.lineJoin='round';
  ground(c,feet);
  for(const i of [0,1]) {
    const side=i*2-1;
    leg(c,feet[i],{x:-side*(depth*6+1),y:waist+5},i===1,across);
  }
  c.translate(.6*swing,waist);
  c.rotate(.034*walk+.014*swing+.14*reach);
  freeArm(c,swing);
  coat(c,back,-.09*swing);
  shape(c,'M-6 -49 L5 -51 L6 -39 L-7 -38Z','#d98453');
  c.save(); c.translate(1,-46-bounce*.25); c.rotate(-.04*walk+.015*swing+look);
  head(c,{view,phase,blink});
  c.restore();
  kerchief(c,.23*walk+.12*walk*Math.sin(2*a-.6));
  deliveryArm(c,{full,reach},swing,back);
  c.restore();
};
