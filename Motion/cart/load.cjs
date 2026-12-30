'use strict';
const {shape,fill,pen,disk,oval,line,rod,local,rivet,gradient,ink,lit,dye}=require('../neighbours/paint.cjs');

function sprig(c,x,y,angle,h) {
  local(c,x,y,angle,()=>{
    rod(c,0,1,0,-h,1.24,'#ffd653','#783533');
    for(let i=0;i<7;i++) {
      const side=i%2===0?1:-1,yy=-h+13-i*2;
      oval(c,2*side,yy,2.44,3.95,'#9e4724',side*.5);
      oval(c,2*side-.29,yy-.4,1.96,3.61,i%3?'#ffc748':'#ffec96',side*.5);
    }
  });
}

function grain(c,x,y,r) {
  local(c,x,y,r,()=>{
    for(let i=-3;i<=3;i++) sprig(c,i*3,-24,i*.118,46+i%4*2);
    shape(c,'M-18 -45Q-9 -40 17 -45L25 -10Q7 4 -24 -10Z',
      gradient(c,-23,-34,22,-35,['#df9735','#ffe080','#d68223','#824429']),ink,1.7);
    for(let j=-3;j<=3;j++) pen(c,'M'+(4*j)+' -41l'+(2*j)+' 30','#92442b',1);
    for(let j=0;j<2;j++) rod(c,-18,-41+j*5,17,-41+j*5,2.92,'#df4e29');
    rivet(c,-9,-39,3);
  });
}

function flour(c,x,y,r) {
  local(c,x,y,r,()=>{
    shape(c,'M-2 -72Q-26 -84 -14 -64L-8 -59Q-34 -34 -22 -13Q-31 -4 -18 -6Q12 -2 24 -8Q18 -10 23 -21Q26 -41 10 -60L16 -74L5 -73L2 -77Z',
      gradient(c,-22,-47,25,-33,['#ffe5a8','#fff8d3','#ffdd9a','#d4945c','#8b4432']),ink,1.7);
    pen(c,'M-13 -74L-6 -64M8 -72L4 -64M-14 -49L-1 -62M13 -49L4 -61M-22 -11L-13 -16M18 -13L11 -21','#a45c44',1.46);
    pen(c,'M-11 -50Q-19 -41 -20 -35','#fffbec',3);
    rod(c,-11,-61,11,-62,4,dye.scarlet[1]);
    disk(c,-1,-35,13.68,dye.russet[2],lit,1.83);
    local(c,0,-23,.11,()=>{c.scale(.77,.77);sprig(c,0,0,0,29);});
  });
}

function fruit(c,x,y,r) {
  local(c,x,y,r,()=>{
    for(let j=0;j<3;j++) for(let i=0;i<=j;i++) {
      const X=(i-j*.5)*19,Y=-54+j*13;
      disk(c,X,Y,10.9,gradient(c,X-5,Y-9,X+7,Y+9,['#ffdc7b','#ff8a3c','#d12f36','#831944']));
      pen(c,'M'+X+' '+(Y-9)+'q5 6 3 11','#ad4239',.91);
      oval(c,X-3,Y-5,3.12,1.76,'#fff4ac',-.67);
      oval(c,X+7,Y-10,9.2,3.99,'#294649',-.26);
      oval(c,X+7,Y-11,7.53,3.31,'#8db745',-.26);
    }
    shape(c,'M-28 -30H28L22 -6H-22Z',gradient(c,-27,-20,25,-16,['#af452e','#e9a338','#9c6331','#733636']));
    for(let i=-3;i<=3;i++) pen(c,'M'+i*7+' -29l'+(-i)+' 20','#ffcf70',2);
    rod(c,-28,-29,28,-29,4,dye.gold[1]);
  });
}

function iron(c) {
  for(let i=0;i<4;i++) {
    local(c,36,-81-12*i,0,()=>{
      shape(c,'M-45 -11H51L65 -8V3H-39L-45 0Z',
        gradient(c,0,-11,0,5,['#fef6bf','#7d9eaf','#435e85','#142041']));
      pen(c,'M-42 -9L-38 -6H60','#d5ffff',1.46);
      fill(c,'M-43 -8L-39 -5V2L-43 -1Z','#8592a6');
    });
  }
  for(const x of [14,78]) {
    rod(c,x,-131,x,-82,6,'#ae5029');
    line(c,x-1,-129,x-1,-98,1.41,'#f3cb68');
    rivet(c,x,-109,3.1);
  }
}

function puff(c) {
  for(const [x,y,r] of [[-12,0,8],[10,-3,12.2],[2,-9,11],[-5,4,11],[1,1,12],[11,8,7]]) {
    const g=c.createRadialGradient(x,y,1,x,y,r);
    g.addColorStop(0,'#fffef4ef'); g.addColorStop(.63,'#ffffebbb'); g.addColorStop(1,'#e9f6ff00');
    oval(c,x,y,r,r,g);
  }
}

function marker(c) {
  rod(c,0,0,0,-68,2,'#faf2b0');
  shape(c,'M0 -65Q12 -70 19 -63T45 -65L39 -50L45 -39Q33 -33 20 -40T0 -42Z',
    gradient(c,0,-69,42,-41,['#ff6334','#b22024','#f34516','#971832']),ink,1.3);
  pen(c,'M3 -63Q13 -65 19 -60T41 -61M3 -45Q10 -48 20 -43T40 -41','#f8ca70',1.43);
  disk(c,17,-53.1,5.31,'#ffeaa2',null);
  rivet(c,0,-69,2.72);
}

function gleam(c) {
  const g=c.createRadialGradient(0,0,0,0,0,34);
  g.addColorStop(0,'#fffad8'); g.addColorStop(.19,'#ffca38cd'); g.addColorStop(1,'#f6331100');
  oval(c,0,0,34,34,g);
  fill(c,'M-19 0L-4 -1L-9 -9L-1 -3L0 -12L2 -2L11 -5L5 0L22 1L4 3L8 11L0 4L-5 10L-2 2Z','#fffce5');
}
module.exports={grain,flour,fruit,iron,puff,marker,gleam};
