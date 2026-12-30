'use strict';
const {local,shape,fill,pen,rod,rivet,line,ink,lit,oval,wash,dye}=require('./paint.cjs');
function pannier(c) {
  shape(c,'M-11 -13L15 -13L11 12Q0 17 -10 12Z',wash(c,'gold',15,-14,28));
  for(const x of [-8,-2,4,10]) {
    line(c,x,-12,x-2,12,.91,'#843424');
    line(c,x+1,-12,x,12,.84,lit);
  }
  for(let i=-8;i<=10;i+=5) pen(c,'M-10 '+i+'q10 3 21 0','#7e3721',1.31);
  rod(c,-11,-12,15,-12,4.1,'#b46933');
  pen(c,'M-11 -13L10 -13','#ffd981',1.17);
  rod(c,-10,12,10,12,2.4,'#bb6730');
}
function pack(c) {
  shape(c,'M-12 -22L11 -22L14 12Q1 16 -13 12Z',wash(c,'pine',14,-20,30));
  for(const y of [-21,11]) rod(c,-12,y,13,y,4,'#ad522d');
  rod(c,-12,-23,-12,14,3,'#9f4f2a');
  rod(c,-8,-11,8,-11,5,'#bc6f38');
  for(const x of [-8,7]) {
    rod(c,x,-21,x,10,2.8,'#ce713a');
    rivet(c,x,-11,2.3);
    rivet(c,x,9,2.17);
  }
  local(c,0,-28,-.1,()=>{
    shape(c,'M-13 -6H10Q17 0 10 6H-13Z',wash(c,'ivory',12,-6));
    oval(c,-11,0,5.3,6.3,ink);
    oval(c,-11,0,4.3,5.3,'#ffdd9a');
    pen(c,'M-11 -4Q-6 -4 -9 2Q-12 5 -13 0Q-14 -2 -11 -1','#a86333',1.12);
    rod(c,1,-6,1,6,2.87,dye.scarlet[1]);
    rivet(c,2,-1,2.5);
  });
  shape(c,'M-7 -4Q0 -6 7 -4L7 6Q0 8 -7 6Z',wash(c,'russet',7));
  pen(c,'M-5 -2Q0 5 5 -2',lit,.93);
  rivet(c,0,1,2.45);
}
function bag(c) {
  shape(c,'M-13 -10L11 -11L14 11Q6 15 -11 14Z',wash(c,'umber',16,-11,16));
  fill(c,'M-12 1L10 -4L12 8Q0 13 -9 12Z','#9f4b26');
  shape(c,'M-12 -14H11L12 -4L2 4L-12 -2Z',wash(c,'russet',13,-17));
  pen(c,'M-11 -11L6 -12M-9 -4L2 1L9 -3',lit,.91);
  for(const x of [-8,7]) rod(c,x,-5,x,10,3,dye.umber[1]);
  rivet(c,1,-2,2.86);
}
function behind(c,p) {
  if(!['fisher','merchant'].includes(p.r.key)) return;
  const fisher=p.r.key==='fisher';
  local(c,(fisher?-24:-29)*p.side,(fisher?-6:-16)+1.64*p.flutter,.08*p.side-.028*p.sway,()=>{
    if(fisher) pannier(c); else pack(c);
  });
}
function strap(c,p) {
  if(!['post','fisher','merchant'].includes(p.r.key)) return;
  const messenger=p.r.key==='post';
  const x=messenger?-15:-20;
  c.save();
  c.transform(p.side+.61*p.front,0,0,1,0,0);
  const path='M'+x+' -4Q5 -17 0 -49';
  pen(c,path,ink,6.82); pen(c,path,'#8e4630',4.68);
  pen(c,'M-10 -10Q2 -22 -2 -37','#f7be73',1.31);
  rivet(c,-4,-23,2.5);
  c.restore();
  if(messenger) local(c,-15*p.side,-4+1.56*p.flutter,.08-.08*p.swing,()=>bag(c));
}
module.exports={behind,strap};
