'use strict';
const arms=require('../../neighbours/arms.cjs');
const legs=require('../../neighbours/legs.cjs');
const coat=require('../../neighbours/coat.cjs');
const head=require('../../neighbours/head.cjs');
const luggage=require('../../neighbours/luggage.cjs');
const {mouth,palm}=require('../../neighbours/social/details.cjs');
const {seat,cup}=require('../../neighbours/teaTime/furniture.cjs');
const {fade}=require('../../neighbours/jobs/kitchen.cjs');
const perform=require('./perform.cjs');

function lowerBody(c,p) {
  if(!p.knees) {
    legs.draw(c,p,-1);
    legs.draw(c,p,1);
    return;
  }
  for(const {a,knee,ankle} of [p.knees.far,p.knees.near]) {
    legs.calf(c,p,knee,ankle);
    legs.trousers(c,p,a,knee);
    legs.shoe(c,p,ankle);
  }
}

// Pip's tray starts in both hands. At tea he leaves it at the chair.
// During a greeting the far forearm crosses in front of the apron.
module.exports=function draw(c,page,action,i) {
  const {p,hands}=perform(page,action,i);
  const {near,far,behind,cargo}=hands;
  const tray=cargo||hands;
  const support=p.support??(p.front>.68||p.stow>.15?1:0);
  const face={...p,r:{...p.r,key:p.r.face},voice:p.voice??p.speaking};
  c.save(); c.lineCap=c.lineJoin='round';
  if(cargo) seat(c,p);
  c.translate(p.shift||0,p.hip); c.scale(p.flip,1);
  if(behind) behind(c);
  luggage.behind(c,p);
  arms.sleeve(c,p,far);
  if(support<1) arms.forearm(c,p,far);
  lowerBody(c,p);
  coat(c,p);
  head(c,face);
  mouth(c,face);
  if(support) fade(c,support,()=>arms.forearm(c,p,far));
  fade(c,cargo?1-p.unload:1,()=>{
    tray.basket(c);
    tray.offerItem(c);
  });
  if(p.gesture) palm(c,far.hand,p.gesture);
  else arms.hand(c,p,far);
  if(cargo) cup(c,p);
  arms.sleeve(c,p,near);
  arms.forearm(c,p,near);
  if(p.open) palm(c,near.hand,p.open);
  else arms.hand(c,p,near);
  c.restore();
  return {p,near,far};
};
