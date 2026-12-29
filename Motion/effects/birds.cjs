'use strict';

const {sin, cos, PI, atan2} = Math;
const tau = 2*PI;

// Timed splines through the village. Keys are x, y, apparent size, bank in radians.
// Endpoints beyond the frame make each crossing independent of the loop seam.
const routes = [
  [-2.46,5.35,[[-70,192,.56,.18],[290,148,.73,.52],[619,128,.8,.38],[896,258,.73,-.28],[1285,170,.56,-.48],[1640,103,.41,.15]]],
  [7.6,5.8,[[1640,35,.68,.11],[1265,142,.78,-.33],[925,232,.7,.58],[779,142,.54,.51],[673,-60,.37,.2]]],
  [15.8,4.7,[[-90,545,.94,.08],[379,404,1.18,.45],[865,442,1.29,.18],[1210,283,1.07,-.43],[1460,-90,.66,.05]]],
  [24.1,6.9,[[665,-40,.28,-.17],[776,134,.43,.63],[934,233,.45,.56],[1241,132,.37,-.04],[1635,106,.39,.13]]],
  [34.5,5.7,[[1660,506,.84,.27],[1230,366,1.02,.64],[805,257,1.13,.08],[491,153,.88,-.14],[290,-74,.59,.36]]]
];

// Route, delay, vertical separation and size ratio.
const flights = [
  [0,0,0,1],[0,.38,26,.81],[0,.65,-17,.61],
  [1,0,0,1],[1,.68,-28,.67], [2,0,0,1],
  [3,0,0,1],[3,.32,13,.88],[3,.8,-18,1.04],[3,1.24,19,.8],
  [4,0,0,1],[4,.43,48,.89]
];

function sample(keys,u) {
  const n=keys.length-1, i=Math.min(n-1,Math.floor(u*n)), a=u*n-i;
  return keys[i].map((v,k)=>{
    const w=keys[i+1][k], m=(w-keys[Math.max(i-1,0)][k])/2;
    const p=(keys[Math.min(n,i+2)][k]-v)/2;
    return v + a*(m + a*(3*(w-v)-2*m-p + a*(2*(v-w)+m+p)));
  });
}

function wash(c,color) { c.fillStyle=color; c.fill(); }
function wing(c,side,beat,stroke,bank) {
  const rear=side<0;
  // A hinged wing, with wrist and outer primaries trailing the inner stroke.
  const shoulder=bank*side + stroke*.84*sin(beat);
  const fingers=bank*side + stroke*1.04*sin(beat-.68);
  const depth=-.67*side;
  const elbow=-10.3*(sin(shoulder)+depth*cos(shoulder));
  const tip=elbow-15.8*(sin(fingers)+depth*cos(fingers));
  const sweep= -15.4 + side*2.1 - 5*stroke*cos(beat-.3) - 3.6*cos(fingers);
  const w=(rear?-1:1);
  c.beginPath();
  c.moveTo(2,-1);
  c.quadraticCurveTo(2.9,elbow*.63,-1,elbow);
  c.quadraticCurveTo(sweep*.36,elbow+.76*(tip-elbow),sweep,tip);
  c.lineTo(sweep*.66, tip*.72+elbow*.28-1.7*w);
  c.lineTo(sweep*.76, tip*.77+elbow*.23-1.7*w);
  c.quadraticCurveTo(-6.8,elbow*.92,-7.2,elbow-3.2*w);
  c.quadraticCurveTo(-5.8,elbow*.52,-5.4,-1);
  c.closePath();
  wash(c,rear?'#25324a':'#142435');
  c.beginPath(); c.moveTo(1,-1); c.quadraticCurveTo(.7,elbow*.71,-2.5,elbow);
  c.quadraticCurveTo(-6,elbow*.84+tip*.16,sweep*.78,tip*.85+elbow*.15);
  c.quadraticCurveTo(-1.5,elbow,-4,-1);
  wash(c,rear?'#475474':'#35516c');
}

function swallow(c,beat,stroke,bank) {
  const tail=3+Math.abs(bank)*5;
  c.beginPath(); c.moveTo(-8,-1.4);
  c.quadraticCurveTo(-14,-1,-24,-tail);
  c.lineTo(-15,.1); c.lineTo(-25,tail+.8);
  c.quadraticCurveTo(-17,3,-9,1.9); c.closePath(); wash(c,'#192739');
  wing(c,-1,beat,stroke,bank);
  c.beginPath(); c.moveTo(-14,.6); c.bezierCurveTo(-5,-4.3,-2,-3.8,3.9,-3.2);
  c.quadraticCurveTo(8.4,-4.9,10,-1.1); c.lineTo(13,.1); c.lineTo(9,.72);
  c.bezierCurveTo(5.8,5.6,-3,4.9,-14,.6); wash(c,'#172637');
  c.beginPath(); c.moveTo(-11,.6); c.quadraticCurveTo(-3,1.8,4.5,.7);
  c.lineTo(6.6,2); c.quadraticCurveTo(.9,6.5,-11,.6); wash(c,'#fff2d4');
  c.beginPath(); c.moveTo(5,-.3); c.lineTo(9.7,-.9); c.lineTo(7.8,1.8);
  c.lineTo(4.8,2); wash(c,'#d17148');
  c.beginPath(); c.arc(7.4,-1.7,.48,0,tau); wash(c,'#fff5da');
  wing(c,1,beat,stroke,bank);
}
module.exports=function birds(c,t) {
  flights.forEach(([id,delay,dy,ratio],i)=>{
    const [start,duration,keys]=routes[id];
    const elapsed=((t-start-delay)%45+45)%45;
    if(elapsed>=duration) return;
    const u=elapsed/duration;
    const [x,y,s,bank]=sample(keys,u);
    const [bx,by]=sample(keys,Math.min(1,u+.002));
    const facing=bx>x?1:-1;
    const beat=tau*(3.8+.38*sin(i*12.1))*elapsed+i;
    const stroke=.12+.88*Math.min(1,Math.max(0,.47+1.45*cos(3.48*elapsed+i*.9)));
    c.save();
    c.translate(x,y+dy+6*sin(elapsed*3+i*5)+s*stroke*1.05*sin(beat-.7));
    c.scale(facing*s*ratio,s*ratio);
    c.rotate(atan2(by-y,Math.abs(bx-x)));
    swallow(c,beat,stroke,bank+.11*sin(elapsed*2.2+i));
    c.restore();
  });
};
