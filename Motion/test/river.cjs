'use strict';
const assert = require('node:assert/strict');
const { createCanvas } = require('@napi-rs/canvas');
const { duration } = require('../build/scene.cjs');
const { rise } = require('../effects/fish.cjs');
const { landings } = require('../effects/splashes.cjs');

// Sample the channel interiors in original painting coordinates. The mill,
// steam, sky and passing birds must not make a still river pass this test.
const channels = {
  water: [952, 722, 164, 88],
  east: [916, 630, 555, 54],
  west: [1390, 628, 270, 45]
};

function difference(a, b) {
  let total = 0, changed = 0;
  for (let i = 0; i < a.length; i += 4) {
    let delta = 0;
    for (let k = i; k < i+4; k++) delta = Math.max(delta, Math.abs(a[k]-b[k]));
    total += delta;
    if (delta >= 10) changed++;
  }
  return { total, fraction: changed / (a.length/4) };
}

// A single display must show a jump and spray for every audible landing.
function checkLanding(time) {
  function count(t) {
    const canvas = createCanvas(340,200);
    const ctx = canvas.getContext('2d');
    ctx.translate(-870,-685);
    rise(ctx,'market',t);
    const pixels = canvas.data();
    let solid = 0, spray = 0;
    for (let i=0; i<pixels.length; i+=4) {
      if (pixels[i+3] < 180) continue;
      solid++;
      if (pixels[i+1]>235 && pixels[i+2]>230) spray++;
    }
    return { solid, spray };
  }
  assert(count(time-.25).solid > 50, 'No koi before splash at '+time);
  assert(count(time+.125).spray > count(time-.06).spray, 'Missing spray at '+time);
  assert.equal(count(time+1.5).solid,0,'Koi still above water after '+time);
}

module.exports = function checkRiver() {
  landings.forEach(checkLanding);
  for (const [name, [x,y,w,h]] of Object.entries(channels)) {
    const draw = require('../effects/'+name+'.cjs');
    function frame(i) {
      const canvas = createCanvas(w,h);
      const ctx = canvas.getContext('2d');
      ctx.translate(-x,-y);
      draw(ctx, i/24);
      return canvas.data();
    }
    const last = duration*24 - 1;
    const first = frame(0), end = frame(last);
    const { fraction } = difference(first, frame(15));
    assert(fraction > .20, name+' river barely moves ('+(fraction*100).toFixed(1)+'% changed)');
    // Compare the last-to-first frame step to the steps on either side.
    const ordinary = (difference(frame(last-1), end).total + difference(first, frame(1)).total)/2;
    const seam = difference(end, first).total;
    assert(ordinary > 0 && seam < 2.5*ordinary, name+' river jumps at the loop boundary');
    console.log(name+' river verified, '+(fraction*100).toFixed(1)+'% changed, seam '+(seam/ordinary).toFixed(2)+'×');
  }
};
