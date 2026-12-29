'use strict';
const {shape,line}=require('./paint.cjs');
const {clamp,smooth,lerp}=require('../path.cjs');
const {tint}=require('./lighting.cjs');

// The toe comes into view around the planted heel. Keep the sole, ankle
// and ribbon on a single outline through front, back and profile.
module.exports=function shoe(c,{across,depth,pitch,pivot},tone) {
  const t=smooth(clamp(across/.76));
  const red=tone('#943c26','#57242a');
  const leather=tint(t)(tone('#fff1c6','#c99984'),red);
  const heel=lerp(-7,-6,t),toe=lerp(7,15,t),base=1-t;
  c.save();
  c.translate(pivot,0); c.rotate(pitch); c.translate(-pivot,0);
  c.scale(1-.45*t*(1-across),1);
  shape(c,`M${-5-t} ${-11-t} L${5-t} ${-11-t} L5 -8 Q7 -6 ${toe-2*t} ${-4-t}
    Q${toe+2} -2 ${toe-1} 0 L${heel+1} 0 Q${heel} -1 ${heel} -4Z`,leather);
  shape(c,`M${heel} -4 Q-1 ${-4+3*t} 3 -4 L${4+4*t} ${-4-4*t} L${5+6*t} ${-4-2*t}
    L${6+3*t} -4 L${toe} -4 Q${toe+2*t} ${base} ${toe-4} ${base}
    L${heel+2*base} ${base} Q${heel} 0 ${heel} -4Z`,red);
  line(c,-5,-1-.6*t,toe-2,-1-.6*t,1.3-.2*t,'#ed9e54');
  if(depth>0) {
    c.save(); c.globalAlpha*=1-t;
    shape(c,'M-5 -6 Q-1 -10 5 -6 L4 -4 Q1 -6 -5 -4Z','#ffd188',null);
    c.restore();
  }
  c.globalAlpha*=t;
  line(c,1,-7,7,-3,1.8,'#c75631');
  c.restore();
};
