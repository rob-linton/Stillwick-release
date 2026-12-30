'use strict';
const {paint,stroke,gradient,ink,pearl}=require('./paint.cjs');
const {mix,tau}=require('./motion.cjs');
const {sin,cos,hypot}=Math;

// Cubic centre line grows a ringed brush. Offsets along its normal make
// the bands wrap over the same curved tail in every pose.
function spine(p,hip,t) {
  const {travel:w,stride,side,tail:f,curl,alert}=p;
  const beat=tau*stride;
  const x0=hip.x-10*side,y0=hip.y;
  const x1=mix(-42*side,-47+sin(beat)*2.4,w);
  const y1=mix(-6,-51,w);
  const x2=mix(-61*side,-59+cos(beat)*3,w);
  const y2=mix(-6-31*alert,-101,w);
  const x3=mix((-70+9*f+6*curl)*side,-85+sin(beat)*5,w);
  const y3=mix(-16-12*f-14*alert,-77+sin(beat-.6)*5,w);
  const u=1-t;
  function at(a,b,c,d) {return u*u*u*a+3*u*u*t*b+3*u*t*t*c+t*t*t*d;}
  return {x:at(x0,x1,x2,x3),y:at(y0,y1,y2,y3)};
}

module.exports=function tail(c,p,hip) {
  if(Math.abs(p.side)<.13) return;
  function coord(t,side,angle=0) {
    const {x,y}=spine(p,hip,t);
    const next=spine(p,hip,t+.001);
    const dx=next.x-x,dy=next.y-y;
    const radius=7.15+sin(t*3.56)*1.67;
    const length=Math.max(.00001,hypot(dx,dy));
    const a=radius*side*cos(angle)/length,b=radius*sin(angle)/length;
    return [x-a*dy+b*dx,y+a*dx+b*dy].join(' ');
  }
  function ribbon(lo,hi,from=-1,to=1) {
    const n=Math.ceil(64*(hi-lo));
    let path='M'+coord(lo,from);
    for(let i=1;i<=n;i++) path+='L'+coord(mix(lo,hi,i/n),from);
    if(hi===1) for(let i=1;i<16;i++) path+='L'+coord(1,from,i*Math.PI/16);
    for(let i=n;i>=0;i--) path+='L'+coord(mix(lo,hi,i/n),to);
    return path+'Z';
  }
  const segments=[
    [0,.43,['#302436','#3a3549','#686279']],
    [.43,.57,['#9e4b3a','#e17232','#ffa443']],
    [.57,.72,['#793139','#b04827','#d05c1b']],
    [.72,.88,['#a64a3c','#f4883c','#ffc875']],
    [.88,1,['#ac98ac','#ffdfbe',pearl]]
  ];
  for(const [a,b,colours] of segments) {
    const start=spine(p,hip,a);
    paint(c,ribbon(Math.max(0,a-.02),b),gradient(c,0,start.y+8,0,start.y-7,colours),null);
  }
  stroke(c,ribbon(0,1),ink,1.63);
  const sun=p.side<0?-.7:.7;
  paint(c,ribbon(.67,.96,sun,.55*sun),'#fffed85e',null);
};
