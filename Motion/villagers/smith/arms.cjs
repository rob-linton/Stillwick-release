'use strict';
const {serving}=require('../../residents/bread.cjs');
const {shape,line,bone,gradient,rivet,ink,edge,lit,sea,hide,skin,fill,pen,at}=require('./paint.cjs');

function upper(c,from,to,side) {
  bone(c,from,to,h=>{
    c.scale(side,h/33);
    shape(c,'M-8 1Q-8 -7 0 -8Q8 -9 10 1C12 9 6 14 7 26Q11 35 1 37Q-6 37 -8 33Z',
      gradient(c,-7,10,8,14,skin),edge);
    fill(c,'M-7 17L8 13L6 22L-1 21L-6 25Z','#ad4c36');
    shape(c,'M-11 -4Q-10 -11 -3 -11Q7 -12 11 -7Q16 3 11 11L13 17L-10 20L-13 13L-10 10Z',
      gradient(c,-10,0,12,11,sea));
    fill(c,'M-11 3Q-5 11 5 10L2 7L10 10L8 13L-8 16Z','#20304a');
    pen(c,'M-8 -5Q-5 -9 3 -8M-8 7L-2 10','#8fdbb6',1.36);
    shape(c,'M-11 14Q3 10 12 12L12 16L10 18L11 19L9 22Q-2 21 -10 24L-13 19L-11 17Z',
      gradient(c,-7,14,10,23,['#fff2c9','#e4d8bb','#877777']),ink,.98);
    pen(c,'M-10 18Q-1 15 8 16M-7 21L-2 20','#976766',.79);
    pen(c,'M-8 15L2 13','#fffceb',1.2);
  });
}

function fore(c,elbow,wrist,side) {
  bone(c,elbow,wrist,h=>{
    c.scale(side,h/32);
    shape(c,'M-7 0C-7 -5 6 -7 7 -1C11 9 5 24 5 32L-5 32Q-6 21 -8 15Q-10 5 -7 0Z',
      gradient(c,-7,2,8,9,skin),edge,1.1);
    fill(c,'M1 -2Q4 -2 6 0Q10 5 4 20L-1 20Q6 3 1 -2','#a44436ac');
    pen(c,'M-5 -1Q-8 6 -6 10','#ffdf99',1.34);
    shape(c,'M-9 13Q0 10 9 13L6 28L7 31L-6 33Z',gradient(c,-9,14,6,28,hide));
    pen(c,'M-6 14Q2 12 8 14M-5 17L-4 24','#ffbf70',1.2);
    shape(c,'M-8 23Q-1 20 7 21L7 26L-7 28Z','#522636',ink,.83);
    rivet(c,-3,25,1.95);
  });
}

function grip(c,point,angle) {
  at(c,point,angle,()=>{
    shape(c,'M-6 -3Q-7 -6 -2 -6L3 -6Q8 -5 7 0L5 5L-3 5Q-8 3 -6 -3Z',
      gradient(c,-5,-4,3,5,hide),ink,.94);
    pen(c,'M-3 3L-2 -1M.2 4L1 -1M3 3L4 -1',edge,.82);
    shape(c,'M-7 -2Q-8 -6 -5 -6L1 -5Q4 -3 1 -2L-4 -3L-5 0','#e38e54',ink,.84);
    line(c,-6,-5,-1,-4,1.22,lit);
  });
}
function palm(c,p) {
  at(c,p.wrist,-.68+Math.sin(p.t*.48)*.23,()=>{
    for(let k=-1.5;k<=1.5;k++){
      const length=14-1.7*Math.abs(k);
      line(c,k*2,-3,k*3.1,-length,3.9,ink);
      line(c,k*2,-3,k*3.1,-length,2.54,'#d68249');
    }
    shape(c,'M-4 3L-6 -4L-5 -7Q3 -8 5 -6L7 -9Q10 -10 9 -7L5 -1L4 3',
      gradient(c,-4,-7,2,3,hide),ink,.84);
    pen(c,'M-4 -5L-3 -1M6 -6L3 -3','#f1b475',.91);
  });
}
function collect(c,p) {
  at(c,p.wrist,0,()=>{
    shape(c,'M5 -5L4 1Q0 5 -8 3L-12 1Q-13 -2 -9 -2L-2 -3L-1 -7Z',
      gradient(c,0,-6,-4,4,hide),ink,.9);
    if(p.carry) {
      c.save(); c.translate(-13,-1);
      serving(c,false);
      c.restore();
    }
    pen(c,'M-3 3L-8 1M0 2L-3 1','#eeb175',.8);
    shape(c,'M3 -6Q1 -8 -4 -6L-4 -4Q-1 -3 2 -2','#db8245',ink,.81);
  });
}
module.exports={upper,fore,grip,palm,collect};
