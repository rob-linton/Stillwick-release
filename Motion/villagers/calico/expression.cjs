'use strict';
const {paint,oval,gradient,stroke,within,ink,rim,fill}=require('./paint.cjs');
const {ease}=require('./motion.cjs');

function eye(c,x,y,s,p,far) {
  if(s<.05) return;
  c.save();
  c.translate(x,y);
  c.scale(s,1);
  const a=p.alert, openness=(1-p.closed)*(.94+.2*a);
  const glint=p.gaze*1.25;
  const arch=far?1:-1;
  stroke(c,'M-3 -6 Q0 -8 3.1 -6.5',far?'#ffc772':'#ffe2a1',1.15);
  if(openness<.12){
    stroke(c,'M-4 0 Q-.5 2.8 4 -.8',ink,1.65);
    stroke(c,'M-3 1.4 Q-.4 3 3 1.1','#f9c393',.66);
  } else {
    c.scale(1,openness);
    const outline='M-4.8 -1 Q-4.4 -5.6 -.2 -5 Q4 -5.2 4.32 -1 C4.81 5.3 -3 5.72 -4.8 -1Z';
    paint(c,outline,gradient(c,0,-4,0,4,['#142538','#20636a','#79bb8d','#d7ed9c']),ink,1);
    within(c,outline,()=>{
      oval(c,glint,-1,2.28+a*.65,4.13,'#101726');
      oval(c,-1.83,-2.5,1.12,1.17,rim);
      oval(c,1.92,.25,.46,.45,'#f3fff0');
      stroke(c,'M-2.8 2 Q-.3 4 2 2.18','#ecffc0',.56);
    });
    stroke(c,`M${-arch*4.6} -1 Q0 -8 ${arch*5.1} -1.65`,ink,1.12);
  }
  c.restore();
}

function expression(c,p) {
  const a=p.head;
  const mx=a*19;
  const base=4+.7*a;
  eye(c,-9+15*a,-.22,1-.08*a,p,false);
  eye(c,9+11*a,-.42,1-ease(a,.29,.91),p,true);

  c.save();
  c.translate(mx,base);
  c.scale(1-.18*a,1);
  fill(c,'M-9.2 0 Q-5.4 -3 0 -1 C4.5 -2.2 6.7 .6 6.3 3 Q4.9 8.6 -1.4 8 Q-8 8.1 -9.2 0Z','#fff9ed');
  if(p.lick>.06) {
    const d=p.lick*4;
    paint(c,`M-3.7 3 Q-1.7 ${9+d} .55 ${6+d} Q1.2 ${6+d} 2.1 3Z`,'#f6817b',ink,1);
  }
  stroke(c,'M-4.5 2.96 Q-2.4 4.5 -.1 1.9 Q1.3 3.75 3.47 2.7 M0 2.05 L0 0',ink,.87);
  paint(c,'M-2.79 -1.3 Q0 -2.6 2.84 -1.2 Q2.88 .33 .15 1.2 Q-2.68 .2 -2.79 -1.3Z','#dc7975',ink,.76);
  oval(c,-1.1,-1.08,.67,.29,'#ffe7c9');
  for (const [x,y] of [[-6,1],[-5.7,3],[-4.1,1.88],[5.1,1]]) oval(c,x,y,.49,.44,'#986965');
  c.restore();

  // Bend the whiskers along the cheeks and foreshorten their far roots.
  for(const s of [-1,1]){
    c.save();c.translate(mx,base);c.scale(s*(s>0?1-.55*a:1+.25*a),1);
    const length=s>0?26:27+5*a;
    const lines=`M7 1 Q17 -2 ${length} -4 M6 2 Q18 1 ${length+2} 2 M6 3 Q17 4 ${length-3} 8`;
    stroke(c,lines,'#633934a1',1.1);
    stroke(c,lines,'#fffdf2',.65);
    c.restore();
  }
}
module.exports=expression;
