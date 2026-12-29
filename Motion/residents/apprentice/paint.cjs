'use strict';
const { Path2D } = require('@napi-rs/canvas');
const { gradient, disk, line } = require('../../effects/brass.cjs');
const ink = '#281f33', sun = '#ffda86', cream = '#fff2ce';
function shape(c,path,fill,edge=ink,width=1.2) {
  const p = new Path2D(path);
  if (fill) { c.fillStyle=fill; c.fill(p); }
  if (edge) { c.strokeStyle=edge; c.lineWidth=width; c.stroke(p); }
}
function oval(c,x,y,w,h,fill,angle=0) {
  c.beginPath();
  c.ellipse(x,y,w,h,angle,0,Math.PI*2);
  c.fillStyle=fill; c.fill();
}
function rod(c,x,y,u,v,w,colour,edge=ink) {
  line(c,x,y,u,v,w+2.1,edge);
  line(c,x,y,u,v,w,colour);
}
// Link two known joints, rotating a local downward-pointing limb into place.
function bone(c,from,to,draw) {
  const dx=to.x-from.x,dy=to.y-from.y;
  c.save(); c.translate(from.x,from.y); c.rotate(Math.atan2(-dx,dy));
  draw(Math.hypot(dx,dy));
  c.restore();
}
module.exports={ shape, oval, rod, bone, gradient, disk, line, ink, sun, cream };
