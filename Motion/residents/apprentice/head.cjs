'use strict';
const {paint,ink,shade,chestnut,crown,bun,ribbon,nape}=require('./hair.cjs');
const portrait=require('./portrait.cjs');
const {ease}=require('./profile.cjs');
const fallback={away:-1,back:-.72,profile:0,front:.72,toward:1};

function curl(c,temple,sway,scale) {
  c.save();
  c.translate(temple,-21); c.scale(scale,1); c.rotate(.087*sway);
  paint(c,'M-2 2 C4 5 -1 12 3 15 C.5 11 6 8 2 2 L2 -1',shade,ink,.6);
  paint(c,'M1.4 2 C4 7 .7 10 2 13',null,'#ac5836',.48);
  paint(c,'M2 2 C6 6 1 10 5 13.5',null,ink,.42);
  c.restore();
}

// The two sides of a slightly off-centre part sweep to the temples. Keep
// the part on the same side as she turns through a front view.
function lock(c,span,long,sway) {
  c.save();
  c.scale(span/15,1);
  c.transform(1,0,.035*sway,1,0,0);
  const edge=long?
    'M0 -14 C7 -17 17 -10 15 5 Q14 1 11 -1 L12 1 Q6 0 3 -6 Q4 -3 7 -1 C3 -2 0 -5 -1 -9':
    'M0 -14 Q13 -14 15 4 Q12 1 9 -5 Q9 -2 11 0 Q5 -1 3 -7 Q3 -4 4 -3 Q0 -5 -1 -8';
  paint(c,edge,chestnut(c,7,-16,19),ink,.72);
  paint(c,'M1 -13 Q10 -14 13 -4 Q9 -10 5 -9 L6 -7 Q3 -9 1 -13Z','#a05d3f77',null);
  paint(c,'M4 -9 Q7 -11 10 -9 L9 -9 L11 -7 L8 -8 L7 -7 L6 -8Z','#d4844f87',null);
  paint(c,'M5 -9 L6 -9.2 M7.5 -8.6 L9 -8.2',null,'#ffda90',.56);
  paint(c,'M1 -7 Q3 -3 5 -2 M9 -6 C13 -1 14 -2 15 3',null,'#48262a',.38);
  c.restore();
}

function fringe(c,temple,sway,across,yaw,direction) {
  if(yaw>=151) return;
  const behind=ease(yaw,94,130);
  // The side lock wraps over the cheek before the ear reaches the nape.
  c.save();
  const retreat=ease(yaw,120,151);
  c.globalAlpha*=1-retreat;
  curl(c,temple+.7*behind,sway,(1+.39*behind)*(1-.86*retreat));
  c.restore();
  if(yaw<36) curl(c,13.2+across,sway,-(1-ease(yaw,1,36)));
  c.save();
  const left=temple-2.5, right=15.7+across;
  c.translate((left+right)/2,-20); c.scale((right-left)/30,1);
  c.globalAlpha*=1-ease(yaw,114,145);
  const part=-4.5*direction*(1-.56*across);
  c.translate(part,0);
  lock(c,-15-part,direction<0,sway*direction);
  lock(c,15-part,direction>0,sway*direction);
  c.scale(direction,1);
  paint(c,'M-1 -12 Q-1 -4 -6 0 Q-2 -1 -.5 -6 Q1 -1 5 -.7 Q.5 -4 1 -11Z','#67362d',null);
  paint(c,'M-.6 -7 Q-1 -2 -5 0 M0 -7 Q1 -.5 6 -.5',null,ink,.42);
  paint(c,'M-1 -11 Q-.5 -18 6 -18 M-2 -13 Q-8 -19 -12 -12',null,ink,.49);
  c.restore();
}

// Local positive X points along the walk. Keep asymmetric details of the hair
// in screen space as the torso switches between its two mirrored drawings.
module.exports=function head(c,{view='profile',blink=0,sway=0,depth=fallback[view],
  across=Math.sqrt(Math.max(0,1-depth*depth)),direction=1,smile=0,gaze=0,gazeY=0}={}) {
  const yaw=Math.atan2(across,depth)*180/Math.PI;
  c.save();
  // Exactly front and back have a single drawing for either approach.
  if (across<.00001 && direction<0) {
    c.scale(-1,1);
    direction=1;
    gaze=-gaze;
  }
  const x=-15*across*direction+.44*sway;
  const y=-31-1.8*depth;
  c.lineCap=c.lineJoin='round';
  c.save(); c.scale(direction,1);
  bun(c,x,y,sway);
  ribbon(c,x,-24-6*depth,sway);
  crown(c,sway,Math.min(1,Math.max(0,.47-.50*depth+.72*direction*across)));
  c.save(); c.globalAlpha*=Math.min(1,Math.max(0,.2-depth*1.15));
  nape(c,true); c.restore();
  c.restore();
  const temple=portrait(c,{yaw,across,blink,smile,gaze,gazeY});
  fringe(c,temple,sway,across,yaw,direction);
  if(depth>0) {
    // The hair hides the bow as her bun passes behind the crown.
    const edge=-5-20*depth;
    c.beginPath();
    c.moveTo(-32,-50);
    c.lineTo(edge+9,-50);
    c.quadraticCurveTo(edge-9,-26,edge,-10);
    c.lineTo(-32,-10); c.closePath(); c.clip();
  }
  c.scale(direction,1);
  bun(c,x,y,sway);
  ribbon(c,x,-24-6*depth,sway);
  c.restore();
};
