'use strict';
const {createCanvas} = require('@napi-rs/canvas');
const {roll} = require('./apprentice/basket.cjs');
const {oval,shape} = require('./apprentice/paint.cjs');

// A little paper tray stays on the smith's stool while the basket goes back.
module.exports = function bread(){
  const tray=createCanvas(112,64), c=tray.getContext('2d');
  c.scale(2,2); c.translate(28,25);
  serving(c,true);
  return tray;
};

function serving(c,landed){
  if(landed) oval(c,1,1,23,4,'#43213180');
  shape(c,'M-22 -4 L-16 -9 L14 -9 L22 -4 L17 0 L-17 0Z','#ffe9ad');
  roll(c,-12,-7,-.17); roll(c,11,-8,.24);
  roll(c,0,-12,.03); roll(c,-1,-6,-.14);
  shape(c,'M-22 -5 Q-1 -2 22 -5 L18 0 Q0 3 -18 0Z','#ffeaad');
}
module.exports.serving=serving;
