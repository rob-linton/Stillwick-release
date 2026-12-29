'use strict';
const current = require('./current.cjs');
const westTram = require('./rail/west.cjs');
const fish = require('./fish.cjs');
const { plume } = require('./steam.cjs');
const { TAU, gold, gradient, disk, line, arc, hub, rivet } = require('./brass.cjs');
const fract = x => x - Math.floor(x);

// Turn the six spokes inside the clockmaker's painted brass rim.
function flywheel(c, phase) {
  c.save();
  c.translate(84, 541);
  c.scale(.92, 1);
  c.lineCap = 'round';
  const a = TAU * 8 * phase;
  const metal = gradient(c, -5, -21, 3, 21, gold);
  disk(c, 0, 0, 22.1, gradient(c, 0, -22, 0, 22, ['#211c21','#5b3823','#2e1e19']), '#764321');
  line(c, -4, -21, -5, 21, 3, '#99602c');
  line(c, -5, -21, -6, 21, .9, '#ffd481');
  for (let i = 0; i < 6; i++) {
    const angle = a + TAU * i / 6;
    const x = 21 * Math.cos(angle), y = 21 * Math.sin(angle);
    line(c, -1, 1, x-1, y+1, 4.5, '#39211c');
    line(c, 0, 0, x, y, 3.6, metal);
    line(c, -.6, -.7, x-.6, y-.7, 1, '#fff0a5');
  }
  arc(c, 0, 0, 21.9, 0, TAU, 2, metal);
  arc(c, 0, 0, 22.2, 3.65, 4.9, 1.2, '#fff9c4');
  arc(c, 0, 0, 16.5, a-.43, a+.43, 5, metal);
  rivet(c, 16.5*Math.cos(a), 16.5*Math.sin(a), 1.7);
  hub(c, 0, 0, 6.4);
  c.restore();
}

// The post tower's lens passes behind the individual panes.
function beacon(c, phase) {
  const sweep = fract(phase * 4 + .18);
  if (sweep >= .52) return;
  const u = sweep / .52;
  const x = 452 + 166 * u;
  c.save();
  c.beginPath();
  for (const [left, width, top] of [[471,10,130],[486,9,125],[500,13,121],
    [519,11,119],[537,13,119],[556,11,122],[572,10,126],[587,8,131]]) {
    c.rect(left, top, width, 154-top);
  }
  c.clip();
  c.globalAlpha = .72 * Math.sin(Math.PI*u);
  const glow = c.createRadialGradient(x, 139, 2, x, 139, 33);
  glow.addColorStop(0, '#fffeed');
  glow.addColorStop(.46, '#ffe38dba');
  glow.addColorStop(1, '#ffbd4500');
  c.fillStyle = glow;
  c.fillRect(x-34, 116, 68, 42);
  c.restore();
}

function canal(c, phase) {
  c.save();
  c.beginPath();
  c.moveTo(1307, 642);
  for (const [x,y] of [[1310,634],[1557,610],[1726,595],[1708,645],
    [1665,661],[1612,716],[1480,708],[1468,673],[1420,670],[1397,666],[1377,671],[1322,663]]) c.lineTo(x,y);
  c.closePath();
  c.clip();
  c.lineCap = 'round';
  fish.below(c,'west',phase*45);
  current(c,phase,'west');
  fish.rise(c,'west',phase*45);
  c.restore();
}

module.exports = function west(ctx, t) {
  const phase = fract(t/45);
  plume(ctx, phase*45, 1302, 253, 13, 17, .84, 80);
  westTram(ctx, phase*45);
  flywheel(ctx, phase);
  beacon(ctx, phase);
  canal(ctx, phase);
};
