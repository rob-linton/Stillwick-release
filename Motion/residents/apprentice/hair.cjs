'use strict';
const { Path2D } = require('@napi-rs/canvas');

const ink='#291b25', shade='#37212a', auburn='#713934', shine='#b76540', edge='#ffca79';
const paths=new Map();
function paint(c,d,fill,stroke=ink,width=.9) {
  if (!paths.has(d)) paths.set(d,new Path2D(d));
  const path=paths.get(d);
  if (fill) { c.fillStyle=fill; c.fill(path); }
  if (stroke) { c.lineWidth=width; c.strokeStyle=stroke; c.stroke(path); }
}
function dot(c,x,y,w,h,colour) {
  c.fillStyle=colour;
  c.beginPath();
  c.ellipse(x,y,w,h,0,0,2*Math.PI);
  c.fill();
}

// The silhouette stays broad at the crown, tapering at the nape.
function crown(c,sway) {
  paint(c,'M-5 -2 Q-12 -4 -15 -13 C-19 -23 -15 -35 -5 -36 Q-1 -39 4 -36 C14 -36 19 -25 15 -15 Q16 -7 8 -4 L6 -6 Q6 -2 2 -1 L3 -4 Q0 -1 -3 -2 L-6 0 Z',shade,ink,1.2);
  paint(c,'M-15 -15 C-19 -30 -7 -39 4 -35 Q14 -34 15 -24 L12 -25 Q13 -16 5 -11 L7 -16 Q1 -10 -5 -10 L-1 -14 Q-8 -10 -13 -14 L-11 -11Z','#512b2c',null);
  paint(c,'M-16 -19 C-16 -33 -6 -38 4 -35 Q-5 -33 -9 -25 L-8 -29 Q-13 -25 -16 -19Z',auburn,null);
  paint(c,'M-15 -23 Q-13 -32 -4 -35 Q-11 -31 -12 -26 L-12 -28Z',shine,null);
  paint(c,'M-15 -24 Q-14 -31 -8 -33.7 M-6 -35 L-5 -35.4',null,edge,.7);
  c.save();
  c.translate(-12,-15);
  c.rotate(.11*sway);
  paint(c,'M-3 -1 Q-2 6 -6 7 Q-3 7 -2 5 Q-2 11 3 12 Q0 8 2 4 L4 1',shade,ink,.74);
  paint(c,'M-2 0 Q-2 4 -4 5 M-1 6 Q-1 9 1 10',null,shine,.48);
  c.restore();
}

function bun(c,x,y,sway) {
  c.save();
  c.translate(x,y+.4*sway);
  paint(c,'M-7 3 Q-10 1 -8 -3 Q-8 -7 -4 -8 Q-1 -11 4 -8 C10 -8 11 1 7 4 Q6 9 -1 8 Q-6 9 -7 3Z',shade,ink,1.2);
  paint(c,'M-8 -1 Q-7 -10 3 -8 Q-4 -7 -3 -1 Q-1 -5 6 -5 Q1 -2 -1 2 Q-5 3 -7 1Z',auburn,null);
  paint(c,'M-7 3 Q-8 -5 -2 -7 M-5 1 Q-3 -5 6 -5 M-1 5 Q8 3 8 -3 M4 -8 Q9 -9 10 -4',null,ink,.7);
  paint(c,'M-7 -4 Q-4 -9 1 -8 Q-3 -7 -4 -4 L-4 -5Z M-2 -3 Q1 -5 4 -4 L-1 -2Z',shine,null);
  paint(c,'M-8 -2 Q-7 -6 -4 -7 M-2 -8.2 Q0 -9 2 -8',null,edge,.82);
  paint(c,'M-8 1 Q-11 -8 -4 -10 M-1 -8 Q2 -12 6 -9',null,ink,.48);
  c.restore();
}

// Two loose ends, a folded silk bow and a little chased brass ear of wheat.
function ribbon(c,x,y,sway) {
  c.save();
  c.translate(x,y);
  c.rotate(.07*sway);
  paint(c,'M-1 1 Q-1 8 -6 11 L-4 10 L-3 12 Q2 8 1 1Z','#c5262d',ink,.72);
  paint(c,'M1 0 Q-3 4 -7 2 Q-6 7 -9 8 Q-5 9 -3 6 Q0 7 1 0Z','#e53c23',ink,.7);
  paint(c,'M-1 0 C-3 -5 -7 -5 -6 -2 Q-7 3 -5 3 Q-3 4 0 1 Q5 5 6 3 Q7 -2 5 -3 Q2 -3 -1 0Z','#e3332a',ink,.87);
  paint(c,'M-5 1 Q-3 -1 -1 1 L-5 2Z M1 1 Q5 0 5 2Z','#8f2030',null);
  paint(c,'M-5 -2 Q-5 -4 -2 -2 M2 -.4 L4 -1 M-6 4 L-5 4.5 M-2 8 L-3 9',null,'#ff993b',.76);
  dot(c,0,0,2.35,2.4,ink);
  dot(c,0,0,1.84,1.85,'#d9972c');
  dot(c,-.4,-.55,.92,.88,'#fffbd2');
  c.rotate(-.59);
  paint(c,'M0 -1 L0 -10',null,'#4e231e',1.65);
  paint(c,'M0 -1 L0 -10',null,'#ffcb4a',.8);
  for (let j=0; j<5; j++) {
    c.save();
    c.translate(0,-3.6-1.4*j);
    c.rotate(j===4?0:j%2?.7:-.7);
    paint(c,'M0 .3 Q-2 -1 -.1 -3.9 Q1.8 -1 0 .3Z','#f9b735','#62291b',.45);
    dot(c,-.21,-2,.36,.82,'#fffbba');
    c.restore();
  }
  c.restore();
}

function nape(c,away) {
  paint(c,'M-10 -27 Q-3 -40 9 -33 Q13 -31 14 -26 Q9 -32 3 -30 L4 -27 Q-2 -30 -10 -27Z',auburn,null);
  paint(c,'M-11 -26 C-5 -35 6 -38 14 -27 M3 -29 Q10 -31 14 -21',null,ink,.65);
  paint(c,'M4 -3 Q3 -12 12 -19 Q8 -17 8 -21 Q8 -15 2 -10 L-1 -6 Q3 -13 5 -20 L1 -16 L5 -25 C6 -28 12 -21 11 -18 Q16 -26 13 -28 Q18 -19 8 -13Z','#45242a',null);
  paint(c,'M4 -29 Q11 -27 12 -23 L9 -25 L9 -23 L6 -25 L7 -25Z M-12 -18 L-9 -14 L-8 -15 L-7 -12Z',auburn,null);
  paint(c,'M2 -35 Q7 -34 9 -32 M-13 -22 L-12 -20 M3 -32 L7 -31',null,shine,.86);
  c.save();
  if (!away) c.translate(-4,0);
  paint(c,'M-12 -24 Q-14 -13 -6 -8 C-3 -6 -4 -3 -3 -2 M-6 -25 Q-8 -13 -2 -9 M5 -26 Q10 -18 5 -10 Q2 -7 3 -4 M9 -23 Q13 -12 7 -8',null,ink,.82);
  paint(c,'M-12 -23 Q-11 -17 -8 -15 M-10 -23 Q-8 -17 -6 -16 M3 -19 Q4 -14 2 -12 M7 -22 Q9 -18 7 -16',null,shine,.75);
  c.restore();
}

module.exports={paint,dot,ink,shade,auburn,shine,edge,crown,bun,ribbon,nape};
