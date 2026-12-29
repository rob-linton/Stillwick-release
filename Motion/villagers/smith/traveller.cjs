'use strict';
const {point,step}=require('./pose.cjs');
const {ink,edge,shape,gradient,hide,pen,at}=require('./paint.cjs');
const {steps}=require('./stride.cjs');
const {coat}=require('./coat.cjs');
const arm=require('./arms.cjs');
const portrait=require('./smith-face.cjs');

function relaxed(c,shoulder,swing,side,spread) {
  const elbow=point(shoulder.x+6+8*swing+spread*(11*side-6),shoulder.y+31-2*swing*swing);
  const glove=point(elbow.x-9+10*swing+spread*(9-4*side),elbow.y+29-3*swing*swing+2*swing);
  arm.upper(c,shoulder,elbow,1);
  arm.fore(c,elbow,glove,1);
  at(c,glove,.15-.24*swing,()=>{
    shape(c,'M-6 -4L5 -4L5 7Q1 11 -6 7L-8 1Z',gradient(c,-6,0,5,4,hide),ink,.95);
    pen(c,'M-4 3L-3 7M-1 4L0 8M2 4L3 7',edge,.74);
    shape(c,'M-5 -3Q-9 0 -7 4Q-5 6 -3 1','#df9758',ink,.86);
  });
}

function body(walk,phase,front) {
  const a=phase*2*Math.PI;
  const swing=walk?Math.cos(a-.15):0;
  const bob=walk?2.6*Math.cos(2*a-.78):front*1.3;
  const hip=point(0,4.4+bob);
  const angle=walk?-.075+.017*Math.sin(a):-.037*(1-front);
  const head=point(57*angle,hip.y-57-.43*bob);
  const pitch=.045-.06*front+(walk?.028*Math.cos(2*a-1.7):0);
  return {walk,phase,front,swing,hip,angle,head,pitch,
    look:.91-.5*front,blink:0,smile:.47,bend:0};
}
function traveller(c,action,t) {
  const progress=action==='turn'?step(t,0,11):0;
  const front=Math.sin(progress*Math.PI);
  const p=body(action==='walk',t/24,front);
  // The established forge portrait faces left. Mirror the full articulated
  // figure to walk east, passing through a front view before turning west.
  c.save();
  c.scale(progress>.5?1:-1,1);
  steps(c,p);
  const x=p.angle*47;
  relaxed(c,point(x-12-8*front,p.hip.y-44),-p.swing,-1,front);
  c.save();
  c.scale(.90+.13*front,1);
  coat(c,p);
  c.restore();
  portrait(c,p);
  relaxed(c,point(x+7+13*front,p.hip.y-44),p.swing,1,front);
  c.restore();
}
module.exports=traveller;
