'use strict';
// A smooth path with an arc-length lookup in strides. A step covers less
// ground on the screen uphill or in the distance than on the near pavement.
function sample(points,u) {
  const i=Math.min(Math.floor(u),points.length-2), t=u-i;
  const a=points[Math.max(0,i-1)], b=points[i], d=points[Math.min(points.length-1,i+2)], e=points[i+1];
  return b.map((x,k)=>x+(e[k]-x)*t*t*(3-2*t)+
    .5*t*(1-t)*((e[k]-a[k])*(1-t)-(d[k]-x)*t));
}
function path(points) {
  const steps=[0], resolution=40;
  let previous=points[0];
  for(let i=1;i<=(points.length-1)*resolution;i++) {
    const p=sample(points,i/resolution);
    const ground=Math.hypot(p[0]-previous[0],2.15*(p[1]-previous[1]));
    steps.push(steps.at(-1)+ground*1.6/p[2]);
    previous=p;
  }
  const length=steps.at(-1);
  function at(distance) {
    const i=steps.findIndex(d=>d>=distance);
    if(i===0) return points[0];
    if(i<0) return points.at(-1);
    const t=(distance-steps[i-1])/(steps[i]-steps[i-1]);
    return sample(points,(i-1+t)/resolution);
  }
  return {length,at};
}
module.exports={path};
