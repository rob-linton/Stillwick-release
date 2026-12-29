'use strict';
const { grade } = require('./east-track.cjs');

// The ends of the run are out of sight behind the roofs. Sample distance
// along the rail once, allowing a little more travel time over the crest.
const start=400, end=1225;
const travel=[0];
for (let x=start; x<end; x++) {
  const segment=Math.hypot(1,grade(x+1)-grade(x));
  const ease=1+.14*Math.exp(-(((x-1040)/90)**2));
  travel.push(travel.at(-1)+segment*ease);
}

function position(u) {
  const distance=(u-.012*Math.sin(2*Math.PI*u))*travel.at(-1);
  const i=travel.findIndex(value => value>=distance);
  if (i<1) return i===0 ? start : end;
  return start+i-1+(distance-travel[i-1])/(travel[i]-travel[i-1]);
}

function pose(fraction,returning) {
  const x=position(returning ? fraction : 1-fraction);
  const height=36-7*(x-start)/(end-start), length=2.7*height;
  // Both axles sit on the curve. Solve for their projected separation so
  // that tilting the car preserves its wheelbase and window proportions.
  const halfBase=.31*length;
  let reach=halfBase;
  for (let i=0;i<5;i++) {
    const slope=(grade(x+reach)-grade(x-reach))/(2*reach);
    reach=halfBase/Math.hypot(1,slope);
  }
  const a=grade(x-reach), b=grade(x+reach);
  return { x, y:(a+b)/2, angle:Math.atan2(b-a,2*reach), length, height };
}

module.exports = { pose };
