'use strict';
const legs=require('../legs.cjs');
const arms=require('../arms.cjs');
const coat=require('../coat.cjs');
const head=require('../head.cjs');
const luggage=require('../luggage.cjs');
const packs=require('../packs.cjs');
const {acting}=require('./acting.cjs');
const gesture=require('./hands.cjs');
const {mouth,palm}=require('./details.cjs');

module.exports=function draw(c,r,action,i) {
  const p=acting(r,action,i),hands=gesture(p,action,i);
  const {near,far,basket,offerItem,implement}=hands;
  c.save();
  c.lineCap=c.lineJoin='round'; c.translate(0,p.hip);
  packs.behind(c,p);
  luggage.behind(c,p);
  arms.sleeve(c,p,far);
  if(p.support<1) {
    arms.forearm(c,p,far);
    if(!offerItem) arms.hand(c,p,far);
  }
  legs.draw(c,p,-1);
  legs.draw(c,p,1);
  coat(c,p);
  packs.strap(c,p);
  head(c,p);
  mouth(c,p);
  // As the load changes hands the supporting forearm comes round the coat.
  if(p.support) {
    c.save(); c.globalAlpha*=p.support;
    arms.forearm(c,p,far);
    c.restore();
  }
  if(basket) basket(c);
  if(offerItem) {
    offerItem(c);
    arms.hand(c,p,far);
  }
  if(implement&&p.support===1) {
    implement(c);
    arms.hand(c,p,far);
  }
  arms.sleeve(c,p,near);
  arms.forearm(c,p,near);
  if(implement&&p.support<1) implement(c);
  if(p.open) palm(c,near.hand,p.open);
  else arms.hand(c,p,near);
  c.restore();
  return {p,near,far};
};
