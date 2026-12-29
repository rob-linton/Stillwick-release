'use strict';
const {createCanvas} = require('@napi-rs/canvas');
const {writeFileSync} = require('node:fs');
const {join} = require('node:path');
const {renderer} = require('../../residents/render.cjs');
const {frames} = require('../../residents/Delivery.json');
const {stairForeground} = require('../../effects/village/street-depth.cjs');
const {makeStreet} = require('../street.cjs');

// Offline placement study only. Isolate the apprentice from the market
// at the first unoccluded pose without changing her route or native players.
async function preview(out) {
  const pose = (await renderer({residentOnly:true}))(0,true);
  const {x,y,size} = frames[0];
  const sheet = createCanvas(960,396), ctx = sheet.getContext('2d');
  for(const [panel,column,footX,footY,height] of [
    ['East',0,2094,969,145],['West',480,1877,1039,155]
  ]) {
    const street = (await makeStreet(panel))(0);
    const {layer,x:left,y:top} = stairForeground(panel,street);
    writeFileSync(join(out,panel+'-balustrade.png'),layer.toBuffer('image/png'));
    ctx.save();
    ctx.beginPath(); ctx.rect(column,0,480,396); ctx.clip();
    ctx.translate(column+240-footX,278-footY);
    ctx.drawImage(street,0,0);
    ctx.save();
    ctx.translate(footX,footY);
    ctx.scale(height/size,height/size);
    ctx.drawImage(pose,x-105,y-212,210,236,-105,-212,210,236);
    ctx.restore();
    ctx.drawImage(layer,left,top);
    ctx.restore();
  }
  writeFileSync(join(out,'Street-depth.png'),sheet.toBuffer('image/png'));
}
preview(process.argv[2]).catch(error=>{console.error(error);process.exitCode=1;});
