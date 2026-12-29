'use strict';
const {paint,stroke,fill,within,fur,ink,gradient}=require('./paint.cjs');
const {mix}=require('./motion.cjs');

function paw(c,pos,side,near,angle) {
  c.save();
  c.translate(pos.x,pos.y); c.scale(side,1); c.rotate(angle);
  paint(c,'M-4.9 -6.5 Q-6.3 -.1 -3 -.4 L4 -.24 C11 -.2 7.3 -9 1.6 -8.48 L-2 -9.15',
        near?fur(c,-9,9):'#c4acb5',ink,1.32);
  stroke(c,'M1.9 -.5 Q.9 -1.39 1.68 -3.4 M5.3 -1.1 Q5.2 -3 4.3 -3.5','#97707a',.92);
  if(near) stroke(c,'M-1 -7 Q2.37 -8 4 -5.76','#fffef4',.91);
  c.restore();
}

function fore(c,p,chest,target,near) {
  const side=p.side<0?-1:1;
  const {travel:w,side:s}=p;
  const x=chest.x+(near?-4:10)*s;
  const y=chest.y;
  const tx=target.x-side*1.2,ty=target.y-5;
  const elbowX=mix(x,tx,.49)-side*(3+target.lift*6+4*p.curl);
  const elbowY=mix(y,ty,.51)+4*p.curl;
  const nearColour=fur(c,y,Math.max(6,ty-y+8));
  const limb=`M${x-7} ${y+3} Q${x-8} ${y+7} ${elbowX-5} ${elbowY}
    Q${elbowX-5} ${elbowY+2} ${elbowX-3} ${elbowY+3}
    L${tx-4} ${ty} Q${tx} ${ty+2} ${tx+5} ${ty-1} L${elbowX+5} ${elbowY}
    Q${x+8} ${y+5} ${x+7} ${y+2}`;
  paint(c,limb,near?nearColour:gradient(c,0,y,0,ty,['#886878','#94879e','#c4acb5']));
  if(near) within(c,limb,()=>{
    fill(c,`M${x-13} ${y-9} h22 v14 l-7 4 l1.1 -2.9 l-13 5.28Z`,fur(c,y,12,'apricot'));
    stroke(c,`M${tx-3} ${ty-5} l-2 -5`,'#fffdfa',1.13);
  });
  paw(c,target,side,near,.18*w*target.lift);
}

// When grooming, the wrist comes in front of the bib but the shoulder
// stays behind it. Overlap the two rounded strokes at the flexing elbow.
function washing(c,p,chest,target,lower) {
  const r=p.reach;
  const x=mix(3,-7,r),y=mix(-24,-26,r);
  const angle=-1.08*r;
  const wristX=target.x+4*Math.sin(angle);
  const wristY=target.y-4*Math.cos(angle);
  const d=lower?`M${x} ${y} L${wristX} ${wristY}`:
    `M${chest.x-4} ${chest.y+2} L${x} ${y}`;
  stroke(c,d,ink,13);
  stroke(c,d,lower?fur(c,-38,27):fur(c,-39,20,'apricot'),10);
  if(lower) {
    stroke(c,`M${x-1} ${y+2} l2 0`,'#ffefcf',1.4);
    paw(c,target,1,true,angle);
  }
}

function hind(c,p,hip,target,near) {
  const {travel:w,side:s}=p;
  const side=s<0?-1:1;
  c.save();
  c.translate(hip.x,hip.y); c.scale(side,1);
  const x=(target.x-hip.x)*side,y=target.y-hip.y;
  const knee=mix(11,11+.28*x,w);
  const hock=mix(-5,x-7,w);
  const h=y-8-w*(5+target.lift*2);
  const d=`M-16 -4 C-16 8 -9 10 ${knee-14} 12
    L${hock-5} ${h-1} Q${hock-7} ${h+4} ${x-2} ${y-3}
    L${x+4} ${y-6} L${hock+6} ${h+1}
    Q${knee+7} 14 ${knee+5} 8 Q${knee+3} -7 1 -10`;
  paint(c,d,near?fur(c,8,y-9):gradient(c,0,0,0,y,['#795876','#7e7089','#c4acb5']));
  if(near) within(c,d,()=>{
    fill(c,`M-24 -15 H36 V11 Q8 7 2 15 L0 13 L-18 18Z`,fur(c,-10,27,'apricot'));
    stroke(c,`M${hock-4} ${h+3} l4 3`,'#fffbed',1.09);
  });
  c.restore();
  paw(c,target,side,near,.18*w*target.lift);
}
module.exports={fore,hind,washing};
