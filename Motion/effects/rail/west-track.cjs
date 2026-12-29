'use strict';
const { line, rivet } = require('../brass.cjs');
const { ink } = require('./west-style.cjs');

// Track heights follow the capstones, with a tighter bend behind the cherry.
function track(x) {
  const d = x - 1094;
  return 450.4 + .022*d + .000242*d*d + .0000055*Math.max(0,-d)**3;
}
const guardRail = x => track(x) - 17.6 + (x-1094)*.009;
function stroke(c, x0, x1, y, weight, colour) {
  c.beginPath();
  c.moveTo(x0,y(x0));
  for (let x=x0+6; x<x1; x+=6) c.lineTo(x,y(x));
  c.lineTo(x1,y(x1));
  c.strokeStyle=colour;
  c.lineWidth=weight;
  c.stroke();
}

function railing(c) {
  // The handrail, stone lip and posts sit in front of both sets of wheels.
  stroke(c,959,1706,x=>track(x)+1.4,4,'#7e5944');
  stroke(c,959,1706,x=>track(x)+2.6,1.9,'#fff0cc');
  stroke(c,957,1706,x=>guardRail(x)*.4+track(x)*.6,2.5,'#64362c');
  stroke(c,957,1706,x=>guardRail(x)*.4+track(x)*.6-.6,1,'#ffa954');
  for (const x of [961,977,998,1030,1068,1093,1135,1199,1253,1305,1362,1401,1438,1478,1516,1551,1597,1627,1655,1680]) {
    const h=guardRail(x), r=3.5-(x-970)*.0014;
    line(c,x,h,x,track(x),r*2,ink);
    line(c,x,h,x,track(x),r*1.4,'#ae5c31');
    line(c,x-1,h+1,x-1,track(x),1.5,'#ffd294');
    rivet(c,x,h-1.6,r);
  }
  stroke(c,955,1706,guardRail,4.6,'#512f29');
  stroke(c,955,1706,x=>guardRail(x)-.4,2.9,'#ba552e');
  stroke(c,955,1706,x=>guardRail(x)-1.45,1.35,'#ffdda0');
}

module.exports = { track, stroke, railing };
