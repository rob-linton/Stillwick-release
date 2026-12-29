'use strict';
const {paint,dot,warmInk:ink}=require('./hair.cjs');
const {profile,ease}=require('./profile.cjs');
const {lerp}=require('../path.cjs');
const umber='#52282a', warmth='#f39a69';

function wash(c,x,y,rx,ry,colour) {
  c.save();
  c.translate(x,y); c.scale(rx,ry);
  const tint=c.createRadialGradient(0,0,0,0,0,1);
  tint.addColorStop(0,colour);
  tint.addColorStop(1,colour.slice(0,7)+'00');
  dot(c,0,0,1,1,tint);
  c.restore();
}

// One near ear moves continuously from the cheek to the nape. Keep
// its outer rim and stud in place as the opening turns out of sight.
function ear(c,x,width,back) {
  c.save();
  c.translate(x,-12.35); c.scale(width,1);
  paint(c,'M1.8 -1.4 C1.62 -4.7 -2.25 -4.62 -2.35 -1.5 C-2.4 1 -1 3.1 .16 3.13 Q2.4 3.2 1.8 -1.4Z','#ffcb9d',umber,.72);
  c.save(); c.translate(-.45*back,0); c.scale(1-.65*back,1);
  paint(c,'M1 -.24 Q.03 -3.8 -1.7 -1.2 Q-.6 -1.76 -.42 -.35 Q-.24 1.45 1 .85Z','#d8795d',null);
  c.restore();
  paint(c,'M-1.6 -2.1 Q-.63 -4 1 -2.6',null,'#ffedc9',.58);
  dot(c,.15,2.99,1.08,1.16,umber);
  dot(c,.15,2.9,.82,.91,'#f6b745');
  dot(c,-.1,2.61,.48,.53,'#fff4b4');
  c.restore();
}

// The upper lid sweeps across the iris. Both lips of the aperture meet
// along the same curve, allowing a relaxed blink or a smiling crescent.
function eye(c,blink,look,gazeY,smile,profile) {
  const open=1-blink, corner=.51*blink-.42*smile;
  const outer=-.1+corner, inner=.28+corner*.72-.26*profile;
  const arc=.97-1.66*smile;
  const top=arc*blink-open*(3.06-.22*smile);
  function upper() {
    c.beginPath(); c.moveTo(-3.65,outer);
    c.bezierCurveTo(-2.36+1.08*profile,top-.52*open,2.13+.7*profile,top+.21*open,3.54,inner);
  }
  if(open>.02) {
    c.save();
    upper();
    const lower=arc*blink+open*(2.66-.45*smile);
    c.bezierCurveTo(2.13+.65*profile,lower,-2.36+1.28*profile,lower-.54*profile,-3.65,outer);
    c.fillStyle='#fffaf0'; c.fill(); c.clip();
    const iris=c.createLinearGradient(0,-2.3,0,2);
    iris.addColorStop(0,'#231b26'); iris.addColorStop(.52,'#3e2524');
    iris.addColorStop(.8,'#814127'); iris.addColorStop(1,'#c37432');
    c.translate(look,gazeY);
    dot(c,0,-.12,2.36,2.82,'#331c21');
    dot(c,0,-.05,2.07,2.52,iris);
    dot(c,-.05,-.61,1.58,2.03,'#221822');
    dot(c,.33,1.63,.77,.24,'#ffd073');
    dot(c,-.86,-1.08,.81,.8,'#fffef3');
    dot(c,.96,.55,.36,.34,'#ffeac2');
    c.restore();
  }
  upper();
  c.lineWidth=.91; c.strokeStyle=ink; c.stroke();
  c.save(); c.translate(-3.48,outer);
  paint(c,'M.9 -.78 Q-.1 .05 -1.64 -1.05 Q-1.1 .38 .17 .57 L1 -.27Z',ink,ink,.22);
  c.restore();
  c.save(); c.globalAlpha*=open;
  paint(c,'M-3.42 -.71 Q-3.6 -1.38 -4.18 -1.75 M-2.9 1.06 Q-2.4 1.88 -.92 2',null,'#773a34',.36);
  paint(c,'M-3 -2.28 Q-1.7 -3.6 .3 -3.39',null,'#be7052',.38);
  c.restore();
}

function expression(c,x,w,side,{blink,smile,gaze,gazeY,across,yaw}) {
  if(w<=0) return;
  const profile=side<0?ease(yaw,49,92):0;
  c.save(); c.translate(x,-14.65); c.scale(-side*w,1);
  c.globalAlpha*=ease(w,0,.32);
  c.save();
  c.translate(-1.86-1.4*across,4.8-.53*smile);
  wash(c,-.3,.2,6.5,3.55,'#ef614968');
  wash(c,.5,-.35,4.9,1.7,'#ff857055');
  paint(c,'M-2.2 .65 L-1.54 -.26 M-.91 .61 L-.4 -.12 M.3 .18 L.64 -.31',null,'#d462527d',.36);
  dot(c,-1.12,-.91,.66,.31,'#fff4d0b8');
  dot(c,1.3,-.46,.27,.26,'#c0684b');
  c.restore();
  eye(c,blink,.1-side*(.66*across+.92*gaze)+.31*profile,.84*gazeY,smile,profile);
  c.translate(0,.2*blink-.33*smile);
  paint(c,'M-4.56 -3.88 Q-2.58 -6.47 2.38 -5.65 Q3.83 -5.36 3.36 -4.64 C.92 -4.81 -2.21 -5.66 -4.56 -3.88Z',umber,umber,.19);
  c.restore();
}

function face(c,left,right,chin,nose,turn,rear,oblique) {
  const jaw=.46-10.4*rear, lip=right-1.02+.19*turn;
  const tuck=ease(rear,.08,.91);
  const cheek=(a,b)=>lerp(a,b,oblique);
  c.beginPath(); c.moveTo(left,-12);
  c.quadraticCurveTo(left-.8,-26,(left+right)*.5,-26);
  c.quadraticCurveTo(right+1,-26,right,-16);
  c.bezierCurveTo(right-.04,-14.71,right+.9*turn,-13.25,nose-.28*turn,-11.75);
  // Both cheeks share the same outline at the centre of a turn. Only
  // project the far lip and the tip of the nose as she turns sideways.
  c.quadraticCurveTo(nose+.53*turn,-10.65,cheek(13,right-.16),cheek(-10,-9.42));
  c.quadraticCurveTo(cheek(12.95,lip-.27*turn),cheek(-9.8,-8.51-.91*tuck),
    cheek(12.84,lip),cheek(-9.4,-7.66-1.5*tuck));
  c.bezierCurveTo(cheek(12.8,lip+.5*turn),cheek(-9.2,-6.95-2*tuck),
    cheek(12.7,lip-.59*turn),cheek(-8.9,-6.59-2.14*tuck),
    cheek(12.6,lip-.34*turn),cheek(-8.6,-5.94-2.68*tuck));
  c.bezierCurveTo(cheek(11.8,lip-.86),cheek(-4.55,-3.1-5.8*rear),chin+3.34-2.67*rear,jaw,chin,jaw);
  c.bezierCurveTo(chin-3.34+1.4*rear,jaw,left+1.4,-4.55-2.8*rear,left+.6,-8.6-2.18*rear);
  c.quadraticCurveTo(left,-10,left,-12);
  const tone=c.createLinearGradient(0,-21,0,1);
  tone.addColorStop(0,'#ed986d'); tone.addColorStop(.26,'#ffce9f');
  tone.addColorStop(.61,'#ffddaf'); tone.addColorStop(1,'#ffc49a');
  c.fillStyle=tone; c.fill(); c.strokeStyle=umber; c.lineWidth=.88; c.stroke(); c.clip();
  wash(c,chin,-7,12,12,'#fff1bfa6');
  c.beginPath(); c.moveTo(left,-24);
  c.lineTo(left-2,0); c.lineTo(chin,jaw);
  c.quadraticCurveTo(left+1.5+2*turn,-6-3*rear,left+2,-15);
  c.lineTo(left+4,-20); c.quadraticCurveTo((left+right)*.5,-17.5,right-.9,-19.7);
  c.lineTo(right+1,-14); c.lineTo(right+2,-28);
  c.save(); c.globalAlpha*=oblique;
  c.fillStyle='#dc765460'; c.fill(); c.restore();
}

function features(c,nose,mouth,turn,yaw,smile) {
  c.save(); c.translate(nose,-10.14); c.globalAlpha*=1-ease(yaw,58,85);
  wash(c,-1,.04,2.95,2.37,'#ff82597a');
  paint(c,'M-.33 -2.34 Q-.13 -1 .81 -.17 Q1.04 .16 -.55 .8 Q-.25 -.3 -.33 -2.34Z',warmth,null);
  paint(c,'M-.39 .52 Q.51 .29 .63 -.28',null,'#a34e3b',.56);
  dot(c,-.46,-.87,.38,.42,'#fff1c7');
  c.translate(-turn*2.9,.5);
  dot(c,-.7,.05,.36,.19,'#ad583b');
  c.restore();

  const width=(2.72+.66*smile)*(1-.42*turn)*(1-ease(yaw,99,119));
  if(width<=0) return;
  c.save(); c.translate(mouth-.54*ease(yaw,76,101),-6.1-1.7*ease(yaw,93,119));
  c.scale(width/3,1-.58*ease(yaw,94,116));
  c.globalAlpha*=ease(width,0,.9);
  wash(c,0,.46,3.5,1.42,'#e057548c');
  const corner=-.03-.62*smile;
  c.beginPath(); c.moveTo(-3,corner);
  c.bezierCurveTo(-1.56,.39+.53*smile,1.6,.39+.49*smile,3,corner+.32*turn);
  c.lineWidth=.71; c.strokeStyle='#702c2c'; c.stroke();
  dot(c,-2.9,corner,.43,.41,'#953f32');
  dot(c,2.9,corner+.32*turn,.43,.41,'#953f32');
  dot(c,.02,1.48+.23*smile,1.1,.38,'#fff0c9');
  c.restore();
}

module.exports=function portrait(c,p) {
  const {yaw,across,smile}=p;
  const {temple,chin,x,w,far,fw,nose,mouth,rear,turn}=profile(yaw);
  const right=13.2+1.54*across+.6*rear;
  if(yaw<145) {
    c.save();
    c.globalAlpha*=1-ease(yaw,120,137);
    face(c,temple,right,chin,Math.max(right,nose),turn,rear,ease(yaw,0,33));
    expression(c,far,fw,1,p);
    expression(c,x,w,-1,p);
    features(c,nose,mouth,turn,yaw,smile);
    c.restore();
  }
  const back=ease(yaw,103,166);
  ear(c,temple-.95+.95*back,1-.25*back,back);
  if(yaw<36) ear(c,14.15+.028*yaw,-(1-ease(yaw,1,36)),0);
  if(yaw>141) ear(c,-15,-.75*ease(yaw,141,179),1);
  return temple;
};
