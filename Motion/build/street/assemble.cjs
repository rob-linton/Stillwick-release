'use strict';
const {join,resolve} = require('node:path');
const {mkdirSync} = require('node:fs');
const {read,write,crop} = require('./pixels.cjs');
const layouts = require('./layout.cjs');
const layers = {...require('./layers.cjs'),...require('./market-layers.cjs')};
const guide = require('./guides.cjs');
const place = require('./place.cjs');
const {cut,over} = require('./composite.cjs');
const background = require('./background.cjs');
const root = join(__dirname,'../../..');

async function assemble(panel,directory,mode) {
  if(!Object.hasOwn(layouts,panel) || !directory || ![undefined,'--guides','--layers'].includes(mode))
    throw Error('Choose a painting, output directory and optionally --guides or --layers');
  const out = resolve(directory);
  const {grid,section,master,rows} = layouts[panel];
  const source = await guide(panel,layouts[panel]);
  if(source.width!==grid.width || source.height!==grid.height) throw Error('Street coordinates changed');
  mkdirSync(out,{recursive:true});
  function file(key) {
    if(typeof key!=='number') return key+'.png';
    // Same paving and foreground stalls in both market variations.
    const name = panel==='Morning' && key>=15 ? 'Skygarden' : panel;
    return name+'-'+key+'.png';
  }
  if(mode==='--guides') {
    for(let i=0;i<rows*5;i++) write(join(out,panel+'-'+i+'.png'),crop(source,section(i)));
    for(const {name,box,clean} of layers[panel]) if(!clean) write(join(out,file(name)),crop(source,box));
    return;
  }
  async function paint(key,box,clean=false) {
    const art = await read(join(root,'Masters/Street/Paint',file(key)));
    return place(source,art,box,clean);
  }
  const scene = await background(paint,layouts[panel]);
  const base = join(out,panel+'-base.png'), stack = [];
  if(mode==='--layers') write(base,scene);
  for(const layer of layers[panel]) {
    const art = cut(await paint(layer.name,layer.box,layer.clean),layer);
    const path = join(out,file(layer.name));
    write(path,art);
    stack.push({name:layer.name,file:path,x:layer.box.left,y:layer.box.top});
    over(scene,art,layer.box);
  }
  if(scene.width!==master.width || scene.height!==master.height) throw Error('Unexpected master size');
  for(let p=3;p<scene.data.length;p+=4) if(scene.data[p]!==255) throw Error('Gap in assembled street');
  const merged = join(out,panel+'.png');
  write(merged,scene);
  if(mode==='--layers') {
    const writeOpenRaster = require('./openraster.cjs');
    writeOpenRaster(join(out,panel+'.ora'),panel,master,base,stack,merged);
  }
  console.log('Assembled',panel,scene.width,scene.height);
}

if(require.main===module) assemble(process.argv[2],process.argv[3],process.argv[4])
  .catch(e=>{console.error(e);process.exitCode=1;});
