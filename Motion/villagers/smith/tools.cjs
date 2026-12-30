'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {shape,oval,line,rod,gradient,disk,rivet,ink,edge,lit,brass,metal,fill,pen,at}=require('./paint.cjs');

// Trace the unmodified foreground in the market film. Both the anvil horn
// and the recessed stone pedestal mask a different part of the far arm.
function block(c) {
  c.save();
  c.clip(new Path2D('M-36 3.7L-33 2L-11 1L-9 0L-3 -1L46 -1L77 1V130H-30L-31 63L-28 60L-10 57L-9 51L-4 50Q9 38 -1 29L-10 23L-11 21L-34 11L-36 9Z'));
  c.clearRect(-38,-2,120,140);
  c.restore();
}
function pin(c,p) {
  const light=p.impact<0?0:Math.max(0,1-p.impact/10);
  const g=c.createRadialGradient(-1,-3,1,-1,-3,15+light*5);
  g.addColorStop(0,'#ff9b30c9');g.addColorStop(1,'#ff672000');
  oval(c,-1,-3,21,12,g);
  shape(c,'M-12 -1L-10 -4L10 -4L16 -2L11 .5L-9 .4Z',
    gradient(c,-10,-2,12,-2,['#ffb834','#ffd741','#ff9641','#ad4031']),edge,.83);
  line(c,-9,-3,9,-3,1.27,light>.4?'#fffcec':'#fffac2');
}

function tongs(c,{tool}) {
  const a=Math.atan2(tool.y+2,tool.x-11);
  at(c,{x:11,y:-2},a,()=>{
    const length=Math.hypot(tool.y+2,tool.x-11)+8;
    for(const k of [-1,1]) {
      rod(c,0,k*1.5,9,0,2,'#687582');
      rod(c,9,0,length,-k*3.2,1.85,'#556578');
    }
    rivet(c,9,0,2.8);
    line(c,1,-2,7,-1.1,.84,lit);
  });
}

function hammer(c,p) {
  at(c,p.hammer,p.swing,()=>{
    shape(c,'M-14 -2L-11 -3L26 -2L27 2L-13 3Z',gradient(c,0,-3,0,3,['#ffd88b','#bd6334','#642332']));
    pen(c,'M-10 -2L15 -1.5','#ffdda6',.7);
    for(let x=-10;x<7;x+=3) pen(c,`M${x-1} -2l2 4`,'#713036',1.1);
    shape(c,'M21 -10L33 -10L33 -7L31 -5L31 4L33 5L33 8L20 8L20 5L22 4L22 -6L21 -7Z',
      gradient(c,21,-1,33,-1,metal),ink,1.2);
    fill(c,'M21 -10L33 -10L30 -8L22 -8Z',lit);
    shape(c,'M19 -5L22 -5L22 4L19 4Z',brass,ink,.9);
    line(c,20,-5,20,3,.94,lit);
    line(c,22,4.5,31,4.5,1.4,'#c0d9db');
    disk(c,27,-.4,2.65,'#382434',ink,.82);
    rivet(c,27,-.4,1.75);
  });
}

function spark(c,{impact}) {
  if(impact<0||impact>=9) return;
  c.save();
  c.globalAlpha=1-impact/9;
  if(!impact) {
    fill(c,'M-11 -1L-20 -8L-9 -4L-11 -12L-6 -5L4 -3L10 -10L8 -4L16 -8L9 -1Z','#ffffbd');
  }
  // Small short-lived scatter with separate arcs and weight.
  for(const [dx,dy] of [[-4,-3],[-2,-5.2],[.7,-3],[2.4,-5],[4,-2]]) {
    const x=(impact+2)*dx,y=-2+impact*dy+impact**2*.32;
    if(y>0) continue;
    const u=x-.84*dx,v=y-.84*(dy+impact*.64);
    line(c,x,y,u,v,2.3,'#ff7734');
    line(c,x,y,u,v,1.25,'#fffcae');
  }
  c.restore();
}
module.exports={block,pin,tongs,hammer,spark};
