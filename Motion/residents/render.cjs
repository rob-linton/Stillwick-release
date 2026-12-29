'use strict';
// Use the same body, shoe anchors, props and depth changes as Core Animation.
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {join}=require('node:path');
const data=require('./Delivery.json');
async function renderer({residentOnly=false,scale=1}={}){
  if(scale!==1 && scale!==2) throw Error('Use the route or movie resolution');
  const [art,legs,heads,hair,mask,farMask,bread,stone]=await Promise.all(
    ['Apprentice','Steps','Head','Hair','MarketMask','BridgeMask','Loaves','StepsStone']
    .map(name=>loadImage(join(__dirname,name+'.png'))));
  const layer=createCanvas(mask.width*scale,mask.height*scale), c=layer.getContext('2d');
  c.scale(scale,scale);
  const {frames,fps,bridge}=data;
  function sprite(image,sheet,anchor,cell){
    const {width,height,columns,rows,pivot,foot}=sheet;
    const w=image.width/columns,h=image.height/rows;
    c.save();
    c.translate(anchor.x,anchor.y);
    c.scale(anchor.size*anchor.facing/160,anchor.size/160);
    if(anchor.angle) c.rotate(anchor.angle);
    c.drawImage(image,cell%columns*w,Math.floor(cell/columns)*h,w,h,-pivot,-foot,width,height);
    c.restore();
  }
  return function render(t,rest=false){
    const f=frames[Math.floor(t*fps+1e-7)%frames.length];
    c.clearRect(0,0,mask.width,mask.height);
    if(!residentOnly) c.drawImage(stone,450,738,120,100);
    const a=data.tray, clock=t%(frames.length/fps);
    if(!residentOnly && clock>=a.arrives && clock<a.clears) {
      c.save(); c.globalAlpha=Math.min(1,(a.clears-clock)*2);
      c.drawImage(bread,a.x,a.y,a.width,a.height); c.restore();
    }
    for(const leg of [f.far,f.near]) sprite(legs,data.legs,rest?f:leg,rest?leg.rest:leg.cell);
    function piece(image,sheet,p) {
      const anchor=rest?{x:p.restX,y:p.restY,size:f.size,facing:f.facing}:p;
      sprite(image,sheet,anchor,rest?p.rest:p.cell);
    }
    piece(art,data,f.torso);
    piece(hair,data.hair,f.hair);
    piece(heads,data.heads,f.head);
    if(residentOnly) return layer;
    c.save(); c.globalCompositeOperation='destination-in';
    c.drawImage(clock>=bridge.enter && clock<bridge.leave?farMask:mask,0,0);
    c.restore();
    return layer;
  };
}
module.exports={renderer};
