'use strict';
// Render an exported Swift pose against the current masters. Every trigger,
// pose and prop comes from the snapshot, never a second village simulation.
const {join,resolve}=require('node:path');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {makeScene,duration}=require('../build/scene.cjs');
const {makeStreet}=require('../build/street.cjs');
const {eastPeriod}=require('../effects/rail/timetable.cjs');
const route=require('../residents/Delivery.json');
const smith=require('./smith/Smith.json');
const cat=require('./calico/Calico.json');

function sprite(c,image,sheet,pose) {
  const {width,height,columns,rows,pivot,foot}=sheet;
  const {x=sheet.x,y=sheet.y,cell,size=160,facing=1,angle}=pose;
  if(!Number.isInteger(cell) || cell<0 || cell>=columns*rows) throw Error('Invalid sprite cell '+cell);
  const w=image.width/columns,h=image.height/rows;
  c.save();
  c.translate(x,y);
  c.scale(facing*size/160,size/160);
  if(angle) c.rotate(angle);
  c.drawImage(image,cell%columns*w,Math.floor(cell/columns)*h,w,h,-pivot,-foot,width,height);
  c.restore();
}

function compositor() {
  const images=new Map(),panels=new Map();
  async function image(file) {
    if(!images.has(file)) images.set(file,await loadImage(file));
    return images.get(file);
  }
  const resident=name=>join(__dirname,'../residents',name+'.png');

  // Reuse one transparent layer for depth cuts. A wall or branch can cover
  // parts of several limbs, without erasing the studio or the foreground cat.
  let layer;
  async function walker(canvas,f,visitor,scale,mask) {
    if(!layer || layer.width!==canvas.width)
      layer=createCanvas(canvas.width,canvas.height);
    const c=layer.getContext('2d');
    c.clearRect(0,0,layer.width,layer.height);
    c.save();
    c.scale(scale,scale);
    if(f) {
      const legs=await image(resident('Steps'));
      for(const step of [f.far,f.near]) sprite(c,legs,route.legs,step);
      sprite(c,await image(resident('Apprentice')),route,f.torso);
      sprite(c,await image(resident('Hair')),route.hair,f.hair);
      sprite(c,await image(resident('Head')),route.heads,f.head);
    }
    if(visitor) sprite(c,await image(join(__dirname,'smith/Smith.png')),smith,visitor);
    c.restore();
    if(mask) {
      c.save();
      c.globalCompositeOperation='destination-in';
      c.drawImage(await image(mask),0,0,layer.width,layer.height);
      c.restore();
    }
    canvas.getContext('2d').drawImage(layer,0,0);
  }

  return async function render(frame) {
    const {panel,time}=frame;
    const market=panel==='Skygarden', scale=market?2:1;
    if(!Number.isFinite(time)) throw Error('Missing snapshot time');
    if(!panels.has(panel)) panels.set(panel,market?await makeScene():await makeStreet(panel));
    const canvas=panels.get(panel)(time%(panel==='East'?eastPeriod:duration));
    const c=canvas.getContext('2d');
    if(market) {
      c.save();
      c.scale(scale,scale);
      if(frame.smith) sprite(c,await image(join(__dirname,'smith/Smith.png')),smith,frame.smith);
      c.drawImage(await image(resident('StepsStone')),450,738,120,100);
      if(frame.tray) {
        const {x,y,width,height}=route.tray;
        c.drawImage(await image(resident('Loaves')),x,y,width,height);
      }
      c.restore();
    }
    const visitor=market?null:frame.smith;
    if(frame.apprentice || visitor) {
      const mask=frame.mask?resolve(frame.mask):market?resident('MarketMask'):null;
      await walker(canvas,frame.apprentice,visitor,scale,mask);
    }
    if(market && frame.cat) {
      c.save();
      c.scale(scale,scale);
      sprite(c,await image(join(__dirname,'calico/Calico.png')),cat,frame.cat);
      c.restore();
    }
    return canvas;
  };
}
module.exports={compositor};
