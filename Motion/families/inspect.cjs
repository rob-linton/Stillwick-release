'use strict';
const assert=require('node:assert/strict');
const {w:standard,h,density,layout}=require('../neighbours/bake.cjs');

function inspect(at,pixels,stride,left,top,fresh,w=standard) {
  const alpha=Buffer.allocUnsafe(w*h);
  let ink=0,contact=0,diff=0;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const k=4*(y*w+x),q=4*((top+y)*stride+left+x);
    for(let ch=0;ch<4;ch++) diff=Math.max(diff,Math.abs(pixels[q+ch]-fresh[k+ch]));
    const a=alpha[y*w+x]=fresh[k+3];
    if(!a) continue;
    if(x<4||y<4||x>=w-4||y>=h-4) assert.fail(at+' ink at edge '+x+','+y);
    ink+=a;
    if(y===layout.foot*density-1&&a>127) contact++;
  }
  assert(contact>0,at+' lifted off the street');
  assert(diff<=2,at+' pixels differ from source by '+diff);
  return {ink,alpha};
}

module.exports={inspect};
