'use strict';

// Tighten ink boundaries at export size. Follow the slope of edge strength
// towards the flatter paint on each side, without shifting the centre line.
// One displacement for all channels keeps coloured outlines together.
function restoreEdges(rgba, width, height) {
  if (rgba.length !== width*height*4) throw Error('Incomplete street frame');
  const luma = new Float32Array(width*height);
  const edge = new Float32Array(width*height);
  const output = new Uint8ClampedArray(rgba);
  for (let p=0; p<luma.length; p++) {
    const i = 4*p;
    luma[p] = .2126*rgba[i] + .7152*rgba[i+1] + .0722*rgba[i+2];
  }
  // Sobel magnitude on the original samples. Leave the two-pixel perimeter
  // intact rather than borrowing pixels across row boundaries.
  for (let y=1; y<height-1; y++) {
    for (let p=y*width+1; p<(y+1)*width-1; p++) {
      const u = p-width, d = p+width;
      const a = luma[d+1]-luma[u-1], b = luma[u+1]-luma[d-1];
      const gx = a+b+2*(luma[p+1]-luma[p-1]);
      const gy = a-b+2*(luma[d]-luma[u]);
      edge[p] = Math.sqrt(gx*gx+gy*gy)/8;
    }
  }
  for (let y=2; y<height-2; y++) {
    for (let p=y*width+2; p<(y+1)*width-2; p++) {
      const u = p-width, d = p+width;
      const a = edge[u-1]-edge[d+1], b = edge[d-1]-edge[u+1];
      const gx = a+b+2*(edge[p-1]-edge[p+1]);
      const gy = a-b+2*(edge[u]-edge[d]);
      // Suppress weak gradients in sky and mist. Even on the strongest
      // contours the sampling point stays within 0.62 of an output pixel.
      const scale = .62 / Math.sqrt(130*130 + gx*gx + gy*gy);
      const tx = Math.abs(gx)*scale, ty = Math.abs(gy)*scale;
      const dx = gx<0 ? -4 : 4, dy = gy<0 ? -4*width : 4*width;
      // Limit contrast recovery at thin strokes and lamp highlights.
      const high = luma[p] - (luma[u]+luma[d]+luma[p-1]+luma[p+1])*.25;
      const contrast = 10*high / (13+Math.abs(high));
      for (let i=p*4; i<p*4+3; i++) {
        const near = rgba[i]*(1-tx)+rgba[i+dx]*tx;
        const far = rgba[i+dy]*(1-tx)+rgba[i+dx+dy]*tx;
        output[i] = near*(1-ty)+far*ty+contrast;
      }
    }
  }
  return output;
}

module.exports = restoreEdges;
