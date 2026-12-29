'use strict';
const { drawCar } = require('./car.cjs');
const { track, stroke, railing } = require('./west-track.cjs');
const { foreground } = require('./west-trees.cjs');
const platform = require('./west-station.cjs');
const { westStop } = require('./timetable.cjs');

function position(t) {
  const stop = westStop(t);
  if (!stop) return 1822;
  return stop.approach != null ? 1192+630*stop.approach : 1192-332*stop.departure;
}

function carriage(c,x) {
  const turn=Math.min(1,Math.max(0,(1100-x)/178));
  const distance=Math.max(0,(x-1192)/650);
  const size=1-.465*distance-.35*turn*turn;
  const length=212*size*(1-.39*turn*turn), height=109*size;
  // Join wheel contacts with a chord. The rigid body does not bend at the crest.
  const axle=.31*length;
  const a=track(x-axle), b=track(x+axle);
  c.save();
  c.translate(x,(a+b)/2-2.8);
  c.rotate(Math.atan2(b-a,2*axle));
  drawCar(c,length,height,'west');
  c.restore();
}

module.exports = function westTram(c,t) {
  c.save();
  c.lineCap=c.lineJoin='round';
  platform(c);
  // Retain the painted lantern on the left, shop and branches on the right.
  c.beginPath();
  c.moveTo(944,290);
  for (const [x,y] of [[1704,290],[1704,430],[1738,443],[1738,470],[1724,474],
    [1721,486],[1708,489],[1714,496],[1698,510],[1707,528],[1698,552]]) c.lineTo(x,y);
  for (let x=1698; x>950; x-=5) c.lineTo(x,track(x)+3);
  for (const [x,y] of [[951,466],[951,429],[962,425],[961,419],[944,408]]) c.lineTo(x,y);
  c.closePath();
  c.clip();
  stroke(c,948,1720,x=>track(x)-1,6,'#41332e');
  stroke(c,948,1720,x=>track(x)-3,1.6,'#e9c783');
  // Hold the car offstage between runs so the clipping pass is identical.
  carriage(c,position(t));
  railing(c);
  c.restore();
  foreground(c);
};
