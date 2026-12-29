'use strict';
// Each island has its own silhouette. Only the small transparent drawings
// are cached, once for a whole export. The three films play as before.
const {createCanvas}=require('@napi-rs/canvas');
const tree=require('./tree.cjs');
const arcade=require('./arcade.cjs');
const terrace=require('./terrace.cjs');
const {foundation}=require('./shrine.cjs');
const {gable}=require('../village/gables.cjs');
const {bough}=require('../village/foliage.cjs');
const {gradient,line}=require('../brass.cjs');

function place(c,draw,x,y,s,mirror=false){
  c.save();c.translate(x,y);c.scale(mirror?-s:s,s);
  draw(c);
  c.restore();
}

function terraceTop(c){
  c.beginPath();c.ellipse(0,2,91,11,0,0,Math.PI*2);
  c.fillStyle=gradient(c,0,-8,0,11,['#7ba34a','#ddef5a','#85b830','#285e48']);c.fill();
  c.save();c.clip();
  for(let i=0;i<119;i++){
    const x=90*Math.sin(i*103.7)*Math.cos(i*.07),y=2+10*Math.sin(i*7.53);
    line(c,x,y,x+1+i%8,y-.25,.7,i%3?'#f3f882':'#457136');
  }
  for(const x of [-57,0,54]){
    c.beginPath();c.ellipse(x+7,0,17,3.92,-.13,0,Math.PI*2);
    c.fillStyle='#235b4b78'; c.fill();
  }
  c.restore();
}

function stoneGarden(c){
  terraceTop(c);
  place(c,tree,33,-5,1.04);
  place(c,tree,-54,-4,.53,true);
  place(c,arcade,0,1,1);
  for(const x of [-75,69])bough(c,x,0,6,x<0);
}

function orchard(c){
  terraceTop(c);
  place(c,tree,-28,-1,.99);
  place(c,tree,50,1,.53,true);
  for(const x of [-54,8,64])bough(c,x,1,7,x>40);
}

function granary(c){
  terraceTop(c);
  place(c,tree,-38,-3,.81,true);
  gable(c,-34,2,.64,0);
  gable(c,-58,4,.45,2,true);
  for(const x of [-72,-17,62])bough(c,x,1,7,x===-72);
}

function shrine(c){
  // A nimbus of cool vapour veils the old brass finial just below the
  // new crystal, while leaving the original cherry roof in full view.
  const air=c.createRadialGradient(-3,46,1,-3,46,26);
  air.addColorStop(0,'#cef8ff');air.addColorStop(.67,'#91d8fd');air.addColorStop(1,'#8ed9ff00');
  c.fillStyle=air;c.fillRect(-30,19,54,54);
  place(c,tree,54,-4,.78);
  for(const x of [-80,-66,-32,52,72,82])bough(c,x,1,6,x===-32);
}

const paintings=new Map();
module.exports=function garden(c,kind){
  if(!paintings.has(kind)){
    const layer=createCanvas(828,660),brush=layer.getContext('2d');
    brush.scale(3,3); brush.translate(138,132);
    brush.lineCap=brush.lineJoin='round';
    ({stoneGarden,granary,orchard,shrine})[kind](brush);
    // The market shrine has a shallow base to clear the postal route.
    if(kind==='shrine')brush.scale(1,foundation);
    terrace(brush,kind);
    paintings.set(kind,layer);
  }
  c.drawImage(paintings.get(kind),-138,-132,276,220);
};
