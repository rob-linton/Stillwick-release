'use strict';
const {elbow}=require('../neighbours/arms.cjs');
const {shape,oval,pen,local,flower,rivet,lit,ink,gradient,wash}=require('../neighbours/paint.cjs');
const {beat}=require('../neighbours/pose.cjs');

// Tilt into the crook of the arm, then come upright across the chest
// through the turn. The head and both wrists follow the same rigid sling.
function cradle(p,action,i) {
  const {side,front,walk}=p;
  const hush=action==='teach'?beat(i,1,10,22,34):0;
  const sway=hush*Math.sin((i-10)*Math.PI/12);
  const x=(24+1.1*p.sway-2.1*hush+1.6*sway)*side;
  const y=-25+.74*p.flutter-3.2*hush;
  const angle=-.4*side+.065*p.sway-.06*hush+.1*sway;
  const at=(dx,dy)=>({
    x:x+dx*Math.cos(angle)-dy*Math.sin(angle),
    y:y+dx*Math.sin(angle)+dy*Math.cos(angle),
  });
  const far=elbow(p,-1,{...at(3*side-8*front,10),angle:-1.23*side});
  const near=elbow(p,1,{...at(6*side+9*front,5),angle:-1.17*side});
  p.pitch+=side*((walk?.1:.06)+.19*hush);
  p.nod+=.18*side+.64*hush;
  p.pass=0;
  const show=c=>local(c,x,y,angle,()=>swaddle(c,p));
  return {near,far,show};
}

function swaddle(c,p) {
  shape(c,'M-19 -8Q-14 -22 9 -19Q21 -17 21 -4Q20 12 0 13C-13 16 -26 5 -19 -8Z',
    wash(c,'ivory',20,-15,22));
  local(c,8*p.side,-11,.16*p.side+.055*p.flutter,()=>{
    oval(c,0,-1,12.2,11.8,ink);
    oval(c,0,-1,11.2,11,wash(c,'gold',10,-8));
    oval(c,.3,1,9.7,9,'#863631');
    oval(c,.3,1.2,9,8.4,gradient(c,0,-8,4,8,['#ef8755','#ffdfae','#ffb270']));
    shape(c,'M-10 -2Q-5 -13 7 -7Q5 -3 1 -3Q4 -6 1 -6Q-2 -2 -6 -2L-5 -4Z',
      wash(c,'umber',6,-7),ink,.66);
    for(const sign of [-1,1]) {
      local(c,sign*4,.75,0,()=>{
        pen(c,'M-2 -.2Q0 2.1 2 -.2',ink,1);
        oval(c,sign*1.8,2.2,2.15,.97,'#f27657a0');
      });
    }
    pen(c,'M-1 4Q0 5.1 1 4','#9c4336',.81);
    pen(c,'M-10 -4Q-6 -13 3 -11',lit,1.54);
  });
  shape(c,'M-19 -8Q-4 -6 19 0L15 7Q3 17 -13 11Q-22 7 -19 -8Z',
    wash(c,'azure',18,-8,18));
  shape(c,'M-21 -6Q-18 -1 13 8L9 12Q-7 18 -19 9Q-23 3 -21 -6Z',
    wash(c,'gold',18,-1,17));
  pen(c,'M-17 1Q-10 5 8 10M-5 .5L10 3',lit,1.26);
  flower(c,-12,5,3.7,'#fff7bd');
  rivet(c,-12,5,1.4);
}
module.exports=cradle;
