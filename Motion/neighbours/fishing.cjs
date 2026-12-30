'use strict';
const {pose,ease,beat}=require('./pose.cjs');
const {fisher}=require('./cast.cjs');

const clips={cast:48,watch:48,haul:48};
// The working grip, measured up from the sole. The native line uses these
// same marks. The second hand slides onto the upper binding as he lifts.
const ready=[25.42,94,80], watching=[30,107,22];
const packed=ready[2]*Math.PI/180;
const cast=[
  [0,...ready],[7,26,104,65],[12,30,115,61],[17,32,133,94],
  [20,31,137,107],[23,31,136,103],[27,32,124,64],[32,31,103,14],
  [35,31,102,12],[41,30,108,24],[47,...watching],
];
const haul=[
  [0,...watching],[5,31,103,15],[8,31,101,13],[13,33,121,49],
  [17,31,133,74],[22,30,128,70],[27,32,122,63],[32,32,124,72],
  [37,30,117,78],[42,27,101,76],[47,...ready],
];

// Interpolate the drawn keys with continuous velocity and no overshoot at
// the tip of the backswing or at the water. Angles are in degrees here.
function grip(keys,i) {
  const k=keys.findIndex(row=>row[0]>=i);
  if(k===0) return keys[0].slice(1);
  const a=keys[k-1],b=keys[k],dt=b[0]-a[0],u=(i-a[0])/dt;
  function coordinate(j) {
    function tangent(n) {
      if(n===0||n===keys.length-1) return 0;
      const x=keys[n-1],y=keys[n],z=keys[n+1];
      const l=(y[j]-x[j])/(y[0]-x[0]),r=(z[j]-y[j])/(z[0]-y[0]);
      return l*r<=0?0:2*l*r/(l+r);
    }
    return a[j]+(b[j]-a[j])*ease(u)+dt*u*(1-u)*((1-u)*tangent(k-1)-u*tangent(k));
  }
  return [coordinate(1),coordinate(2),coordinate(3)];
}

function fishing(action,index) {
  const p=pose(fisher,'stand',0);
  // Animate the quiet hold on twos. The actual snatch plays on ones.
  const i=action==='watch'?index-index%2:index;
  const c=action==='cast'?i:0, h=action==='haul'?i:0;
  const wait=action==='watch'?Math.sin(i*Math.PI/48)**2:0;
  const raise=beat(c,2,13,14,22), back=beat(c,11,21,22,31);
  const throwOut=beat(c,23,32,34,46), dip=beat(h,0,7,8,16);
  const heave=beat(h,8,17,19,30), land=beat(h,18,28,35,46);
  const watchingWeight=action==='cast'?ease(i,31,47):action==='haul'?1-ease(i,0,9):1;
  const [x,y,degrees]=action==='watch' ? [watching[0]-.8*wait,watching[1]+1.6*wait,watching[2]+1.2*wait]
    : grip(action==='cast'?cast:haul,i);
  p.rod={x,y,angle:degrees*Math.PI/180,
    brace:action==='cast'?ease(i,0,10):action==='haul'?1-ease(i,35,46):1,
    spin:3*Math.PI*2*(ease(c,26,42)-ease(h,15,36))};
  p.lean+=2*watchingWeight+3*raise-11*back+8*throwOut+7*dip-12*heave+3*land-wait;
  p.hip+=watchingWeight+2*raise-back+4*throwOut+4.5*dip-1.2*heave+2.5*land;
  p.breath=.4*watchingWeight+1.3*back-.6*throwOut+heave+wait;
  p.pitch=.14*watchingWeight+.18*beat(c,0,6,8,14)-.08*back+
    .08*throwOut+.17*dip-.06*heave+.19*land-.03*wait;
  p.yaw-=5*watchingWeight+8*raise+9*back+6*heave+15*land+3*wait;
  p.smile+=.15*watchingWeight-.23*back+.42*throwOut-.23*dip+.71*land;
  p.eyes=Math.max(beat(c,3,5,5,8),beat(c,21,23,23,25),beat(h,8,10,10,12),beat(h,37,39,39,41),
    action==='watch'?beat(i,26,30,30,32):0);
  p.hem=5*back-4*throwOut-3*dip+4*heave;
  p.flutter=beat(c,17,25,26,32)-beat(c,28,36,37,46)+beat(h,10,19,20,30)-.42*wait;
  p.sway=.8*back-.9*throwOut+.9*heave-.5*land;
  return p;
}
// Reuse the boundary poses at either end of the loop and the stowed
// drawing at the end of the haul. Every other watch frame is a hold.
function sharedCell(action,i,schedule,cells) {
  if(action==='watch'&&i%2) return cells[i-1];
  if(action!=='cast'&&i===0) return schedule.cast.cells.at(-1);
  if(action==='haul'&&i===clips.haul-1) return schedule.cast.cells[0];
}
module.exports={clips,packed,fishing,sharedCell};
