'use strict';
const {paint,fill,stroke,oval,within,fur,rim,pearl,ink,gradient}=require('./paint.cjs');
const expression=require('./expression.cjs');

// In profile the far ear narrows and moves toward the crown. The
// contrasting ears swivel separately at the start of a splash or yawn.
function ear(c,side,p) {
  const a=p.head;
  c.save();
  const near=side<0;
  c.translate(side*(13-(near?0:3)*a)-a*3.3,-10+1.3*p.curl);
  c.scale(side*(near?1:1-.27*a),1);
  c.rotate((near?.42:.12)*p.ears+.19*p.curl-.08*p.alert);
  const edge='M-9 -1 Q-4.6 -12.3 5.2 -19.8 Q7.88 -22.2 8.32 -18 Q10 -9 6.8 3 Z';
  paint(c,edge,fur(c,-20,21,'apricot'));
  within(c,edge,()=>{
    c.save(); c.translate(near?0:Math.min(1,(a+p.curl+p.reach)*2.5)*19,0);
    fill(c,'M-10 -7 L9 -25 L13 7 L-11 5Z',fur(c,-20,23,'charcoal'));
    c.restore();
  });
  stroke(c,'M-7 -3 Q-1 -14.2 5.7 -18.7',pearl,1.18);
  paint(c,'M-4.3 -3 Q-2 -8.7 5.46 -15.8 Q7.38 -9.09 4 .1Z',gradient(c,1,-14,0,.3,['#ffa99e','#ea858a','#a33e4b']),'#6e3a45',.99);
  fill(c,'M-5.2 -1.3 L-4.46 -6 L-1 -4.8 L-.54 -9.2 L1 -5.28 L4 -8.47 L3.4 -.9Z','#ffe1b9');
  stroke(c,'M2.8 -12 L4 -13.5 L4 -11.7',pearl,.59);
  c.restore();
}

function head(c,position,p) {
  c.save();
  c.translate(position.x,position.y);
  if(p.head<0) {
    c.scale(-1,1);
    p={...p,head:-p.head,gaze:-p.gaze};
  }
  c.rotate(p.pitch);
  const a=p.head;
  ear(c,1,p);
  ear(c,-1,p);

  const outline='M-20 -7 Q-21 -11.2 -16 -11.3 C-11.7 -21 11 -20.6 17 -11.48 '+
    'Q20.6 -8.37 20.54 -1.3 L22.73 .83 L20.7 1.32 L23.19 4.84 L21 4.62 '+
    'Q21.6 8.29 17 10.9 L17.65 12.9 L13.24 12.57 Q9.2 17.53 1.13 17.15 '+
    'Q-8.7 18.1 -13.3 13.3 L-17.1 13.24 L-16.67 11.6 Q-20 11 -22.66 8.1 '+
    'L-20 7.25 L-23.8 5.2 L-21.99 3 L-24 1 L-21.28 .02 Q-21.35 -4.8 -20 -7Z';
  paint(c,outline,fur(c,-13,32));
  within(c,outline,()=>{
    // The cream blaze follows the nose as it turns through the light.
    const m=a*19;
    c.save();
    c.translate(m,0);
    fill(c,'M-60 -32 H60 V6 Q22 7 13 3 L16 6 Q5 -1 4 -7 L1.7 -5.6 L-.52 -11.85 L-1.63 -7.3 L-2.32 -8.3 Q-4.38 -.01 -16 5 L-14 3 L-48 8Z',fur(c,-18,25,'apricot'));
    fill(c,'M-17 -11 Q-10 -10.4 -6.7 -7.67 Q-9.77 -13 -18.22 -14.08Z M4.2 -11.04 Q8.23 -15 16 -14 L18 -12 Q9 -11 4.2 -8.84Z','#b84929');
    fill(c,'M4.85 -17 Q4 -10.2 2.2 -10.1 L2.45 -19 Z M-4 -18 L-2.7 -11.61 Q-6 -14 -8.1 -18Z','#d55d2c');
    c.restore();

    // At the middle of a turn, both charcoal ear patches are visible.
    for(const s of [1,-1]) {
      const shift=Math.min(1,a*2.4+p.curl+p.reach);
      c.save();
      c.scale(s,1);
      c.translate(-9+s*(9*shift+.48*m),0);
      fill(c,'M-56 12 V-22 L-4 -20 Q-.77 -16 -6 -10 L-3 -12 L-4.46 -5.13 L-3.5 -4 Q-4 3 -12.88 5.2 L-11.49 6.62 L-20.9 5.2 L-20 7.04Z',fur(c,-20,27,'charcoal'));
      fill(c,'M-24 -8 Q-18 -14 -9 -14 L-11 -12 L-7 -12 Q-8 -8.6 -14 -8.6 L-12 -10 L-18 -8 L-17 -10.4Z','#75819a');
      fill(c,'M-34 -9 L-14 -5 L-24 -5.49 L-19 -1.96 L-28 -.6Z M-18 -19 Q-14 -16 -14.6 -11 Q-18 -15 -22 -16Z','#2c293c');
      c.restore();
    }

    stroke(c,'M-16 -10.65 Q-11 -18.57 3 -17.2 M5 -16.9 L9 -16','#ffedb4',1.13);
    fill(c,'M-25 4 Q-12 14 0 12 Q16 12 25 3 L21 17 L-3 25 L-22 13Z','#9f859347');
    stroke(c,'M-21 1 L-18 1.8 M-20 4 L-16 4.2 M16 3.76 L19 2.14',rim,.88);
    oval(c,-12+12*a,4,3.13,1.25,'#fb97886b');
    oval(c,13+12*a,4,2.3,1.24,'#fb97885b');
  });
  expression(c,p);
  c.restore();
}
module.exports=head;
