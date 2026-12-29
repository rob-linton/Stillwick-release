'use strict';

// Skygarden and Morning share the foreground. Keep the last four sections
// on one plane. Matching individual patches of leaf shadow bends the paving.
function plane({width:w,x},dx,dy) {
  const stretch = x===927 ? .049 : .080;
  for(let p=0;p<dx.length;p++) {
    const y = Math.floor(p/w);
    const t = Math.min(1,Math.max(0,(y-70)/72));
    const weight = t*t*(3-2*t);
    dx[p] *= 1-weight;
    dy[p] += weight*(stretch*y-dy[p]);
  }
}

// The last mortar line on the left of section 18 rises sooner than in
// 17. Pin the two courses after smoothing, easing into the next flagstone.
function pin({width:w,height:h,x:left},dx,dy) {
  if(left!==927) return;
  for(let y=195;y<h;y++) for(let x=0;x<210;x++) {
    const along = Math.min(1,(210-x)/170);
    const mix = along*along*(3-2*along);
    const shift = y<=222 ? (y-195)*.075 : 2+(y-222)*.359;
    dy[y*w+x] -= mix*shift;
    dx[y*w+x] += mix*Math.min(2,(y-195)*.05);
  }
}
module.exports = {plane,pin};
