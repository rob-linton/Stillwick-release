'use strict';
const {pose}=require('./pose.cjs');
const {fishing,clips}=require('./fishing.cjs');
const legs=require('./legs.cjs');
const arms=require('./arms.cjs');
const coat=require('./coat.cjs');
const head=require('./head.cjs');
const luggage=require('./luggage.cjs');
const packs=require('./packs.cjs');
const carriage=require('./carriage.cjs');

module.exports=function draw(c,r,action,i) {
  const craft=action==='craft';
  const p=craft?pose(r,'stand',0):clips[action]?fishing(action,i):pose(r,action,i);
  const hands=craft?require('./jobs/'+r.key+'.cjs')(p,i):carriage(p);
  c.save();
  c.lineCap=c.lineJoin='round'; c.translate(0,p.hip); c.scale(p.flip,1);
  if(hands.behind) hands.behind(c);
  packs.behind(c,p);
  luggage.behind(c,p);
  arms.sleeve(c,p,hands.far);
  if(hands.tackle) hands.tackle(c);
  const stowed=p.stow>.15;
  const receiving=p.front>.68||stowed;
  if(!receiving) {
    arms.forearm(c,p,hands.far);
    if(!hands.offerItem) arms.hand(c,p,hands.far);
  }
  legs.draw(c,p,-1);
  legs.draw(c,p,1);
  coat(c,p);
  packs.strap(c,p);
  head(c,p);
  if(receiving) {
    arms.forearm(c,p,hands.far);
    if(!hands.offerItem&&!stowed) arms.hand(c,p,hands.far);
  }
  if(hands.basket) hands.basket(c);
  if(hands.offerItem) {
    hands.offerItem(c);
    arms.hand(c,p,hands.far);
  }
  if(hands.implement&&stowed) {
    hands.implement(c);
    arms.hand(c,p,hands.far);
  }
  arms.sleeve(c,p,hands.near);
  arms.forearm(c,p,hands.near);
  if(hands.implement&&!stowed) hands.implement(c);
  arms.hand(c,p,hands.near);
  if(hands.front) hands.front(c);
  c.restore();
};
