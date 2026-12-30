'use strict';
const {headpiece,collar}=require('../families/finery.cjs');
const {mouth,palm}=require('../neighbours/social/details.cjs');
const {seat,cup}=require('../neighbours/teaTime/furniture.cjs');
const {mix}=require('../neighbours/jobs/kitchen.cjs');
const arms=require('../neighbours/arms.cjs'),legs=require('../neighbours/legs.cjs');
const coat=require('../neighbours/coat.cjs'),head=require('../neighbours/head.cjs');
const acting=require('./acting.cjs');

function leg(c,p,side) {
  if(!p.knees) return legs.draw(c,p,side);
  const {a,knee,ankle}=side>0?p.knees.near:p.knees.far;
  if(p.r.skirt) {
    const start={x:mix(knee.x*.46,knee.x-7,p.depth),y:mix(39,knee.y,p.depth)};
    legs.calf(c,p,start,ankle);
  } else {
    legs.calf(c,p,knee,ankle);
    legs.trousers(c,p,a,knee);
  }
  legs.shoe(c,p,ankle);
}

// Work equipment stays at the shop. Keep the scarf, haircut, hat and
// occupational details so a person is recognisable away from the counter.
module.exports=function draw(c,r,action,i,body=acting(r,action,i)) {
  const {p,near,far}=body;
  const face=r.face?{...p,r:{...r,key:r.face}}:p;
  c.save();
  c.lineCap=c.lineJoin='round';
  if(p.chair) seat(c,p);
  c.translate(p.shift||0,p.hip);
  c.scale(p.flip,1);
  arms.sleeve(c,p,far);
  arms.forearm(c,p,far);
  arms.hand(c,p,far);
  leg(c,p,-1); leg(c,p,1);
  coat(c,p);
  collar(c,p);
  head(c,face);
  headpiece(c,p);
  mouth(c,face);
  if(p.cup) cup(c,{...p,r:{...p.r,key:p.glaze}});
  body.tool?.(c);
  arms.sleeve(c,p,near);
  arms.forearm(c,p,near);
  if(p.open) palm(c,near.hand,p.open);
  else arms.hand(c,p,near);
  c.restore();
  return body;
};
