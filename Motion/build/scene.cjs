'use strict';
const {createCanvas} = require('@napi-rs/canvas');
const {root,preparePainting,paintingCoordinates} = require('./painting.cjs');
const duration = 45;
const effects = [
  'aerial/sky', 'aerial/walkway', 'water', 'engine', 'clock', 'wind', 'steam', 'rail/market',
  'village/bakery', 'village/bunting', 'post/flight', 'birds', 'petals'
];

async function makeScene({enabled=effects}={}) {
  const background = await preparePainting('Skygarden');
  const layers = effects.filter(id=>enabled.includes(id)).map(id => require('../effects/'+id+'.cjs'));
  const canvas = createCanvas(background.width, background.height);
  const ctx = canvas.getContext('2d');
  return function render(time) {
    ctx.drawImage(background,0,0);
    for (const draw of layers) {
      ctx.save();
      paintingCoordinates(ctx,'Skygarden');
      ctx.beginPath();
      draw(ctx,time);
      ctx.restore();
    }
    return canvas;
  };
}
module.exports = { makeScene, root, duration, effects };
