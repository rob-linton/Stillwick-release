'use strict';

// Back, flank, belly, saddle, fin and ink. The host supplies depth and light.
const colours = [
  ['#fffceb','#fff3d6','#cbab96','#e64a25','#ffe1badd','#74382d'],
  ['#ffe981','#ffac27','#d56822','#e96119','#ffcd62df','#853918'],
  ['#70b4aa','#326569','#233946','#f6b645','#61a29bd9','#142f3d']
];

// Local coordinates run from the fork at -20 to the snout at +16.
module.exports = function koi(c, beat, variant) {
  const [back, flank, belly, saddle, fin, ink] = colours[variant];
  const sway = Math.sin(beat);
  const root = 1.65*sway;
  const flick = Math.sin(beat-1.13);
  function paint(fill, stroke, width=.55) {
    if (fill) { c.fillStyle=fill; c.fill(); }
    if (stroke) { c.strokeStyle=stroke; c.lineWidth=width; c.stroke(); }
  }
  function dot(x,y,r,colour) {
    c.beginPath(); c.arc(x,y,r,0,Math.PI*2); paint(colour);
  }
  c.save();
  c.lineJoin = c.lineCap = 'round';
  // The two lobes trail the bend of the caudal peduncle.
  c.save();
  c.translate(-10.5,root);
  c.rotate(-.34*flick);
  c.beginPath();
  c.moveTo(1,-1);
  c.bezierCurveTo(-3,-1,-5,-5.4,-10,-5.1);
  c.quadraticCurveTo(-9.2,-2.2,-5.4,.1);
  c.quadraticCurveTo(-8.5,2.3,-9.2,4.7);
  c.bezierCurveTo(-4.8,4.7,-3,1,1,1);
  paint(fin,ink);
  for (const side of [-1,1]) {
    c.beginPath(); c.moveTo(-.3,0);
    c.quadraticCurveTo(-4,side*.8,-8,side*3.9);
    paint(null,'#fffad4cf',.68);
  }
  c.restore();

  c.beginPath();
  c.moveTo(-8,root-1.5);
  c.quadraticCurveTo(-5,-4.5+sway,-5.4,-7+.6*sway);
  c.quadraticCurveTo(-1.8,-7.5,4,-4.2);
  paint(fin,ink);

  const body = c.createLinearGradient(0,-5,0,5);
  body.addColorStop(0,back); body.addColorStop(.55,flank); body.addColorStop(1,belly);
  c.beginPath();
  c.moveTo(16,-.15);
  c.bezierCurveTo(15,-3.7,9,-5.4,3,-5.05);
  c.bezierCurveTo(-3,-4.9+.45*sway,-6.3,root-1.5,-11,root-1.1);
  c.lineTo(-11,root+1.15);
  c.bezierCurveTo(-5.8,root+1.3,-1.8,5+.35*sway,4,5.1);
  c.bezierCurveTo(10,5.2,15.2,2.6,16,-.15);
  paint(body,ink,.72);
  c.save();
  c.clip();
  // Brush-shaped markings follow the back, leaving the belly clear.
  c.beginPath();
  c.moveTo(-9,-5); c.lineTo(-1,-6);
  c.quadraticCurveTo(-1,1,-4,root*.5);
  c.quadraticCurveTo(-7,root+2.8,-9,-5);
  c.moveTo(.5,-6); c.lineTo(6,-6);
  c.bezierCurveTo(8,-3,5.5,-3,5.7,-.6);
  c.bezierCurveTo(3,2.5,.5,.4,.5,-6);
  c.moveTo(8,-6); c.lineTo(14,-5);
  c.quadraticCurveTo(10,.3,8,-6);
  paint(saddle);
  c.beginPath(); c.moveTo(-5,-2.2+.75*sway);
  c.quadraticCurveTo(2,-5.1,9,-3.7);
  paint(null,'#fffde4bc',.86);
  c.restore();

  // Near pectoral fin, gill cover, mouth and eye.
  c.beginPath(); c.moveTo(7.5,1.4);
  c.quadraticCurveTo(5.6,5.7,1.2+sway,7.1+.65*flick);
  c.quadraticCurveTo(.2,2.9,7.5,1.4);
  paint(fin,ink,.5);
  c.beginPath(); c.moveTo(9,-1.5); c.quadraticCurveTo(7.6,1.2,10,2.9);
  c.moveTo(14,.9); c.lineTo(15.6,.7);
  paint(null,ink,.49);
  dot(12,-.95,1.33,'#ffecaa');
  dot(12.2,-.95,1.04,'#182333');
  dot(12.54,-1.37,.34,'#ffffff');
  c.restore();
};
