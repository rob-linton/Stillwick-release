'use strict';
const { TAU, gradient, disk, line, finish, rivet } = require('../brass.cjs');
const { track, stroke } = require('./west-track.cjs');
const { ink, honey, light, seed } = require('./west-style.cjs');
const roof = x => 335 + .064*(x-1074) - .00046*(x-1188)**2;
const ridge = x => 299 + .071*(x-1113);

// A curved tiled canopy with upturned corners, ridge tiles and a clock.
function canopy(c) {
  const tiles=gradient(c,1176,300,1173,342,['#244567','#81bfce','#2d6982','#16314f','#1f4a64']);
  c.beginPath();
  c.moveTo(1052,roof(1052));
  c.quadraticCurveTo(1086,318,1113,299);
  c.lineTo(1288,ridge(1288));
  c.quadraticCurveTo(1306,333,1339,roof(1339));
  for (let x=1339; x>=1052; x-=7) c.lineTo(x,roof(x));
  c.closePath();
  finish(c,tiles,ink,2.2);
  for (let i=0; i<36; i++) {
    const x=1055+i*8, r=1114+i*4.93;
    const h=roof(x);
    line(c,r,ridge(r),x,h,3.8,'#163149a9');
    line(c,r-.9,ridge(r),x-1,h,1.35,i%3?'#8ed2d9':'#cdf1ed');
    for (let n=1; n<4; n++) {
      const a=n/4, u=r+(x-r)*a, v=ridge(r)+(h-ridge(r))*a;
      line(c,u+1,v,u+5.8,v+.44,1,'#152a4169');
      if (seed(i+n*20)>.58) line(c,u+1,v-.6,u+4,v-.35,1,'#fffbea97');
    }
  }
  for (const [a,b,edge] of [[1052,1339,roof],[1110,1290,ridge]]) {
    stroke(c,a,b,edge,6,ink);
    stroke(c,a,b,edge,4.35,'#844927');
    stroke(c,a,b,x=>edge(x)-1.15,1.45,light);
    for (const x of [a,b]) {
      line(c,x,edge(x),x,edge(x)-8,2.8,ink);
      rivet(c,x,edge(x)-8,3.45);
    }
  }
  for (let x=1057; x<1338; x+=8) {
    disk(c,x,roof(x)+2,2.35,'#38617a','#1b2c3c',.9);
    disk(c,x-.6,roof(x)+1.5,1.1,'#bfdedf',null);
  }
  const x=1180, y=321;
  disk(c,x,y,18.4,'#155665',ink,1.8);
  disk(c,x,y,15,gradient(c,x,y-14,x,y+14,['#93613b','#ffe6a5','#fffbd1']),'#eba653',2.4);
  for (let i=0; i<12; i++) {
    const a=TAU*i/12, s=Math.sin(a), v=-Math.cos(a);
    line(c,x+10*s,y+10*v,x+13*s,y+13*v,i%3?1:2,ink);
  }
  line(c,x,y,x+8,y-5,1.6,ink);
  line(c,x,y,x-5,y-5,2.3,ink);
  rivet(c,x,y,2.2);
}

function platform(c) {
  const glass=gradient(c,1187,355,1180,422,['#122337','#28607b','#84c7ce','#ffefc1']);
  const posts=[1078,1121,1163,1204,1244,1282,1319];
  c.beginPath();
  c.moveTo(1077,321);
  c.lineTo(1320,337);
  for (let x=1320; x>=1077; x-=3) c.lineTo(x,track(x));
  c.closePath();
  finish(c,gradient(c,0,344,0,440,['#241d25','#583631','#ba7240','#52372c']));
  for (let i=0; i<posts.length-1; i++) {
    const x=posts[i]+3, w=posts[i+1]-x-3, y=roof(x)+21, h=track(x)-y-34;
    c.beginPath();
    c.roundRect(x,y,w,h,[w/2,w/2,1,1]);
    finish(c,glass,'#f3bb65',1.8);
    c.save();
    c.clip();
    // The opposite bank breaks up the reflections in the glazing.
    for (let j=0; j<14; j++) {
      const u=x+seed(x+j)*w, v=y+h-(4+seed(x-j-1)*13);
      line(c,u,v,u,y+h,5,j%3?'#3c656c9c':'#314953ab');
      line(c,u,v+2,u,v+5,2.5,'#fff4b29c');
    }
    line(c,x+w*.7,y,x+w*.2,y+h,6,'#ffffee52');
    line(c,x+w*.88,y,x+w*.38,y+h,2,'#d8fffc99');
    for (const offset of [.25,.5,.75]) line(c,x+w*offset,y,x+w*offset,y+h,1.8,'#592c22');
    line(c,x,y+15,x+w,y+15,2.2,'#59372e');
    for (const dx of [0,w]) line(c,x+dx,y+21,x+w*.5,y+9,1.4,'#e9a955');
    c.restore();
    line(c,x,y+h+2,x+w,y+h+2,2.2,'#3d261f');
    for (let j=0; j<6; j++) {
      const u=x+2+j*(w-4)/5;
      line(c,u,y+h+5,u,y+h+20,1.4,j%2?'#e5a85c':'#7d4629');
    }
  }
  stroke(c,1076,1321,x=>track(x)-10,13,'#68453a');
  stroke(c,1076,1321,x=>track(x)-15,3,'#fadca2');
  for (const x of posts) {
    const y=roof(x)+10, bottom=track(x)-11;
    for (const delta of [-17,17]) {
      line(c,x,y+21,x+delta,y,4,ink);
      line(c,x,y+18,x+delta,y,1.3,honey);
    }
    line(c,x,y-10,x,bottom,8,ink);
    line(c,x,y-10,x,bottom,5,gradient(c,x-2,y,x+3,y,['#467682','#0e4a52','#0b2630']));
    line(c,x-1.4,y-8,x-1.4,bottom,1.2,'#8fdacf');
    for (const v of [y,y+6,bottom-4,bottom]) {
      line(c,x-4,v,x+4,v,3.4,'#6c3f25');
      line(c,x-4,v-1,x+4,v-1,1.35,'#ffcf70');
    }
  }
  for (const x of [1099,1299]) {
    const y=roof(x)+26;
    line(c,x,y-22,x,y+9,1.4,ink);
    c.beginPath();
    c.ellipse(x,y,6.5,8.5,0,0,TAU);
    finish(c,gradient(c,x,y-9,x,y+9,['#853022','#ef643e','#ffb359','#fff7b6','#a84624']));
    for (let k=-6; k<=6; k+=3) line(c,x-5,y+k,x+5,y+k,.55,'#82361fa9');
    for (const k of [-8,8]) line(c,x-2,y+k,x+2,y+k,2,ink);
  }
  stroke(c,1061,1331,x=>roof(x)+5,9,'#472529');
  stroke(c,1062,1331,x=>roof(x)+8,1.6,'#eda551');
  for (let x=1068; x<1331; x+=9) rivet(c,x,roof(x)+4,1.8);
  canopy(c);
}

module.exports = platform;
