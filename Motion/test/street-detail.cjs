'use strict';
const assert = require('node:assert/strict');
const restoreEdges = require('../build/street-detail.cjs');

// A softened, centred ink boundary. Exercise both screen axes on a rectangle.
function sample(horizontal) {
  const ramp = [40,40,40,40,40,46,68,103,151,186,208,214,214,214,214,214];
  const width = horizontal ? 9 : ramp.length;
  const height = horizontal ? ramp.length : 9;
  const pixels = Buffer.alloc(width*height*4);
  for (let p=0; p<width*height; p++) {
    const value = ramp[horizontal ? Math.floor(p/width) : p%width];
    pixels.set([value,value+8,value-8,255],4*p);
  }
  const frame = restoreEdges(pixels,width,height);
  const row = ramp.map((_,i) => {
    const p = 4*(horizontal ? i*width+4 : 4*width+i);
    const value = frame[p];
    assert.deepEqual([...frame.subarray(p+1,p+4)], [value+8,value-8,255]);
    return value;
  });
  assert(row[8]-row[7] > ramp[8]-ramp[7], 'Soft edge should become clearer');
  assert.equal(row[7]+row[8], ramp[7]+ramp[8], 'Boundary moved');
  assert.deepEqual(row.slice(0,4), ramp.slice(0,4), 'Flat paint changed');
  assert(Math.min(...row) >= 38 && Math.max(...row) <= 216, 'Halo on softened edge');
  return row;
}

module.exports = function checkStreetDetail() {
  assert.deepEqual(sample(true),sample(false));
  assert.throws(() => restoreEdges(Buffer.alloc(8),2,2), /Incomplete street frame/);
  console.log('Street edge contrast, alignment and flat colours verified');
};
