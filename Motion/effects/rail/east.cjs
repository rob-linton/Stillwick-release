'use strict';
const { eastRun } = require('./timetable.cjs');
const { drawCar } = require('./car.cjs');
const pass = require('./east-pass.cjs');
const { drawRail, shadow } = require('./east-track.cjs');
const { pose } = require('./east-motion.cjs');

// The castle roofs and the bathhouse hide opposite ends of the line.
function openings(c) {
  c.beginPath();
  for(const [px,py] of [[453,211],[1175,210],[1170,226],[1160,250],[1142,276],[1128,279],
    [1122,274],[1126,270],[1121,264],[1120,254],[1118,264],[1112,271],[1114,277],
    [1108,285],[1094,293],[1084,296],[1069,299],[1061,297],[1068,318],
    [562,385],[559,351],[548,347],[546,343],[537,347],[530,350],[501,345],[491,355],[453,318]]) c.lineTo(px,py);
  c.closePath(); c.clip();
}

module.exports = function eastTram(c,t) {
  pass(c);
  c.save();
  openings(c);
  drawRail(c);
  const run = eastRun(t);
  if (run) {
    const { x, y, angle, length, height } = pose(run.fraction,run.returning);
    shadow(c,x,length);
    c.translate(x,y);
    c.rotate(angle);
    if (run.returning) c.scale(-1,1);
    c.globalAlpha=.97;
    drawCar(c,length,height,'east');
  }
  c.restore();
};
