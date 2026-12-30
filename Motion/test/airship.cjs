'use strict';
const assert=require('node:assert/strict');
const {createCanvas}=require('@napi-rs/canvas');
const sky=require('../effects/aerial/sky.cjs');
const {dispatch,position}=require('../effects/post/dispatch.cjs');

// The distant island's night lamp is above the movie in DayWest.swift.
// Check the whole approach in DayStage points, including the swinging light.
function clearLamp(){
  const {scaleX,scaleY,inset}=require('../build/street/layout.cjs').West;
  const lamp=createCanvas(14,14), c=lamp.getContext('2d');
  c.translate(7-1291-inset/4,7-136);
  c.scale(scaleX/4,scaleY/4);
  for(let i=6*24;i<19*24;i++)dispatch(c,i/24,'West');
  assert(!lamp.data().some(Boolean),'Western flight crossed the island lamp');
}

// The narrow laptop crop of a wing. Compare to the very same sky without
// the ship so drifting fruit trees, sails and waterfalls cannot pass the test.
function visible(panel,t){
  const canvas=createCanvas(1252,240), c=canvas.getContext('2d');
  c.translate(-345,0);
  function frame(draw){
    c.clearRect(345,0,1252,240);
    sky(c,t,panel,draw);
    return Buffer.from(canvas.data());
  }
  const a=frame(), b=frame(dispatch);
  let count=0;
  for(let i=0;i<a.length;i+=4){
    if(a[i]!==b[i] || a[i+1]!==b[i+1])count++;
  }
  return count;
}

module.exports=function airships(){
  clearLamp();
  for(const [panel,period,fps,clear,behind,pause] of [
    ['West',45,24,15,26,0],['East',90,25,0,12,37]
  ]){
    const open=visible(panel,clear);
    assert(open>10000,panel+' airship lost in the laptop crop');
    const glimpse=visible(panel,behind);
    assert(glimpse>0 && glimpse<open/4,panel+' airship should peek through the near island');
    assert.equal(visible(panel,pause),0,panel+' missing break between flights');
    assert.deepEqual(position(0,panel),position(period,panel));
    for(let i=0;i<period*fps;i++){
      const p=position(i/fps,panel), q=position((i+1)/fps,panel);
      if(!p || !q){
        const end=p || q;
        if(end)assert(end.y+137*end.size<0,panel+' visible at a route endpoint');
        continue;
      }
      assert(Math.hypot(p.x-q.x,p.y-q.y)*fps<55,panel+' jump at frame '+i);
      assert(p.y+137*p.size<230,panel+' airship descended into the railway');
    }
  }
  assert(visible('East',48)>6000,'Missing return over the baths');
  assert.equal(position(0,'East').direction,1);
  assert.equal(position(48,'East').direction,-1);
  console.log('Postal flights, island depth, laptop crop and loop continuity passed');
};
