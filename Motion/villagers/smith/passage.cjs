'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {point,blend,step,pulse,pose}=require('./pose.cjs');
const {leg,coat}=require('./coat.cjs');
const portrait=require('./smith-face.cjs');
const arm=require('./arms.cjs');
const tools=require('./tools.cjs');

// The forge's left jamb and sloping roof cut off the passage behind it.
// Keep the anvil and tools on the shop side of this cut.
const opening=new Path2D('M-126 -112H65L48 -92L47 -90V-84L50 -83L48 -80Q42 -80 42 -71V-19H40V119H-126Z');

function threshold(c,t,ready) {
  const progress=step(t,6,35);
  const rise=step(t,3,13), relax=step(t,5,16);
  const first=step(t,6,18),second=step(t,15,29),third=step(t,23,35);
  const bob=pulse(t,5,8,10,16)+pulse(t,16,20,20,24)+pulse(t,24,28,30,35);
  const x=10+96*progress,y=8-6*rise-9*progress+3*bob;
  const hip=point(x,y);
  const place=(a,b)=>point(x+a,y+b);
  const attitude={
    hip,angle:-.19+.18*rise,
    head:blend(ready.head,place(-4,-57),rise),pitch:ready.pitch+.35*rise-.1*bob,
    look:rise,blink:pulse(t,3,5,5,7),smile:.35*rise,bend:0
  };
  // One step brings the front boot into the shadow. The other leg is
  // already hidden by the anvil long before the smith clears the doorway.
  leg(c,place(7,0),point(24+66*second,50),point(30+63*second,91));
  leg(c,place(-8,0),point(-22+44*first+60*third,49-8*bob),
    point(-36+43*first+73*third,102-12*first-9*pulse(t,6,11,12,18)));
  const far=blend(ready.far,place(-19,-46),rise);
  const near=blend(ready.near,place(19+4*rise,-47),rise);
  const lead=blend(ready.lead,place(-25,-16),relax);
  const elbow=blend(ready.back,place(29,-18),relax);
  const left=blend(ready.hammer,place(-30,12),relax);
  const right=blend(ready.tool,place(16+9*bob,11),relax);
  arm.upper(c,far,lead,1);
  arm.fore(c,lead,left,-1);
  arm.grip(c,left,ready.swing-.5*relax);
  coat(c,attitude);
  portrait(c,attitude);
  arm.upper(c,near,elbow,-1);
  arm.fore(c,elbow,right,1);
  arm.grip(c,right,-.26+.43*relax);
}

function passage(c,action,i) {
  // An arrival retraces the same planted steps, now walking forward.
  const t=action==='depart'?i:action==='arrive'?35-i:35;
  const p=pose('rest',0);
  const release=step(t,0,5);
  p.hammer.x+=5*release;
  p.hammer.y+=4.8*release;
  p.swing-=.235*release;
  p.tool.y+=7*release;
  if(t<35) {
    c.save();
    // Pull the elbow in from in front of the jamb before passing behind it.
    const inset=19*(1-step(t,3,10));
    c.translate(inset,0);
    c.clip(opening);
    c.translate(-inset,0);
    threshold(c,t,p);
    c.restore();
    tools.block(c);
  }
  tools.pin(c,p);
  tools.tongs(c,p);
  tools.hammer(c,p);
  if(t<=5) {
    arm.grip(c,p.tool,-.26);
    arm.grip(c,p.hammer,p.swing);
  }
}
module.exports=passage;
