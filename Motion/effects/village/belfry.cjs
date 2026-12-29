'use strict';
const {gradient,line,disk,hub,TAU}=require('../brass.cjs');
const {paint,casement}=require('./gables.cjs');
const ink='#3e3040', gold='#ffd477',light='#fffad0';
function belfry(c,x,y,s,patina){
  c.save();c.translate(x,y);c.scale(s,s);c.lineJoin=c.lineCap='round';
  const roof=patina?['#ffec9b','#88bbaa','#3f8a89','#16526c','#312f46']:
    ['#ffcd73','#f77544','#a64339','#75313d','#432c43'];
  const copper=gradient(c,-21,-96,21,-91,roof);
  paint(c,'M-16 0 L-14 -83 L15 -83 L17 0Z',gradient(c,-17,-50,16,-50,['#e8a16e','#fff8ce','#ffdfa0','#b7785e','#735266']));
  for(const x of [-11,-5,5,11]) {
    line(c,x,-63,x*1.06,-6,1,'#8045327a');
    casement(c,x,-61,.43,true);
  }
  for(const y of [-55,-26]){
    line(c,-16,y,16,y,4,ink);line(c,-16,y-1,16,y-1,2,gold);
    line(c,-15,y-2,5,y-2,1,light);
  }
  disk(c,-2,-41,12,ink);
  disk(c,-2,-41,10.4,gradient(c,-9,-52,8,-30,['#fff8aa','#d68d35','#ffd86b']),ink,.6);
  disk(c,-2,-41,8.7,'#fff4c8',ink,.9);
  for(let i=0;i<12;i++){
    const u=Math.cos(i*TAU/12),v=Math.sin(i*TAU/12);
    line(c,-2+u*6.7,-41+v*6.7,-2+u*8,-41+v*8,.95,ink);
  }
  line(c,-1,-40,-6,-45,1.2,ink);line(c,-2,-41,3,-44,1.2,ink);
  disk(c,-2,-41,1.1,gold,ink,.5);
  paint(c,'M-22 -75 Q-14 -81 -13 -90 L13 -90 Q14 -81 22 -75Z',copper);
  line(c,-22,-75,22,-75,1.45,gold);
  paint(c,'M-12 -90 V-107 H12 V-90Z','#392e40');
  for(const u of [-11,-4,4,11]) {
    line(c,u,-106,u,-89,2.5,'#b76d3c'); line(c,u-1,-106,u-1,-89,1.1,light);
  }
  hub(c,0,-97,3.5);
  paint(c,'M-16 -105 C-7 -111 -24 -119 -11 -132 Q-1 -141 0 -152 Q2 -140 12 -132 C25 -119 7 -111 16 -105Z',
    gradient(c,-17,-135,17,-122,roof));
  for(const n of [-1,-.48,.28,.85]){
    c.save();c.scale(n,1);
    paint(c,'M0 -151 C-2 -131 -26 -132 -11 -107',null,'#643633',1.65);
    paint(c,'M1 -147 C-4 -131 -24 -132 -10 -107',null,gold,1);
    c.restore();
  }
  paint(c,'M-15 -105 H15 M-12 -90 H12 M-15 -122 Q-3 -126 16 -122',null,gold,1.55);
  paint(c,'M-12 -128 Q-11 -132 -6 -135 M-9 -130 L-11 -126',null,light,1.4);
  line(c,0,-151,0,-170,1.55,ink);line(c,-9,-162,10,-162,1,ink);
  paint(c,'M10 -166 L15 -162 L10 -159Z',gold,ink,.8);
  disk(c,0,-151,3,gold,ink,.75);disk(c,-.8,-152,1.5,light,null);
  disk(c,0,-169,1.65,gold,ink,.7);
  c.restore();
}
module.exports=belfry;
