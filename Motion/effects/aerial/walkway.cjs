'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {TAU,line,disk}=require('../brass.cjs');
const garden=require('./arcade-garden.cjs');
const {paint}=require('../village/gables.cjs');

// Match the upward sweep of the original footbridge at each landing.
// Leave a clear span above the tallest roof and below the incoming post.
const deck=x=>314-.00044*(x-947)**2;
function planters(){
  const bed=createCanvas(756,126),c=bed.getContext('2d');
  c.scale(2,2);c.translate(-742,-282);
  const {flowers,moss,root}=garden(c);
  for(const [x,w] of [[759,44],[796,28],[1043,31],[1070,37]]){
    const y=deck(x);
    c.save();c.translate(x,y);c.rotate(-.00088*(x-947));
    paint(c,'M0 0 L'+w+' 0 l-3 6 h-'+(w-4)+'Z','#7a4636','#332438',.95);
    line(c,1,3,w-2,3,1.2,'#fac16d');
    for(const u of [3,w*.48,w-3])root(u,2,8+6*Math.sin(u)**2,2);
    for(let k=0;k<4;k++)flowers(5+k*4,1,8+10*Math.sin(k+x)**2);
    moss(-1,-.5,w+1,4.2);
    c.restore();
  }
  return bed;
}
const pots=planters();
module.exports=function walkway(c,t){
  const q=TAU*(t%45)/45;
  c.drawImage(pots,742,282,378,63);
  for(const x of [840,1040]){
    c.save();c.translate(x,deck(x)+1);
    c.rotate(.14*Math.sin(14*q+x)+.06*Math.sin(5*q));
    line(c,0,0,0,8,1.4,'#3e3146');
    disk(c,0,4.8,1.85,'#ffc556','#623323',.65);
    paint(c,'M0 7 L4 12 L0 20 L-4 12Z','#26cfd4','#59332f',1);
    paint(c,'M0 8 L-1 12 L0 19 L-3 12Z','#ddffff',null);
    line(c,-4,12,4,12,1.1,'#ffd764');
    disk(c,0,20,1.4,'#ffcf7c','#674234',.77);
    c.restore();
  }
};
