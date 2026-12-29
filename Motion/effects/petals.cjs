'use strict';

// Small airborne details follow one breeze. Particles have analytic tracks so
// rendering the final second needs no warm-up or state from previous frames.
const {sin,cos,PI}=Math;
const tau=PI*2;
function seed(n) {
  const v=sin(n*913.81+17.67)*43758.545;
  return v-Math.floor(v);
}
const flights=[];
function gust(start,count,x,y,width,fall,drift,duration,size,leaf) {
  for (let i=0;i<count;i++) {
    const j=flights.length*7;
    flights.push({
      start:start+seed(j)*2.7,
      x:x+width*seed(j+1),y:y+seed(j+2)*32,
      fall:fall*(.81+.38*seed(j+3)),drift:drift*(.84+.32*seed(j+4)),
      duration:duration*(.85+.30*seed(j+5)),
      size:size*(.68+.64*seed(j+6)),angle:tau*seed(j+7),leaf
    });
  }
}
for (const t of [-3,13,28]) gust(t,8,855,68,175,236,327,7.6,3.2,false);
for (const t of [-6.1,4.6,19,29.7]) gust(t,6,395,331,111,432,722,10.2,6.2,false);
for (const t of [-4,9.1,22,33.7]) gust(t,3,-70,157,125,510,886,9.7,7.3,true);
for (const t of [2.7,18.6,36]) gust(t,3,1045,2,173,485,481,7.1,6.5,true);
gust(11,3,35,345,30,618,923,7.4,12,true);
gust(31,5,395,400,100,569,864,8.6,10.4,false);

function flake(c,leaf) {
  c.beginPath();c.moveTo(-1,0);
  c.bezierCurveTo(-.37,-.34,.13,-.79,1,-.21);
  if(!leaf) {c.lineTo(.77,-.02);c.lineTo(.95,.13)}
  c.bezierCurveTo(.38,.59,-.15,.7,-1,0);
  c.fillStyle=leaf?'#7eaa28':'#ea90a5'; c.fill();
  c.beginPath(); c.moveTo(-.95,0); c.bezierCurveTo(-.27,-.49,.31,-.61,.94,-.18);
  c.quadraticCurveTo(.41,.04,-.95,0);
  c.fillStyle=leaf?'#d8ec56':'#fff2ec'; c.fill();
}
module.exports=function petals(c,t) {
  const breeze=sin(tau*t/9)+.6*sin(tau*t*11/45);
  for(const p of flights) {
    const age=((t-p.start)%45+45)%45;
    const u=age/p.duration;
    if(u>=1) continue;
    const phase=p.angle+age*2.26;
    const x=p.x+p.drift*u+12*breeze+15*sin(phase);
    const y=p.y+p.fall*u+9*cos(phase*1.22)+7*sin(phase*.66);
    const taper=Math.min(1,u*8,(1-u)*5);
    c.save();
    c.globalAlpha=.94*taper;
    c.translate(x,y);
    c.rotate(.41+.84*cos(phase)+.44*sin(age*5+p.angle));
    c.scale(p.size,p.size*sin(age*3.64+p.angle));
    flake(c,p.leaf);
    c.restore();
  }
};
module.exports.flake = flake;
