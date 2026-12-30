'use strict';
const {local,shape,pen,fill,rod,line,rivet,oval,gradient,dye,ink,gold,lit}=require('../paint.cjs');
const {hub}=require('../../effects/brass.cjs');
const {counter}=require('./tradingDesk.cjs');

function parcel(c,x,y,tilt) {
  local(c,x,y,tilt,()=>{
    // The knot is the grip. Its base sits twenty points lower on the pan.
    shape(c,'M-5 -3L-2 -5L0 -3L5 -5L4 -2L2 1Q16 18 6 20H-6Q-15 18 -2 1Z',
      gradient(c,-9,2,8,16,['#fffbe2','#ffe2aa','#cc8051']));
    fill(c,'M-2 4L-4 12L-1 9L0 16L4 10L4 16L7 10Q12 18 5 19H-7Z','#ad604663');
    pen(c,'M-4 8L-6 15',lit,1.42);
    // Wheat on the flour sack matches the supply he takes to the bakery.
    pen(c,'M0 16V8M0 10L-2 8M0 13L-3 11M1 11L3 9M0 14L3 12','#9c3921',1.1);
    rod(c,-3,1,3,1,1.52,'#eb5133');
    rivet(c,3,2,1.56);
  });
}

function pedestal(c) {
  counter(c,'pine');
  rod(c,80,-74,80,-8,5,'#dc883e');
  line(c,79,-67,79,-13,1.36,lit);
  shape(c,'M77 -21H83L84 -13L91 -9H69L76 -13Z',gradient(c,73,-20,86,-9,dye.gold));
  rod(c,68,-7,92,-7,3.51,'#23626d');
  shape(c,'M63 -78Q80 -92 97 -78L91 -68H69Z',gradient(c,80,-86,80,-65,dye.ivory));
  pen(c,'M66 -77Q80 -88 94 -77','#b54e3f',1.26);
  for(let j=-3;j<=3;j++) local(c,80,-66,j*.215,()=>{
    line(c,0,-16,0,j%3?-14:-12,1.21,ink);
  });
}

function beam(c,angle) {
  local(c,80,-66,angle,()=>{
    rod(c,-22,0,22,0,3.4,'#e2a13f');
    line(c,-21,-1,20,-1,.87,lit);
    pen(c,'M-21 -2Q-6 -4 -4 -9M21 -2Q6 -4 4 -9','#cd8d38',1.62);
    rivet(c,-22,0,2.84); rivet(c,22,0,2.84);
  });
  local(c,80,-66,angle*2.3,()=>{
    shape(c,'M-2 0L0 -17L2 0Z','#e93326',ink,.74);
  });
  hub(c,80,-66,5.25);
}

function hooks(angle,sign) {
  return {x:80+sign*22*Math.cos(angle),y:-66+sign*22*Math.sin(angle)};
}

function weight(c) {
  const colour=gradient(c,-6,-12,7,1,dye.pine);
  rod(c,0,-16,0,-10,3,gold);
  rod(c,-3,-16,3,-16,2.7,gold);
  shape(c,'M-5 -12H5L8 -1H-8Z',colour);
  pen(c,'M-4 -10L-5 -5',lit,1.29);
  pen(c,'M-7 -3H7',gold,1.67);
  rivet(c,0,-7,2.41);
}

// Suspensions hang from rotating pins. The pans stay horizontal.
function scale(c,angle,loaded) {
  pedestal(c);
  for(const side of [-1,1]) {
    const {x,y}=hooks(angle,side);
    local(c,x,y,0,()=>{
      for(const dx of [-12.5,12.5]) rod(c,0,0,dx,34,1.12,gold,'#422636');
      oval(c,0,35,13,2.55,ink);
      if(side===1) local(c,0,35,0,()=>weight(c));
      else if(loaded) parcel(c,0,15,0);
      shape(c,'M-13 34Q-10 42 0 42T13 34Q0 37 -13 34Z',gradient(c,-12,34,9,41,dye.gold));
      line(c,-10,36,-1,37,.9,lit);
      rod(c,-13,34,13,34,1.64,gold);
    });
  }
  beam(c,angle);
}
module.exports={hooks,parcel,scale};
