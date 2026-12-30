'use strict';
const legs=require('../neighbours/legs.cjs');
const arms=require('../neighbours/arms.cjs');
const coat=require('../neighbours/coat.cjs');
const head=require('../neighbours/head.cjs');
const {mouth,palm}=require('../neighbours/social/details.cjs');
const {performance,arm}=require('./acting.cjs');
const {veil,headpiece,collar}=require('./finery.cjs');
const cradle=require('./cradle.cjs');
const trades=require('./trades.cjs');
const demonstrate=require('./lessons/index.cjs');

function draw(c,r,action,i,craft) {
  const p=performance(r,action,i);
  const lesson=craft?craft(p,action,i):action==='teach'&&demonstrate(p,i);
  const {far,near,show,base,tool}=r.carrier?cradle(p,action,i):lesson||{near:arm(p,1),far:arm(p,-1)};
  const face=r.face?{...p,r:{...r,key:r.face}}:p;
  c.save(); c.lineCap=c.lineJoin='round';
  c.translate(0,p.hip); c.scale(p.flip,1);
  veil(c,p);
  trades.behind(c,p);
  arms.sleeve(c,p,far);
  if(!r.carrier) {
    arms.forearm(c,p,far);
    arms.hand(c,p,far);
  }
  legs.draw(c,p,-1); legs.draw(c,p,1);
  coat(c,p);
  trades.strap(c,p);
  collar(c,p);
  head(c,face);
  headpiece(c,p);
  mouth(c,face);
  if(r.carrier) {
    arms.forearm(c,p,far);
    arms.hand(c,p,far);
  }
  if(base) base(c);
  arms.sleeve(c,p,near);
  if(show) show(c);
  arms.forearm(c,p,near);
  if(tool) tool(c);
  if(p.open&&!r.carrier) palm(c,near.hand,p.open);
  else arms.hand(c,p,near);
  c.restore();
  return {p,near,far};
}
module.exports=draw;
