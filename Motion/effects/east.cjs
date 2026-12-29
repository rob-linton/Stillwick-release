'use strict';
const eastTram = require('./rail/east.cjs');
const current = require('./current.cjs');
const fish = require('./fish.cjs');
// The baths, the glasshouse and the little landing on the 1942 × 809 east bank.
const { plume } = require('./steam.cjs');
const { TAU, line } = require('./brass.cjs');
const seed = i => {
  const n = 412.7 * Math.sin(i * 103.39 + 12.1);
  return n - Math.floor(n);
};

function glow(c, x, y, r, colour, strength) {
  const light = c.createRadialGradient(x,y,0,x,y,r);
  light.addColorStop(0,colour);
  light.addColorStop(1,colour+'00');
  c.fillStyle = light;
  c.globalAlpha = strength;
  c.fillRect(x-r,y-r,r*2,r*2);
}

function glint(c, x, y, r, strength) {
  if (strength < .04) return;
  glow(c,x,y,r*1.55,'#ffefab',strength*.62);
  c.globalAlpha = strength;
  line(c,x-r,y,x+r,y,1.35,'#fffce1');
  line(c,x,y-r*.74,x,y+r*.74,.94,'#ffffff');
}

function canal(c, time) {
  const q = TAU*time/45;
  // Clip around the mooring, gangway, quay posts and overhanging flowers.
  c.save();
  c.beginPath();
  c.moveTo(537,567);
  for (const [x,y] of [
    [738,554],[743,578],[788,590],[858,595],[884,616],[1040,618],
    [1200,622],[1328,625],[1440,618],[1470,606],[1526,605],[1510,629],
    [1516,679],[1481,698],[1360,710],[1210,711],[1030,697],[860,676],
    [850,643],[815,644],[812,651],[742,641],[730,595],[699,597],
    [693,607],[610,584],[589,568],[560,575]
  ]) c.lineTo(x,y);
  c.closePath();
  c.clip();
  fish.below(c,'east',time);
  current(c,time/45,'east');
  // The boat's wake and the reflected pilings move with the same swell.
  for (const x of [900,949,977,1008,1325,1374,1405,1430]) {
    for (let i=0; i<9; i++) {
      const a = q*8 + x*.04 - i*.88;
      const u = x + 5*Math.sin(a);
      const y = 627 + i*5.2 + Math.sin(a)*1.8;
      c.globalAlpha = (.34+.26*Math.cos(a))*(1-i*.075);
      line(c,u-4,y,u+5,y-.23,1.24,x<1100 ? '#ffc47f' : '#fff5be');
    }
  }
  for (let i=0; i<44; i++) {
    const a = q*(6+i%7) + i*2.4;
    const x = 618+880*seed(i+1560)+4*Math.sin(a);
    const y = 562+136*seed(i+1520);
    glint(c,x,y,2.7+3*seed(i+1604),Math.pow(Math.max(0,Math.cos(a)),15));
  }
  fish.rise(c,'east',time);
  c.restore();
}

function lights(c, q) {
  // A few bright points travel along the copper rims as the steam thins.
  for (const [x,y,offset] of [[1457,128,0],[1521,172,2],[1339,179,4],[1588,229,1]]) {
    const a = 3*q+offset;
    glint(c,x+4*Math.sin(a),y,7.5,.87*Math.pow(Math.max(0,Math.cos(a)),22));
  }
  for (const [x,y] of [[1089,460],[1265,449],[1712,473],[259,454]]) {
    glow(c,x,y,29,'#ffcc54',.24+.09*Math.sin(q*7+x)+.05*Math.sin(q*11+y));
  }
  // Banked coals in the open forge. A few points brighten in a passing draught.
  glow(c,114,599,30,'#f77727',.24+.1*Math.sin(q*13)+.04*Math.cos(q*39));
  for (let i=0; i<14; i++) {
    const x = 89+seed(2050+i)*47;
    const y = 593+seed(2130+i)*13;
    const heat = .5+.5*Math.sin(q*(20+i)+x);
    glow(c,x,y,2.8+heat,'#ff9a39',heat*.83);
  }
}

module.exports = function east(ctx,t) {
  const time = t%45;
  const q = TAU*time/45;
  ctx.save();
  ctx.lineCap = 'round';
  plume(ctx,time,1448,76,13,19,1.43,103);
  plume(ctx,time,1514,76,16,15,1.26,88);
  eastTram(ctx,t);
  canal(ctx,time);
  lights(ctx,q);
  ctx.restore();
};
