'use strict';
const {createCanvas,Path2D} = require('@napi-rs/canvas');
const {blur} = require('./pixels.cjs');

// Build transparent, separately replaceable object layers. A small feather
// hides differences in brushwork just beyond each architectural silhouette.
// The hard depth masks used for residents are independent of this transition.
function cut(art,{box,outline}) {
  const {w,h,scaleX,scaleY,inset} = box;
  const ctx = createCanvas(w,h).getContext('2d');
  ctx.setTransform(scaleX,0,0,scaleY,box.x*scaleX-inset-box.left,box.y*scaleY-box.top);
  ctx.fill(new Path2D(outline));
  const pixels = ctx.getImageData(0,0,w,h).data;
  const mask = new Float32Array(w*h);
  for(let i=0;i<mask.length;i++) mask[i]=pixels[i*4+3];
  const edge = blur(blur(mask,w,h,6),w,h,4);
  for(let i=0;i<mask.length;i++) art.data[i*4+3]=edge[i];
  return art;
}

function over(scene,art,{left,top}) {
  const {width,height,data} = art;
  for(let y=0;y<height;y++) for(let x=0;x<width;x++) {
    const p = (y*width+x)*4;
    const q = ((top+y)*scene.width+left+x)*4;
    const alpha = data[p+3]/255;
    for(let c=0;c<3;c++) scene.data[q+c] += (data[p+c]-scene.data[q+c])*alpha;
  }
}
module.exports = {cut,over};
