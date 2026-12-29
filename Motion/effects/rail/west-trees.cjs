'use strict';
const { TAU, disk, line } = require('../brass.cjs');
const { createCanvas } = require('@napi-rs/canvas');

const { seed } = require('./west-style.cjs');

// Paint overhanging clusters on the near bank to screen the two bends.
function bough(c,x,y,r,blossom) {
  const tones=blossom
    ? ['#3c344a','#975886','#d683ba','#f5add9','#ffd5ed','#fff5fe']
    : ['#073b37','#085343','#167046','#53a125','#96cb23','#e9f555'];
  disk(c,x,y,r*.89,tones[1],null);
  for (let n=0; n<34; n++) {
    const a=TAU*seed(x+n*57), d=Math.sqrt(seed(y+n*27))*r;
    const u=x+Math.sin(a)*d, v=y+Math.cos(a)*d;
    const shade=Math.floor(1+1.7*seed(n)+(y-v)/r);
    disk(c,u,v,4.3+seed(n+x)*2,tones[shade],null);
    for (let k=0; k<11; k++) {
      const dx=seed(n*21+k+x)-.45, dy=seed(n*52+k+y)-.68;
      const tone=Math.min(5,Math.max(0,Math.round(shade+seed(k+n)*1.4-2.4*dy)));
      c.fillStyle=tones[tone];
      c.beginPath();
      c.ellipse(u+dx*10,v+dy*8,1.1+seed(x+2*n+k)*2.45,.8+seed(y+n+k)*1.4,
        2.6*dx,0,TAU);
      c.fill();
    }
  }
}

function cherry(c) {
  // Leave the original lamp in front of the branches.
  c.beginPath();
  c.moveTo(830,308);
  for (const [x,y] of [[1025,308],[1025,476],[948,476],[949,462],[953,458],
    [951,429],[962,425],[961,419],[944,410],[937,400],[933,395],
    [927,401],[927,410],[903,423],[906,429],[914,429],[914,476],[830,476]]) c.lineTo(x,y);
  c.closePath();
  c.clip();
  c.lineCap='round';
  for (const [x,y,u,v,w] of [[948,470,939,409,15],[939,418,925,385,11],[939,418,961,397,10],
      [943,419,974,410,5],[961,397,998,380,4],[925,385,889,377,5],[925,385,931,354,6]]) {
    line(c,x,y,u,v,w,'#30212c');
    line(c,x-2,y-2,u-2,v-2,w*.34,'#8c5648');
    line(c,x-3,y-1,u-3,v-1,w*.1,'#c58b62');
  }
  for (const [x,y,r] of [[950,454,13],[955,437,9],[975,415,8],[954,402,15],[928,382,14],
    [914,375,13],[967,379,17],[945,357,16],[985,378,12],[922,365,18],[893,370,12],
    [873,382,7],[994,385,5],[962,367,12],[913,350,12],[936,344,8]]) {
    bough(c,x,y,r,true);
  }
}

// Foliage stays fixed. Cache only the two small clusters once per export.
let borders;
function foreground(c) {
  if (!borders) {
    borders=[[840,308,178,175],[1680,413,103,153]].map(([x,y,w,h],i)=>{
      const image=createCanvas(w,h), g=image.getContext('2d');
      g.translate(-x,-y);
      if (i===0) cherry(g);
      else for (const [u,v,r] of [[1748,512,20],[1740,493,18],[1759,470,15],[1725,507,12],
        [1751,448,12],[1722,530,18],[1740,523,12],[1710,538,8]]) bough(g,u,v,r,false);
      return {image,x,y};
    });
  }
  for (const {image,x,y} of borders) c.drawImage(image,x,y);
}

module.exports = { foreground };
