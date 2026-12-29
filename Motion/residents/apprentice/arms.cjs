'use strict';
const { shape, line, disk, bone, gradient, rod, ink, cream, sun } = require('./paint.cjs');
const basket = require('./basket.cjs');

function arm(c,shoulder,elbow,hand,near) {
  bone(c,elbow,hand,h=>{
    rod(c,0,0,0,h,7.9,near?'#ffce92':'#ce7455');
    line(c,2,2,2,h-1,1.5,near?'#ffefbc':'#ffaa72');
  });
  bone(c,shoulder,elbow,h=>{
    c.scale(1,h/23);
    const blue = gradient(c,-9,0,8,6,near ? ['#1b315f','#3560a1','#3b69a3','#182e54'] :
      ['#12234b','#253f79','#203054']);
    shape(c,'M-7 -3 Q-2 -10 5 -4 Q10 0 8 12 L10 24 L-9 25 Q-8 20 -12 15Z',blue);
    line(c,-8,9,-4,14,.86,'#86accc');
    line(c,-6,0,-4,-2,1.3,'#91c6d5');
    line(c,-10,16,-2,19,1.2,'#10234e');
    shape(c,'M-10 19 Q1 21 9 18 L9 24 Q0 27 -10 25Z',near?cream:'#c78d77');
    line(c,-9,22,8,21,1.45,'#c37935');
    // Gold stitching on the rolled cuff.
    for (const x of [-6,-1,4]) disk(c,x,22,1.2,sun,'#945123',.5);
  });
  disk(c,hand.x,hand.y,4.55,near?'#ffd398':'#db8658',ink,1.06);
}

function freeArm(c,swing) {
  const a=.42*swing;
  const elbow={x:11+24*Math.sin(a),y:-33+24*Math.cos(a)};
  const hand={x:elbow.x+21*Math.sin(a+.27),y:elbow.y+21*Math.cos(a+.27)};
  arm(c,{x:10,y:-34},elbow,hand,false);
}

function deliveryArm(c,{full,reach},swing,back) {
  const x=back?4:-8;
  const elbow={x:x+7-3*swing,y:-12-5*reach};
  const hand={x:x+26-3*swing+6*reach,y:-6-17*reach-1.5*swing};
  arm(c,{x,y:-33},elbow,hand,true);
  c.save(); c.translate(hand.x,hand.y);
  c.rotate(-.083*swing+.035*reach);
  basket(c,full);
  shape(c,'M-5 -3 Q-4 -6 -1 -5 L4 -3 Q6 -2 4 2 L2 4 L-4 2Z','#ffcb86',ink,1);
  for(let i=-2;i<=2;i+=2) line(c,i,2,i+.42,.52,.72,'#b25b35');
  c.restore();
}
module.exports={ freeArm,deliveryArm };
