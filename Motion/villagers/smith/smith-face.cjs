'use strict';
const {shape,oval,line,gradient,disk,ink,edge,lit,gold,brass,skin,fill,pen,at}=require('./paint.cjs');
const shadow='#2b2233',ash='#9c8980';

function eye(c,x,y,w,{look,blink,smile,bend}) {
  at(c,{x,y},0,()=>{
    c.scale(w,1);
    const aperture=(1-blink)*(1-.22*smile);
    c.save();
    c.scale(1,Math.max(.01,aperture));
    fill(c,'M-3.5 -.3Q-.7 -3.8 3.8 -.4C2.4 2.5 -2.6 2.8 -3.5 -.3Z','#fff0ce');
    const u=.3-1.64*look-1.4*bend, v=.65-1.1*look;
    oval(c,u,v,1.94,1.93,'#291921');
    oval(c,u,v+1.1,1.06,.57,'#995432');
    oval(c,u-.56,v-.88,.73,.66,'#fff9e3');
    c.restore();
    pen(c,`M-3.5 0Q.6 ${-3.8*aperture-.36*smile} 3.9 -.4`,shadow,1.05);
    pen(c,'M1.4 2.6Q3.2 2.2 4.2 1.2M3.7 .6L5.4 1','#984631',.53);
    c.translate(0,-2*look+blink);
    shape(c,'M-4 -2.4Q-2 -4.3 4 -5.7L6.1 -5Q4.8 -3.1 -2 -2L-3 -1.1Z',
      '#3f2e31',ink,.6);
    pen(c,'M1.5 -4.4L4.4 -5.2',ash,.74);
  });
}

function cheeks(c,p) {
  const front=p.front||0;
  shape(c,'M-16 -28Q-21 -22 -18 -15L-18 -10L-15 -6Q-14 3 -6 4C2 6 9 1 12 -8Q21 -16 12 -28Z',
    gradient(c,-16,-24,6,-5,skin),ink,1.1);
  fill(c,'M-18 -23L-18 -18L-10 -22Q-1 -20 5 -17L6 -8L1 -1L10 -4L16 -25L-8 -31Z','#b45e4a96');
  fill(c,'M-9 -16Q-6 -12 4 -16Q8 -10 0 -8L-10 -10Z','#ffcb87');
  oval(c,-1,-11.2,6,2.5,'#ff73413a');
  pen(c,'M-2 -10L-1 -11M-.3 -10L.7 -11M2 -10L3 -11','#ad5339a6',.51);
  eye(c,-16+8*front,-16,.52+.48*front,p);
  eye(c,-6.7+14.7*front,-16.1,1,p);
  c.save();
  c.translate(13*front,0);
  shape(c,'M-13 -18Q-13 -16 -17.3 -13Q-18 -10 -13 -10L-8.9 -11.1',
    '#ffb072','#a04330',.69);
  fill(c,'M-16 -12Q-13 -11 -10 -13L-9 -10L-14 -9Z','#d35c38');
  oval(c,-15.5,-12.9,1.42,.71,lit,-.4);
  pen(c,'M-11 -10L-9.5 -10.7','#772531',.97);
  c.restore();
  shape(c,'M10 -17C16 -22 18 -16 15 -11Q13 -8 10 -10', '#e09163',edge,.94);
  pen(c,'M12 -13Q14 -18 14 -14L12.5 -12','#944034',1.07);
  disk(c,13.4,-9.1,1.34,gold,ink,.66);
  oval(c,13.2,-9.6,.66,.58,lit);
}

function beard(c,smile,front=0) {
  shape(c,'M-17 -11L-15 -9L-15 -7Q-14 -6 -11 -6L-3 -7Q6 -8 8 -17L11 -19L11 -9Q10 -4 6 -1L6 1L2 .6Q1 4 -5 6L-7 5L-9 7L-13 4L-15 4L-14 2Q-18 1 -17 -5L-19 -4Z',
    gradient(c,-16,-10,3,3,['#665355','#453643','#242033']),ink,.87);
  fill(c,'M0 -6Q6 -8 10 -15L8 -7L6 -4L8 -7Q6 -2 1 0L3 -3L-2 .4Z','#71616a');
  pen(c,'M7 -9L4 -6M9 -10L7 -7M-13 0L-11 3M-15 -2L-13 1M-8 2L-7 4','#c8af96',.82);
  c.save();
  c.translate(9*front,0);
  const rise=2.2*smile;
  shape(c,`M-14 -6Q-10 -4 -4 ${-5-rise*.4}Q-9 ${-2+rise*.4} -14 -5Z`,'#e29764',null);
  shape(c,`M-14 -6Q-11 -3.5 -4 ${-6-rise*.53}Q-9 ${-2.6+rise} -14 -6Z`,
    smile>.1?'#fff6dd':'#75352e','#662934',.72);
  // Two curls taper towards the cheeks, leaving the corners of the smile free.
  shape(c,'M-13 -10Q-19 -12 -21 -5Q-19 -6 -18 -6L-19 -4Q-16 -4 -13 -7Q-9 -6 -4 -7L0 -6L-1 -8L1 -8Q-2 -12 -9 -11Z',
    '#483039',ink,.62);
  pen(c,'M-9 -10L-3 -9M-15 -10Q-18 -10 -19 -8','#baa292',.84);
  c.restore();
}

function hair(c) {
  shape(c,'M-18 -22Q-25 -24 -25 -30L-21 -29Q-22 -33 -19 -36L-20 -31Q-16 -42 -9 -41L-12 -38Q-1 -46 10 -38L8 -40Q16 -39 20 -31L21 -34Q24 -29 22 -22L25 -24Q25 -20 22 -15L24 -14Q21 -10 16 -10L17 -8L11 -7L12 -10C19 -12 17 -20 11 -16L10 -12Q5 -13 5 -22L-2 -26L-2 -23L-9 -27Q-13 -24 -18 -22Z',
    gradient(c,-10,-38,16,-8,['#655362','#443747','#241c2f','#181b2d']));
  fill(c,'M-19 -32Q-13 -39 -5 -39L-10 -36L-5 -38L-9 -34L4 -38L1 -35L13 -35Q9 -31 -3 -32L-8 -31Z','#ad9b90');
  pen(c,'M-17 -35Q-14 -39 -10 -40M-5 -39Q-1 -41 6 -39M16 -32Q22 -28 19 -21M17 -27L17 -23',
    '#ebd4b5',.84);
  fill(c,'M20 -24L18 -17L23 -21L20 -14L14 -10L17 -16L15 -19L10 -17L12 -21Z','#726873');
  pen(c,'M16 -17L20 -21M17 -14L20 -16M10 -22L8 -17','#ddc3ad',.71);
  shape(c,'M-20 -33Q-3 -31 15 -28L20 -30L22 -24Q15 -20 8 -21L-16 -27L-22 -28Z','#bd431d',ink,.95);
  pen(c,'M-2 -29Q13 -24 20 -27','#ff9b37',1.9);
  pen(c,'M6 -24L16 -23','#803432',1.2);
}

function lens(c,x,y,scale) {
  at(c,{x,y},.11,()=>{
    c.scale(scale,1);
    disk(c,0,0,6.2,gradient(c,-2,-5,2,4,[lit,gold,brass,'#602736']),ink,1.1);
    disk(c,0,0,4.4,gradient(c,-1,-3,1,4,['#1b2946','#2e7995','#9be3cb']),ink,.8);
    fill(c,'M-3.8 -.6Q-3 -4 1.3 -3.9L-2.2 .2Z','#d6fff2');
    pen(c,'M.3 -1L1.2 -2M2 -.1L2.6 -.8',lit,.85);
    oval(c,-2.8,-4.6,1.5,.66,'#fffcec',-.32);
  });
}

// As the temple comes into view, open up the far side of the hairline.
// Both eyes and the moving bridge of the nose must clear the sideburns.
function temple(c,p) {
  if(!(p.front>.36)) return;
  const x=-6.7+14.7*p.front;
  at(c,{x,y:-16.1},0,()=>{
    shape(c,'M-4 -5L-4 -9L3 -9L6 -6L7 1Q6 6 1 7L-4 5Z',
      gradient(c,-4,-4,6,4,skin),null);
    pen(c,'M4 -8L6 -4L7 0L6 3','#61403b',.85);
    eye(c,0,0,1,p);
  });
}
function portrait(c,p) {
  at(c,p.head,p.pitch,()=>{
    cheeks(c,p);
    beard(c,p.smile,p.front);
    hair(c);
    temple(c,p);
    shape(c,'M-21 -31L8 -29L14 -25L12 -22L-21 -26Z','#6a3828',ink,.77);
    const front=p.front||0;
    line(c,-15+11*front,-31,-9+13*front,-31,2.5,gold);
    lens(c,-18+11*front,-30,.76+.24*front); lens(c,-5+12*front,-29,1);
    disk(c,8+7*front,-25,1.6,gold,ink,.6);
  });
}
module.exports=portrait;
