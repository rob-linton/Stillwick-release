'use strict';
const {createCanvas,loadImage,ImageData} = require('@napi-rs/canvas');
const {writeFileSync} = require('node:fs');

function frame(width,height) {
  return {width,height,data:new Uint8ClampedArray(width*height*4)};
}

async function read(file) {
  const image = await loadImage(file);
  const {width,height} = image;
  const ctx = createCanvas(width,height).getContext('2d');
  ctx.drawImage(image,0,0);
  return ctx.getImageData(0,0,width,height);
}

function write(file,{width,height,data}) {
  const surface = createCanvas(width,height);
  surface.getContext('2d').putImageData(new ImageData(data,width,height),0,0);
  writeFileSync(file,surface.toBuffer('image/png'));
}

function crop(source,{x,y,width,height}) {
  const result = frame(width,height);
  for(let row=0;row<height;row++) {
    const start = 4*((y+row)*source.width+x);
    result.data.set(source.data.subarray(start,start+4*width),4*width*row);
  }
  return result;
}

// Bilinear sample. Coordinates refer to pixel centres.
function sample(data,w,h,x,y,stride=1,channel=0) {
  x = Math.max(0,Math.min(w-1.00001,x));
  y = Math.max(0,Math.min(h-1.00001,y));
  const a = Math.floor(x), b = Math.floor(y);
  x -= a; y -= b;
  const p = (b*w+a)*stride+channel, q = p+w*stride;
  return (data[p]*(1-x)+data[p+stride]*x)*(1-y) +
    (data[q]*(1-x)+data[q+stride]*x)*y;
}

function blur(data,w,h,r) {
  const out = new Float32Array(data.length);
  // Separable box filter with repeated edge samples.
  function pass(src,dst,n,step,lines,advance) {
    for(let i=0;i<lines;i++) {
      const offset = i*advance;
      let sum = r*src[offset];
      for(let j=0;j<=r;j++) sum += src[offset+j*step];
      for(let j=0;j<n;j++) {
        dst[offset+j*step] = sum/(2*r+1);
        sum += src[offset+Math.min(n-1,j+r+1)*step]-src[offset+Math.max(0,j-r)*step];
      }
    }
  }
  const tmp = new Float32Array(data.length);
  pass(data,tmp,w,1,h,w);
  pass(tmp,out,h,w,w,1);
  return out;
}
module.exports = {read,write,frame,crop,sample,blur};
