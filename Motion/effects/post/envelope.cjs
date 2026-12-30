'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {paint,trace,pipe,metal,ink,sun,gradient,line,rivet,hub}=require('./enamel.cjs');

// The post tower's ginkgo seal, stitched across the centre panel.
function crest(c){
  c.save();
  c.translate(11,2);
  paint(c,'M0 13 Q-8 0 -25 -2 Q-25 -10 -19 -10 Q-18 -16 -12 -15 Q-8 -20 -3 -19 L0 -11 L3 -19 Q10 -20 13 -15 Q19 -16 20 -10 Q26 -9 25 -2 Q9 0 0 13Z',
    gradient(c,0,-19,3,13,['#fff49a','#ffc641','#d87214']),'#9c4d20',1.45);
  for(const x of [-19,-11,-5,5,11,19]){
    const y=-18+.44*Math.abs(x);
    const vein='M0 11 Q'+x*.3+' -2 '+x+' '+y;
    trace(c,vein,'#c68320',1.35);
    c.save(); c.translate(-1,-.4); trace(c,vein,sun,.75); c.restore();
  }
  trace(c,'M0 8 Q-1 18 -9 19 Q-16 20 -12 15 M0 9 Q1 18 9 19 Q16 20 12 15','#974825',2.6);
  trace(c,'M0 9 Q1 18 9 18 M0 9 Q-1 18 -8 18','#ffe678',1.3);
  c.restore();
}

function stabiliser(c,trim){
  const fin='M-71 -16 C-93 -20 -94 -45 -126 -40 Q-116 -28 -114 -3 L-92 2Z';
  paint(c,fin,trim,ink,1.8);
  trace(c,'M-112 -35 Q-104 -33 -95 -21 L-110 -24Z',sun,1.6);
  pipe(c,'M-122 -39 L-107 -9',2.6);
  trace(c,'M-109 -37 Q-100 -35 -88 -23','#ffde78',1.8);
}

const silk='M-108 0 C-89 -23 -50 -47 5 -47 C61 -47 99 -23 107 0 C100 24 61 44 5 44 C-46 44 -91 23 -108 0Z';
const shell=new Path2D(silk);
function envelope(c,west){
  const trim=west ?
    gradient(c,0,-43,0,40,['#adffec','#369eab','#186188','#14335a']) :
    metal(c,-44,88,'vermilion');
  stabiliser(c,trim);
  c.save(); c.scale(.91,-.8); c.translate(-8,0); stabiliser(c,trim); c.restore();
  paint(c,silk,gradient(c,-5,-46,5,45,
    ['#ffe5a2','#ffffed','#fff4cb','#f4cf8e','#bc805d','#754050']),ink,2.1);
  c.save(); c.clip(shell);
  // Narrow bands of reflected sky run along each inflated strip of silk.
  paint(c,'M-110 0 C-52 19 42 35 108 0 Q16 80 -110 0Z','#9b625832',null);
  paint(c,'M-98 -6 C-52 -41 43 -49 94 -13 Q63 -24 -1 -22 Q-50 -20 -98 -6Z','#fffef6a8',null);
  for(const side of [1,-1]){
    c.save(); c.scale(side,1);
    const sash='M46 -48 C87 -30 89 29 48 47 L80 48 C113 19 110 -23 84 -48Z';
    paint(c,sash,trim,'#78371c',1.6);
    trace(c,'M51 -47 C90 -26 91 25 53 45 M74 -47 C107 -22 106 24 77 46','#ffe688',2.1);
    for(const [x,y] of [[83,-19],[85,0],[83,19]]){
      c.save(); c.translate(x,y); c.rotate(y*.023);
      paint(c,'M0 -7 Q1 -1 5 0 Q1 1 0 7 Q-1 1 -5 0 Q-1 -1 0 -7Z',sun,'#b67525',.8);
      c.restore();
    }
    c.restore();
  }
  for(const h of [-45,-25,0,26,44]){
    const path='M-108 0 C-54 '+h+' 57 '+h+' 107 0';
    trace(c,path,'#99543094',1.35);
    c.save(); c.translate(0,-1.1); trace(c,path,'#fffad99c',1); c.restore();
  }
  // Hoops curve with the hull. Keep the centre bay free for the seal.
  for(const [x,bow] of [[-66,-17],[-45,-12],[-17,-6],[37,7],[60,16]]){
    const path='M'+x+' -48 q'+bow+' 49 0 96';
    trace(c,path,'#8b5227',1.75);
    c.save(); c.translate(-1.25,0); trace(c,path,'#ffda85',1.08); c.restore();
    rivet(c,x+bow/2,0,2.1);
  }
  crest(c);
  trace(c,'M-69 -28 Q-50 -38 -23 -41 M-14 -42 L-1 -43','#fffff9',2.9);
  c.restore();
  for(const side of [1,-1]){
    c.save(); c.scale(side,1);
    paint(c,'M98 -13 Q105 -11 111 -3 L119 0 L111 3 Q105 11 98 12 Q104 0 98 -13Z',metal(c,-12,24),ink,1.65);
    hub(c,105,0,5.2);
    c.restore();
  }
}
module.exports=envelope;
