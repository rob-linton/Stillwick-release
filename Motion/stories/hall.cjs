'use strict';
// An anonymous passer-by behind the shop doors. Keep feet, arms, hair and
// clothing from the original rig in a small backlit walk cycle.
const {createCanvas} = require('@napi-rs/canvas');
const {writeFileSync} = require('node:fs');
const {join} = require('node:path');
const {frame,looks} = require('./bake.cjs');
const {w,h} = require('../neighbours/bake.cjs');
const cell = createCanvas(w,h), pen = cell.getContext('2d');
const atlas = createCanvas(6*w/2,4*h/2), c = atlas.getContext('2d');
for (let i = 0; i < 24; i++) {
  frame(pen,looks.woman,'walk',i);
  pen.save();
  pen.globalCompositeOperation = 'source-atop';
  pen.fillStyle = 'rgba(51,22,33,0.72)';
  pen.fillRect(0,0,w,h);
  pen.restore();
  c.drawImage(cell,i%6*w/2,Math.floor(i/6)*h/2,w/2,h/2);
}
writeFileSync(join(__dirname,'Hall.png'),atlas.toBuffer('image/png'));
