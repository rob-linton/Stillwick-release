'use strict';
const {blur} = require('./pixels.cjs');

// Find a continuous low-contrast path through the overlap. Avoid doubling
// high-frequency features such as single roof tiles and tree branches.
function path(cost,w,h) {
  const distance = blur(cost,w,h,2);
  const parent = new Int8Array(w*h);
  const margin = 16;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const p = y*w+x;
    if(x < margin || x >= w-margin) {
      distance[p] = Infinity;
      continue;
    }
    distance[p] += 4*(2*x/w-1)**2;
    if(y===0) continue;
    let best = distance[p-w];
    for(let d=-2;d<=2;d++) {
      const price = distance[p-w+d]+2*Math.abs(d);
      if(price<best) { parent[p] = d; best = price; }
    }
    distance[p] += best;
  }
  const line = new Int32Array(h);
  const last = distance.subarray((h-1)*w);
  line[h-1] = last.indexOf(Math.min(...last));
  for(let y=h-1;y>0;y--) line[y-1] = line[y]+parent[y*w+line[y]];
  return line;
}

module.exports = function join(base,next,start,overlap,vertical=false) {
  const width = vertical ? next.height : next.width;
  const height = vertical ? next.width : next.height;
  const across = vertical ? base.width : 1;
  const down = vertical ? 1 : base.width;
  const src = next.data, dst = base.data;
  const cost = new Float32Array(height*overlap);
  for(let y=0;y<height;y++) for(let x=0;x<overlap;x++) {
    const a = 4*((start+x)*across+y*down);
    const b = 4*(vertical ? x*height+y : y*width+x);
    const dr = dst[a]-src[b], dg = dst[a+1]-src[b+1], db = dst[a+2]-src[b+2];
    cost[y*overlap+x] = Math.sqrt(.25*dr*dr+.60*dg*dg+.15*db*db);
  }
  const line = overlap ? path(cost,overlap,height) : null;
  for(let y=0;y<height;y++) {
    const seam = line ? line[y] : -16;
    for(let x=Math.max(0,seam-14);x<width;x++) {
      const a = 4*((start+x)*across+y*down);
      const b = 4*(vertical ? x*height+y : y*width+x);
      if(x>=seam+14) {
        dst[a]=src[b]; dst[a+1]=src[b+1]; dst[a+2]=src[b+2];
      } else {
        // Narrow transition across strokes, broad across smooth washes.
        const radius = 2+12/(1+cost[y*overlap+x]/9);
        const t = Math.max(0,Math.min(1,.5+.5*(x-seam)/radius));
        const mix = t*t*(3-2*t);
        for(let c=0;c<3;c++) dst[a+c] += (src[b+c]-dst[a+c])*mix;
      }
      dst[a+3]=255;
    }
  }
  return line;
};
