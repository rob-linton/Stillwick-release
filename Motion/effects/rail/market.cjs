'use strict';
const { marketRun } = require('./timetable.cjs');
const { drawCar } = require('./car.cjs');

// Seconds, rail contact in the original painting, projected carriage height.
// The line bends away from the balcony and doubles back behind the two piers.
const route = [
  [0,1254,333,27], [1.3,1196,348,26], [2.5,1146,361.2,24.5],
  [4,1090,378.2,22], [5.35,1046,394.4,20], [6.35,1021,408,18],
  [7.15,1010,417,16.6], [7.65,1007.5,424,15.8], [8.3,1011.5,431,15],
  [9.3,1028,435,14], [10.55,1058,442,13.2], [12.4,1099,449,12.3],
  [14.4,1140,454,11.6], [17.7,1204,460,10.9]
];

function sample(t) {
  const i = route.findIndex(p => p[0] >= t);
  if (i < 1) return route[i === 0 ? 0 : route.length-1].slice(1);
  const a=route[Math.max(0,i-2)], b=route[i-1], c=route[i], d=route[Math.min(i+1,route.length-1)];
  const dt = c[0]-b[0], u = (t-b[0])/dt;
  return [1,2,3].map(k => {
    const p = dt*(c[k]-a[k])/(c[0]-a[0]);
    const q = dt*(d[k]-b[k])/(d[0]-b[0]);
    return b[k] + (c[k]-b[k])*u*u*(3-2*u) + u*(1-u)*((1-u)*p-u*q);
  });
}

function openings(c) {
  // Near rail, under the station floor and its curved timber brace.
  c.beginPath();
  c.moveTo(970,326); c.lineTo(1134,326); c.lineTo(1142,328); c.lineTo(1150,322);
  c.lineTo(1168,322); c.quadraticCurveTo(1185,331,1194,344);
  c.bezierCurveTo(1134,362,1064,381,1028,403);
  c.quadraticCurveTo(1005,415,1004,427);
  c.lineTo(970,439); c.closePath();
  // Windows between the piers. The pagoda spire rises in front of the far rail.
  c.moveTo(1027,430); c.lineTo(1039,423); c.lineTo(1049,436);
  c.lineTo(1049,441); c.lineTo(1028,435); c.closePath();
  c.moveTo(1064,435); c.lineTo(1076,416); c.lineTo(1154,410);
  c.lineTo(1154,456); c.lineTo(1143,455); c.lineTo(1133,444);
  c.lineTo(1130,425); c.lineTo(1128,443); c.lineTo(1121,452);
  c.lineTo(1064,443); c.closePath();
  c.moveTo(1169,421); c.lineTo(1186,421); c.lineTo(1174,458);
  c.lineTo(1169,458); c.closePath();
  c.clip();
}

module.exports = function skyTram(c,t) {
  const run = marketRun(t,route.at(-1)[0]);
  if (!run) return;
  const { time, returning } = run;
  const [x,y,h] = sample(time);
  const [ax,ay] = sample(time-.4), [bx,by] = sample(time+.4);
  // Project the longitudinal axis and cab width separately. At the apex the
  // carriage is end-on, so the lamp stays centred as the visible flank changes.
  const dx = bx-ax, dy = by-ay;
  const side = Math.min(2.36*h,1.8*Math.abs(dx));
  const width = Math.hypot(.85*h,side);
  const slope = dx*dy / (dx*dx + (.86*dy)**2);
  const facing = (dx < 0) !== returning ? 1 : -1;
  c.save();
  openings(c);
  // Keep the window uprights vertical while the axles follow the track.
  c.transform(facing, facing*slope, 0, 1, x, y);
  drawCar(c,width,h,'market');
  c.restore();
};
