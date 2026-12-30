'use strict';
const {pose,beat,ease}=require('../pose.cjs');
const {mix}=require('../jobs/kitchen.cjs');
const {profile}=require('../../residents/apprentice/profile.cjs');
const {elbow}=require('../arms.cjs');
const legs=require('../legs.cjs');
const carriage=require('../carriage.cjs');
const drape=require('./drape.cjs');
const {sin,cos,PI}=Math;

// Vary the timing, speaking hand, bow and seated carriage independently.
// Positive delay puts a resident's answer a little later in the exchange.
const manner={
  tea:   {delay:1, gesture:.36, bow:.94, relax:1},
  baker: {delay:-1,gesture:.77, bow:.86, relax:2},
  fruit: {delay:-2,gesture:1,   bow:1.14,relax:1},
  post:  {delay:0, gesture:.86, bow:1.09,relax:4},
  fisher:{delay:2, gesture:.55, bow:.82, relax:3},
  elder: {delay:3, gesture:.24, bow:.95, relax:2}
};

function planted(p,side) {
  const shoe=legs.step(p,side),a={x:0,y:0};
  const ankle={...shoe,x:shoe.x-p.shift,y:shoe.y-p.hip};
  const knee=legs.kneeAt(p,a,ankle);
  return {a,ankle,knee};
}
function lips(p) {
  const {r,pitch,yaw}=p;
  const x=profile(yaw).mouth*r.head*(['baker','fisher'].includes(r.key)?1.07:1);
  const y=(r.skirt?-6.1:-5.75)*r.head;
  return {x:p.lean-.7+x*cos(pitch)-y*sin(pitch),y:-r.chin-p.breath+x*sin(pitch)+y*cos(pitch)};
}
function onCup(cup,x,y,angle) {
  const u=cos(cup.angle),v=sin(cup.angle);
  return {x:cup.x+x*u-y*v,y:cup.y+x*v+y*u,angle:angle+cup.angle};
}
function reach(p,arm,destination,amount) {
  const {hand,elbow:joint,side}=arm;
  const angle=hand.angle??Math.atan2(joint.x-hand.x,hand.y-joint.y);
  return elbow(p,side,{x:mix(hand.x,destination.x,amount),
    y:mix(hand.y,destination.y,amount)-10*amount*(1-amount),
    angle:mix(angle,destination.angle,amount)});
}

function performance(r,action,i) {
  const p=pose(r,'stand',0),standing=carriage(p);
  const {delay,gesture,bow,relax}=manner[r.key];
  const s=action==='sit'?i:35, t=action==='sip'?i:0, u=action==='listen'?i:0;
  // Lean to counterbalance the hips before flexing the knees. Ease the
  // weight onto the cushion and allow a little recoil in the shoulders.
  const depth=ease(s,4,27),settle=beat(s,19,27,27,34);
  const tip=beat(s,0,15,22,35), take=ease(s,21,35),lift=beat(t,2,21+delay,28+delay,47);
  const taste=beat(t,20+delay,25+delay,26+delay,29+delay);
  const turn=beat(u,0,9+delay,13+delay,29),nod=beat(u,5+delay,13+delay,13+delay,23+delay);
  const answer=beat(u,9+delay,18+delay,20+delay,35);
  const breadth=sin(PI*u/35)**2, savour=sin(PI*t/47)**2;
  const breathe=.89*breadth+.92*savour;
  const seatDepth={fruit:8,fisher:11.5}[r.key]??13.5;
  Object.assign(p,{
    hip:-93+38*depth+settle,shift:-seatDepth*ease(s,2,25),
    lean:r.bend+9*tip-relax*depth+2*lift-2.65*taste+3.8*nod*bow-1.35*answer,
    breath:breathe-.8*settle+.72*answer, depth, sip:lift, gesture:gesture*answer,
    chair:ease(s,0,17),serve:ease(s,6,18),unload:ease(s,0,11),
    flutter:.54*tip-.51*settle+.25*lift+.25*nod-.14*answer,
    hem:-1.3*tip+2.3*settle-.68*lift-.82*nod+.44*answer,
    sway:-.37*tip+.59*settle+.39*lift-.21*taste+.52*nod-.33*answer,
    yaw:82-16*tip-3*depth+5*lift-16*turn,
    glance:.37*turn,nod:tip+.69*nod+.62*beat(t,0,10,13,21),
    eyes:Math.max(beat(s,7,9,9,12),beat(t,16+delay,21+delay,27+delay,32+delay),
      beat(u,9+delay,11+delay,12+delay,15+delay)),
    smile:.25+.35*depth-.54*lift+.32*answer+.27*beat(t,30,34,36,46),
    pitch:.18*tip+.07*settle-.03*depth+.13*lift-.21*taste+
      .16*nod*bow-.079*answer+.084*beat(t,0,11,11,18),
    // Close each steam cycle, including the phase advance on settling.
    curl:(t/47+u/35+(s-35)/35+delay*.075)*2*PI/.18,
    speaking:beat(u,11+delay,14+delay,15+delay,18+delay)+
      .8*beat(u,18+delay,21+delay,22+delay,25+delay)+.64*beat(u,25+delay,27+delay,27+delay,31+delay)
  });
  p.knees={near:planted(p,1),far:planted(p,-1)};
  if(depth>0) {p.drape=drape.skirt;p.apron=drape.apron;}
  // Lift vertically off the table before drawing the bowl back. A drink
  // uses a second arc with one point on the rim fixed to the moving lip.
  const raise=ease(s,20,32), drink=beat(t,3,19+delay,29+delay,46);
  const rim=lips(p),angle=-.045*take-.11*lift-.36*taste;
  const x=mix(40-p.shift,31+.68*nod,take);
  const y=mix(-91-p.hip,-35-.58*breathe,raise)-12*raise*(1-raise);
  p.cup={x:mix(x,rim.x+9*cos(angle),drink)+15*drink*(1-drink),
    y:mix(y,rim.y+9*sin(angle),drink),angle};
  const far=onCup(p.cup,2.8,9,-1.38),near=onCup(p.cup,-9,8.4,-1.35);
  far.x+=gesture*answer*12.5;
  far.y-=gesture*answer*17;
  far.angle-=gesture*answer*.75;
  p.hands={
    near:reach(p,standing.near,near,ease(s,8,20)),
    far:reach(p,standing.far,far,ease(s,7,20)),
    cargo:standing
  };
  return p;
}
module.exports={performance,manner,lips};
