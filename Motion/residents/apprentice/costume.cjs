'use strict';
const {shoulderRise,coatWidth}=require('./proportions.cjs');
const {shape,disk,line,gradient}=require('./paint.cjs');
const ink='#303048',leather='#663c36',gold='#ffd88a',rose='#812935';

// The saffron pouch has a curved flap with a brass catch. The worn edge
// catches the same warm light as the scored tops of the rolls.
function satchel(c,x,sway,lift) {
  c.save(); c.translate(x,5+lift); c.rotate(sway);
  shape(c,'M-10 -7 Q-5 -10 8 -8 Q12 -7 11 -2 L11 7 Q12 14 0 14 Q-11 14 -12 9 Q-13 3 -10 -7Z',
    gradient(c,-2,-7,2,14,['#c37736','#a3522f','#d7883b','#9a5033']),leather,1.14);
  shape(c,'M-11 -6 Q-8 -10 8 -8 Q12 -7 11 -3 L10 0 Q4 6 -9 3 Q-13 2 -11 -6Z',
    gradient(c,-6,-8,5,4,['#ffd577','#eea146','#cf7033']),leather,1);
  shape(c,'M-9 -5 Q-7 -8 5 -7 L-5 -5 Q-8 -4 -9 -1Z','#ffe7a6',null);
  shape(c,'M-9 8 Q-7 11 5 10 Q0 13 -7 11Z','#febd69',null);
  shape(c,'M-2 0 Q0 -2 2 0 L2 7 Q0 9 -2 7Z','#9c5030',leather,.65);
  disk(c,0,3.6,2.15,gold,leather,.88); disk(c,-.6,3,.81,'#fff8cf',null);
  c.restore();
}

// As the pouch rounds a hip, let the curved edge of the coat uncover it
// from the outside in. Both passes share the same swing and attachment.
function wrapSatchel(c,x,sway,lift,depth,front) {
  if (front ? depth>=.4 : depth<=-.4) return;
  c.save();
  if (Math.abs(depth)<.4) {
    const side=Math.sign(x), edge=side*(front?40:-40);
    // Overlap by one drawing unit to keep the cut through the leather opaque.
    const seam=15+24*depth+(front?0:1);
    c.beginPath();
    c.moveTo(side*(seam-4),-10);
    c.bezierCurveTo(side*(seam-3),3,side*(seam+3),12,side*(seam+5),25);
    c.lineTo(edge,25);
    c.lineTo(edge,-10);
    c.clip();
  }
  satchel(c,x,sway,lift);
  c.restore();
}

// The gathered linen opens below the sash. Each pleat widens toward a
// different point on the rolling hem and follows the thigh underneath.
function apron(c,hem,fold) {
  c.save();
  c.transform(1,0,hem*.051,1+fold*.032,0,0);
  const linen=gradient(c,-18,-3,19,21,['#dfad79','#fff6ce','#fffbe8','#ffedc5','#dca77a']);
  shape(c,'M-12 -5 C-13 3 -15 12 -18 19 Q-16 23 -12 23 Q-8 26 -2 24 Q5 28 10 24 Q18 25 20 21 C17 12 16 3 13 -5 Q1 -2 -12 -5Z',
    linen,'#725046',1.07);
  shape(c,'M-12 -3 C-10 6 -12 15 -17 19 L-12 23 Q-10 16 -6 -2Z M9 -3 C14 5 11 19 10 24 Q13 22 15 22 Q14 9 13 -4Z',
    '#dfaa73b8',null);
  shape(c,'M-5 -4 Q-8 2 -8 17 Q-5 9 -5 -4 M3 -4 C5 2 4 11 7 15 Q7 3 3 -4Z','#dfb589',null);
  shape(c,'M-3 2 Q-1 4 1 10 Q2 16 -3 21 Q-1 13 -3 2 M9 9 L11 19 L8 20Z','#fffde6',null);
  shape(c,'M-16 17 Q-11 20 -8 19 Q-5 22 0 20 Q6 23 10 20 Q15 21 18 18',null,'#bf6750',.91);
  shape(c,'M-15 19 Q-10 23 -8 21 Q-4 24 0 22 Q6 25 10 22 Q15 23 18 20',null,'#ffc77c',.85);
  c.restore();
}

// Teal binding follows the moving hem. A few pale stitches suggest the
// curling ironwork along the sky railway without filling every fold.
function binding(c,left,right,fold) {
  const trim=`M${left+3} ${16-fold} Q1 24 ${right-3} ${16+fold}`;
  shape(c,trim,null,'#22505e',3.8);
  shape(c,trim,null,'#54a296',2.15);
  shape(c,trim,null,'#ffeabe',.79);
  for (const sign of [-1,1]) {
    c.save();
    c.translate(sign<0?left+6:right-6,16.9+sign*fold);
    c.scale(-sign,1);
    shape(c,'M-1 0 C1 -4 5 -4 5 -2 C5 0 2 -.6 3 -1.5 M5 -2 Q7 -2 9 1',null,'#ffce7f',.77);
    shape(c,'M.5 -2 Q-2 -4 0 -6 Q2 -5 .5 -2Z','#9fd3be',null);
    c.restore();
  }
}

function coat(c,back,{across,depth,direction,t,walk,twist,side,advance}) {
  // Draft the lapel and cross-body strap in screen coordinates. When the
  // feet turn through the centre the same seam stays on the same side.
  c.save();
  c.scale(direction,1);
  const forward=direction*across;
  advance*=direction;
  const hem=walk*(1.85*Math.cos(t-.33)*forward+.75*Math.sin(t)*depth);
  const fold=.95*walk*Math.sin(2*t-.65);
  const hip=16*depth-16*forward+walk*1.3*Math.cos(t-.83)*forward;
  const sway=-.107*walk*Math.cos(t-.86)*forward+.09*twist*depth*direction;
  const lift=.92*walk*Math.cos(2*t-1.45);
  const hipDepth=forward+depth;
  wrapSatchel(c,hip,sway,lift,hipDepth,false);
  c.save();
  c.scale(coatWidth*(1.1-.26*across),1+shoulderRise/39);
  const blue=gradient(c,-18,-32,16,12,['#7e9aba','#4770a0','#2a497a','#223459','#1c2947']);
  const left=-24+hem,right=23+hem;
  shape(c,`M-15 -34 C-11 -43 10 -43 16 -34 Q19 -29 15 -21 C10 -12 13 -4 16 2 Q20 12 ${right} ${18+fold} C16 25 -10 26 ${left} ${19-fold} Q-17 10 -15 0 Q-11 -9 -15 -21 Q-18 -29 -15 -34Z`,
    blue,ink,1.18);
  shape(c,`M-12 -4 Q-15 11 ${left+2} ${18-fold} Q-18 22 -9 22 Q-12 12 -12 -4 M11 -2 Q20 13 ${right-2} 18 Q15 22 10 21 Q15 16 11 -2Z`,'#1b2749ba',null);
  shape(c,`M-13 1 Q-14 9 ${left+5} 17 Q-14 15 -13 1 M-10 -11 Q-15 -22 -9 -24 Q-11 -19 -7 -12Z`,'#7496bd',null);
  binding(c,left,right,fold);
  shape(c,'M-11 -37 Q-3 -43 11 -38 L0 -30Z','#fff0c7',ink,.85);
  c.save();
  if (!back) {
    const wrap=Math.max(0,Math.min(1,(.5+depth)/.69));
    c.translate((12-6*wrap)*advance-1,0);
    c.scale((.99-.42*across)*wrap,1);
    shape(c,'M-11 -38 Q-1 -30 10 -23 L8 -20 Q-6 -28 -12 -35Z','#ffeaba',ink,.74);
    shape(c,'M12 -37 Q9 -28 -10 -12 L-6 -8 Q12 -24 15 -34Z','#5b7ea2',ink,.77);
    shape(c,'M13 -36 Q8 -26 -8 -12',null,'#ffe6ae',1.42);
    apron(c,hem,fold);
  } else {
    shape(c,'M-7 -33 Q-4 -25 -8 -12',null,'#85a6c3',.88);
    // The little golden wheat fan belongs to the bakery.
    c.save();
    c.translate(-7*advance,0);
    c.scale((1-.38*across)*Math.min(1,(-depth-.48)*4),1);
    for(let i=-2;i<=2;i++) {
      c.save(); c.translate(1,-16); c.rotate(i*.37);
      shape(c,'M0 0 Q-2 -5 0 -10 Q2 -6 0 0Z',i%2?gold:'#f4bd63',null);
      c.restore();
    }
    line(c,1,-17,1,-14,1.4,gold);
    c.restore();
  }
  c.restore();
  c.restore();
  const shoulder=coatWidth*(9*advance-11*side);
  const edge=Math.max(-13,Math.min(13,hip));
  line(c,shoulder,-38-shoulderRise,edge,-4,4.2,leather);
  line(c,shoulder-.35,-38-shoulderRise,edge-.35,-4,2.6,'#bc703d');
  line(c,shoulder-.8,-38-shoulderRise,edge-.8,-4,.88,'#ffd98d');
  c.save();
  c.scale(coatWidth*(1.1-.26*across),1+shoulderRise/39);
  shape(c,'M-15 -10 Q-4 -7 14 -11 Q13 -7 16 -3 Q2 1 -16 -3 Q-15 -7 -15 -10Z',
    gradient(c,-12,-8,12,-6,['#bd513d','#eb7550','#b83e33','#8c302b']),'#642b35',1);
  shape(c,'M-14 -7 Q1 -4 14 -8',null,'#ffcc73',1.12);
  c.restore();
  wrapSatchel(c,hip,sway,lift,hipDepth,true);
  c.restore();
}

function tails(c,{t,walk,across,twist,depth,effort,direction,breeze}) {
  const drag=.18*breeze+walk*((direction>0 ? .51 : .20)+.06*effort+.082*Math.cos(2*t-.83));
  const wave=-3*breeze+walk*(2.15*Math.sin(2*t-1.65)+.64*Math.sin(t));
  const fringe=-1.8*breeze+walk*(1.8*Math.sin(2*t-2.2)+.9*Math.sin(t-.35));
  c.save(); c.translate(-10*across,-39-shoulderRise);
  c.scale(direction,1);
  c.rotate(-1.23+direction*(across*(.92+drag)+.19*twist*depth));
  c.scale(.59+.41*across,1);
  const silk=gradient(c,-15,0,-12,14,['#ff8154','#ee4731','#c02e2b','#931f31']);
  shape(c,`M2 -2 C-9 -6 -17 ${10+wave} -30 ${4+wave} C-27 ${7+wave} -29 ${10+wave} -24 ${12+wave} C-16 ${15+wave} -8 2 2 3Z`,silk,rose,1.1);
  shape(c,`M-1 -1 C-8 -1 -19 ${10+wave} -27 ${6+wave} Q-22 ${11+wave} -15 5 Q-7 0 -1 -1Z`,'#ffae76',null);
  c.transform(1,-fringe/24,0,1,0,0);
  shape(c,'M0 0 C-9 -1 -9 13 -23 14 Q-19 16 -15 16 Q-15 19 -11 20 C-6 13 -6 7 1 3Z','#ee4c33',rose,1);
  shape(c,'M-2 2 Q-8 5 -9 13 Q-6 6 -2 2Z','#ffac71',null);
  c.restore();
}

// A tiny brass wind rose with a turquoise enamel centre.
function clasp(c) {
  disk(c,0,0,4.2,gradient(c,-3,-3,3,3,['#fff6bb','#ffcb64','#ab552f']),leather,.95);
  disk(c,0,0,3.15,'#82432d',null);
  shape(c,'M0 -4.7 L1.1 -1.2 L4.5 0 L1.1 1.1 L0 4.6 L-1.1 1.1 L-4.5 0 L-1.1 -1.2Z',
    '#ffe39a','#b6733d',.45);
  disk(c,0,0,1.82,'#218081','#78412d',.51);
  disk(c,-.45,-.55,.93,'#a8f1d6',null);
  disk(c,-2.55,-2.45,.63,'#fffbc8',null);
}

function kerchief(c,{across,direction}) {
  c.save();
  c.translate(0,-shoulderRise); c.scale(direction*.93,1);
  shape(c,'M-12 -42 Q-3 -38 11 -44 C16 -42 14 -35 8 -32 Q-5 -28 -13 -37Z','#a02f32',rose,1.05);
  shape(c,'M-12 -44 Q0 -40 11 -45 Q15 -44 14 -40 C10 -34 -6 -33 -13 -38 Q-15 -41 -12 -44Z',
    gradient(c,-13,-42,14,-37,['#ff8556','#fa553c','#df3b2e','#ba2e32']),rose,1);
  shape(c,'M-11 -42 C-4 -41 4 -41 11 -44 Q3 -39 -5 -40Z','#ffb477',null);
  shape(c,'M-6 -36 Q5 -34 10 -39 Q7 -34 0 -34Z','#fb6746',null);
  c.translate(-8.25*across*direction,-39.6);
  clasp(c);
  c.restore();
}
module.exports={coat,kerchief,tails};
