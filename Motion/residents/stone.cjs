'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {gradient,shape,line,oval}=require('./apprentice/paint.cjs');

// Two intermediate treads between the café terrace and the towpath.
// The top landing and bottom paving already exist in the painting.
module.exports=function stone(){
  const image=createCanvas(240,200), c=image.getContext('2d');
  c.scale(2,2); c.translate(-450,-738);
  c.lineJoin='round'; c.lineCap='round';
  oval(c,511,816,54,9,'#38203c47',-.2);
  function tread(x,y){
    c.save();c.translate(x,y);
    const edge='#8c6653';
    shape(c,'M-31 11L32 -7L32 5L-29 23Z',
      gradient(c,0,-2,5,15,['#916b55','#d6b798','#817b78']),edge,1);
    shape(c,'M-31 11L-49 0L-49 12L-29 23Z','#91878a',edge,1);
    for(let i=-28;i<31;i+=6){
      const level=11-(i+31)*.29;
      line(c,i,level+3,i+2,level+7,1.5,i%4?'#eccea77f':'#6957504d');
    }
    shape(c,'M-49 1L-49 -2Q-49 -4 -45 -5L10 -17Q13 -18 17 -16L33 -9L33 -4L-29 14Z',
      gradient(c,-4,-6,1,13,['#f8d590','#c69c79','#a3775a']),edge,.87);
    shape(c,'M-49 -2Q-50 -3 -46 -6L10 -18Q13 -19 17 -17L33 -9Q34 -8 32 -7L-28 10Q-31 11 -33 9Z',
      gradient(c,-15,8,24,-11,['#efe6d3','#fff5d8','#fee1a8','#fffbe0']),edge,.85);
    line(c,-30,9,30,-7,1.7,'#fff9db');
    line(c,-29,10,-28,13,1.6,'#fff9db');
    line(c,-19,-10,-14,-9,.82,'#cd9e69');line(c,-14,-9,-10,-5,.75,'#bc9366');
    line(c,-30,-3,-22,-4,1.4,'#eeb57999');
    line(c,14,-10,20,-9,1.3,'#e78f5777');
    line(c,-9,7,0,4.5,1,'#edbb6b');
    c.restore();
  }
  tread(520,802);
  tread(501,781);
  return image;
};
