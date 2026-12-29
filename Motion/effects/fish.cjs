'use strict';
const koi = require('./koi.cjs');
const { splash, landings } = require('./splashes.cjs');
const { TAU } = require('./brass.cjs');

// Landing point, time cue, direction, size and markings. The small distant
// rises in the market keep all three sound cues visible on a single screen.
const routes = {
  market: [[1077,807,0,1,1.07,0], [1000,748,1,-1,.60,2], [997,809,2,-1,.96,1]],
  east: [[1206,679,1,1,1.08,1]],
  west: [[1518,667,2,-1,.87,0]]
};
const drift = { market:[2,8], east:[19,1], west:[-9,3] };

// A shoal cruises under the reflections between visits to the surface.
const shallows = {
  market: [[14,14,1168,932,786], [36,13,949,1122,800]],
  east: [[-3,18,1340,912,650], [22,20,831,1440,657]],
  west: [[1,15,1640,1345,642], [19,16,1328,1655,650]]
};

function swim(c,x,y,scale,side,tilt,beat,variant,opacity) {
  c.save();
  c.translate(x,y);
  c.scale(scale*side,scale);
  c.rotate(tilt);
  c.globalAlpha=opacity;
  koi(c,beat,variant);
  c.restore();
}

function below(c,reach,time) {
  for (const [start,duration,x1,x2,y] of shallows[reach]) {
    for (let i=0; i<2; i++) {
      const u=((time-start-i*1.24+45)%45)/duration;
      if (u<=0 || u>=1) continue;
      const a=u*TAU+i*.48;
      const beat=TAU*(u*duration*(1.04+.11*i)+.12*Math.sin(3*a));
      const x=x1+(x2-x1)*u;
      const depth=Math.min(1,5*u,5*(1-u));
      swim(c,x,y+i*12+8*Math.sin(a)+.65*Math.sin(beat),i?.57:.79,
        Math.sign(x2-x1),.15*Math.cos(a)+.048*Math.sin(beat),beat,i?2:1,
        depth*(.49+.13*Math.sin(2*a)));
    }
  }
}

// Speed up below the surface, then follow a ballistic arc with the head
// tangent to the trajectory. Time zero is the nose touching down.
function rise(c,reach,time) {
  const [dx,dy]=drift[reach];
  for (const [x,y,cue,side,size,variant] of routes[reach]) {
    const age=time-landings[cue];
    if (age < -4 || age > 3) continue;
    const flight=.68*Math.sqrt(size);
    const travel=76*size;
    const height=31*size;
    const u=(age-.065)/flight+1;
    const air=u>=0 && u<=1;
    // Match launch speed on each side of the parabola, easing out underwater.
    const t=Math.max(0,Math.min(1,u));
    const d=u-t;
    const px=x+side*travel*(t-1-.032+.53*Math.asinh(d/.53));
    const py=y-(air?4*height*u*(1-u):-13*size*Math.tanh(Math.abs(d)*7));
    const tilt=Math.atan2(4*height*(2*t-1),travel)*Math.exp(-Math.abs(d)*5);
    const beat=TAU*(age*1.35+.19*Math.tanh(6*age));
    const opacity=Math.max(0,1-Math.abs(d)*.27);
    c.save();
    c.fillStyle='#00384c';
    c.globalAlpha=.38*opacity;
    c.beginPath();
    c.ellipse(px,y+3,17*size,3.6*size,0,0,TAU);
    c.fill();
    c.restore();
    splash(c,x-side*travel*1.032,y,age+flight-.065,.45*size,dx,dy);
    // The waterline passes along the body from snout to tail on entry.
    // Keep the submerged portion dim and the fins above the water in full sun.
    const angle=tilt+.045*Math.sin(beat);
    swim(c,px,py,size,side,angle,beat,variant,.47*opacity**2);
    if (Math.abs(d)<.35) {
      c.save();
      c.beginPath();
      c.rect(px-35,y-70,70,70);
      c.clip();
      swim(c,px,py,size,side,angle,beat,variant,1);
      c.restore();
    }
    splash(c,x,y,age,size,dx,dy);
  }
}
module.exports = { below, rise };
