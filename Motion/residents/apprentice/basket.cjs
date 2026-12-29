'use strict';
const { Path2D } = require('@napi-rs/canvas');
const { gradient, finish, line } = require('../../effects/brass.cjs');

const ink = '#492631';
const cane = ['#b75826','#ffe391','#e69b40','#974324','#65332b'];
const handle = new Path2D('M-18 16 C-17 5 -10 0 0 0 S17 5 18 16');
const bowl = new Path2D('M-20 16 L-16 30 Q-15.5 33 0 33 T16 30 L20 16 Z');
const cloth = new Path2D('M4 17 Q5 14 9 15 Q14 13 18 15 L21 23 Q21 25 22 26 L16 27 L14 25 L13 29 L6 30 Q7 21 4 17 Z');

function stroke(c, path, colour, width) {
  c.strokeStyle = colour;
  c.lineWidth = width;
  c.stroke(path);
}

function wicker(c) {
  c.fillStyle = gradient(c,-20,0,20,0,cane);
  c.fill(bowl);
  c.save();
  c.clip(bowl);
  // Curved rows of split cane alternately cross over the upright ribs.
  for (let row = 0; row < 6; row++) {
    const y = 16.5+2.6*row;
    const spacing = 4-.12*row;
    const arch = x => y + 2.3 - .007*x*x;
    for (let i = -5; i <= 5; i++) {
      const x = i*spacing, top = arch(x);
      const over = (row+i)%2 === 0;
      line(c,x,top,x-i*.12,top+2.5,1.7,'#864125');
      line(c,x-.3,top,x-i*.12-.3,top+2.3,.8,'#ffcf71');
      const width = (over ? .64 : .35)*spacing;
      line(c,x-width,arch(x-width),x+width,arch(x+width),.8,'#884224');
      line(c,x-width,arch(x-width)+.8,x+width,arch(x+width)+.8,.78,
        x<2 ? '#fff1ae' : '#eb9c43');
    }
  }
  c.fillStyle = gradient(c,-10,21,13,28,['#ffe99d10','#87251616','#4713317a']);
  c.fill(bowl);
  c.restore();
  stroke(c,bowl,ink,1.14);
  const foot = new Path2D('M-15.5 31 Q0 35.5 15.5 31');
  stroke(c,foot,ink,2.7);
  stroke(c,foot,'#c47831',1.15);
}

function roll(c, x, y, angle) {
  c.save();
  c.translate(x,y);
  c.rotate(angle);
  c.beginPath();
  c.ellipse(0,0,6.4,4.9,0,0,Math.PI*2);
  finish(c,gradient(c,-1,-4,1,4,['#fff599','#f9b736','#cf601d','#8d3820']),ink,.95);
  // Flour-dusted cuts open to the pale crumb at the crown.
  for (const u of [-3,0,3]) {
    const v = -4.15 + .067*u*u;
    c.beginPath();
    c.moveTo(u-.8,v);
    c.quadraticCurveTo(u+1,v+.6,u+.8,v+3.6);
    c.quadraticCurveTo(u,v+1.5,u-1,v+.6);
    finish(c,'#fff4c5','#bb521c',.36);
  }
  line(c,-5,-1,-4.5,-1.8,.76,'#fffdea');
  c.restore();
}

function gingham(c) {
  c.save();
  c.translate(0,1);
  c.fillStyle = '#47172888';
  c.fill(cloth);
  c.restore();
  c.save();
  c.clip(cloth);
  c.fillStyle = '#fff0d1';
  c.fill(cloth);
  for (let x = 3; x < 22; x+=5.8)
    line(c,x,14,x+2.1,31,2.9,'#ea4439c0');
  for (let y = 16.2; y < 32; y+=5.4)
    line(c,3,y,23,y-3,2.7,'#d31829b8');
  c.fillStyle = gradient(c,10,18,17,17,['#56082a00','#640b3185','#ffce6b28']);
  c.fill(cloth);
  line(c,7,16,11,15.4,.75,'#fffad3');
  c.restore();
  stroke(c,cloth,'#642131',.97);
}

// Hand grip at the origin. The folded liner stays behind after delivery.
module.exports = function basket(c, full) {
  c.save();
  c.lineCap = c.lineJoin = 'round';
  const willow = gradient(c,-20,0,20,0,cane);
  stroke(c,handle,ink,3.7);
  stroke(c,handle,willow,1.86);
  stroke(c,new Path2D('M-17 10 Q-14 1 -4 -.4'),'#fff0a4',.63);
  wicker(c);
  c.beginPath();
  c.ellipse(0,16,20.5,2.6,0,0,Math.PI*2);
  finish(c,'#6a3227','#e69a47',1.2);
  if (full) {
    c.save();
    c.clip(new Path2D('M-20 16 Q0 20.5 20 16 V3 H-20 Z'));
    roll(c,-.4,10.4,.12);
    roll(c,9.5,13.2,.3);
    roll(c,-10.5,13.3,-.32);
    roll(c,.2,15.5,.05);
    c.restore();
  }
  const lip = new Path2D('M-20 16 Q0 20.5 20 16');
  stroke(c,lip,ink,3.85);
  stroke(c,lip,willow,2.04);
  for (const x of [-17,-8,1,17]) {
    const y = 18.25-.0056*x*x;
    line(c,x-.68,y-1.12,x+.4,y+1.12,1.6,'#8f4326');
    line(c,x-.28,y-1.14,x+.8,y+.95,.72,'#ffe69a');
  }
  gingham(c);
  c.restore();
};

module.exports.roll = roll;
