'use strict';
const { Path2D } = require('@napi-rs/canvas');

const ink='#38202a', shade='#39232b', auburn='#7d4231', shine='#b86b45', edge='#ffd585';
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

// Soft chestnut washes under two distinct bands of sun and reflected light.
function chestnut(c,x,y,r) {
  const colour=c.createRadialGradient(x,y,0,x,y,r);
  for(const [t,hex] of [[0,'#98523a'],[.42,'#68362d'],[.74,'#4a2b2c'],[1,'#34232b']])
    colour.addColorStop(t,hex);
  return colour;
}

function crown(c,sway,tendril=1) {
  paint(c,'M-6 -3 C-12 -4 -15 -9 -15 -14 C-20 -24 -14 -35 -6 -36 Q-1 -39 4 -36 C14 -36 19 -25 15 -15 C16 -9 12 -5 8 -4 L8 -6 Q5 -2 2 -2 L3 -4 Q0 -1 -4 -2 L-3 -4Z',
    chestnut(c,-12,-36,28),ink,1.05);
  paint(c,'M-15 -11 Q-19 -22 -12 -27 Q-15 -21 -11 -16 Q-12 -18 -11 -21 Q-9 -14 -5 -12 Q-9 -13 -11 -14 Q-8 -9 -5 -9 Q-11 -8 -15 -14Z','#60312f',null);
  paint(c,'M-16 -19 C-16 -33 -6 -38 4 -35 Q-5 -33 -9 -25 L-8 -29 Q-13 -25 -16 -19Z','#99533580',null);
  paint(c,'M-15 -23 Q-13 -32 -4 -35 Q-11 -31 -12 -26 L-12 -28Z',shine,null);
  paint(c,'M-15.5 -24 Q-14 -31 -8 -33.7 M-6 -35 L-5 -35.4',null,edge,.68);
  paint(c,'M-16 -20 Q-18 -33 -8 -34 M-7 -32 C-1 -41 11 -38 12 -31 M-6 -36 Q-11 -39 -13 -35',null,ink,.42);
  c.save();
  c.translate(-12,-15); c.scale(tendril,tendril);
  c.rotate(.15*sway);
  paint(c,'M-3 -1 C-2 4 -5 10 -9 8 Q-6 11 -3 7 Q-4 12 0 14 Q-1 11 2 8 L4 1',shade,ink,.59);
  paint(c,'M-3 2 Q-4 7 -7 8 M-2 7 Q-2 10 -.5 11',null,shine,.48);
  paint(c,'M-4 -2 C-2 3 -8 5 -5 11 Q-3 14 0 15',null,ink,.43);
  c.restore();
}

function bun(c,x,y,sway) {
  c.save();
  c.translate(x,y+.58*sway);
  c.rotate(-.075*sway);
  paint(c,'M-7 3 Q-10 1 -8 -3 Q-8 -7 -4 -8 Q-1 -11 4 -8 C10 -8 11 1 7 4 Q6 9 -1 8 Q-6 9 -7 3Z',chestnut(c,-6,-9,15),ink,.96);
  paint(c,'M-8 0 Q-7 -10 3 -8 Q-4 -7 -3 -1 Q-1 -5 6 -5 Q1 -3 -1 2 Q-5 4 -7 2Z',auburn,null);
  paint(c,'M-7 3 Q-8 -5 -2 -7 M-5 1 Q-3 -5 6 -5 M-1 5 Q8 3 8 -3 M4 -8 Q9 -9 10 -4',null,ink,.64);
  paint(c,'M-7 -4 Q-4 -9 1 -8 Q-3 -7 -4 -4 L-4 -5Z M-2 -3 Q1 -5 4 -4 L-1 -2Z',shine,null);
  paint(c,'M-8 -2 Q-7 -6 -4 -7 M-2 -8.2 Q0 -9 2 -8',null,edge,.76);
  paint(c,'M-8 2 C-13 -7 -5 -11 -1 -9 M-3 -8 Q1 -13 6 -9 M3 -6 C7 -9 12 -4 10 1',null,ink,.44);
  c.restore();
}

// Two loose ends, a folded silk bow and a little chased brass ear of wheat.
function ribbon(c,x,y,sway) {
  c.save();
  c.translate(x,y);
  c.rotate(.14*sway);
  paint(c,'M-1 1 Q-1 8 -6 11 L-4 10 L-3 12 Q2 8 1 1Z','#b12a38',ink,.72);
  paint(c,'M1 0 Q-3 4 -7 2 Q-6 7 -9 8 Q-5 9 -3 6 Q0 7 1 0Z','#e34432',ink,.7);
  paint(c,'M-1 0 C-3 -5 -7 -5 -6 -2 Q-7 3 -5 3 Q-3 4 0 1 Q5 5 6 3 Q7 -2 5 -3 Q2 -3 -1 0Z','#d9372d',ink,.72);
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

module.exports={paint,dot,ink,shade,auburn,shine,edge,chestnut,crown,bun,ribbon,nape};
