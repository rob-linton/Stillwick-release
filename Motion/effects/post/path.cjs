'use strict';

// Cubic Hermite interpolation of time, centre, scale and pitch. Match the
// velocity on either side of each waypoint even when they are unevenly timed.
module.exports=function sample(route,t){
  const i=route.findIndex(p=>p[0]>t)-1;
  const a=route[Math.max(0,i-1)], b=route[i], d=route[i+1], e=route[Math.min(i+2,route.length-1)];
  const span=d[0]-b[0],u=(t-b[0])/span;
  return b.slice(1).map((v,index)=>{
    const k=index+1;
    const m=(d[k]-a[k])*span/(d[0]-a[0]),n=(e[k]-b[k])*span/(e[0]-b[0]);
    return v+(d[k]-v)*u*u*(3-2*u)+u*(1-u)*(m*(1-u)-n*u);
  });
};
