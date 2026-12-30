'use strict';
const { createCanvas } = require('@napi-rs/canvas');
const { duration } = require('./scene.cjs');
const { preparePainting, paintingCoordinates } = require('./painting.cjs');
const { grid } = require('./street/layout.cjs').East;
const sky = require('../effects/aerial/sky.cjs');
const { dispatch } = require('../effects/post/dispatch.cjs');
const eastCanopy = require('./street/east-canopy.cjs');
const bunting = require('../effects/village/bunting.cjs');
const birds = require('../effects/birds.cjs');
const petals = require('../effects/petals.cjs');

// A wing shares the market's breeze and birds. Offset each flight so the same
// flock never appears to cross two neighbouring streets in lockstep.
async function makeStreet(panel) {
  if (!['West','East'].includes(panel)) throw Error('Choose --panel East or --panel West');
  const east = panel === 'East';
  const details = require('../effects/'+panel.toLowerCase()+'.cjs');
  const painting = await preparePainting(panel);
  const leaves = east && eastCanopy(painting);
  const canvas = createCanvas(painting.width, painting.height);
  const ctx = canvas.getContext('2d');
  return function render(t) {
    const time = t % duration;
    ctx.drawImage(painting, 0, 0);
    ctx.save();
    // Draw paths straight into the output pixels with the painting's transform.
    paintingCoordinates(ctx,panel);
    sky(ctx, t, panel, dispatch);
    if (east) leaves(ctx);
    ctx.save();
    // Give each route the full clock. Birds and petals repeat with the market.
    details(ctx, t);
    ctx.restore();
    bunting(ctx, time, panel);
    ctx.save();
    ctx.scale(grid.width/1585, .82);
    birds(ctx, (time + (east ? 42 : 4.2)) % duration);
    ctx.restore();
    ctx.save();
    ctx.translate(east ? 280 : -40, -45);
    petals(ctx, (time + (east ? 8 : 24)) % duration);
    ctx.restore();
    ctx.restore();
    return canvas;
  };
}
module.exports = { makeStreet };
