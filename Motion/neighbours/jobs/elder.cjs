'use strict';
const {beat,ease}=require('../pose.cjs');
const {local,oval,lit}=require('../paint.cjs');
const {elbow}=require('../arms.cjs');
const carriage=require('../carriage.cjs');
const {crumbs}=require('../street.cjs');
const sparrow=require('./sparrow.cjs');

// The loose grain stays in the paper bag until the forward flick.
// Compute the point of release from the same moving wrist as the sleeve.
function gesture(i) {
  const scoop=beat(i,0,13,17,26), cast=beat(i,21,35,40,62);
  const offer=beat(i,41,61,96,130), recoil=beat(i,93,99,100,109);
  const look=beat(i,18,29,45,63), settle=beat(i,33,42,48,60);
  const hip=-93+2*scoop+3.5*settle-.6*offer-1.9*recoil;
  const x=18.42+3*scoop-6*beat(i,14,22,22,31)+37*cast+37*offer;
  const y=-13-10*scoop-21*beat(i,15,23,24,33)+5*settle-23*offer-5*recoil;
  return {scoop,cast,offer,recoil,look,settle,hip,x,y};
}

const grains=[63,71,83,76,85,90,77,98,94].map((to,k)=>{
  const at=29+.85*k,{x,y,hip}=gesture(at);
  return {at,x:x+5,y:hip+y-1,to,ground:-6-(k*5)%13,span:20+(k*5)%8};
});
function scatter(c,i) {
  for(const [k,g] of grains.entries()) {
    const t=Math.min(1,(i-g.at)/g.span);
    if(t<0) continue;
    const eaten=ease(i,67+k*5,70+k*5);
    if(eaten>=1) continue;
    const x=g.x+(g.to-g.x)*t, y=g.y+(g.ground-g.y)*t*t-53*t*(1-t);
    local(c,x,y,t*5+k,()=>{
      c.globalAlpha*=1-eaten;
      oval(c,0,0,2.02,1.65,'#7b371e');
      oval(c,-.3,-.4,1.64,1.28,'#ffcd52');
      oval(c,-.6,-.6,.8,.45,lit);
    });
  }
}

function visit(c,i,h) {
  // The first sparrow brakes to land on her fingers, then lifts over
  // her shoulder and is occluded by her hair as it flies out of sight.
  if(i>30&&i<114) {
    const land=ease(i,30,61), lift=ease(i,96,114);
    const open=(1-ease(i,56,66))+ease(i,90,98);
    const x=105+(h.x+6-105)*land;
    const y=-184+(h.hip+h.y-4+184)*land+10*Math.sin(Math.PI*land);
    local(c,x+(3-x)*lift,y+(-170-y)*lift,0,()=>{
      c.globalAlpha*=ease(i,30,36)*(1-ease(i,110,114));
      sparrow(c,i,0,0,.29+.66*land-.56*lift,1,open,-.22*(1-land)+.32*lift,
        beat(i,67,71,72,77)+beat(i,81,84,85,89));
    });
  }
  // A second bird comes out from behind the skirt, lands and hops after
  // the moving grain. Keep the stones fixed as the elder straightens.
  if(i>33&&i<138) {
    const land=ease(i,33,60), lift=ease(i,106,138);
    const hop=ease(i,73,81), skip=ease(i,91,98);
    const x=3+49*land+12*hop+12*skip+29*lift;
    const y=-71+59*land-7*Math.sin(Math.PI*hop)-6*Math.sin(Math.PI*skip)-159*lift;
    const open=1-ease(i,55,64)+ease(i,102,111);
    const peck=beat(i,64,68,69,73)+beat(i,81,85,86,91)+beat(i,98,101,102,105);
    local(c,x,y,0,()=>{
      c.globalAlpha*=1-ease(i,128,138);
      sparrow(c,i+3,0,0,.35+.54*land-.56*lift,-1,open,-.38*(1-land)+.5*lift,peck);
    });
  }
}

module.exports=function elder(p,i) {
  if(!i||i===143) return carriage(p);
  const h=gesture(i);
  const {scoop,cast,offer,recoil,look,settle}=h;
  const listen=beat(i,48,65,95,114);
  p.hip=h.hip;
  p.lean+=4*scoop+6*cast+4*settle+6*offer-5*recoil;
  p.pitch=.34*scoop+.48*look+.24*listen-.31*beat(i,98,110,116,140);
  p.nod=.5*scoop+.87*look+.37*listen;
  p.yaw-=19*scoop+9*look+5*offer+33*beat(i,101,118,122,140);
  p.eyes=Math.max(beat(i,16,18,19,21),beat(i,49,51,52,54),beat(i,94,96,97,101));
  p.smile+=.59*look+.93*listen+.4*recoil;
  p.breath=(.76*Math.sin(i*.13)+.45)*beat(i,0,10,127,143);
  p.sway=-.56*cast+.28*offer+.48*recoil;
  p.hem=2.1*cast+1.2*recoil;
  p.pass=beat(i,23,33,102,119);
  const left={x:25-4*cast-2*offer,y:-9-3*scoop+4*offer};
  const right={x:h.x,y:h.y,angle:-1.5-.21*offer+.6*settle};
  return {near:elbow(p,1,right),far:elbow(p,-1,left),
    basket:c=>local(c,left.x,left.y,0,()=>crumbs(c,p)),
    behind:c=>local(c,0,-p.hip,0,()=>{scatter(c,i);visit(c,i,h);})};
};
