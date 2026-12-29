'use strict';
const {paint,trace,pipe,metal,ink,sun,brass,gradient,line,rivet,arc,hub,TAU}=require('./enamel.cjs');

// Each long spar fans the silk out from a common crank. A trailing
// edge twists behind the stroke. Sunlight glances off the outer cells.
function wing(c,angle,span,chord,roll,front){
  c.save(); c.rotate(angle); c.scale(span/82,chord);
  c.transform(1,0,.25*Math.sin(roll),1,0,0);
  const silk=gradient(c,-24,-11,-31,8,front?
    ['#ffed93e8','#fffeeac8','#83edecb3','#2797c59a']:
    ['#fffde3ec','#c6fffbc2','#6bd9e3a0','#3376af9c']);
  const shape='M-3 0 C-19 -5 -43 -16 -70 -12 C-84 -10 -89 -1 -71 5 C-51 14 -20 4 -3 0Z';
  paint(c,shape,silk,'#60341e',1.15);
  trace(c,'M-4 0 Q-37 -8 -75 -9 M-2 0 Q-40 -3 -77 2 M-31 0 L-48 8 M-51 1 L-62 7 M-65 2 L-70 5','#866040',.85);
  trace(c,'M-11 -1 Q-34 -6 -67 -6 M-34 -7 L-45 -12 M-49 -8 L-59 -13 M-63 -9 L-69 -12','#aa7938',.64);
  trace(c,'M-7 -1 C-34 -11 -57 -15 -72 -11 Q-86 -8 -80 -1','#ffe9a1',1.6);
  trace(c,'M-24 -7 Q-57 -17 -77 -9 M-45 6 L-52 5','#fffef6',1.1);
  paint(c,'M-73 -10 C-82 -7 -83 -3 -79 -1 L-67 -6Z','#e4572f','#7f481f',.76);
  line(c,-4,0,-27,-3,2.1,brass);
  rivet(c,-14,-1.5,1.6);
  c.restore();
}

function wings(c,t,front){
  const cycle=TAU*(1.21*t+.055*Math.sin(1.17*t));
  const up=Math.sin(cycle), trail=Math.sin(cycle-.68);
  c.save(); c.translate(front?-8:-4,front?-6:-18);
  if(front){
    wing(c,.18+.32*trail,60,.79+.21*Math.cos(cycle),cycle,true);
    wing(c,.54+.32*up,83-8*up,.91+.19*Math.cos(cycle-.45),cycle,true);
    pipe(c,'M-3 -6 L4 14',4.2);
    line(c,-7,-2,0,8,2.4,ink);
    line(c,-7,-2,0,8,1.15,sun);
  }else{
    wing(c,1.76+.27*trail,47+5*trail,.79+.13*up,cycle,false);
    wing(c,1.09+.3*up,53+2*up,.88+.18*up,cycle,false);
  }
  hub(c,0,0,5.35);
  const crank=cycle+.65;
  rivet(c,3.7*Math.cos(crank),3.7*Math.sin(crank),1.16);
  c.restore();
}

function propeller(c,t){
  pipe(c,'M-55 4 L-80 4',3.6);
  paint(c,'M-73 0 L-63 0 Q-59 4 -63 8 H-73Z',metal(c,0,8));
  c.save(); c.translate(-78,4); c.scale(.36,1);
  for(let i=0;i<3;i++){
    const a=t*TAU*2.25+i*TAU/3;
    arc(c,0,0,20,a-.48,a,2.15,'#fffdc299');
    c.save(); c.rotate(a);
    paint(c,'M0 -1 Q8 -5 17 -4 Q25 -4 21 1 Q16 5 0 1Z',metal(c,-5,10,'mahogany'),ink,1.8);
    trace(c,'M15 -3 L17 2 M18 -3 L20 1','#ffd869',1.6);
    c.restore();
  }
  c.restore();
  rivet(c,-78,4,3.7);
}
module.exports={wings,propeller};
