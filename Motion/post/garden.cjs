'use strict';
const {base,grasp,ease,beat,sin}=require('./pose.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');
const {shape,oval,line,pen,rod,flower,wash,rivet,local,lit}=require('../neighbours/paint.cjs');

// Keep the reed tips on the paving. The lower grip drives the lateral
// sweep and the upper wrist steers round a fixed shaft length.
function sweep(r,t) {
  const stroke=beat(t,0,.18,.82,1);
  const p=base(r,t,6,.31);
  const reach=ease(t,.17,.83);
  const bottom=40-34*reach,top=10+9*reach;
  p.lean+=stroke*(2-5*reach);
  p.yaw-=15*reach*stroke;
  p.sway+=.55*stroke;
  const angle=Math.asin((bottom-top)/147);
  const x=d=>bottom-d*sin(angle),y=d=>-d*Math.cos(angle);
  const far=grasp(p,-1,x(113),y(113),-.72,stroke);
  const near=grasp(p,1,x(91),y(91),-.65,stroke);
  const tool=c=>local(c,bottom,-p.hip,-angle,()=>fade(c,stroke,()=>{
    rod(c,0,-25,0,-147,3.6,'#aa4a29');
    pen(c,'M-1 -142V-38','#ffbc63',1.1);
    shape(c,'M-4 -34L-12 -2Q2 2 11 -3L4 -34Z',wash(c,'gold',14,-32));
    for(let j=-2;j<=2;j++) line(c,1.1*j,-31,4*j,-2,1.2,j===-1?lit:'#a34f31');
    for(const y of [-24,-30]) rod(c,-5,y,5,y,2.7,'#b33130');
    rivet(c,0,-121,2.56);
  }));
  return {p,near,far,tool};
}

function can(c) {
  pen(c,'M-11 0Q-12 -11 -3 -12Q8 -15 10 -1','#392837',4.8);
  pen(c,'M-11 0Q-12 -11 -3 -12Q8 -15 10 -1','#d2ab59',2.25);
  shape(c,'M8 10L25 -4L28 -3L11 18Z',wash(c,'jade',24));
  shape(c,'M22 -4L27 -8L32 -2L26 2Z',wash(c,'gold',16,-4));
  shape(c,'M-12 -1H12L14 17Q0 21 -14 17Z',wash(c,'jade',14));
  for(const y of [0,15]) rod(c,-12,y,12,y,1.58,'#f4ca68');
  flower(c,-3,7,4.4,'#ffdc8e');
}

function garden(r,t) {
  const p=base(r,t,5,.31);
  const weight=beat(t,0,.19,.82,1),tilt=beat(t,.14,.42,.68,.9);
  const x=20-tilt*2,y=-90-11*tilt;
  p.pitch+=.08*tilt;
  const near=grasp(p,1,x+11*tilt-4,y-11+6*tilt,-1.17,weight);
  const far=grasp(p,-1,x+4-12*tilt,y+6-1.5*tilt,-1.65,weight);
  const tool=c=>local(c,x,y-p.hip,0,()=>fade(c,weight,()=>{
    local(c,0,0,tilt*.99,()=>can(c));
    if(tilt>.79) for(let j=0;j<8;j++) {
      const phase=(t*7+j*.125)%1;
      const length=beat(t,.33,.43,.62,.77);
      if(phase>length) continue;
      const px=19+12*phase,py=24+40*phase*phase;
      oval(c,px,py,.95,2.3,j%2?'#1b8ca8':'#c0fff4',-1.1+phase);
    }
  }));
  return {p,near,far,tool};
}
module.exports={garden,sweep};
