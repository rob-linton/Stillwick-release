'use strict';
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const path = require('node:path');
const fs = require('node:fs/promises');
const assert = require('node:assert/strict');
const roofs = require('../effects/village/roofs.cjs');
const duration = 45;
const root = path.resolve(__dirname, '../..');
const scene = path.join(root, 'Backgrounds/Market/Skygarden');
const effects = [
  'aerial/sky', 'aerial/walkway', 'water', 'engine', 'clock', 'wind', 'steam', 'rail/market',
  'village/bakery', 'village/bunting', 'post/flight', 'birds', 'petals'
];

async function assemble() {
  const [size, ...ids] = (await fs.readFile(path.join(scene, 'layout.txt'), 'utf8')).trim().split(/\s+/);
  const [w,h] = size.split('x').map(Number);
  assert.equal(size, '1585x992', 'Effect anchors need the original Skygarden canvas');
  const canvas = createCanvas(w,h);
  const ctx = canvas.getContext('2d');
  for (const id of ids) {
    assert.match(id, /^[a-z0-9-]+$/);
    const layer = await loadImage(path.join(scene, 'sections', id+'.png'));
    assert.equal(layer.width,w);
    assert.equal(layer.height,h);
    ctx.drawImage(layer,0,0);
  }
  roofs(ctx,'Skygarden');
  // Freeze the assembled artwork once. Only the export process draws effects.
  return loadImage(canvas.toBuffer('image/png'));
}

async function makeScene({enabled=effects}={}) {
  const background = await assemble();
  const layers = effects.filter(id=>enabled.includes(id)).map(id => require('../effects/'+id+'.cjs'));
  const canvas = createCanvas(background.width, background.height);
  const ctx = canvas.getContext('2d');
  return function render(time) {
    ctx.drawImage(background,0,0);
    for (const draw of layers) {
      ctx.save();
      ctx.beginPath();
      draw(ctx,time);
      ctx.restore();
    }
    return canvas;
  };
}
module.exports = { makeScene, root, duration, effects };
