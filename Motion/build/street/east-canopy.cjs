'use strict';
const {createCanvas}=require('@napi-rs/canvas');

// The outermost leaves at the eastern approach sit against clear blue sky.
// Lift that fringe once from the reduced painting, including the tiny gaps
// between the leaves. Keep it registered to whole movie pixels on playback.
module.exports=function eastCanopy(painting){
  const x=520,w=400,h=132;
  const layer=createCanvas(w,h), brush=layer.getContext('2d');
  brush.drawImage(painting,-x,0);
  const patch=brush.getImageData(0,0,w,h);
  const rgba=patch.data;
  for(let i=0;i<rgba.length;i+=4){
    const blue=rgba[i+2]-Math.max(rgba[i],rgba[i+1]);
    rgba[i+3]=4*(36-blue);
  }
  brush.putImageData(patch,0,0);
  return c=>{
    c.save();
    c.resetTransform();
    c.drawImage(layer,x,0);
    c.restore();
  };
};
