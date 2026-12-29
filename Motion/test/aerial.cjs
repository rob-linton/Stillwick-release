'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const assert=require('node:assert/strict');
const sky=require('../effects/aerial/sky.cjs');
const terrace=require('../effects/aerial/terrace.cjs');
const shrine=require('../effects/aerial/shrine.cjs');
const flight=require('../effects/post/flight.cjs');

module.exports=function aerial(){
  // Check the distant panels in isolation. Per-panel water or birds
  // elsewhere in the frame could otherwise hide a stationary sky.
  const canvas=createCanvas(1942,310),c=canvas.getContext('2d');
  function layer(t,panel){
    c.clearRect(0,0,canvas.width,canvas.height);
    sky(c,t,panel);
    return Buffer.from(canvas.data());
  }
  for(const panel of ['Skygarden','East','West']){
    const first=layer(0,panel);
    assert(!first.equals(layer(.65,panel)),panel+' island is static');
    for(const t of [0,5,10,15,20,25,30,35,40]){
      const pixels=layer(t,panel);
      const edge=canvas.width*4*4;
      assert(!pixels.subarray(0,edge).some(Boolean) && !pixels.subarray(-edge).some(Boolean),
        panel+' island crosses its sky margin at '+t);
    }
    assert(first.equals(layer(45,panel)),panel+' island loop or seek mismatch');
  }

  // Follow the wing tips under the crystal through the entire crossing.
  const window=createCanvas(66,94),brush=window.getContext('2d');
  brush.translate(-914,-163);
  const draw=(paint,t)=>{
    brush.clearRect(914,163,66,94);
    paint(brush,t);
    return window.data();
  };
  // Draw only solid masonry. The opaque highlight in the surrounding
  // vapour can legitimately pass behind the wings.
  const base=Buffer.from(draw(c=>{
    c.save();
    c.translate(shrine.x,shrine.y); c.scale(shrine.scale,shrine.scale*shrine.foundation);
    terrace(c,'shrine');
    c.restore();
  },0));
  for(let n=9*24;n<=14*24;n++){
    const boat=draw(flight,n/24);
    for(let i=3;i<boat.length;i+=4){
      if(boat[i]>160) assert(base[i]<160,'Post boat hit the shrine at frame '+n);
    }
  }
  console.log('Floating gardens, sky margins and post boat clearance verified');
};
