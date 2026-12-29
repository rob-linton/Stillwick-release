'use strict';
const { paint,dot,ink,shade,auburn,shine,edge,crown,bun,ribbon,nape } = require('./hair.cjs');
const skin='#ffd598', shadow='#cf7651';

function ear(c,x,y,scale=1) {
  c.save();
  c.translate(x,y);
  c.scale(scale,1);
  paint(c,'M1 -2 C-2 -6 -5 -3 -3 .2 Q-2 4 .6 3 L2 2',skin,ink,.85);
  paint(c,'M.5 0 Q-2 -4 -2.5 -1 Q-1.6 -1.5 -.8 .1 Q-.9 2 .4 1Z',shadow,null);
  dot(c,-.15,2.8,1.06,1.06,ink);
  dot(c,-.3,2.6,.75,.77,'#ffdf79');
  c.restore();
}

// Slide the lid over the iris, keeping the highlights fixed during a blink.
function eye(c,x,y,width,blink,look) {
  c.save();
  c.translate(x,y);
  c.scale(width,1);
  const top=1.8-5.86*(1-blink), corner=blink*1.1;
  function eyelid() {
    c.beginPath();
    c.moveTo(-3.36,corner-.5);
    c.bezierCurveTo(-2.23,top,2.45,top,3.19,corner+.1);
  }
  if (blink<1) {
    c.save();
    eyelid();
    c.quadraticCurveTo(.4,4.2-2*blink,-3.36,corner-.5);
    c.fillStyle='#fff8d9';
    c.fill();
    c.clip();
    dot(c,look,0,2.3,2.94,'#321e24');
    dot(c,look,.6,1.81,1.9,'#975026');
    dot(c,look+.04,-.71,1.55,2.09,'#241921');
    dot(c,look+.4,1.4,.8,.45,'#ffbf45');
    dot(c,look-.88,-1.45,.86,.86,'#fffef3');
    dot(c,look+.86,-.64,.38,.38,'#fff6b7');
    c.restore();
  }
  eyelid();
  c.lineWidth=1.05;
  c.strokeStyle=ink;
  c.stroke();
  c.translate(0,corner);
  paint(c,'M-2.5 -.7 Q-3.6 -.6 -4.4 -1.8 Q-4.3 -.3 -3.2 .1Z',ink,ink,.46);
  c.restore();
}

function cheek(c,x,y) {
  dot(c,x,y,3.66,1.84,'#f8755464');
  dot(c,x+.4,y-.6,.34,.3,'#b85138');
  dot(c,x-1,y,.3,.31,'#b85138');
  dot(c,x-1.5,y-.6,.79,.38,'#ffedaf');
}

function portrait(c,blink,front) {
  const face=front
    ? 'M-11 -23 Q-4 -34 12 -27 Q18 -21 14 -11 Q14.3 -7 11 -4 Q6.1 -.1 3.9 0 Q1.5 .4 -7 -5 Q-12 -9 -11 -23Z'
    : 'M-6 -12 Q-9 -30 7 -30 Q16 -27 14 -16 Q13.5 -13.5 17 -11.5 Q18 -10.5 15 -9.6 L14.6 -7.6 Q15.3 -6.9 14.3 -6 Q13.6 -5.3 14.2 -4.5 Q13.5 .2 10 .1 Q6 .1 -2 -4Z';
  paint(c,face,skin,ink,1.05);
  if (front) {
    paint(c,'M-10 -20 Q-12 -8 -5 -5 L-.6 -2 Q-7 -7 -6 -15 Q-5 -19 -2 -21 L-1 -18 L3 -23 Q8 -18 15 -17 L13 -26 L-9 -27Z','#e79465',null);
    cheek(c,-6.4,-9.6);
    cheek(c,10,-9.7);
    eye(c,-3.25,-14.3,1,blink,.63);
    eye(c,9.72,-14.5,-.82,blink,-.64);
    paint(c,'M-7 -19 Q-5 -21 -.2 -19.8 M7 -19.6 Q10 -21 12 -20',null,'#652d25',.98);
    paint(c,'M4 -12 Q4.2 -10 5.4 -9.8 L4.3 -9.1',shadow,'#a24b38',.56);
    paint(c,'M1 -6.3 Q3.7 -4 7.1 -6.4',null,'#6d342c',.91);
    dot(c,4,-4.25,1.2,.41,'#ffefbd');
    ear(c,-10,-12.5);
  } else {
    paint(c,'M-5 -8 L-4 -22 L12 -25 L14 -19 L10 -21 L10 -19 L6 -21 Q6 -16 2 -15 L1 -10 L-1 -11 L0 -5Z','#eb9e6c',null);
    paint(c,'M16 -11 L14.5 -9 L13 -10Z',shadow,null);
    cheek(c,4.4,-9.6);
    eye(c,8.36,-14.3,.99,blink,1.06);
    paint(c,'M4 -19 Q7 -21.1 11 -19.8',null,'#652d25',1.08);
    paint(c,'M10 -6.8 Q11.4 -5.6 14.4 -6.9',null,'#6d342c',.94);
    dot(c,12.35,-4.8,.96,.39,'#ffedb4');
    ear(c,-3.65,-12);
  }
}

function fringe(c,front,sway) {
  const d=front
    ? 'M-13 -19 C-12 -29 -5 -35 3 -34 Q16 -34 16 -18 Q9 -19 5 -25 Q5 -21 8 -19 Q2 -21 1 -26 Q0 -21 -6 -18 L-5 -23 Q-9 -21 -9 -15 Q-12 -16 -13 -19Z'
    : 'M-11 -23 Q-8 -33 4 -34 Q16 -34 17 -22 L18 -17 Q12 -18 10 -24 Q10 -21 12 -19 Q7 -20 5 -25 Q6 -21 .1 -16 L-2 -14 Q-9 -14 -11 -23Z';
  paint(c,d,'#542b2c',ink,.91);
  paint(c,'M-12 -23 Q-7 -35 4 -33 Q-5 -31 -7 -24 L-7 -27 Q-10 -23 -10 -21Z M1 -33 Q10 -34 14 -27 Q8 -30 6 -28 L7 -30 L5 -29Z',auburn,null);
  paint(c,'M-10 -25 L-8 -29 L-7 -28 L-3 -31 L-5 -28 L-3 -28 L-7 -25 L-7 -26Z M3 -31 L8 -31 L11 -28 L8 -29 L8 -28 L6 -30 L4 -29Z',shine,null);
  paint(c,'M-9 -27 L-7.5 -28.3 M-5.2 -29 L-4.6 -29.4 M4 -30 L5.8 -30.4',null,edge,.78);
  paint(c,'M-1 -33 Q0 -37 5 -38 M5 -34 Q7 -38 12 -36 M13 -31 Q18 -29 18 -24',null,ink,.6);
  c.save();
  c.translate(front?-10:-2,-20);
  c.rotate(.066*sway);
  paint(c,'M-1 2 Q3 5 1 12 Q6 8 3 2 L3 -1',shade,ink,.75);
  paint(c,'M2 2 Q3 4 2 7',null,shine,.57);
  c.restore();
}

module.exports=function head(c,{view='profile',blink=0,phase=0}={}) {
  const front=view==='front', away=view==='away', back=view==='back';
  const sway=Math.sin(2*Math.PI*(phase%1));
  c.save();
  c.lineCap=c.lineJoin='round';
  if (front || (!back && !away)) bun(c,front?-9:-15,front?-33:-30,sway);
  crown(c,sway);
  if (back || away) {
    if (back) paint(c,'M8 -5 Q15 -8 16 -13 L15 -20 Q9 -17 10 -10Z',skin);
    ear(c,back?10:14,-12,-.88);
    if (away) ear(c,-14,-12,.8);
    nape(c,away);
    bun(c,away?0:-9,-30,sway);
    ribbon(c,away?-1:-10,-23,sway);
  } else {
    portrait(c,Math.max(0,Math.min(1,blink)),front);
    fringe(c,front,sway);
    ribbon(c,front?-13:-14,front?-26:-23,sway);
  }
  c.restore();
};
