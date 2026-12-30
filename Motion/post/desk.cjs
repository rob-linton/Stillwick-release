'use strict';
const acting=require('../stories/acting.cjs');
const {grasp,mix,ease,beat,sin,PI}=require('./pose.cjs');
const {letter,feather,seal,book}=require('./paper.cjs');
const {local}=require('../neighbours/paint.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');

// Reuse the tea room's planted feet and seated drape. Slide a page
// beneath the lifting hand, then lower its edge back to the table.
function seated(r,t) {
  const v=acting(r,'sit',35*t);
  const {p}=v;
  delete p.cup;
  const weight=ease(t,.23,.97);
  v.near=grasp(p,1,9,-90,-1.14,weight);
  v.far=grasp(p,-1,24,-89,-1.18,weight);
  return v;
}

module.exports=function desk(r,action,t) {
  if(action==='seat') return seated(r,t);
  const v=seated(r,1);
  const {p}=v;
  const open=action==='book'||action==='turnPage';
  const pulse=sin(PI*t);
  const dip=beat(t,0,.23,.75,1);
  const writing=action==='pen', flush=action==='fold';
  const amount=open ? .2 : writing ? .8 : .46;
  p.nod+=dip*amount;
  p.pitch+=dip*amount*.44;
  p.lean+=dip*amount*8.4;
  p.breath-=dip*amount;
  p.sway+=.23*sin(2*PI*t);
  p.eyes=beat(t,.11,.18,.19,.24);
  p.yaw-=dip*(open?14:8);
  p.smile+=pulse*(open ? .45 : -.32);
  let x=9,y=-90,angle=-1.14;
  if(writing) {
    const ready=beat(t,0,.17,.79,1), ink=ease(t,.15,.83);
    const nib=16+ink*17;
    const flick=sin(ink*PI*8);
    x=mix(x,nib-3.1,ready); y-=ready*(4.35+1.65*flick);
    angle-=.34*ready;
    v.tool=c=>local(c,-p.shift,-p.hip,0,()=>{
      local(c,28,-80,0,()=>{c.scale(1,.32);letter(c,1,0,ink);});
      fade(c,ready,()=>feather(c,x+3.1,y+12.5));
    });
  } else if(flush) {
    const fold=ease(t,0,.34),press=beat(t,.39,.56,.82,1);
    const stamp=beat(t,.51,.68,.72,.84),smooth=beat(t,0,.21,.32,.49);
    x+=13*smooth+16*press;
    y-=smooth*5+press*13-stamp*9;
    angle-=smooth*.18;
    p.pitch+=.16*stamp;
    p.lean+=3*stamp;
    v.tool=c=>local(c,-p.shift,-p.hip,0,()=>{
      fade(c,1-ease(t,.87,1),()=>local(c,28,-81,0,()=>{
        c.scale(1,.4+.19*sin(fold*PI));
        letter(c,1-fold,ease(t,.57,.69));
      }));
      fade(c,press,()=>seal(c,x+3,y+12));
    });
  } else if(open) {
    const raise=action==='book'?ease(t,0,1):1;
    const turn=action==='book'?0:ease(t,.12,.88);
    x+=7*raise+9*sin(turn*PI);
    y-=7*raise+13*sin(turn*PI);
    p.pitch+=.18*raise;
    p.lean+=1.7*sin(turn*PI);
    v.far=grasp(p,-1,24+5*raise,-89-11*raise);
    v.tool=c=>local(c,24-p.shift,-89-p.hip-13*raise,-.09*raise,
      ()=>fade(c,raise,()=>book(c,turn)));
  }
  v.near=grasp(p,1,x,y,angle);
  return v;
};
