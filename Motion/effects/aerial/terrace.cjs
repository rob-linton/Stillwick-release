'use strict';
// Bowed courses of an old cistern. The foundation breaks into basalt
// and exposed roots where the outside ring of stone has fallen away.
const {gradient,disk,line,TAU,rivet}=require('../brass.cjs');
const {paint}=require('../village/gables.cjs');
const garden=require('./arcade-garden.cjs');
const dark='#23364c',sun='#fff6bc',brass='#cf8739';

function ashlar(c) {
  const colors=['#ffdb9d','#f3c188','#c99365','#a78062','#826869','#6b6272','#48526a'];
  const ellipse=(a,r,y)=>[r*Math.sin(a),y+8*Math.cos(a)];
  for(let j=3;j>=0;j--){
    const y=j*6+4,r=[90,85,80,68][j];
    for(let i=0;i<17;i++){
      const a=Math.PI*(i-.27*(j%2))/17-Math.PI/2;
      const p=[ellipse(a,r,y),ellipse(a+.186,r,y),ellipse(a+.186,r-2,y+6),ellipse(a,r-2,y+6)];
      c.beginPath();
      for(const [x,y] of p)c.lineTo(x,y);
      c.closePath();
      c.fillStyle=colors[Math.min(6,Math.floor(i*.248+.83*j+Math.abs(Math.sin(i*91+j))))];
      c.fill(); c.strokeStyle='#4b4253'; c.lineWidth=.63;c.stroke();
      line(c,...p[0],...p[1],.64,j<2?sun:'#b9c3ab');
      if((i+j)%4===0)line(c,p[0][0]+1.2,p[0][1]+1,p[0][0]+2.3,p[0][1]+2.4,.65,'#684a41');
    }
  }
  for(const [r,y] of [[89,4],[79,16],[65,28]]){
    for(const [width,color,dy] of [[3.6,dark,1],[2.3,brass,0],[.8,sun,-1]]){
      c.beginPath(); c.ellipse(0,y+dy,r,8,0,0,TAU/2);
      c.strokeStyle=color;c.lineWidth=width;c.stroke();
    }
  }
}

function bedrock(c) {
  paint(c,'M-72 19 L-56 33 L-54 42 L-45 40 L-36 54 L-22 53 L-15 65 L-3 61 L6 71 L14 62 L20 64 L32 51 L41 54 L48 36 L61 34 L72 15Z',
    gradient(c,0,20,3,65,['#152e3e','#2a5060','#396480','#183e5d']),dark,1.1);
  const colours=['#a69672','#896e57','#56665c','#587c7b','#316171','#345069','#234162'];
  for(let i=0;i<25;i++){
    const x=-61+5*i, tip=(57-26*Math.abs(x/60))+8*Math.cos(i*34);
    c.save(); c.translate(x,20);
    c.scale(1,(tip-20)/32);
    paint(c,'M-5 0 L-4 15 L1 21 L3 31 L8 29 L10 10 L8 0Z',colours[Math.min(6,Math.floor(i/4+1.5*Math.sin(i)**2))],dark,.64);
    paint(c,'M3 29 L1 21 L4 16 L5 5 L8 10 L7 23Z','#1a374cab',null);
    line(c,-3,11,-1,16,.93,'#cbca9e90');
    c.restore();
  }
}

function heart(c){
  c.save();c.translate(0,33);
  const rim=gradient(c,-20,-2,20,0,['#93461c',sun,'#f1a040','#a85819','#ffe589','#794120']);
  paint(c,'M-28 4 Q-24 -6 -16 -8 L17 -8 Q23 -6 27 4 L20 9 L13 21 L0 27 L-14 21 L-22 10Z',rim,dark,1.2);
  paint(c,'M-20 5 Q-13 -2 -11 -2 H12 L20 4 L13 19 L0 23 L-13 18Z','#183347',dark,.97);
  paint(c,'M-14 8 L0 2 L14 8 L13 18 L0 39 L-13 17Z',gradient(c,0,5,4,37,
    ['#11698e','#23bcc5','#8bfcea','#28bfd0','#154686']),'#132840',1.7);
  paint(c,'M-14 8 L-3 12 L0 39 L-13 17Z','#37a4b1',null);
  paint(c,'M14 8 L5 13 L0 39 L13 18Z','#1e6190',null);
  paint(c,'M-13 8 L-3 12 L5 13 L13 8 L0 3Z','#94fef2',null);
  paint(c,'M-4 12 L-3 20 L0 32 L3 15 L-1 18Z','#e5fff0',null);
  paint(c,'M-13 8 L-3 12 L5 13 L13 8 M-13 17 L0 38 L-3 12',null,'#edfff7',.91);
  for(const s of [-1,1]){
    c.save();c.scale(s,1);
    paint(c,'M-32 -6 L-26 -7 Q-23 4 -9 5 L-6 9 Q-29 8 -32 -6Z',rim,dark,.86);
    line(c,-29,-5,-17,5,1,sun);
    rivet(c,-21,3,2.2);
    c.restore();
  }
  disk(c,0,4,3.3,sun,dark,.91);rivet(c,0,4,2.5);
  c.restore();
}

function terrace(c,kind) {
  c.save();c.lineJoin=c.lineCap='round';
  const {moss,root,flowers,garland}=garden(c);
  if(kind==='granary'||kind==='orchard'){
    // The older fields are supported by rock and tree roots alone.
    c.save(); c.translate(0,-24);c.scale(1.22,1.42); bedrock(c); c.restore();
    paint(c,'M-89 4 L-81 21 L-57 28 L-43 22 L-12 35 L26 21 L53 27 L77 17 L88 4 Q-8 17 -89 4Z',
      gradient(c,0,5,0,30,['#162f42','#3c5f46','#587975']),dark,.85);
    for(const [x,y,w] of [[-85,15,31],[-62,18,32],[-33,25,32],[9,21,28],[21,19,25],[50,16,27]]){
      moss(x,y,w,5);root(x+w*.3,y,28,6); root(x+w*.48,y,36,4);
    }
    if(kind==='granary'){
      paint(c,'M-24 24 Q-10 51 22 25 L14 42 L0 61 L-15 45Z',brass,dark,1.15);
      paint(c,'M-12 39 L0 43 L11 38 L0 55Z','#50e7df',dark,.84);
      line(c,-9,41,0,52,1.1,sun);
      rivet(c,0,39,4);
    }
  }else{
    bedrock(c); ashlar(c); heart(c);
  }
  for(const [x,y,d] of [[-52,29,16],[-45,29,32],[30,30,27],[44,22,18],[53,19,25]]){
    root(x,y,d,x<0?4:-4);
    moss(x-4,y-1,13,3);
  }
  garland(-71,12,39,15);garland(26,13,49,14);
  for(const [x,y,len] of [[-70,6,27],[-63,7,21],[-22,10,19],[22,9,32],[34,8,18],[71,6,25],[81,6,9]])
    root(x,y,len,3*Math.cos(x));
  for(const [x,y,w,h] of [[-92,2,52,7],[-62,6,33,5],[-35,10,31,5],[-7,9,27,5],[7,9,38,6],[44,6,43,5],[66,3,26,5]]){
    moss(x,y,w,h);
    for(let i=0;i<3;i++)flowers(x+4+i*3,y+2,5+12*Math.sin(i+x)**2);
  }
  c.restore();
}
module.exports=terrace;
