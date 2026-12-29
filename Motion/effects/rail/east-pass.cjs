'use strict';
const { createCanvas } = require('@napi-rs/canvas');
const { gradient } = require('../brass.cjs');

// Paint the missing sliver of mountainside behind the parked car. Build it
// once, with a soft boundary to catch the atmospheric haze of the distant peaks.
function mountains() {
  const canvas=createCanvas(320,148), c=canvas.getContext('2d');
  c.scale(2,2); c.translate(-720,-250);
  c.fillStyle=gradient(c,775,255,790,311,['#249edd','#61c9f4','#adf2ff']);
  c.fillRect(720,250,160,74);
  let seed=67;
  const random=()=> (seed=seed*16807%2147483647)/2147483647;
  function ridge(x,y,w,rise,light,shade) {
    c.fillStyle=gradient(c,x,y,x+6,y+20,[shade,light]);
    c.beginPath(); c.moveTo(x-w,y+rise);
    for (let i=-w; i<=w; i+=1.2) {
      const h=Math.abs(i/w)*rise + 1.3*Math.sin(.3*i) + random()*1.4;
      c.lineTo(x+i,y+h);
    }
    c.lineTo(x+w,330); c.lineTo(x-w,330); c.fill();
    for(let i=0;i<32;i++) {
      const d=(random()-.5)*w, t=Math.sign(d);
      const u=y+Math.abs(d/w)*rise+2+random()*9;
      c.fillStyle=i%3?light:shade;
      c.beginPath(); c.moveTo(x+d,u);
      c.lineTo(x+d+t*(2+random()*5),u+1+random()*4);
      c.lineTo(x+d+t*(9+random()*6),u+7+random()*4); c.fill();
    }
  }
  ridge(846,262,75,26,'#4dc2ea','#0b9dda');
  ridge(812,279,62,18,'#7bd9fa','#3fb8e5');
  ridge(734,291,47,16,'#57d0e5','#069dbd');
  ridge(759,302,34,13,'#60d6e9','#22bfd7');
  // Feather only the outer edge. The original silhouette is fully covered.
  const mask=createCanvas(320,148), g=mask.getContext('2d');
  g.scale(2,2); g.translate(-720,-250);
  g.filter='blur(3px)'; g.beginPath();
  for (const [x,y] of [[739,317],[743,280],[767,273],[823,263],[852,266],[862,284],[855,294]])
    g.lineTo(x,y);
  g.closePath(); g.fill();
  c.resetTransform();
  c.globalCompositeOperation='destination-in';
  c.drawImage(mask,0,0);
  return canvas;
}

const foothills=mountains();
module.exports = function pass(c) {
  c.save();
  c.filter='blur(0.80px)';
  c.drawImage(foothills,720,250,160,74);
  c.restore();
};
