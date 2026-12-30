'use strict';
const {local,shape,fill,oval,pen,ink,lit,line,wash}=require('../paint.cjs');

// A folded wing hugs the flank. The primaries fan out and the far wing
// trails the near one on the downstroke. The bird faces left at rest.
function wing(c,open,phase,far) {
  const stroke=Math.sin(phase-(far?.38:0));
  const angle=-.03-open*(.39+1.11*stroke+(far?.62:0));
  local(c,-2,-1.5,angle,()=>{
    c.scale(1+open*.54,.85+.35*open);
    shape(c,'M0 3C-4 -1 0 -6 5 -4L14 -2L11 -.8L13 .5L9 1L10 2Q5 4 0 3Z',
      wash(c,far?'navy':'umber',7,-5,10),ink,.83);
    shape(c,'M-1 1Q-2 -3 3 -3L9 -1Q6 2 2 2Z',far?'#78534b':'#c4773c',ink,.62);
    pen(c,'M2 -3Q6 -2 4 .5M8 -2L6 .52',lit,1.03);
    pen(c,'M8 -.4L11 -.84M8 1L10 .72','#311e32',.8);
  });
}

// Feet are the registration point, including the short pecks. The breast
// tips forward while the toes stay on the stones or the outstretched palm.
module.exports=function sparrow(c,i,x,y,scale,facing,open,dive,peck) {
  local(c,x,y,0,()=>{
    c.scale(scale*facing,scale);
    const fold=open*open;
    for(const d of [-1.7,1.7]) {
      local(c,d,0,fold*.8,()=>{
        line(c,0,-5,-.8,0,1.17,'#512e29');
        line(c,-3,0,1,0,1.27,ink);
        line(c,-2.5,-.45,0,-.45,.63,'#ffae42');
      });
    }
    local(c,0,-6.8,dive-.81*peck,()=>{
      const beat=i*1.33;
      local(c,6,-.6,-.29+.15*Math.sin(i*.42)+.32*open,()=>{
        shape(c,'M-3 -2L12 -2L10 -.2L13 2L-2 2Z','#653333',ink,.89);
        pen(c,'M3 -.85H9',lit,.8);
      });
      if(open>.02) wing(c,open,beat,true);
      shape(c,'M-10 -5C-5 -11 6 -6 10 -1C6 4 -3 8 -8 4Q-11 1 -10 -5Z',
        wash(c,'ivory',6,-3,12),ink,.98);
      fill(c,'M-9 -2Q-6 -6 -1 -1Q-6 5 -8 2Z','#da8845');
      local(c,-6.9,-5.6,-.1+.12*Math.sin(i*.35)-.14*peck,()=>{
        shape(c,'M-5 -1L-10 .2L-4 2Z','#f69d3a',ink,.81);
        shape(c,'M-5 1C-9 -7 3 -9 6 -2L5 2Q-1 7 -5 1Z','#fff2cf',ink,.9);
        fill(c,'M-5.5 -1C-6 -6 3 -8 5.6 -2Q1 -4 -1 -1Z','#ae522a');
        pen(c,'M-4.6 -3Q-2 -6 1 -5','#ffbb79',.91);
        oval(c,1,1,2.35,1.85,'#4e282c',-.5);
        oval(c,-3.2,-.72,1.61,1.6,ink);
        oval(c,-3.68,-1.25,.6,.58,'#ffffff');
      });
      wing(c,open,beat,false);
    });
  });
};
