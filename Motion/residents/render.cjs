'use strict';
// Offline preview and visual checks use exactly the two layers and cel
// coordinates shipped in the Swift bundles. Time is in seconds.
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {join}=require('node:path');
const data=require('./Delivery.json');
async function renderer(){
  const [art,mask,bread]=await Promise.all(['Apprentice','MarketMask','Loaves'].map(x=>loadImage(join(__dirname,x+'.png'))));
  const layer=createCanvas(mask.width,mask.height), c=layer.getContext('2d');
  const {width,height,columns,rows,foot,frames,fps}=data;
  const w=art.width/columns,h=art.height/rows;
  return function render(t,rest=false){
    const f=frames[Math.floor(t*fps)%frames.length],cell=rest?f.rest:f.cell;
    c.clearRect(0,0,mask.width,mask.height);
    const a=data.tray, clock=t%(frames.length/fps);
    if(clock>=a.arrives && clock<a.clears) {
      c.save(); c.globalAlpha=Math.min(1,(a.clears-clock)*2);
      c.drawImage(bread,a.x,a.y,a.width,a.height); c.restore();
    }
    c.save(); c.translate(f.x,f.y); c.scale(f.size*f.facing/160,f.size/160);
    c.drawImage(art,cell%columns*w,Math.floor(cell/columns)*h,w,h,-width/2,-foot,width,height);
    c.restore();
    c.save(); c.globalCompositeOperation='destination-in'; c.drawImage(mask,0,0);c.restore();
    return layer;
  };
}
module.exports={renderer};
