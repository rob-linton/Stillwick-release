'use strict';
const {shape,pen,rod,line,local,lit,disk,rivet,gradient,ink,wash,flower}=require('../neighbours/paint.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');

// Same double-ruled sheet at the desk and in the recipient's hands. The
// crease travels towards the reader as the flap rotates around its fold.
function letter(c,open,stamp,writing=1) {
  const t=1-2*open,y=-8+11*t;
  shape(c,'M-14 -8L14 -8L14 9H-14Z',wash(c,'ivory',18,-9));
  line(c,-12,7,12,7,.79,'#bc6954');
  for(let j=0;j<3;j++) {
    const v=Math.min(1,3*writing-j);
    if(v>0) pen(c,'M-9 '+(j*3-3)+'h'+((18-j)*v),'#69424c',1.12);
  }
  if(open>.5) {
    const scale=open*2-1;
    local(c,0,-8,0,()=>{ c.scale(1,scale);
      shape(c,'M-14 0V-12H14V0Z','#ffefd2');
      pen(c,'M-11 -4H2M-11 -7H-1','#974a31',1);
      flower(c,8,-6,3.6,'#db3550');
    });
  } else {
    shape(c,'M-14 -8H14L14 '+y+'L-14 '+y+'Z','#fffae1');
    pen(c,'M-14 -8L0 '+y+'L14 -8','#a15c51',1.24);
    pen(c,'M-13 8L-3 '+(y-1)+'M13 8L3 '+(y-1),'#8b4f42');
    if(stamp) fade(c,stamp,()=>{
      disk(c,0,y-1,4.1,'#99253a',ink,.92);
      disk(c,0,y-2,3.19,'#e63534','#ed6c38',.71);
      pen(c,`M-1 ${y-3}L0 ${y-1}L1 ${y-3}`,lit,.79);
    });
  }
}

function feather(c,x,y) {
  local(c,x,y,.43,()=>{
    rod(c,1,-3,-9,-30,2.28,'#e9a332');
    shape(c,'M-8 -28Q-16 -32 -18 -39L-14 -39L-19 -43Q-20 -49 -22 -50Q-8 -49 -7 -39L-9 -36L-6 -37Q-4 -31 -8 -28Z',
      gradient(c,-19,-40,-6,-37,['#8df3ec','#33b9ad','#144461']));
    pen(c,'M-17 -46L-9 -30M-14 -41L-10 -40','#fff5cd',1.03);
    shape(c,'M-2 -6L2 -6L1 1Z','#273041');
  });
}

function seal(c,x,y) {
  local(c,x,y,0,()=>{
    shape(c,'M-6 0L-5 -4L-2 -6V-12Q-10 -21 0 -24Q10 -21 2 -12V-6L5 -4L6 0Z',wash(c,'scarlet',9,-19));
    rod(c,-5,-3,5,-3,2.49,'#ffc55b');
    rivet(c,-1,-18,2.19);
  });
}

function book(c,t) {
  shape(c,'M-18 -6Q-10 -5 0 0Q7 -6 17 -8L16 10Q9 11 0 17Q-9 12 -17 11Z',wash(c,'jade',18));
  pen(c,'M-16 -2Q-10 -2 0 4Q7 -2 16 -4M0 4V15M-15 8L-2 12','#ffe891',1.2);
  flower(c,-9,4,3.45,'#ffad42');
  shape(c,'M-13 -9Q-7 -9 0 0Q0 -12 14 -11L17 -8Q8 -7 0 1Q-9 -5 -17 -6Z',lit);
  shape(c,'M0 0Q'+(13*Math.cos(t*Math.PI))+' -1 '+(15*Math.cos(t*Math.PI))+' '+(-9-12*Math.sin(t*Math.PI))+'Q1 -10 0 0Z','#fffbdc','#a1633e',.7);
}
module.exports={letter,feather,seal,book};
