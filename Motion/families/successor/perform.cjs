'use strict';
const {pose}=require('../../neighbours/pose.cjs');
const carriage=require('../../neighbours/carriage.cjs');
const oven=require('../../neighbours/jobs/baker.cjs');
const {parts}=require('../../neighbours/jobs/pages.cjs');
const {acting}=require('../../neighbours/social/acting.cjs');
const gesture=require('../../neighbours/social/hands.cjs');
const {performance}=require('../../neighbours/teaTime/motion.cjs');
const {successor}=require('../wardrobe.cjs');

// Use the very same shutter, crank, peel, loaf and saucer registrations.
// The new baker brings his own proportions, gait and collar to each pose.
module.exports=function perform(page,action,i) {
  if(page==='salon'&&(action!=='sit'||i!==0)) {
    const p=performance(successor,action,i);
    return {p,hands:p.hands};
  }
  if(page==='social') {
    const p=acting(successor,action,i);
    return {p,hands:gesture(p,action,i)};
  }
  const part=parts.indexOf(page);
  const rest=part>=0||page==='salon';
  const p=pose(successor,rest?'stand':action,rest?0:i);
  return {p,hands:part>=0?oven(p,48*part+i):carriage(p)};
};
