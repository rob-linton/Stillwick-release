'use strict';
const {paint,trace,pipe,metal,ink,sun,brass,gradient,disk,line,rivet,hub}=require('./enamel.cjs');

// The pilot shelter is a glazed conservatory with a swept copper sunshade.
function cabin(c){
  paint(c,'M-12 -3 L-10 -18 Q-7 -33 15 -33 Q36 -33 43 -17 L49 -4Z',metal(c,-32,27,'glass'));
  paint(c,'M-8 -15 Q-5 -31 14 -30 Q33 -30 39 -18 Q18 -23 -8 -15Z','#c5ffffa8',null);
  paint(c,'M20 -16 Q22 -24 29 -23 Q36 -22 35 -15 L38 -14 L36 -11 Q35 -7 32 -7 L35 -1 L18 1 L24 -9Z','#24213a',null);
  paint(c,'M22 -17 Q24 -24 31 -22 L35 -18 L38 -17 L31 -16Z','#ec7831');
  disk(c,32,-17.8,2.5,sun,ink,.8);
  disk(c,27,-15.3,2.2,brass,ink,.8);
  for(const path of ['M-1 -4 Q0 -21 5 -28','M14 -4 Q13 -23 17 -28','M40 -5 Q39 -23 24 -28'])
    pipe(c,path,1.9);
  trace(c,'M6 -18 L10 -23 M6 -14 L10 -19 M38 -22 L42 -15',sun,1.4);
  paint(c,'M-16 -22 Q-10 -24 -7 -30 Q4 -29 13 -36 Q20 -30 30 -30 Q33 -26 40 -24 Q11 -28 -16 -22Z',metal(c,-34,13,'vermilion'));
  pipe(c,'M-15 -22 Q10 -28 39 -24',2.1);
  trace(c,'M-6 -26 Q6 -29 13 -34 L18 -31','#ffbc53',1.4);
  rivet(c,13,-36,2.1);
  pipe(c,'M-11 -11 Q21 -7 47 -11',1.7);
}

function boiler(c){
  const copper=gradient(c,-38,0,-17,0,['#6e2e24','#e68632','#ffe899','#d46023','#581f21']);
  paint(c,'M-37 -3 L-37 -20 C-37 -29 -17 -27 -17 -21 L-17 -2Z',copper);
  pipe(c,'M-28 -21 Q-28 -31 -33 -35 L-28 -37 Q-23 -32 -24 -23',3.1);
  paint(c,'M-34 -34 L-39 -40 L-38 -43 L-25 -46 L-22 -43 L-25 -35Z',metal(c,-46,10));
  paint(c,'M-38 -41 Q-34 -46 -25 -44 Q-29 -40 -38 -41Z',ink,ink,.8);
  pipe(c,'M-40 -17 L-15 -17 M-37 -11 L-17 -11',1.7);
  for(const x of [-33,-26,-20])rivet(c,x,-14,1.1);
  paint(c,'M-52 0 L-49 -13 Q-46 -20 -41 -16 L-37 -10 L-37 0Z',metal(c,-16,16,'vermilion'));
  pipe(c,'M-50 -8 L-38 -8',1.7);
  pipe(c,'M-38 -18 Q-47 -26 -51 -17 L-56 -7',2.4);
}

function stamp(c,x,y,s){
  c.save(); c.translate(x,y); c.scale(s,s); c.rotate(-.09);
  paint(c,'M-10 -6 H10 V6 H-10Z','#fff5ce',ink,1.3);
  trace(c,'M-10 -6 L0 1 L10 -6 M-10 6 L-3 0 M10 6 L3 0','#ab5123',1);
  disk(c,0,.6,2.1,'#d22022','#761e21',.65);
  disk(c,-.5,-.1,.7,'#ffce65',null);
  c.restore();
}

// A lacquered mail launch, with its paper seal picked out on the bow.
function launch(c){
  const hull='M-68 -12 Q-53 -2 -24 -3 C10 -3 40 1 71 -14 Q63 -5 55 10 C39 28 -30 32 -52 12 Q-62 5 -68 -12Z';
  paint(c,hull,metal(c,-9,34,'vermilion'),ink,1.8);
  paint(c,'M-46 12 Q-16 25 52 10 Q35 27 -16 23 Q-37 22 -46 12Z','#731438',null);
  paint(c,'M-49 -4 Q4 1 46 -5 Q21 4 -13 3 Q-45 1 -49 -4Z','#ffab62',null);
  for(const x of [-43,-33,-23,-13,-3,7,17,27,37,47]){
    const y=17.5-.0028*(x-3)**2;
    line(c,x+1,y-2,x+4,y-2.2,1.1,'#ec572b');
    rivet(c,x,y,1.1);
  }
  pipe(c,'M-52 11 C-35 26 39 26 55 9',2.5);
  trace(c,'M-36 23 Q0 32 36 21','#81371a',1.8);
  pipe(c,'M-68 -12 C-44 2 32 3 71 -14',3.1);
  pipe(c,'M-65 -11 Q-53 21 -24 21 M68 -13 C56 -1 64 12 38 17',2.7);
  for(const x of [-43,-30,-17,11,46]){
    const y=8-.0027*x*x;
    disk(c,x,y,4.35,metal(c,y-4.3,8.6),ink,1);
    disk(c,x,y,2.96,metal(c,y-3,6,'glass'),ink,.95);
    disk(c,x-1,y-1,.92,sun,null);
  }
  stamp(c,28.5,6,.95);
  trace(c,'M20 -3 Q29 -3 38 -5','#ffe58a',1.25);
  // Scroll prow and twin whiskers.
  pipe(c,'M55 5 Q63 -4 64 -13 C64 -26 82 -23 77 -14 C74 -9 67 -13 71 -17',2.6);
  pipe(c,'M57 3 Q61 -7 53 -16 Q58 -16 62 -10',1.65);
  disk(c,72,-16,2.5,'#d7ffff','#8e3b1e',1.1);
  trace(c,'M-54 0 Q-49 6 -49 2 L-46 0',sun,1.5);
  hub(c,-4,7,7.3);
}

function lamps(c,t){
  c.save(); c.translate(38,20); c.rotate(.1*Math.sin(t*2.3)+.12);
  line(c,0,0,0,5,1.5,ink);
  const light=c.createRadialGradient(0,9,1,0,9,12);
  light.addColorStop(0,'#fff49fd7');light.addColorStop(1,'#fba63a00');
  disk(c,0,9,12,light,null);
  paint(c,'M-4 6 L0 3 L4 6 L3 12 L0 15 L-3 12Z','#ffe97d',ink);
  trace(c,'M-4 6 L4 6 M-3 12 L3 12','#98431b',1.8);
  disk(c,-.6,8.7,2.15,'#ffffe3',null);
  c.restore();
}
function boat(c,t){
  lamps(c,t);
  boiler(c);
  cabin(c);
  launch(c);
}
module.exports=boat;
