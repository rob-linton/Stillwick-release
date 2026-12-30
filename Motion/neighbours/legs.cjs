'use strict';
const {shape,fill,pen,rod,bone,rivet,local,wash,dye,ink,lit}=require('./paint.cjs');
const {stride,ease}=require('./pose.cjs');
const {cos,sin,PI}=Math;

// Positive side is the near foot. During support the heel travels exactly
// opposite the root. Rock the shoe about a fixed heel or toe at either end.
function step(p,side) {
  let x=side*18, lift=0, roll=0;
  if(p.walk) {
    const phase=(p.t+.03+(side===1?0:.5))%1;
    const swing=Math.max(0,(phase-.56)/.44);
    x=stride*(.28-phase+ease(swing));
    lift=p.r.lift*sin(PI*swing)**1.4;
    const heel=-.12*(1-ease(phase,0,.084));
    const toe=.36*ease(phase,.46,.65);
    roll=heel+toe-.48*ease(phase,.71,1);
  } else if(p.turning) {
    const f=Math.min(p.t,1-p.t)*2;
    const pivot=side===1?ease(f,.04,.48):ease(f,.51,.88);
    x-=side*7*pivot;
    lift=sin(PI*pivot)*(side===1?4:3);
    roll=.1*sin(PI*pivot);
  }
  const edge=roll<0?-7:15;
  const dx=edge*(1-cos(roll))+8*sin(roll), dy=8*(1-cos(roll))-edge*sin(roll);
  return {x:x+dx,y:-8-lift+dy,roll};
}

function shoe(c,p,a) {
  const {r}=p;
  local(c,a.x,a.y,a.roll,()=>{
    c.translate(-3.6*p.front,0);
    c.scale(.72+p.side*.28,1);
    shape(c,'M-7 -10L5 -12L7 -3Q8 0 14 1Q18 2 16 6L14 7L-7 7Z',wash(c,r.boot,12));
    shape(c,'M-7 4Q0 7 16 4L16 7L13 8L2 8L-1 7L-2 8H-7Z',dye[r.boot][3],ink,.86);
    pen(c,'M-5 -3Q3 -3 7 -7M-4 -6L4 -8','#f9b658',1.2);
    pen(c,'M8 1L13 2M-5 1L-5 -2','#ffcf91',.9);
    rivet(c,1,-5,1.54);
  });
}

function trousers(c,p,a,b) {
  const {r}=p;
  bone(c,a,b,h=>{
    c.scale(1,h/43);
    shape(c,'M-10 -2Q-6 -12 9 -6Q14 14 10 31L12 38L9 47Q1 53 -10 45Q-15 39 -12 34Z',
      wash(c,r.bottom,13,5,28));
    fill(c,'M10 18Q2 27 3 38L-5 34L2 43L-8 41L8 47L10 41L8 35Z',dye[r.bottom][3]+'a0');
    pen(c,'M-7 12Q-10 23 -8 29M-9 35L-5 38',dye[r.bottom][0],1.3);
    if(r.key==='child') {
      shape(c,'M-11 34Q-2 39 11 35L12 41Q4 45 -11 41Z',dye.navy[1]);
      pen(c,'M-10 39L8 40',lit);
    }
  });
}

function calf(c,p,a,b) {
  const {r}=p, short=r.key==='child';
  bone(c,a,b,h=>{
    c.scale(1,h/43);
    if(short) {
      rod(c,0,-8,0,21,12,'#f8b078');
      pen(c,'M-4 6L-4 10','#ffe8bd',1.5);
    }
    const cloth=short?'ivory':r.skirt?'ivory':r.bottom;
    c.save();
    if(short) {c.translate(0,20);c.scale(.86,.56);}
    shape(c,'M-9 -1Q-2 -5 9 0Q11 10 7 18L8 24L5 31L5 42H-6L-9 24L-7 21Z',wash(c,cloth,10,4,18));
    pen(c,'M-7 5Q-1 11 3 9M6 17L-3 21',dye[cloth][2]);
    if(short) pen(c,'M-8 3L8 3',dye.azure[1],3.2);
    c.restore();
    const top=['post','merchant','fisher'].includes(r.key)?17:30;
    shape(c,'M-8 '+top+'q6 3 16 0l-2 '+(43-top)+'H-6Z',wash(c,r.boot,8,top));
    rod(c,-8,top,8,top,3.5,dye[r.boot][1]);
    pen(c,'M-6 '+(top+2)+'L-4 41',dye[r.boot][0]);
    if(top===17) pen(c,'M-6 21L5 28L-6 34L5 39M5 21L-6 28L5 34','#cc8654',.99);
  });
}
function kneeAt(p,a,b) {
  const dx=b.x-a.x,dy=b.y,d=Math.hypot(dx,dy);
  // Bent two-link leg. Let the hip foreshorten under the fabric at full reach.
  const allowance=44.1**2-(d/2)**2;
  const bend=Math.sqrt(10+14*Math.log1p(Math.exp(allowance/14)))*p.side;
  return {x:(a.x+b.x)/2+dy*bend/d,y:dy/2-dx*bend/d};
}
function draw(c,p,side) {
  const a={x:side*p.front*9,y:0}, sole=step(p,side), b={...sole,y:sole.y-p.hip};
  const knee=kneeAt(p,a,b);
  if(p.r.skirt) {
    // Only the shin emerging below the skirt is visible. Its top remains
    // under the hem as the knee lifts inside the pleats.
    calf(c,p,{x:knee.x*.46,y:39},b);
  } else {
    calf(c,p,knee,b);
    trousers(c,p,a,knee);
  }
  shoe(c,p,b);
}
module.exports={draw,step,kneeAt,shoe,calf,trousers};
