'use strict';
// Check a newly exported Stillwick stack, independent of the painter's
// blending code. Run once per panel to release full-size canvases between jobs.
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');
const {resolve,basename} = require('node:path');
const {createCanvas,loadImage} = require('@napi-rs/canvas');
const layouts = require('../build/street/layout.cjs');
const objects = {...require('../build/street/layers.cjs'),...require('../build/street/market-layers.cjs')};

async function check(file) {
  const panel = basename(file,'.ora');
  assert(Object.hasOwn(layouts,panel),'Choose an exported Stillwick .ora');
  const {width,height} = layouts[panel].master;
  const member = name=>execFileSync('unzip',['-p',resolve(file),name],{maxBuffer:width*height*4});
  assert.equal(member('mimetype').toString(),'image/openraster');
  const xml = member('stack.xml').toString();
  assert(xml.includes('w="'+width+'" h="'+height+'"'));
  const layers = [...xml.matchAll(/<layer name="(\w+)" src="(data\/layer\d+\.png)" x="(\d+)" y="(\d+)"/g)].reverse();
  assert.deepEqual(layers.map(m=>m[1]),['Background',...objects[panel].map(o=>o.name)]);
  const canvas = createCanvas(width,height), ctx = canvas.getContext('2d');
  for(const [,name,path,x,y] of layers) {
    const image = await loadImage(member(path));
    assert(+x+image.width<=width && +y+image.height<=height,name+' exceeds canvas');
    ctx.drawImage(image,+x,+y);
  }
  const assembled = Buffer.from(canvas.data());
  ctx.clearRect(0,0,width,height);
  ctx.drawImage(await loadImage(member('mergedimage.png')),0,0);
  const merged = canvas.data();
  // Skia premultiplies RGB by alpha. Allow for rounding at feathered edges.
  let max = 0;
  for(let i=0;i<assembled.length;i++) max=Math.max(max,Math.abs(assembled[i]-merged[i]));
  assert(max<=2,'Recomposed '+panel+' differs by '+max+' channel levels');
  console.log(panel,layers.length,'layers match the merged image, largest channel difference',max);
}
check(process.argv[2]).catch(error=>{console.error(error);process.exitCode=1;});
