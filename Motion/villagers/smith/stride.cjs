'use strict';
const {point,pulse,step}=require('./pose.cjs');
const {leg}=require('./coat.cjs');

// One stride moves eighty design points. During double support each shoe
// still advances backwards by exactly that amount per second. Roll about
// the loaded edge of the sole, then ease the ankle past the planted foot.
const travel=80, support=.58;
function footprint(phase,ground) {
  const air=Math.max(0,(phase-support)/(1-support));
  const x=travel*(phase-support/2-step(air,0,1));
  const y=ground-9*Math.sin(Math.PI*air)**2;
  const angle=.19*(1-step(phase,0,.075))-.55*pulse(phase,.42,.6,.66,.89)
    +.19*step(phase,.83,1);
  const pivot=angle>0?9:-22;
  return {angle,x:x+pivot*(1-Math.cos(angle)),y:y-pivot*Math.sin(angle)};
}

function trouser(c,hip,shoe,side,bend) {
  const a=shoe.angle;
  const ankle=point(shoe.x+21*Math.sin(a),shoe.y-21*Math.cos(a));
  const x=hip.x+side*4,y=hip.y;
  const u=ankle.x-x,v=ankle.y-y;
  const d=Math.hypot(u,v);
  const k=bend*Math.sqrt(Math.max(0,44*44-d*d/4))/d;
  const knee=point(x+u/2-v*k,y+v/2+u*k);
  leg(c,point(x,y),knee,ankle,shoe);
}

// In a turn each toe leaves the ground separately. The feet move apart
// slightly as the hips square up, giving the torso room to change sides.
function steps(c,p) {
  for(const side of [1,-1]) {
    const ground=109-(side>0?3:0)*(1-p.front);
    if(p.walk) {
      trouser(c,p.hip,footprint((p.phase+(side>0?.5:0))%1,ground),side,.80);
    } else {
      const lift=p.front*(1-p.front)*(side===1?9:4);
      const shoe={x:side*(9+6*p.front),y:ground-lift,angle:0,front:p.front};
      trouser(c,p.hip,shoe,side,.22*(1-p.front));
    }
  }
}
module.exports={footprint,travel,support,steps};
