'use strict';
// Seconds of first contact with the surface, shared by the film and sound mix.
const landings = [7.5, 19.75, 34.5];
module.exports = { landings };

// Rings spread out in the water plane. The current carries the centre away
// while individual droplets rise and fall under gravity.
function splash(c, x, y, age, size, dx, dy) {
  if (age < 0 || age >= 2.4) return;
  c.save();
  c.translate(x + dx*age, y + dy*age);
  c.scale(size,size);
  c.lineCap='round';
  for (let i=0; i<3; i++) {
    const t=(age-i*.16)/2.05;
    if (t<=0 || t>=1) continue;
    const r=4+53*Math.sqrt(t);
    c.globalAlpha=(1-t)**2;
    c.lineWidth=(1.8-.35*i)*(1-.5*t);
    for (let j=0; j<2; j++) {
      c.beginPath();
      c.ellipse(0,0,r,r*.23,0,j*Math.PI+.12+.5*t,(j+1)*Math.PI-.13);
      c.strokeStyle=j?'#a5f9ff':'#ffffff';
      c.stroke();
    }
  }
  for (let i=0; i<25; i++) {
    const u=age/(.25+.28*((i*13)%25)/25);
    if (u>1) continue;
    const vx=28*Math.cos(i*2.4);
    const h=5+(i*7)%17;
    const px=vx*(.16+u), py=-4*h*u*(1-u)+4*u*Math.sin(i*2.4);
    c.globalAlpha=1-u*u;
    c.fillStyle=i%3?'#fffef4':'#9eeaff';
    c.beginPath();
    c.ellipse(px,py,.78+i%3*.27,1.3+1.8*Math.abs(2*u-1),.45*vx/28*(1-2*u),0,2*Math.PI);
    c.fill();
  }
  c.restore();
}
module.exports.splash = splash;
