'use strict';
const assert = require('node:assert/strict');
const { join } = require('node:path');
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const { build } = require('../residents/atlas.cjs');
const checkDrawingMemory = require('../residents/drawing-memory.cjs');
const { renderer } = require('../residents/render.cjs');
const timeline = require('../residents/delivery.cjs');
const market = require('../residents/market.cjs');
const data = require('../residents/Delivery.json');
const { frames, fps, columns, rows, tray } = data;

// Compare decoded pixels, independent of PNG compression and metadata.
async function checkBake(name, source) {
  const image = await loadImage(join(__dirname, '../residents', name+'.png'));
  assert.deepEqual([image.width,image.height], [source.width,source.height], name+' dimensions');
  const canvas = createCanvas(image.width,image.height);
  canvas.getContext('2d').drawImage(image,0,0);
  assert(canvas.data().equals(source.data()), name+' differs from its drawing. Rebuild the resident art.');
}

function checkCells(atlas,layout,parts) {
  const {columns,rows}=layout;
  const w=atlas.width/columns, h=atlas.height/rows, pixels=atlas.data();
  assert(Number.isInteger(w) && Number.isInteger(h) && w/layout.width===h/layout.height);
  const cells = new Set(parts.flatMap(f=>[f.cell,f.rest]));
  for (const cell of cells) {
    assert(Number.isInteger(cell) && cell>=0 && cell<columns*rows, 'Invalid cel '+cell);
    const start=Math.floor(cell/columns)*h*atlas.width+cell%columns*w;
    let solid=0;
    for (let y=0; y<h; y++) for (let x=0; x<w; x++) {
      const alpha=pixels[(start+y*atlas.width+x)*4+3];
      if (alpha>200) solid++;
      if (alpha && (!x || !y || x===w-1 || y===h-1)) assert.fail('Art touches edge of cel '+cell);
    }
    assert(solid>0, 'Empty cel '+cell);
  }
}

// Check the paving just behind the heel in each walking drawing. This
// catches a shadow baked into the sheet even when the shoe stays planted.
function checkHeels(steps) {
  const sheet=data.legs, w=steps.width/sheet.columns, h=steps.height/sheet.rows;
  const scale=w/sheet.width, pixels=steps.data();
  const cells=new Set(frames.flatMap(f=>[f.near.cell,f.far.cell]));
  for(const cell of cells) {
    const x=cell%sheet.columns*w+Math.round((sheet.pivot-14)*scale);
    const y=Math.floor(cell/sheet.columns)*h+Math.round(sheet.foot*scale);
    assert.equal(pixels[(y*steps.width+x)*4+3],0,'Shadow behind heel in cel '+cell);
  }
}

// The same standing pose either side of the handoff isolates the basket
// from the reach animation and the new tray underneath it.
function checkBasket(atlas) {
  const w=atlas.width/columns, h=atlas.height/rows;
  function silhouette({rest}) {
    const pixels=atlas.getContext('2d').getImageData(rest%columns*w,Math.floor(rest/columns)*h,w,h).data;
    let area=0;
    for (let i=3; i<pixels.length; i+=4) area+=pixels[i];
    return area;
  }
  const arrives=Math.round(tray.arrives*fps);
  assert(silhouette(frames[arrives-1].torso)>silhouette(frames[arrives].torso),'Loaves stayed in the basket');
}

function checkJourney() {
  const stops = [market.bakery,market.smith,market.lookout,market.crest];
  for (const [x,y] of stops) assert(frames.some(f=>f.x===x && f.y===y), 'Missed stop at '+[x,y]);
  // She passes through the landing in stride instead of stopping.
  const [lx,ly]=market.landing;
  for (const action of ['uphill','downhill'])
    assert(frames.some((f,i)=>Math.hypot(f.x-lx,f.y-ly)<1 && timeline.sample(i).action===action));
  const changes=[], strides=new Set(), rests=new Map();
  for (const [i,f] of frames.entries()) {
    const prev=frames.at(i-1), state=timeline.sample(i);
    const label='Apprentice at frame '+i;
    assert(f.size>0 && Math.abs(f.facing)===1, label+' invalid scale or direction');
    // Include the last-to-first step. Compare motion in body heights per second
    // so the same limit applies on the distant bridge and the near pavement.
    assert(Math.hypot(f.x-prev.x,f.y-prev.y)*fps<f.size, label+' jumped');
    assert(Math.abs(f.size-prev.size)*fps<f.size*.5, label+' changed size abruptly');
    const key=[state.direction,Math.round(Math.asin(state.depth)*36/Math.PI),state.full].join('/');
    if (!rests.has(key)) rests.set(key,f.torso.rest);
    assert.equal(f.torso.rest,rests.get(key),label+' rest depends on stride');
    if (state.walk>.9 && state.across>.8 && state.full) strides.add(f.torso.cell);
    if (state.full!==timeline.sample((i+frames.length-1)%frames.length).full) {
      changes.push([state.full,f.x,f.y]);
      if (!state.full) assert.equal(i/fps,tray.arrives,'Loaves arrived out of step with the basket');
    }
  }
  assert(strides.size>2,'Walking pose stayed fixed');
  assert.deepEqual(changes,[[false,...market.smith.slice(0,2)],[true,...market.bakery.slice(0,2)]],
    'Deliver once at the smith and refill once at the bakery');
}

async function checkPresentation(bread) {
  const render=await renderer();
  const frame=(i,rest=false)=>render((i+.5)/fps,rest);
  const walk=frames.findIndex((f,i)=>timeline.sample(i).walk>.9 && f.x<tray.x-f.size);
  assert(walk>=0);
  const moving=Buffer.from(frame(walk).data());
  assert(!moving.equals(frame(walk,true).data()),'The visible stride did not settle');
  assert(moving.equals(frame(walk+frames.length).data()),'Loop changed the resident after seeking');

  // Fixed landmarks on the painted bridge. See her coat above the rail and
  // her shoes through its opening, with the near stonework in front.
  const [x,y]=market.crest;
  const bridge=frame(frames.findIndex(f=>f.x===x && f.y===y)).getContext('2d');
  const visible=(left,top)=>bridge.getImageData(left,top,5,4).data.some((v,i)=>i%4===3 && v>128);
  assert(visible(1028,520) && !visible(1028,552) && visible(1028,560),'Bridge mask misaligned');

  // Compare only the stool while the apprentice is clear of it. Other motion
  // on screen cannot stand in for a delivery or its removal.
  const expected=createCanvas(tray.width,tray.height);
  expected.getContext('2d').drawImage(bread,0,0,tray.width,tray.height);
  const clear=f=>f.x+f.size<tray.x;
  for (const [start,end,loaded] of [[0,tray.arrives,false],[tray.arrives,tray.clears,true],
    [tray.clears,frames.length/fps,false]]) {
    const i=frames.findIndex((f,k)=>k/fps>=start && (k+1)/fps<=end && clear(f));
    assert(i>=0,'No unobstructed view of the stool after '+start);
    const stool=createCanvas(tray.width,tray.height);
    stool.getContext('2d').drawImage(frame(i),-tray.x,-tray.y);
    assert(loaded ? stool.data().equals(expected.data()) : !stool.data().some(Boolean),
      'Unexpected tray contents at frame '+i);
  }
}

module.exports = async function checkResident() {
  // Exercise the export limit without allocating a large bitmap.
  assert.doesNotThrow(()=>checkDrawingMemory(16,3*1024**3));
  assert.throws(()=>checkDrawingMemory(17,4*1024**3),/drawing 17 with 4096 MiB/);
  const { atlas,steps,heads,hair,manifest }=build();
  const bread=require('../residents/bread.cjs')();
  assert.deepEqual(data,manifest,'Delivery.json is out of date');
  await checkBake('Apprentice',atlas);
  await checkBake('MarketMask',require('../residents/occlusion.cjs')());
  await checkBake('Loaves',bread);
  await checkBake('BridgeMask',require('../residents/occlusion.cjs')(true));
  await checkBake('StepsStone',require('../residents/stone.cjs')());
  await checkBake('Steps',steps);
  await checkBake('Head',heads);
  await checkBake('Hair',hair);
  checkCells(atlas,data,frames.map(f=>f.torso));
  checkCells(heads,data.heads,frames.map(f=>f.head));
  checkCells(hair,data.hair,frames.map(f=>f.hair));
  checkCells(steps,data.legs,frames.flatMap(f=>[f.far,f.near]));
  checkHeels(steps);
  require('./footwork.cjs')();
  require('./performance.cjs')(hair);
  checkJourney();
  checkBasket(atlas);
  await checkPresentation(bread);
  console.log('Apprentice artwork, route, rest poses, bridge and delivery verified');
};
