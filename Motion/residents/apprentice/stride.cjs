'use strict';
const {shape,line,bone,gradient,cream}=require('./paint.cjs');
const shoe=require('./shoe.cjs');
const {posture}=require('./draw.cjs');
const {plant}=require('../footfalls.cjs');
const {facing}=require('../path.cjs');
const {legLight,tint}=require('./lighting.cjs');

// Both the pose and its registration point refer to the same shoe, even
// during a turn. The drawing changes around that anchor, never vice versa.
function placement(body,near,rest=false){
  const side=(near?1:-1)*body.direction;
  const foot=rest?plant(body,side):body.feet[side===1?1:0];
  const [x,y,size]=body.point, scale=size/160;
  const {waist,sway}=posture(body,rest);
  const dir=rest?body.direction:facing(foot.yaw);
  const u=160/foot.size;
  const hipX=x+(sway*body.direction-side*body.depth*7)*scale;
  const hipY=y+(waist+5+side*Math.cos(body.yaw)*2)*scale;
  const light=legLight(near?body.across:-body.across);
  const pose={light,across:Math.abs(Math.cos(foot.yaw)),depth:Math.sin(foot.yaw),
    hipX:(hipX-foot.x)*u*dir,hipY:(hipY-foot.y)*u,pitch:foot.pitch,lift:foot.lift,flex:foot.flex,
    x:rest?(foot.x-x)*u*dir:0,y:rest?(foot.y-y)*u:0};
  return {x:foot.x,y:foot.y,size:foot.size,facing:dir,pose};
}

function leg(c,p){
  const {light,knee,ankle,hipX,hipY}=p;
  const tone=tint(light);
  const hip={x:hipX,y:hipY};
  c.save();c.lineCap=c.lineJoin='round';
  c.translate(p.x,p.y);
  shoe(c,p,tone);
  bone(c,knee,ankle,h=>{
    c.scale(.86,h/32);
    shape(c,'M-7 -3 Q-10 6 -6 19 L-5 32 L5 32 Q6 24 7 11 L7 0Z',tone('#3e516b','#24304e'));
    for(const y of [18,22,26,30]) {
      line(c,-5,y,5,y-2,2.5,tone('#ecce9d','#9b8075'));
      line(c,1,y-1.2,5,y-2,.8,cream);
    }
    line(c,-5,6,-3,15,1.4,'#637893');
  });
  bone(c,hip,knee,h=>{
    c.scale(.81,h/32);
    shape(c,'M-10 -2 L10 -2 Q15 14 11 25 L12 31 L7 36 Q1 39 -8 36 L-12 29 Q-14 19 -10 -2 Z',
      gradient(c,-10,4,10,8,[tone('#243055','#1b203e'),tone('#455779','#293556'),tone('#273455','#151b32')]));
    shape(c,'M-10 12 L-2 31 L-8 26 L-5 35 L-11 31Z','#171c38',null);
    line(c,6,18,2,31,1.2,tone('#66708a','#485268'));
    line(c,-7,35,7,34,1.7,tone('#b27339','#694743'));
  });
  c.restore();
}
module.exports={placement,leg};
