'use strict';
const { TAU, disk } = require('../brass.cjs');
const { seed } = require('../rail/west-style.cjs');

// Give the hill streets and the station the same sunlit leaves and cherry blossom.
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

module.exports = { bough };
