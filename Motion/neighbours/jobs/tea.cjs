'use strict';
const {ease,beat}=require('../pose.cjs');
const {local,pen,oval,lit}=require('../paint.cjs');
const {tray,pot}=require('../tea.cjs');
const carry=require('../carriage.cjs');
const {grip,level,mix,fade,steam}=require('./kitchen.cjs');
const stand=require('./tea-stand.cjs');

function pour(c,i,spout,cup) {
  const flow=beat(i,59,66,86,92);
  if(flow<=0) return;
  // The stream leaves the porcelain lip and curves down into the cup.
  const dx=cup.x-spout.x,dy=cup.y-spout.y;
  local(c,spout.x,spout.y,0,()=>fade(c,flow,()=>{
    const arc='M0 0Q'+(.7*dx)+' 2 '+dx+' '+dy;
    pen(c,arc,'#85322d',3.04);
    pen(c,arc,'#ffab32',1.94);
    pen(c,arc,lit,.81);
    for(let n=0;n<3;n++) {
      const t=((i+4*n)%12)/12;
      oval(c,dx*t*(1.4-.4*t),4*t*(1-t)+dy*t*t,1,1.53,'#fffad5');
    }
    oval(c,dx,dy,2.8+.85*Math.sin(i),1.08,lit);
  }));
}

module.exports=function tea(p,i) {
  const behind=c=>level(c,p,()=>{
    stand(c,i);
    steam(c,67,-140,i,.66*beat(i,1,28,97,139),.95);
  });
  if(i===0||i===143) return {...carry(p),behind};
  const down=beat(i,1,22,114,142), lift=beat(i,29,60,86,108);
  const swirl=beat(i,23,35,45,57), tilt=beat(i,47,65,82,99);
  const serve=beat(i,108,125,130,143), brace=beat(i,24,41,94,110);
  const nod=beat(i,3,22,26,50)+beat(i,89,107,109,127);
  const cycle=i*.36;
  p.lean+=11*down-12*lift+2*Math.sin(cycle)*swirl+4*serve;
  p.hip+=4*down-5*lift+1.45*serve;
  p.pitch+=.27*nod+.14*lift-.06*serve;
  p.nod=nod+.61*lift;
  p.yaw-=9*down+22*serve+7*swirl;
  p.smile+=.26*tilt+.62*serve;
  p.eyes=Math.max(beat(i,18,20,22,24),beat(i,49,51,52,55),beat(i,104,106,107,110));
  p.breath=.66*down*Math.sin(i*.19);
  p.hem=3*Math.sin(i*.11)*down;
  p.sway=p.flutter=down*Math.sin(i*.17);
  const tx=mix(26,46,down)+7*serve;
  const ty=mix(-105,-100,down)-5*beat(i,0,10,11,21)-14*serve;
  const cup={x:tx+11,y:ty-12};
  const x=tx-5-9*lift+3*swirl*Math.cos(cycle);
  const y=ty-13-40*lift-3*swirl*(1+Math.sin(cycle))+2*tilt*Math.sin(i*.15);
  const angle=.96*tilt+.12*swirl*Math.sin(cycle);
  const sin=Math.sin(angle),cos=Math.cos(angle);
  // The upper hand holds the bamboo loop while the other cradles the base.
  const far=grip(p,-1,x+16*sin,y-16*cos,-.69+angle*.4);
  const near=grip(p,1,mix(tx,x-6*cos-6*sin,brace),mix(ty+1.5,y+6*cos-6*sin,brace),-1.32+.7*brace);
  const spout={x:x+15.7*cos+6.5*sin,y:y+15.7*sin-6.5*cos};
  return {near,far,behind,
    basket:c=>level(c,p,()=>{
      local(c,tx,ty,0,()=>tray(c));
      fade(c,down,()=>{
        oval(c,cup.x,cup.y,5.15,1.44,'#f6e4c3');
        oval(c,cup.x,cup.y,4.99,1.34*ease(i,60,84),'#c76023');
      });
      pour(c,i,spout,cup);
      steam(c,cup.x,cup.y,i,.83*beat(i,66,85,120,142),.95);
    }),
    offerItem:c=>local(c,x,y-p.hip,angle,()=>pot(c))};
};
