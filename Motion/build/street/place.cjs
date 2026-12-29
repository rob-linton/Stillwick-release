'use strict';
const {frame,crop,sample} = require('./pixels.cjs');
const register = require('./register.cjs');

// Bound compression near a crop. A shift towards the edge may consume at
// most 40% of the remaining margin. Never flatten a row or pull a sideways
// shift back to zero just because the sampling point is near the bottom.
function offset(x,size,shift) {
  const room = Math.max(0,shift < 0 ? x : size-x);
  const limit = room*.4;
  const magnitude = Math.abs(shift);
  if (magnitude < limit*.8) return shift;
  if (!limit) return 0;
  return Math.sign(shift)*(limit-.04*limit*limit/(magnitude-.6*limit));
}

// Pull high-resolution pixels just once. Corrections are measured in original
// drawing coordinates so they cannot change the movie's camera or anchor grid.
module.exports = function place(source,art,box,clean=false) {
  const {width:w,height:h,scaleX,scaleY,inset} = box;
  if (art.width < box.w*.95 || art.height < box.h*.95 ||
      Math.abs(art.width*h/art.height/w-1) > .1) {
    throw Error('Check section resolution and aspect ratio: '+art.width+' x '+art.height);
  }
  const {dx,dy,light} = clean ? {} : register(crop(source,box),art,box);
  const result = frame(box.w,box.h);
  for(let y=0;y<box.h;y++) for(let x=0;x<box.w;x++) {
    const u = (x+box.left+inset+.5)/scaleX-box.x-.5;
    const v = (y+box.top+.5)/scaleY-box.y-.5;
    const i = clean ? (x+.5)*art.width/box.w-.5 : (u+.5+offset(u+.5,w,sample(dx,w,h,u,v)))*art.width/w-.5;
    const j = clean ? (y+.5)*art.height/box.h-.5 : (v+.5+offset(v+.5,h,sample(dy,w,h,u,v)))*art.height/h-.5;
    const p = (y*box.w+x)*4;
    for(let c=0;c<3;c++) {
      const shift = clean ? 0 : sample(light[c],w,h,u,v);
      result.data[p+c] = sample(art.data,art.width,art.height,i,j,4,c)
        + Math.max(-24,Math.min(24,shift))*.85;
    }
    result.data[p+3] = 255;
  }
  return result;
};
