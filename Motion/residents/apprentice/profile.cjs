'use strict';
const {clamp,smooth}=require('../path.cjs');
const ease=(v,a,b)=>smooth(clamp((v-a)/(b-a)));

// Head turn in degrees, near temple, chin, near eye centre and span,
// far eye centre and span, nose tip and centre of the mouth. The far
// eye leaves the silhouette before the nose reaches full profile.
const views=[
  [  0,-13.2,  0,  -6,   1,    6,   1,    0,    0],
  [ 15,-13,   2.1, -4.1, 1,    8,  .96,  3.1,  2.4],
  [ 32,-12,   4.3, -1.4, 1,   10,  .82,  6.8,  4.9],
  [ 45,-11,   5.9,   .6, 1,   11.6,.59,  9.6,  6.6],
  [ 54, -9.8, 6.9,  2.5,.99,  12.6,.44, 12.3,  7.8],
  [ 62, -8.7, 7.7,  4.2,.96,  13.6,.29, 14.7,  8.8],
  [ 66, -8.1, 8.1,  5.1,.94,  14.3,.12, 15.7,  9.3],
  [ 70, -7.5, 8.5,  5.9,.92,  15,    0, 16.2,  9.7],
  [ 80, -6,   9.2,  7.2,.85,  15,    0, 16.8, 10.3],
  [ 90, -4.1, 9.8,  8.2,.76,  15,    0, 17,   10.8],
  [100, -1.1,10.6,  9.8,.67,  15,    0, 16.8, 11.5],
  [110,  2.4,11.5, 11.4,.54,  15,    0, 16.4, 12.4],
  [118,  5.4,12.3, 12.8,.43,  15,    0, 16.1, 13.4],
  [124,  7.5,12.9, 13.9,.28,  15,    0, 15.8, 14.1],
  [130,  9.3,13.3, 14.9,.12,  15,    0, 15.5, 14.4],
  [140, 11.2,13.8, 15,    0,  15,    0, 14.8, 14.7],
  [154, 12.7,14,   15,    0,  15,    0, 14.6, 14.7],
  [170, 14.7,14,   15,    0,  15,    0, 14.6, 14.7],
  [180, 15,  14,   15,    0,  15,    0, 14.6, 14.7]
];

// Meet each guide drawing with the same angular velocity on either
// side. Zero tangent at an extremum keeps a vanishing eye closed.
function slope(i,n) {
  const prev=views[i-1], here=views[i], next=views[i+1];
  if(!next) return 0;
  const b=(next[n]-here[n])/(next[0]-here[0]);
  if(!prev) return b;
  const a=(here[n]-prev[n])/(here[0]-prev[0]);
  return a*b>0?2*a*b/(a+b):0;
}

function profile(yaw) {
  const angle=clamp(yaw/180)*180;
  const i=Math.max(0,views.findIndex(v=>v[0]>=angle)-1);
  const a=views[i], b=views[i+1], span=b[0]-a[0], t=(angle-a[0])/span;
  const [,temple,chin,x,w,far,fw,nose,mouth]=a.map((v,k)=>
    v+(b[k]-v)*smooth(t)+span*t*(1-t)*((1-t)*slope(i,k)-t*slope(i+1,k)));
  return {temple,chin,x,w,far,fw,nose,mouth,
    turn:ease(angle,43,88),rear:ease(angle,90,150)};
}
module.exports={profile,ease};
