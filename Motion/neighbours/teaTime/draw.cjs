'use strict';
const {performance,lips}=require('./motion.cjs');
const {seat,cup}=require('./furniture.cjs');
const {mix,fade}=require('../jobs/kitchen.cjs');
const {oval,shape,pen,edge,gradient,local}=require('../paint.cjs');
const arms=require('../arms.cjs');
const legs=require('../legs.cjs');
const coat=require('../coat.cjs');
const head=require('../head.cjs');
const packs=require('../packs.cjs');
const luggage=require('../luggage.cjs');
const road=require('../draw.cjs');

function leg(c,p,{a,ankle,knee}) {
  if(p.r.skirt) {
    const start={x:mix(knee.x*.46,knee.x-7,p.depth),y:mix(39,knee.y,p.depth)};
    legs.calf(c,p,start,ankle);
  } else {
    legs.calf(c,p,knee,ankle);
    legs.trousers(c,p,a,knee);
  }
  legs.shoe(c,p,ankle);
}
// As the far hand leaves the bowl, uncurl the fingers into a palm-up
// gesture, then fold them back around the rim as the reply finishes.
function palm(c,p,far) {
  const t=p.gesture,{x,y,angle}=far.hand;
  if(!t) return arms.hand(c,p,far);
  local(c,x,y,angle,()=>{
    const skin=gradient(c,-4,-3,4,3,['#ffe1af','#ffb47c','#de7050']);
    const tip=8+5*t,base=8+2*t;
    shape(c,'M-4 -3L3 -4Q7 -1 5 4L2 '+base+'Q0 '+tip+' -2 '+tip+
      'Q-5 '+tip+' -4 5Z',skin,edge,.85);
    pen(c,'M-2 '+(tip-1)+'L-2 4M.4 '+(base-1)+'L1 4M3 6L3 4','#ad5434',.66);
    shape(c,'M4 -2Q'+(8+1.4*t)+' -1 '+(5+3*t)+' 4L'+(3+4*t)+
      ' 5Q'+(1+4*t)+' 4 3 1L2 -1',skin,edge,.74);
  });
}
module.exports=function draw(c,r,action,i) {
  if(action==='rise') {action='sit';i=35-i;}
  if(action==='sit'&&!i) return road(c,r,'stand',0);
  const p=performance(r,action,i),{near,far,cargo}=p.hands;
  c.save(); c.lineCap=c.lineJoin='round';
  seat(c,p);
  c.translate(p.shift,p.hip);
  packs.behind(c,p);
  luggage.behind(c,p);
  arms.sleeve(c,p,far);
  arms.forearm(c,p,far);
  if(!cargo.offerItem) palm(c,p,far);
  leg(c,p,p.knees.far);
  leg(c,p,p.knees.near);
  coat(c,p);
  packs.strap(c,p);
  head(c,p);
  if(p.speaking>.04) {
    const {x,y}=lips(p);
    oval(c,x,y+.62,2.04,1.84*p.speaking,'#782d34',p.pitch);
    oval(c,x,y+.6+p.speaking,1.31,.44*p.speaking,'#fc987d',p.pitch);
  }
  fade(c,1-p.unload,()=>{cargo.basket?.(c);cargo.offerItem?.(c);});
  if(cargo.offerItem) palm(c,p,far);
  cup(c,p);
  arms.sleeve(c,p,near);
  arms.forearm(c,p,near);
  fade(c,1-p.unload,()=>cargo.implement?.(c));
  arms.hand(c,p,near);
  c.restore();
};
