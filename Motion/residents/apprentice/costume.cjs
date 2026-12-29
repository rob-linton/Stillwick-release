'use strict';
const { shape, disk, line, gradient, ink, sun, cream } = require('./paint.cjs');

// Local origin at the obi. The saffron satchel sits behind the carrying arm.
function satchel(c,sway) {
  c.save(); c.translate(-14,5); c.rotate(sway);
  shape(c,'M-11 -7 Q-5 -11 9 -8 L12 8 Q9 14 -9 13 Q-14 7 -11 -7Z',
    gradient(c,-5,-8,1,14,['#eb902c','#ffb337','#a2481a']));
  shape(c,'M-11 -7 Q-1 -10 9 -8 L10 0 Q0 7 -11 2Z','#ef9b27');
  line(c,-10,-6,7,-7,1.5,'#ffda74');
  for(let i=-8;i<9;i+=3) line(c,i,10,i+1,9.9,.75,'#ffdf85');
  line(c,0,0,0,6,4,'#88401a');
  disk(c,0,3,2.4,sun,ink,.75); disk(c,-.6,2.6,.8,cream,null);
  c.restore();
}

function coat(c,back,swing) {
  const blue=gradient(c,-18,-37,14,5,['#356ca6','#264a8a','#16305e','#101e40']);
  shape(c,'M-15 -35 Q-11 -42 2 -42 Q14 -41 17 -32 L12 -9 L15 2 L21 16 Q4 24 -24 18 L-17 0 L-13 -9Z',blue);
  shape(c,'M-8 -41 L2 -43 L11 -37 L-2 -32Z','#f9ecbb');
  if (!back) {
    shape(c,'M-10 -39 L-6 -41 L12 -23 L9 -18Z','#f7dda4');
    shape(c,'M12 -38 L16 -33 L-1 -6 L-8 -6Z','#477599');
    line(c,12,-37,-4,-8,1.9,cream);
    shape(c,'M-10 -3 Q4 0 13 -5 L19 20 Q6 25 -12 22Z',
      gradient(c,-8,3,18,16,['#ffd77f','#fff2b9','#dda464']));
    line(c,-10,19,17,18,1.4,'#a1492c');
    line(c,4,1,2,14,1.5,'#d89249');
    line(c,11,1,13,8,1.2,'#c99751');
    shape(c,'M-8 0 L-3 9 L-9 21 L-15 17Z','#a96b42',null);
  } else {
    line(c,-6,-35,-9,-10,1.4,'#6d9abc');
    // Fan-shaped wheat emblem, echoed in the bakery noren.
    for(let i=-3;i<=3;i++) {
      const a=i*.27;
      line(c,1,-16,1+9*Math.sin(a),-16-9*Math.cos(a),2.3,i%2?sun:'#e7ac46');
    }
    line(c,1,-17,1,-13,1.3,sun);
    line(c,-18,15,18,15,1.4,'#72adc5');
  }
  shape(c,'M-16 -11 Q-4 -7 14 -11 L15 -3 Q0 1 -17 -3Z','#be482a');
  line(c,-15,-8,14,-9,1.3,sun);
  line(c,-12,-7,14,-8,.65,cream);
  line(c,10,-38,-16,2,5,'#64362c');
  line(c,9.4,-38,-16.6,1,2.6,'#cf7524');
  line(c,8.6,-38,-17,0,.85,'#ffdb84');
  satchel(c,swing);
}

function kerchief(c,flutter) {
  c.save(); c.translate(-10,-39); c.rotate(flutter);
  shape(c,'M2 -2 Q-8 -4 -17 3 Q-22 8 -29 5 L-25 12 Q-18 16 -12 9 L2 3Z','#d83122');
  shape(c,'M0 1 Q-10 2 -13 11 L-23 15 L-17 16 L-13 21 Q-4 14 1 4Z','#fc5f27');
  line(c,-17,6,-24,8,1.5,'#ff9562');
  line(c,-16,14,-14,17,1.1,sun);
  c.restore();
  shape(c,'M-11 -43 Q-4 -38 12 -44 L13 -37 Q10 -31 6 -31 Q-6 -33 -13 -38Z','#ae231e');
  shape(c,'M-13 -43 Q2 -41 12 -45 L14 -42 Q10 -36 3 -35 Q-5 -34 -13 -39Z','#ef4426');
  line(c,-9,-41,7,-41,1.4,'#ff9051');
  disk(c,-11,-39,4,'#dd2f23',ink,1);
  disk(c,-12,-40,1.6,'#ff8851',null);
}
module.exports={coat,kerchief};
