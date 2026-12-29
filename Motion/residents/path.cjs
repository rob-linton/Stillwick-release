'use strict';
const radians=degrees=>degrees*Math.PI/180;
const clamp=u=>Math.min(1,Math.max(0,u));
const smooth=u=>u*u*(3-2*u);
const lerp=(a,b,t)=>a+(b-a)*t;
const delta=(a,b)=>Math.atan2(Math.sin(b-a),Math.cos(b-a));
const blend=(a,b,t)=>a+delta(a,b)*t;
const facing=yaw=>Math.cos(yaw)<-1e-6 ? -1 : 1;

// Interpolate the hips between consecutive placements. One unit of path
// parameter is one step, including the short steps at a bend or on stairs.
function path(points) {
  const last=points.length-1;
  const knots=points.map(([x,y,size,degrees],i)=>{
    const a=points[Math.max(0,i-1)], b=points[Math.min(last,i+1)];
    const tangent=Math.atan2(2.4*(b[1]-a[1]),b[0]-a[0]);
    const yaw=degrees==null?tangent:radians(degrees);
    return {point:[x,y,size],yaw};
  });
  // Average angular speeds on each side of a footprint. At a change of
  // turn direction the slope must go to zero to avoid overshooting.
  function rate(i) {
    if(i<=0 || i>=last) return 0;
    const a=delta(knots[i-1].yaw,knots[i].yaw), b=delta(knots[i].yaw,knots[i+1].yaw);
    return a*b>0 ? 2*a*b/(a+b) : 0;
  }
  function at(u) {
    u=Math.max(0,Math.min(last,u));
    const i=Math.min(Math.floor(u),last-1), t=u-i;
    const a=knots[Math.max(0,i-1)], b=knots[i], e=knots[i+1], d=knots[Math.min(last,i+2)];
    const point=b.point.map((x,k)=>lerp(x,e.point[k],smooth(t))+
      .5*t*(1-t)*((e.point[k]-a.point[k])*(1-t)-(d.point[k]-x)*t));
    const yaw=blend(b.yaw,e.yaw,smooth(t))+t*(1-t)*((1-t)*rate(i)-t*rate(i+1));
    return {point,yaw};
  }
  return {at,last};
}
module.exports={path,clamp,lerp,smooth,radians,delta,blend,facing};
