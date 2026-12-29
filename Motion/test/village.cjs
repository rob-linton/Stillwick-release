'use strict';
const assert=require('node:assert/strict');
const {createCanvas}=require('@napi-rs/canvas');
const flight=require('../effects/post/flight.cjs');
const bakery=require('../effects/village/bakery.cjs');
const bunting=require('../effects/village/bunting.cjs');

module.exports=function checkVillage(){
  const c=createCanvas(1585,992).getContext('2d');
  function at(draw,time,panel) {
    c.clearRect(0,0,c.canvas.width,c.canvas.height);
    draw(c,time,panel);
    return (x,y,w,h)=>Buffer.from(c.getImageData(x,y,w,h).data);
  }
  // The skiff enters through the top of the picture, then clears the
  // walkway before it is hidden by the roof. Leave the sky empty for a while.
  for(const [time,x,y] of [[0,793,75],[6,815,192],[11,928,263],[15,1035,220]]){
    const crop=at(flight,time);
    assert(crop(x-15,y-8,30,16).some(Boolean),'Missing post boat at '+time);
    assert(!crop(0,285,1585,707).some(Boolean),'Flight crossed the walkway at '+time);
  }
  assert(!at(flight,19.95)(0,0,1585,992).some(Boolean),'Post boat visible after departure');
  assert(!at(flight,32)(0,0,1585,992).some(Boolean),'Missing pause between flights');

  const plaque=[72,511,93,40],bracket=[170,467,11,49];
  const start=at(bakery,0),pendant=start(...plaque),support=start(...bracket);
  const moved=at(bakery,.65);
  assert(support.equals(moved(...bracket)) && !pendant.equals(moved(...plaque)),
    'Only the pendant and chains should swing');
  for(const [panel,...rect] of [['Skygarden',646,405,340,83],['East',352,398,228,84],['West',208,302,204,89]]) {
    const first=at(bunting,0,panel)(...rect);
    assert(!first.equals(at(bunting,.65,panel)(...rect)),panel+' pennants are still');
    assert(first.equals(at(bunting,45,panel)(...rect)),panel+' pennants drifted');
  }
  console.log('Post boat passage, hanging sign and all three pennant lines verified');
};
