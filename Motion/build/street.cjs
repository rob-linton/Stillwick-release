'use strict';
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const { execFileSync } = require('node:child_process');
const { open } = require('node:fs/promises');
const { join } = require('node:path');
const { root, duration } = require('./scene.cjs');
const roofs = require('../effects/village/roofs.cjs');
const sky = require('../effects/aerial/sky.cjs');
const bunting = require('../effects/village/bunting.cjs');
const birds = require('../effects/birds.cjs');
const petals = require('../effects/petals.cjs');

const sourceWidth = 1942, sourceHeight = 809;
const width = 3440, height = 1440;
// Round to an even width so the centre crop takes eight pixels off each side.
const scaledWidth = 2 * Math.round(sourceWidth * height / sourceHeight / 2);
const trim = (scaledWidth - width) / 2;

// Reconstruct the static painting once in RGB. A short Lanczos kernel limits
// ringing along ink outlines before gentle contrast-adaptive sharpening.
async function preparePainting(panel) {
  const path = join(root, 'Backgrounds/Market/Street', panel+'.png');
  // Check the PNG's IHDR before resizing would obscure a changed anchor grid.
  const file = await open(path,'r');
  try {
    const header = Buffer.alloc(24);
    const { bytesRead } = await file.read(header);
    if (bytesRead < 24 || header.readUInt32BE(16) !== sourceWidth ||
        header.readUInt32BE(20) !== sourceHeight) throw Error('Check street effect anchors');
  } finally {
    await file.close();
  }
  const filters = [
    `scale=${scaledWidth}:${height}:flags=lanczos+accurate_rnd:param0=2`,
    'format=gbrp', `crop=${width}:${height}:${trim}:0`,
    'cas=strength=0.15', 'format=rgb24'
  ];
  // Read the master directly. Only the resized frame crosses a pipe.
  const png = execFileSync('ffmpeg', [
    '-nostdin','-v','error','-i',path,'-vf',filters.join(','),'-frames:v','1',
    '-f','image2pipe','-c:v','png','-compression_level','1','pipe:1'
  ], { maxBuffer: width * height * 4 });
  const base = createCanvas(width,height);
  const c = base.getContext('2d');
  c.drawImage(await loadImage(png),0,0);
  paintingCoordinates(c);
  roofs(c,panel);
  return loadImage(base.toBuffer('image/png'));
}

function paintingCoordinates(c) {
  c.translate(-trim,0);
  c.scale(scaledWidth/sourceWidth,height/sourceHeight);
}

// A wing shares the market's breeze and birds. Offset each flight so the same
// flock never appears to cross two neighbouring streets in lockstep.
async function makeStreet(panel) {
  if (!['West','East'].includes(panel)) throw Error('Choose --panel East or --panel West');
  const east = panel === 'East';
  const details = require('../effects/'+panel.toLowerCase()+'.cjs');
  const painting = await preparePainting(panel);
  const canvas = createCanvas(width, height);
  const ctx = canvas.getContext('2d');
  return function render(t) {
    const time = t % duration;
    ctx.drawImage(painting, 0, 0);
    ctx.save();
    // Draw paths straight into the output pixels with the painting's transform.
    paintingCoordinates(ctx);
    sky(ctx, time, panel);
    ctx.save();
    // Give each route the full clock. Birds and petals repeat with the market.
    details(ctx, t);
    ctx.restore();
    bunting(ctx, time, panel);
    ctx.save();
    ctx.scale(sourceWidth/1585, .82);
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
