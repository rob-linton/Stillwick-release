'use strict';
const assert = require('node:assert/strict');
const { createCanvas } = require('@napi-rs/canvas');
const { eastRun } = require('../effects/rail/timetable.cjs');
const { grade } = require('../effects/rail/east-track.cjs');
const { pose } = require('../effects/rail/east-motion.cjs');

function checkEastRide() {
  const fps=25, frames=90*fps;
  let previous, aspect, previousStep, previousPitch;
  for (let i=0; i<frames; i++) {
    const t=i/fps;
    const run=eastRun(t);
    const uphill=t>=2.5 && t<30.5;
    const downhill=t>=43.5 && t<72.5;
    const at='East tram at '+t.toFixed(3)+'s';
    assert.equal(Boolean(run),downhill || uphill,at+' timetable');
    if (!run) {
      previous=previousStep=previousPitch=undefined;
      continue;
    }
    assert.equal(run.returning,uphill,at+' direction');
    assert(run.fraction>=0 && run.fraction<1,at+' route fraction');

    const current=pose(run.fraction,run.returning);
    const { x,y,angle,length,height }=current;
    assert(length>0 && height>0,at+' dimensions');
    // The carriage recedes into the distance, keeping the same proportions.
    aspect ??= length/height;
    assert(Math.abs(length/height-aspect)<1e-9,at+' carriage changed aspect ratio');
    // drawCar puts the axle centres at 19% and 81% of the carriage length.
    for (const offset of [-.31*length,.31*length]) {
      const rail=grade(x+offset*Math.cos(angle));
      const error=Math.abs(y+offset*Math.sin(angle)-rail);
      assert(error<.1,at+' wheel offset '+offset+' missed rail by '+error+'px');
    }
    if (previous) {
      assert(Math.abs(height-previous.height)<.05,at+' abrupt change in apparent size');
      const pitch=(angle-previous.angle)*180/Math.PI;
      const step=Math.hypot(x-previous.x,y-previous.y);
      assert(step*1440/809 < 2.5,at+' advanced more than 2.5 ultrawide pixels');
      assert(Math.abs(pitch)<.8,at+' pitch changed by '+pitch+' degrees in one frame');
      if (previousStep!==undefined) {
        assert(Math.abs(step-previousStep)<.03,at+' abrupt change in speed');
        assert(Math.abs(pitch-previousPitch)<.04,at+' abrupt change in tilt rate');
      }
      previousStep=step;
      previousPitch=pitch;
      assert((x-previous.x)*(uphill?1:-1)>0,at+' stopped or reversed between stations');
    }
    previous=current;
  }
  console.log('Both East rides, wheel contact, proportions and pitch verified over 90s at 25 fps');
}

// Measure the changing silhouette against a frame with a clear track. A
// moving bird or a flashing lamp must not stand in for the carriage moving.
function carriage(id,x,y,w,h,empty,duration=45) {
  const draw = require('../effects/rail/'+id+'.cjs');
  function frame(t) {
    const canvas = createCanvas(w,h);
    const c = canvas.getContext('2d');
    c.translate(-x,-y);
    draw(c,t);
    return Buffer.from(canvas.data());
  }
  const background = frame(empty);
  assert(frame(0).equals(frame(duration)),id+' tram fails to loop');
  return t => {
    const pixels=frame(t);
    let sum=0, count=0;
    for (let i=0; i<pixels.length; i+=4) {
      let distance=0;
      for (let k=i;k<i+4;k++) distance+=Math.abs(pixels[k]-background[k]);
      if (distance>80) { sum+=x+(i/4)%w; count++; }
    }
    return count>25 ? sum/count : null;
  };
}

module.exports = function checkTrams() {
  checkEastRide();
  const east=carriage('east',406,215,798,181,0,90);
  const west=carriage('west',936,275,825,317,10);
  const market=carriage('market',972,286,256,192,16);
  for (const [car,from,to,direction] of [
    [east,12,18,1],[east,54,60,-1],[west,16,20,-1],[west,28,31,-1],
    [market,0,2,-1],[market,30,33,1]
  ]) {
    const a=car(from), b=car(to);
    assert(a!==null && b!==null && (b-a)*direction>30,'Tram travel at '+from+'s');
  }
  assert.equal(west(0),west(1),'Tram should wait at the post office');
  for (const t of [1,37,82,90-1/25]) assert.equal(east(t),null,'Unexpected East tram at '+t+'s');
  assert.equal(west(35),null,'Second gap on the western rail');
  assert.equal(market(37),null,'Second gap at the treehouse');
  console.log('Tram routes, gaps, station stop and loop verified');
};
