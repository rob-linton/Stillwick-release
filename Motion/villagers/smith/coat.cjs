'use strict';
const {shape,oval,line,bone,gradient,rivet,ink,edge,lit,gold,brass,leather,sea,hide,skin,fill,pen,at}=require('./paint.cjs');

// The near boot is concealed by the anvil. The left sole stays on its
// tread even as the smith leans across to the stool.
function boot(c,{x,y,angle=0,front=0}) {
  at(c,{x,y},angle,()=>{
    if(front) { c.translate(5*front,0); c.scale(1-.38*front,1); }
    shape(c,'M-9 -28L8 -30L10 -21L7 -13L9 -6L9 -1Q-4 2 -21 0Q-24 -6 -20 -8L-11 -12L-8 -16Z',
      gradient(c,-17,-6,6,-11,['#a75839','#5a3340','#392438']));
    fill(c,'M-9 -21L7 -23L4 -18L-6 -16Z','#291e35');
    shape(c,'M-23 -4Q-10 -2 9 -6L10 -1Q-4 2 -22 0Z','#302138',ink,1);
    pen(c,'M-20 -8L-12 -11M-8 -15L-5 -20M-5 -6L-1 -9','#fca96a',1.4);
    shape(c,'M-9 -21L8 -24L9 -20L-8 -17Z',leather,ink,.8);
    rivet(c,-6,-19,1.8);
  });
}
function leg(c,hip,knee,ankle,shoe) {
  for(const [from,to] of [[hip,knee],[knee,ankle]]) {
    bone(c,from,to,h=>{
      const tone=gradient(c,-14,0,14,0,['#547189','#354560','#212238','#171b2d']);
      shape(c,`M-13 -5C-9 2 -18 ${h*.65} -10 ${h+6}L11 ${h+5}Q14 ${h-12} 13 -7Z`,tone);
      fill(c,`M-8 0L-11 ${h*.6}L-7 ${h*.78}L-10 ${h-3}Q-1 ${h*.74} -8 0`,'#6989a77d');
      pen(c,`M-11 ${h-6}L-1 ${h-12}L-9 ${h-3}`,'#16172f',1.1);
    });
  }
  boot(c,shoe||{x:ankle.x,y:ankle.y+21});
}
function stance(c,{hip,bend}) {
  leg(c,{x:hip.x+7,y:hip.y},{x:24-bend*22,y:50},{x:30,y:91});
  leg(c,{x:hip.x-8,y:hip.y},{x:-22-22*bend,y:49+11*bend},{x:-36,y:102});
}

function brassButton(c,x,y) {
  rivet(c,x,y,2.3); oval(c,x-.4,y-.6,.8,.5,lit);
}

function tunic(c) {
  shape(c,'M-7 -65L-10 -54L-24 -49Q-30 -41 -22 -27L-20 -6L-24 5L-21 19L15 24L25 10L20 -20L26 -44L9 -53L7 -66Z',
    gradient(c,-9,-52,22,-18,sea));
  fill(c,'M-3 -42L19 -44L21 -21L14 -2L-1 0Q12 -17 0 -18L5 -30Z','#14223aac');
  fill(c,'M-21 -44L-12 -46Q-10 -36 -15 -29L-20 -22Z','#75d2bf');
  shape(c,'M-8 -67L-10 -52L-8 -39L8 -52L7 -67Z',gradient(c,-9,-63,0,-47,skin),edge);
  fill(c,'M-8 -66L7 -65L6 -54L-9 -49Z','#8e3e36');
  shape(c,'M-12 -55L-8 -47Q-3 -49 9 -56L14 -51L-3 -38L-13 -43L-17 -52Z','#ae301d',ink,.9);
  fill(c,'M-14 -54L-9 -47L-3 -44L1 -48L13 -55L9 -49L-2 -43L-10 -43Z','#ff7741');
  pen(c,'M-10 -45L-7 -43L-4 -45',lit,1.3);
  pen(c,'M12 -40Q17 -29 24 -25M21 -20L16 -14M17 -31L9 -21','#268899',1.2);
}

function apron(c) {
  // Buckled harness and the chiseled crescent stamped on each new tool.
  shape(c,'M-17 -53L-21 -52L-20 -34L-16 -32Z',leather,ink,.9);
  shape(c,'M9 -55Q18 -55 19 -47L9 -28L4 -32Q14 -48 9 -55Z',gradient(c,10,-45,17,-43,hide),ink,.9);
  pen(c,'M12 -52Q15 -49 7 -32',gold,.85);
  const colour=gradient(c,-19,-34,12,17,hide);
  shape(c,'M-22 -36Q-15 -32 10 -35L9 -25Q9 -14 19 -10L18 2L21 39Q7 43 -20 41L-27 36L-23 0Z',colour);
  fill(c,'M5 -32Q2 -14 14 -8L11 4L16 38L2 40Q8 23 0 12L7 16L3 3L0 -10Z','#6d2b2891');
  pen(c,'M-19 -31L-20 -4L-23 34L-18 38L13 38','#e9a267',.9);
  pen(c,'M-17 -32Q-3 -29 7 -32',lit,.7);
  brassButton(c,-17,-32); brassButton(c,6,-32);
  shape(c,'M-22 -6Q-5 -2 20 -7L20 0Q2 6 -23 2Z','#462538');
  pen(c,'M-22 -4Q-8 -1 16 -5','#bd7440',1);
  shape(c,'M-12 -6L1 -6L2 3L-12 3Z',brass,ink,.8);
  shape(c,'M-10 -4L0 -4L0 1L-10 1Z',leather,lit,1);
  line(c,-9,-1,-2,-1,1,gold);
  shape(c,'M-18 7L-2 6L0 21L-10 25L-19 22Z','#723326',edge,.8);
  pen(c,'M-17 10L-16 20L-10 23L-2 20','#eba754',.8);
  fill(c,'M-10 -25Q-12 -16 -1 -21Q-3 -15 -9 -16Q-16 -17 -10 -25',gold);
  fill(c,'M-4 -28L-3 -25L0 -24L-3 -23L-4 -20L-5 -23L-8 -24L-5 -25Z',lit);
}
function coat(c,{hip,angle}) {
  at(c,hip,angle,()=>{tunic(c); apron(c);});
}
module.exports={stance,coat,leg};
