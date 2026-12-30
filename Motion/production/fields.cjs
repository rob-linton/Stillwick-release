'use strict';
const {shape,pen,rod,line,local,lit,dye,rivet,oval,wash}=require('../neighbours/paint.cjs');
const {ease}=require('../neighbours/pose.cjs');

// The near wrist releases the seed. Keep the first grain airborne until
// the last one has passed the fingertips, then let them land separately.
function sow(c,hand,t) {
  const throwTime=ease(t,.22,.49);
  for(let j=0;j<11;j++) {
    const a=(t-.41-j*.012)/.36;
    if(a<0||a>1) continue;
    const v=Math.min(1,a*1.7);
    const x=(1-v)*(hand.x+5)+v*(45+a*(27+j%4*4));
    const y=(1-v)*hand.y+v*(-13+79*a*a-40*a*(1-a));
    oval(c,x,y,1.2,2.45,j%2?'#ffdb53':'#fff1af',throwTime+a*6);
  }
}
function basket(c) {
  shape(c,'M-16 -6Q-5 -23 16 -7Z',wash(c,'gold',13,-12));
  shape(c,'M-17 -6L-12 11Q0 19 13 11L17 -6Z',wash(c,'russet',16,-7,21));
  for(let x=-12;x<=12;x+=5)line(c,x,-3,.8*x,11,1.35,'#ffe281');
  pen(c,'M-14 3Q-3 8 14 3M-13 8Q-1 13 12 8','#863524',1.4);
  rod(c,-17,-5,17,-5,3.7,dye.gold[1]);
  pen(c,'M-10 -8Q0 -14 10 -8',lit,1.6);
}
function wheat(c) {
  for(let i=-2;i<=2;i++)local(c,0,0,.162*i,()=>{
    const h=24-3*Math.abs(i);
    line(c,0,14,0,-h,2.1,'#d58121');
    for(let j=0;j<4;j++)for(const s of [-1,1])
      oval(c,s*1.9,-h+j*3.5,1.8,3.9,j%2?'#fff291':'#efb838',s*.6);
  });
  rod(c,-5,3,5,3,4,dye.scarlet[1]);
  rivet(c,1,3,1.94);
}
function sickle(c,t) {
  local(c,0,0,-.27+ease(t,.3,.59)*1.7,()=>{
    rod(c,0,9,0,-17,4,dye.umber[1]);
    rod(c,-2,-10,2,-10,3,dye.gold[1]);
    shape(c,'M-2 -17C4 -31 23 -28 26 -15Q11 -24 2 -12Z',wash(c,'silver',17,-25));
    pen(c,'M2 -16Q11 -24 22 -18',lit,1.6);
  });
}
module.exports={sow,basket,wheat,sickle};
