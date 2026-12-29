'use strict';
const {createCanvas,loadImage} = require('@napi-rs/canvas');
const {readFile} = require('node:fs/promises');
const {join} = require('node:path');
const assert = require('node:assert/strict');
const {read} = require('./pixels.cjs');
const root = join(__dirname,'../../../Backgrounds/Market');

module.exports = async function guide(panel,{grid}) {
  if(panel==='East' || panel==='West') return read(join(root,'Street',panel+'.png'));
  const dir = join(root,panel);
  const [size,...names] = (await readFile(join(dir,'layout.txt'),'utf8')).trim().split(/\s+/);
  const {width,height} = grid;
  assert.equal(size,width+'x'+height,'Market layout changed');
  const ctx = createCanvas(width,height).getContext('2d');
  for(const name of names) {
    assert.match(name,/^[a-z0-9-]+$/);
    const section = await loadImage(join(dir,'sections',name+'.png'));
    assert.deepEqual([section.width,section.height],[width,height]);
    ctx.drawImage(section,0,0);
  }
  return ctx.getImageData(0,0,width,height);
};
