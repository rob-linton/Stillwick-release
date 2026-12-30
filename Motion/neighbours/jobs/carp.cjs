'use strict';
const {local,shape,oval,pen,fill,ink,wash,lit,gradient}=require('../paint.cjs');

// A little festival carp. The mouth hoop is the fixed point. Cloth and
// twin ribbons lag the head as the silk fills, pulls and folds again.
module.exports=function carp(c,i,full) {
  const ripple=Math.sin(i*.33)*.16*full;
  local(c,29,0,ripple,()=>{
    shape(c,'M-3 -5Q4 1 16 -9L14 -4L18 -5Q19 0 14 3L17 8Q8 3 -3 5Z',
      wash(c,'scarlet',16,-7,14),ink,1.05);
    pen(c,'M0 0Q6 0 14 -5M0 2L11 4','#ffc868',1.37);
    fill(c,'M9 0L17 -4L15 0Z','#fff4cb');
    local(c,13,1,.25*Math.sin(i*.37-1.6),()=>{
      shape(c,'M0 0Q5 -5 12 -2L9 -1L10 1Q4 -1 0 2Z','#ffcf50',ink,.68);
      shape(c,'M-2 2Q4 1 10 5L7 5L7 8Q2 3 -2 4Z','#43dad1',ink,.65);
    });
  });
  shape(c,'M7 -6Q12 -14 24 -12L22 -9L28 -9L25 -5L17 1Z',
    wash(c,'azure',11,-12),ink,.96);
  shape(c,'M0 -10C11 -13 20 -8 32 -4L32 4Q21 6 16 9Q6 12 0 10Q-4 0 0 -10Z',
    gradient(c,3,-10,8,10,['#ffdc62','#ff5931','#ba1434','#772541']),ink,1.12);
  fill(c,'M1 1C9 9 18 5 31 1L31 3Q24 4 15 8Q6 11 1 9Z',lit);
  shape(c,'M0 -10Q4 -2 0 10L-2 10Q-6 1 -2 -10Z',wash(c,'gold',3,-10,17),ink,.94);
  for(const x of [12,18,24]) {
    const h=(32-x)/3.7;
    local(c,x,-1,0,()=>{
      pen(c,'M0 '+(-h)+'Q6 '+(-h*.5)+' 0 0Q6 '+(h*.5)+' 0 '+h,'#ffda78',1.32);
    });
  }
  pen(c,'M11 -8Q16 -7 20 -5M26 -4L29 -3','#fff0a8',1.42);
  local(c,12,3,.35*Math.sin(i*.4),()=>{
    shape(c,'M-1 0Q7 0 11 4L8 5L9 8Q1 7 -1 0Z',wash(c,'jade',6,-2),ink,.83);
    pen(c,'M1 1L7 5','#a6ffff',1.05);
  });
  oval(c,6.5,-2,5.36,5.28,ink);
  oval(c,6.5,-2,4.6,4.5,'#ffeda9');
  oval(c,6,-2,3.44,3.38,ink);
  oval(c,5,-3.1,1.28,1.29,'#fff');
};
