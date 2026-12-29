'use strict';
const {createCanvas,loadImage,ImageData} = require('@napi-rs/canvas');
const {execFileSync} = require('node:child_process');
const {open} = require('node:fs/promises');
const {join} = require('node:path');
const layouts = require('./street/layout.cjs');
const roofs = require('../effects/village/roofs.cjs');
const root = join(__dirname,'../..');

function paintingCoordinates(ctx,panel) {
  const {scaleX,scaleY,inset} = layouts[panel];
  ctx.translate(-inset/2,0);
  ctx.scale(scaleX/2,scaleY/2);
}

// The master already contains its camera crop. One RGB reduction for the
// whole export. Draw overlays afterwards on the original logical grid.
async function preparePainting(panel) {
  const {master} = layouts[panel];
  const width = master.width/2, height = master.height/2;
  const file = join(root,'Masters/Street',panel+'.png');
  const source = await open(file,'r');
  try {
    const header = Buffer.alloc(24);
    const {bytesRead} = await source.read(header);
    if(bytesRead < 24 || header.readUInt32BE(16)!==master.width ||
        header.readUInt32BE(20)!==master.height)
      throw Error('Expected '+master.width+' × '+master.height+'. Check Git LFS for '+panel);
  } finally {
    await source.close();
  }
  const pixels = execFileSync('ffmpeg', [
    '-nostdin','-v','error','-i',file,'-vf',
    'scale='+width+':'+height+':flags=lanczos+accurate_rnd:param0=2,format=rgba',
    '-frames:v','1','-f','rawvideo','-pix_fmt','rgba','pipe:1'
  ], {maxBuffer:width*height*4});
  const base = createCanvas(width,height);
  const c = base.getContext('2d');
  const data = new Uint8ClampedArray(pixels.buffer,pixels.byteOffset,pixels.length);
  c.putImageData(new ImageData(data,width,height),0,0);
  paintingCoordinates(c,panel);
  if(panel!=='Morning') roofs(c,panel);
  return loadImage(base.toBuffer('image/png'));
}
module.exports = {root,paintingCoordinates,preparePainting};
