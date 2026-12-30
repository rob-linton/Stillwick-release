'use strict';
const portrait=require('../residents/apprentice/portrait.cjs');
const {profile}=require('../residents/apprentice/profile.cjs');
const {shape,local,pen,ink,line,oval,dye,rivet,lit,gradient}=require('./paint.cjs');
const edge='#5e2a24';

// The same eye-line and nose registration as the apprentice, with a
// heavier jaw, lids and brows for four of the adults.
function eye(c,p,x,scale,look) {
  if(!scale) return;
  local(c,x,-14.7,0,()=>{
    c.scale(scale,1);
    const {r}=p;
    const h=1-p.eyes;
    oval(c,-1,4,4.4,1.8,'#ef735447');
    if(h>.06) {
      oval(c,0,0,3.29,1.88*h,'#fff6d5');
      oval(c,look,.08,1.59,1.81*h,ink);
      oval(c,look-.45,-.79*h,.48,.48*h,lit);
    }
    pen(c,'M-3.44 -.1Q-1 '+(-3.56*h-p.smile)+' 3.33 -.45',edge,.95);
    pen(c,'M-2.85 1.08Q-2.3 1.75 -.6 1.72',edge,.45);
    const slope=r.key==='post'?-.36:r.key==='baker'?.76:0;
    c.translate(0,-.29*p.smile); c.rotate(-slope*.37);
    shape(c,'M-4.3 -3.5Q-3 -6 3.5 -4.7L2.8 -3.5Q-2 -4.4 -4.3 -3.5Z',dye[r.hair][1],edge,.5);
  });
}
function features(c,p,s,v) {
  const {temple,x,w,far,fw,chin,nose,turn,mouth}=v;
  const {r}=p;
  const dark=r.key==='merchant'||r.key==='fisher';
  const skin=dark?['#db7949','#ffbd7d','#e89462']:['#e68a56','#ffda9a','#f4a577'];
  const right=13+1.7*s.across;
  const jaw=r.key==='baker'?1.6:.74;
  const peak=Math.max(right,nose+dark);
  shape(c,'M'+temple+' -11 Q'+(temple-2)+' -30 3 -28 Q'+right+' -27 '+right+' -16'+
    ' Q'+(right-.1)+' -13 '+peak+' -11 L'+(right-.5)+' -9 Q'+right+' -2 '+
    (chin+2)+' '+jaw+' Q'+(chin-8)+' '+(jaw+1)+' '+temple+' -8Z',gradient(c,0,-24,0,3,skin),edge,.86);
  for(const [u,amount] of [[temple-.6,1],[13.7,1-s.across]]) {
    if(amount<.07) continue;
    oval(c,u,-12,2.84*amount,3.6,edge);
    oval(c,u,-12,2.34*amount,3.02,skin[1]);
    oval(c,u+.41,-11.7,1.32*amount,1.55,skin[0]);
  }
  eye(c,p,x,w,.84*s.across);
  eye(c,p,far,-fw,-.84*s.across);
  local(c,nose,-10.8,0,()=>{
    pen(c,'M-1 -1.38L0 .82L-1.31 1.2','#9c4328',.55);
    line(c,-1,-.48,-.62,.1,.63,lit);
  });
  local(c,mouth,-5.75,0,()=>{
    c.scale(1-.4*turn,1);
    pen(c,'M-3.5 '+(-p.smile)+'Q-.1 1.69 3.08 '+(-p.smile),edge,.86);
    oval(c,-.3,1.33,1.31,.32,'#ffdaa3');
  });
  if(r.key==='baker'||r.key==='merchant') local(c,mouth,-7.6,0,()=>{
    for(const side of [1,-1]) {
      c.save(); c.scale(side*(side===1?1-.57*turn:1),1);
      shape(c,'M0 0Q2 -2 6 -.2Q9 1 9 -2Q10 4 4 2L0 1Z',dye[r.hair][2],ink,.55);
      pen(c,'M2 -.4L5 .33',dye[r.hair][0],.65);
      c.restore();
    }
  });
  if(r.key==='merchant') local(c,chin,-1,0,()=>{
    shape(c,'M-4 -2L2 -1Q7 -1 6 -3Q6 3 3 8L2 6L1 9Q-3 5 -4 -2Z',dye.raven[2],ink,.68);
    pen(c,'M-2 0Q-1 4 1 6',dye.raven[0],.58);
  });
  if(r.key==='fisher') {
    for(let i=-4;i<=2;i++) line(c,chin+i*1.67,-1.54-.15*i*i,chin+i*1.7,-.1-.15*i*i,.68,edge);
  }
}
function glasses(c,{temple,x,w,far,fw},key) {
  line(c,temple,-13,x,-13,.83,ink);
  for(const [u,scale] of [[x,w],[far,fw]]) {
    if(scale<=0) continue;
    local(c,u,-13.3,0,()=>{
      c.scale(scale,1);
      oval(c,0,0,4.66,4,key==='elder'?'#c1f7f94d':'#9bf2ff82');
      c.beginPath(); c.ellipse(0,0,4.66,4,0,0,Math.PI*2);
      c.strokeStyle='#663328'; c.lineWidth=1.25; c.stroke();
      c.strokeStyle='#ffd063'; c.lineWidth=.72; c.stroke();
      pen(c,'M-3 -.5Q-2 -2 -1 -2.5',lit,.87);
    });
    if(key==='merchant') break;
  }
  if(key==='elder'&&fw) line(c,x+4*w,-13,far-4*fw,-13,.82,edge);
  if(key==='merchant') rivet(c,temple-1,-8,1.92);
}
module.exports=function face(c,p,s) {
  const v=profile(s.yaw);
  if(['child','tea','fruit','elder'].includes(p.r.key)) portrait(c,s);
  else features(c,p,s,v);
  if(p.r.key==='elder'||p.r.key==='merchant') glasses(c,v,p.r.key);
  if(p.r.key==='elder') pen(c,'M'+(v.x-3)+' -8l-1 -.76m1 1.73l-1 -.2','#b0644a',.6);
  return v.temple;
};
