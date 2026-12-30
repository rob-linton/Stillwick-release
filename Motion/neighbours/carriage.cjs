'use strict';
const {local}=require('./paint.cjs');
const {elbow}=require('./arms.cjs');
const {fishingArms,packedRod}=require('./tackle.cjs');
const bakery=require('./bakery.cjs'), tea=require('./tea.cjs'), street=require('./street.cjs');
const point=(x,y,angle)=>({x,y,angle});
const place=(o,fn,p)=>c=>local(c,o.x,o.y,0,()=>fn(c,p));

// Shared registration for a carried tray and both wrists. The near hand
// braces the load while the other lifts the individual loaf, fruit or pot.
function tray(p) {
  const {r,work,side,front}=p;
  const load=point(side*(26+p.greet*3+p.sway*1.2),-12-p.greet*3+p.flutter*.7);
  load.x-=13*p.stow;
  load.y+=18*p.stow;
  const offer=work*side;
  const anchor=point(load.x+11*front+13*p.stow,load.y+1.5-18*p.stow,-1.32*side);
  let giving=point(load.x-11*front+offer*9,load.y-8*side-23*offer,-.6*side);
  let basket=place(load,bakery.tray,p),offerItem;
  if(r.key==='fruit') {
    basket=place(load,bakery.basket);
    offerItem=c=>bakery.pear(c,giving.x,giving.y-11,'moss');
  } else if(r.key==='tea') {
    // Align the end of the stream with the lip of the cup as the pot tilts.
    const x=load.x-5*side-4*front,y=load.y-13-24*offer;
    const a=.87*offer;
    const spout=point(x+16*Math.cos(a)+6*Math.sin(a),y+16*Math.sin(a)-6*Math.cos(a));
    giving=point(x+16*Math.sin(a)-8*front,y-16*Math.cos(a),-.69*side);
    basket=c=>{place(load,tea.tray)(c); tea.pour(c,p,spout,load);};
    offerItem=c=>local(c,x,y,a,()=>tea.pot(c));
  } else offerItem=c=>bakery.loaf(c,giving.x,giving.y-8,.18-.22*offer,.97);
  // The far hand steadies the tray from beneath once the pot or loaf
  // has been put down. Keep the basket and its contents upright.
  const support={x:giving.x+(load.x+6-giving.x)*p.stow,
    y:giving.y+(load.y+1-giving.y)*p.stow,angle:giving.angle-.69*p.stow};
  return {near:elbow(p,1,anchor),far:elbow(p,-1,support),basket,offerItem};
}
function walking(p) {
  const {r,work,greet,swing,side,front}=p;
  // Bring the free hand up to receive the load in a turn. The weight
  // crosses the midline between the two frontal views.
  const carry=p.walk?swing:.86*(1-work)*(1-greet)*(1-front);
  const transfer=front**3;
  const free={x:side*(r.reach*carry+4)-front*(19-13*transfer),
    y:(1-transfer)*(11+2*p.sway-r.chin+60)};
  const reach=(x,y)=>point(side*x+5*front,y);
  let held,item,basket;
  switch(r.key) {
    case 'post':
      held=reach(17-6*carry+16*work+10*greet,-3-27*work-32*greet);
      item=street.letter;
      break;
    case 'child':
      held=reach(24-5*carry+2*work+3*greet,-1-10*work-6*greet+3*p.flutter);
      item=street.pinwheel;
      break;
    case 'merchant':
      held=reach(21-4*carry+9*work,-5-21*work-9*greet);
      item=street.map;
      break;
    case 'fisher':
      held=reach(28-3*carry,-1-19*work-11*greet+1.3*p.sway);
      // At the counter, lift the folded rod and check the reel.
      free.x+=(held.x+8-free.x)*work;
      free.y+=(held.y-6-free.y)*work;
      item=packedRod;
      break;
    case 'elder':
      free.x=side*25-front*5; free.y=-9;
      basket=place(free,street.crumbs,p);
      held=reach(21+16*work-3*carry,-13-11*work-19*greet);
      item=street.feed;
      break;
  }
  const grip={...held,x:held.x-5*front};
  if(p.stow>0) {
    const x=r.key==='fisher'?18:13;
    const y=r.key==='elder'?3:14;
    for(const point of [free,grip]) {
      point.x+=(x-point.x)*p.stow;
      point.y+=(y-point.y)*p.stow;
    }
  }
  return {near:elbow(p,1,held),far:elbow(p,-1,free),basket,implement:place(grip,item,p)};
}
module.exports=function carriage(p) {
  if(p.rod) return fishingArms(p);
  const arms=['baker','fruit','tea'].includes(p.r.key)?tray(p):walking(p);
  if(p.pass>0) {
    // A common receiving palm lets a single parcel cross between any pair.
    const {hand,elbow:joint}=arms.near;
    const angle=hand.angle??Math.atan2(joint.x-hand.x,hand.y-joint.y);
    const e=p.pass;
    arms.near=elbow(p,1,point(hand.x+(40-hand.x)*e,hand.y+(-102-p.hip-hand.y)*e,
      angle+(-Math.PI/2-angle)*e));
  }
  return arms;
};
