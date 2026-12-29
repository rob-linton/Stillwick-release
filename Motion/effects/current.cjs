'use strict';
const { flake } = require('./petals.cjs');
const { TAU } = require('./brass.cjs');
const { sin, cos } = Math;
const fract = x => x - Math.floor(x);
const seed = i => fract(1771.8*sin(i*72.31 + 38.65));

// Sections across the river, from upstream to downstream, in painting coordinates.
// Moving a point between sections carries it around the bend and spreads out
// neighbouring paths as the river comes closer to the viewer.
const reaches = {
  west: { turns: 2, count: 180, rows: [
    [1570,571,1800,597], [1440,610,1730,643],
    [1300,636,1660,687], [1180,678,1600,749]
  ] },
  market: { turns: 2, count: 194, rows: [
    [923,683,1038,683], [935,708,1090,709], [930,747,1245,743],
    [871,810,1190,806], [860,894,1140,897]
  ] },
  east: { turns: 1, count: 346, rows: [
    [473,531,439,585], [650,538,575,608], [766,574,691,656],
    [911,593,869,692], [1090,602,1060,713], [1300,602,1305,723], [1556,580,1585,722]
  ] }
};

function position(rows, u, lane) {
  const t = u*(rows.length-1), j = Math.floor(t);
  const a = rows[j], b = rows[j+1];
  const at = k => a[k] + (b[k]-a[k])*(t-j);
  return [at(0)*(1-lane)+at(2)*lane, at(1)*(1-lane)+at(3)*lane];
}

// Two tones on each passing wave. The dark trough breaks up the painted
// reflections. The narrower sunward edge catches the light a moment later.
function crest(c,x,y,w,h,bend,ink,alpha) {
  c.globalAlpha = alpha;
  c.fillStyle = ink;
  c.beginPath();
  c.moveTo(x-w,y);
  c.quadraticCurveTo(x-.22*w,y+bend-h,x+w,y+.1*h);
  c.quadraticCurveTo(x+.18*w,y+bend+h,x-w,y);
  c.fill();
}

module.exports = function current(c, phase, reach) {
  const { rows, turns, count } = reaches[reach];
  c.save();
  for (let i=0; i<count; i++) {
    const j = i + count*11;
    const u = fract(phase*turns + seed(j));
    const [x,y] = position(rows,u,seed(j+701));
    const z = .34 + .9*u;
    const a = TAU*((5+i%7)*phase + seed(j+321));
    const swell = .5+.5*cos(a);
    const w = (6+17*seed(j+435)) * z * (.67+.6*swell);
    const h = (.94+1.35*seed(j+165)) * z;
    const bend = z * (sin(a)*1.2+1.6*seed(j+37)-.8);
    const light = i%6 ? '#cbffff' : '#fff1ae';
    crest(c,x,y+1.35*h,1.45*w,1.7*h,bend,'#004e6f',.14+.23*swell);
    crest(c,x,y,w,h,bend,light,.08+.59*swell*swell);
    if (i%3 === 0) crest(c,x+.78*w,y-1.6*h,.56*w,.72*h,-bend,'#f7ffff',.63*swell);
  }
  // A few fallen petals give the eye something to follow between sun glints.
  for (let i=0; i<(reach==='east'?11:6); i++) {
    const j = i + count;
    const u = fract(phase*turns + seed(j));
    const [x,y] = position(rows,u,.13+.74*seed(j+65));
    const z = (.55+.8*u)*(2.4+1.6*seed(j+41));
    const a = TAU*(phase*4+seed(j+542));
    crest(c,x,y+1.3,z*2,1.4,0,'#014559',.5);
    crest(c,x-z,y+2,z,.9,0,'#e6ffff',.7);
    c.save();
    c.globalAlpha = .94;
    c.translate(x,y);
    c.scale(z,z*.54);
    c.rotate(.8*sin(a));
    flake(c,i%3===0);
    c.restore();
  }
  c.restore();
};
