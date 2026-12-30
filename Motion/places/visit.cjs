'use strict';
const {work,hold,bend,grip,beat,ease,sin,PI,mix,size}=require('./pose.cjs');
const {lips}=require('../neighbours/teaTime/motion.cjs');
const {performance}=require('../families/acting.cjs');
const {book}=require('../post/paper.cjs');
const {feed,look}=require('../post/street.cjs');
const {shape,local,pen,oval,lit,wash,ink,line}=require('../neighbours/paint.cjs');

function rest(r,t,load) {
  const p=bend(r,1,true);
  const inhale=beat(t,0,.32,.38,1),sigh=beat(t,.28,.56,.58,1);
  p.breath+=1.7*inhale-.93*sigh;
  // Leave room for the long ponytail on the backward breath.
  p.lean+=sigh*2-inhale*(r.key==='tea'?1.2:3);
  p.pitch+=.14*sigh-.24*inhale;
  p.eyes=beat(t,.33,.42,.61,.74);
  p.smile+=.37*inhale;
  p.yaw-=13*inhale;
  p.hem+=1.5*sigh;
  p.sway+=.36*sigh;
  return hold(p,load,[9+4*sigh,p.hip-14,-1.15],[23,p.hip-13]);
}

function chat(r,t,load) {
  const p=bend(r,1,true);
  const turn=beat(t,0,.29,.39,.94),nod=beat(t,.14,.29,.34,.64);
  const gesture=beat(t,.21,.48,.59,.87);
  p.yaw-=turn*22;
  p.lean+=nod*4-gesture*2;
  p.breath+=sin(PI*t)*1.23;
  p.pitch+=nod*.16-gesture*.08;
  p.sway+=turn*.28;
  p.eyes=beat(t,.08,.16,.18,.24);
  p.smile+=turn*.26;
  p.voice=beat(t,.24,.35,.38,.44)+beat(t,.46,.56,.59,.67);
  p.open=gesture;
  return hold(p,load,[10+17*gesture,p.hip-14-16*gesture,-1.05-gesture],[22,p.hip-12]);
}

// Lift the book from its shelf. Only the nearer hand comes off the cover
// and crosses the spine. The thumb follows the crease to the other side.
function read(r,t,load) {
  const p=work(r,true,t,load);
  const turn=ease(t,.22,.79),lift=sin(PI*turn);
  const nearShelf=1-load;
  p.yaw-=13*lift;
  p.pitch+=load*.16;
  p.smile+=.33*lift;
  p.lean+=lift*1.6;
  const x=28+5*nearShelf,y=-116+nearShelf*8-2*lift;
  return hold(p,load,[x-10+16*lift,y+6-16*lift,-1.25-.71*lift],[x+9,y+4],
    c=>local(c,x,y,-.12,()=>book(c,turn)));
}

function taste(r,t,load) {
  const p=work(r,true,t,load),bite=beat(t,.08,.39,.53,.83);
  const savour=beat(t,.33,.51,.67,1);
  p.pitch-=.15*bite+.16*savour;
  p.eyes=savour;
  p.smile+=savour*.62;
  p.voice=.69*beat(t,.2,.33,.41,.51)+.32*beat(t,.52,.6,.61,.7);
  const rim=lips(p);
  const x=mix(25,rim.x+9,bite),y=mix(-112,p.hip+rim.y+4,bite);
  return hold(p,load,[x-6,y+4,-1.8],[x+6,y+4,-1.8],c=>local(c,x,y,bite*.18,()=>{
    shape(c,'M-12 1C-13 -11 13 -13 12 1Q9 9 0 9Q-9 9 -12 1Z',wash(c,'gold',13,-5));
    pen(c,'M-8 -4L-5 0M-4 -6L0 -1M1 -6L5 -2',lit,1.5);
    shape(c,'M-12 1L-9 9L5 12L13 3L4 5L-4 3Z',wash(c,'ivory',15,0));
    pen(c,'M-8 7L6 10','#bf4028',1.09);
  }));
}

function butterfly(r,t,load) {
  const p=work(r,true,t,load),land=beat(t,.05,.42,.65,.97);
  p.lean+=3*land;
  p.pitch+=.19*land;
  p.eyes=beat(t,.6,.67,.68,.77);
  p.smile+=.58*land;
  p.open=load;
  const x=36-4*land,y=-101-9*land;
  return hold(p,load,[x,y,-1.47],[19,-90],c=>local(c,x+9-6*land,y-36+31*land,-.28,()=>{
    const wing=.48+.51*Math.cos(t*PI*10);
    for(const side of [1,-1]) local(c,0,0,wing*side,()=>{
      oval(c,0,-5,3.8,6.1,ink);
      oval(c,0,-5,2.92,5.2,side>0?'#ef9633':'#ffdd49');
      oval(c,0,-7,1.34,1.5,lit);
    });
    line(c,0,0,0,-5,1.47,ink);
  }));
}

// Both hands close on the arched handle. On the inward half of the
// exchange, lift the lantern a little higher to see the painted flower.
function pass(r,t,give) {
  const p=performance(r,'stand',0);
  const mood=beat(t,0,.26,.31,.49),reach=ease(t,.26,.47);
  const load=ease(t,0,.21);
  const lantern=give?mood:0;
  p.lean+=reach*11+3*mood;
  p.pitch+=mood*.24+reach*.09;
  p.breath-=reach;
  p.yaw-=13*mood;
  p.smile+=.64*load;
  p.eyes=beat(t,.07,.12,.13,.2);
  p.hem+=1.4*mood;
  p.sway+=.31*mood;
  const x=24+20*reach,y=mix(-96-26*lantern,-106/size(r),reach);
  const near=grip(p,1,[x,y,-1.41],load);
  const far=grip(p,-1,[x-6,y+9,-1.29],load*.87);
  return {p,near,far};
}
module.exports={rest,chat,read,taste,butterfly,feed,look,pass};
