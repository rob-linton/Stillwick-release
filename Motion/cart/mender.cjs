'use strict';
const legs=require('../neighbours/legs.cjs');
const arms=require('../neighbours/arms.cjs');
const coat=require('../neighbours/coat.cjs');
const head=require('../neighbours/head.cjs');
const {mouth}=require('../neighbours/social/details.cjs');
const {arm,performance}=require('../families/acting.cjs');
const {headpiece}=require('../families/finery.cjs');
const trades=require('../families/trades.cjs');
const family=require('../families/draw.cjs');
const {ease,beat}=require('../neighbours/pose.cjs');
const {carpenter}=require('../families/wardrobe.cjs');
const {shape,lit,ink,rod,line,local,rivet,wash,dye}=require('../neighbours/paint.cjs');
const {sin,cos,PI}=Math;
const mix=(a,b,t)=>a+(b-a)*t;
const counts={stand:1,walk:24,turn:12,kneel:28,reach:20,drive:24,inspect:20};

function pose(action,i) {
  const p=performance(carpenter,'stand',0);
  const t=i/(counts[action]-1),knee=action==='kneel',hand=action==='reach',hit=action==='drive';
  const down=knee?ease(t,.05,.97):1;
  const reach=hand?ease(t,.05,.95):knee?0:1;
  // On exposure 12 the mallet face meets the pin at (+67, -37)
  // relative to the carpenter's mark. Only the head recoils on contact.
  const lift=hit?beat(i,0,8,8,12):0;
  const strike=hit?beat(i,8,12,12,22):0;
  const echo=hit?beat(i,12,14,14,17):0;
  const check=action==='inspect'?beat(i,0,8,12,19):0;
  p.hip+=44*down;
  p.lean+=down*9+8*reach-lift*4+2.4*strike+check*3;
  p.pitch=.37*(knee?ease(t,0,.57):1)-.1*lift+.08*strike-.1*check;
  p.eyes=knee?beat(t,.08,.14,.16,.25):hit?beat(i,10,12,12,15):beat(t,.65,.72,.75,.85);
  p.hem=knee?-3*sin(t*PI):hit?-2*lift:0;
  p.yaw-=check*17;
  p.breath=1.12*lift-.73*strike+.71*check;
  p.sway=-.36*lift-.28*down;
  const rest=arm(p,1),back=arm(p,-1);
  const handAt=(idle,side,x,y)=>arms.elbow(p,side,{
    x:mix(idle.hand.x,x,reach),y:mix(idle.hand.y,y-p.hip,reach)
  });
  const near=handAt(rest,1,32+3*strike-9*lift,-52-19*lift+10*strike-3*echo+1.1*check);
  const far=handAt(back,-1,58,-47-1.7*strike);
  const angle=-.43-.73*lift+.43*strike-.18*echo-.08*check;
  return {p,near,far,down,reach,angle};
}

function kneeling(c,p,side,down) {
  // The forward foot supports the descent. Behind it the heel rises,
  // then the knee takes the weight and the toes come to rest.
  const a={x:0,y:0},front=side===1;
  const roll=front?0:1.24*down;
  const ankle=front?{x:18,y:-8,roll}:{
    x:-18-20*down,y:-8*cos(roll)-15*sin(roll)-6*sin(PI*down),roll
  };
  const b={...ankle,y:ankle.y-p.hip},knee=legs.kneeAt(p,a,b);
  legs.calf(c,p,knee,b);
  legs.trousers(c,p,a,knee);
  legs.shoe(c,p,b);
}

function tool(c,{hand},angle,reach) {
  local(c,hand.x,hand.y,angle,()=>{
    c.scale(reach,reach);
    rod(c,-7,0,27,0,4.2,dye.russet[1]);
    for(let x=-3;x<10;x+=4) line(c,x,-2,x+1.3,2,1,'#fdd586');
    shape(c,'M17 -10H31V10H17L19 5V-5Z',wash(c,'umber',12,-10),ink,1.45);
    shape(c,'M29 -10H32V10H29Z',wash(c,'silver',6,-10));
    line(c,18,-8,28,-8,1.7,lit);
    rivet(c,23,0,3);
  });
}

function draw(c,action,i) {
  if(['stand','walk','turn'].includes(action)) return family(c,carpenter,action,i);
  const sketch=pose(action,i);
  const {p,near,far,down,reach,angle}=sketch;
  const face={...p,r:{...carpenter,key:carpenter.face}};
  c.save(); c.lineJoin=c.lineCap='round'; c.translate(0,p.hip);
  trades.behind(c,p);
  arms.sleeve(c,p,far); arms.forearm(c,p,far); arms.hand(c,p,far);
  kneeling(c,p,-1,down); kneeling(c,p,1,down);
  coat(c,p); trades.strap(c,p);
  head(c,face); headpiece(c,p); mouth(c,face);
  arms.sleeve(c,p,near); arms.forearm(c,p,near);
  if(reach>0) tool(c,near,angle,reach);
  arms.hand(c,p,near);
  c.restore();
  return sketch;
}
module.exports={draw,counts,pose};
