'use strict';
const {hold,work,size,ease,sin,PI,beat}=require('./pose.cjs');
const {shape,rod,line,pen,local,wash,lit,ink,rivet,oval}=require('../neighbours/paint.cjs');

function measure(r,t,load) {
  const p=work(r,false,t,load),y=-53/size(r);
  const extend=ease(t,0,.39)*(1-ease(t,.72,1));
  const mark=beat(t,.35,.5,.54,.75),x=42+17*extend;
  p.lean+=extend*5;
  p.yaw-=mark*13;
  p.pitch+=mark*.07;
  return hold(p,load,[x,y-8-mark*2,-1],[38,y-5],c=>{
    rod(c,36,y-2,x+4,y-2,4,'#fbb549');
    for(let k=39;k<x+4;k+=3) line(c,k,y-4,k,y-(k%2?2:1),.94,'#844042');
    local(c,x,y-3,mark*.23,()=>{
      rod(c,0,-2,-3,-18,3,'#c6332d');
      line(c,-3,-18,-3,-16,3,lit);
      shape(c,'M-2 -2H2L1 2Z',lit,ink,.7);
    });
  });
}

function saw(r,t,load) {
  const p=work(r,false,t,load),y=-53/size(r);
  const push=.5-.5*Math.cos(2*PI*t),x=34+10*push;
  p.lean+=push*6;
  p.pitch+=push*.072;
  p.breath-=push*1.3;
  p.sway+=push*.29;
  return hold(p,load,[x,y-10,-1.55],[41,y-5,-1.32],c=>{
    local(c,x,y,-.014,()=>{
      shape(c,'M2 -15L23 -11L24 -1H1Z',wash(c,'silver',16,-10));
      pen(c,'M4 -13L21 -10',lit,1.54);
      for(let i=6;i<=22;i+=3) shape(c,'M'+i+' -2l1 3l2 -3','#c2c6cc',ink,.68);
      shape(c,'M-5 -19L5 -18L9 -3L-6 -2L-8 -10Z',wash(c,'russet',9,-17));
      rivet(c,4,-6,1.7);
    });
    for(let i=0;i<4;i++) {
      const f=(t+i/4)%1;
      if(f<.68&&t>.09&&t<.89) oval(c,56+14*f,y+14*f*f,.78,1.8,'#ffdb83',f-1);
    }
  });
}

// A short anticipation, an accelerating stroke and a slower rebound.
// At t=.5 the striking face is flat on the pin at (57, -53) or (42, -110).
function mallet(r,t,load,high=false) {
  const p=work(r,high,t,load),y=-(high?110:53)/size(r);
  const lift=beat(t,0,.34,.34,.5),hit=beat(t,.33,.5,.5,1);
  const echo=beat(t,.5,.6,.6,.78),recoil=1-hit+.46*echo;
  p.lean+=hit*4-lift*3;
  p.pitch+=.11*hit-.12*lift;
  p.breath+=lift*1.2-hit;
  p.eyes=beat(t,.39,.48,.51,.64);
  p.hem-=1.6*lift;
  const a=-.16*recoil-.98*lift,x=(high?22:37)-6*lift,v=y-9-recoil*4-10*lift;
  return hold(p,load,[x,v,a-1.44],[high?30:42,y-7],c=>{
    local(c,x,v,a,()=>{
      rod(c,-8,0,21,0,4,'#bf6439');
      line(c,4,-1,18,-1,1.05,lit);
      shape(c,'M13 -10H27V-7H25V6H27V9H13V6H15V-7H13Z',wash(c,'umber',19,-8));
      rod(c,14,7,26,7,2.37,'#b4c8cd');
      line(c,15,-8,24,-8,1.4,lit);
      rivet(c,20,0,2.94);
    });
    if(t>=.5&&t<.72) for(let i=0;i<3;i++) {
      const f=(t-.5)/.22, dx=(i+1)*f;
      line(c,x+20+dx*2,y-(3-i)*f*3,x+22+dx*2,y-(3-i)*f*4,2*(1-f),'#fff5a0');
    }
  });
}

function rub(r,t,load,high=false) {
  const p=work(r,high,t,load),y=-(high?110:53)/size(r);
  const swipe=.5-.5*Math.cos(2*PI*t),x=(high?25:40)+17*swipe;
  const v=y-4-(high?9*sin(2*PI*t):0);
  p.lean+=swipe*5;
  p.pitch+=swipe*.11;
  p.breath-=swipe*1.3;
  p.yaw-=swipe*8;
  return hold(p,load,[x,v-5,-1.2],[high?23:38,y-5],c=>local(c,x,v,0,()=>{
    if(high) {
      shape(c,'M-8 -6Q0 -10 8 -6L10 4L6 11L-2 7L-8 10Z',wash(c,'jade',8));
      pen(c,'M-6 6L-2 4L6 8L8 4',lit,1.28);
    } else {
      shape(c,'M-9 -5H9V4H-9Z',wash(c,'gold',8));
      line(c,-9,2,9,2,2,'#713139');
      for(let j=-8;j<9;j+=3) line(c,j,0,j+1,3,.67,lit);
    }
  }));
}
module.exports={measure,saw,drive:mallet,sand:rub,
  tack:(r,t,v)=>mallet(r,t,v,true),polish:(r,t,v)=>rub(r,t,v,true)};
