'use strict';
const {paint,stroke,within,oval,fill,fur,gradient,ink,rim}=require('./paint.cjs');

function body(c,p,bones) {
  const {hip,chest}=bones;
  const side=p.side<0?-1:1;
  c.save();
  c.scale(side,1);
  const h=side*hip.x,y=hip.y,k=side*chest.x,z=chest.y;
  const r=19+2*p.curl,m=(h+k)/2;
  const low=Math.min(-2,y+15);
  const under=Math.min(-2,z+17);
  const back=y-18.5-p.breath;
  const tuck=1-p.travel-p.curl;
  const spine=`M${h-r} ${y+2} Q${h-r-1} ${back+1} ${h-1-7*tuck} ${back}
    C${m-11*tuck} ${back} ${k-18} ${z-17} ${k+3} ${z-14}
    Q${k+25} ${z-12} ${k+14} ${under-3} Q${k+7} ${under+3} ${m+4} ${under}
    L${m+5} ${under+3} Q${m} ${under+1.7} ${m-1} ${under+1}
    L${m} ${under+3.8} Q${m-6} ${under+2} ${m-7} ${under+1}
    Q${h-r+3} ${low+8*p.travel} ${h-r} ${y+2}Z`;
  paint(c,spine,fur(c,Math.min(back,z-10),Math.max(y,z)-Math.min(back,z-10)+15));
  within(c,spine,()=>{
    c.save();c.translate(h,y);
    fill(c,'M-25 -25 L10 -28 Q17 -21 8.62 -11 Q6 -9 4.9 -4 L3 -6 C2.3 -1 -6.37 -2 -5.24 4 L-9 0.15 Q-10.09 3 -18 3Z',fur(c,-19,26,'charcoal'));
    fill(c,'M-15 -12 Q-5 -20 3 -14 L-5 -14 L-3 -12 L-9 -12 L-10 -9 L-12 -10Z','#ffe4c84a');
    stroke(c,'M-17 -9 Q-14.5 -17 -3 -17 M-1 -17 L1 -16','#ffefc9',1.08);
    c.restore();
    c.translate(k,z);
    fill(c,'M-32 -24 L17 -23 Q13 -10 6 -7 Q5.34 2 1.4 1 L.3 -1.6 Q-.36 3.9 -12 8 L-10 4.55 Q-20 6 -24 -3 L-26 1.96Z',fur(c,-16,28,'apricot'));
    fill(c,'M-19 -22 Q-21 -12.87 -19 -6 C-12 -14 -15 -16 -9 -20Z M-11 -18 Q-10 -8 -14 -4 Q-4 -7 -4 -19Z','#ad4434');
    stroke(c,'M-20 -11 Q-10 -15 2 -13','#ffdf98',1.34);
  });
  c.restore();
}

// Thigh tuft conceals the moving hip joint as weight shifts to that foot.
function flank(c,p,{hip}) {
  const side=p.side<0?-1:1;
  c.save();
  c.translate(hip.x,hip.y);
  c.scale(side*(.46+.54*Math.abs(p.side)),1);
  const path='M-17 -4 Q-15 -16 1 -12 C11 -10 17 -2 15.67 7 L13.64 6 L15.2 10.39 Q8 12 1.8 13.9 C-7 16 -16 12 -17 -4Z';
  fill(c,path,fur(c,-12,26,'apricot'));
  stroke(c,'M10.86 -7.07 Q17 -2 15.67 7 L13.64 6 L15.2 10.39','#93412f',1.26);
  fill(c,'M-15 -4 Q-9 -4 -6 1 C-7 -5 -10 -6 -13 -8 L-15 -6Z M-14 1 Q-7 3 -6 6.5 Q-10 4 -13 5Z','#bd4a28');
  fill(c,'M-14 9 C-10 6 1 13 8 9 L6.56 11.5 L14 10.1 L8.22 14.1 C-6.78 18.46 -11 14 -14 9Z',fur(c,9,7));
  stroke(c,'M-11 -9 Q-6 -13 2 -11 M4 -10 L6 -9','#ffd681',1.15);
  c.restore();
}

function ruff(c,p,{chest,face}) {
  const side=p.side<0?-1:1;
  c.save();
  c.translate(chest.x,chest.y);
  c.scale(side,1);
  const d='M-13 -10 L-10 -19 Q8 -15 16 -13 L20 -3 L17 -4 Q19 0 21 1 L18 1.07 L19 8.38 L16 6.63 L15.79 10.89 L13 8.92 Q12.69 15.2 6.43 16.83 L5.18 14.24 L2.6 15.98 Q-5 12 -6 8 L-9 10 L-11 5 L-13 7.4 Q-17 3 -13 -10';
  paint(c,d,fur(c,-15,32));
  within(c,d,()=>{
    fill(c,'M-16 2 Q-3 15 14 6 L6 13 L9 12 L7 19 L-10 16Z','#8f7b921f');
    stroke(c,'M-11 2 L-9 5 L-8 4.5 M3 8 L6 10 L7 8.5',rim,1.25);
    fill(c,'M-19 -11 L16 -11 L18 -3 Q-1 4 -19 -1Z','#61304455');
  });
  c.restore();

  c.save();c.translate(face.x,face.y+16);
  c.scale(side,1);
  paint(c,'M-14 -6 Q1 -2 13 -5 L12 -.4 Q0 4.83 -14 .24Z',gradient(c,0,-4,0,3,['#942533','#ec4544','#9f2128']),ink,1.2);
  stroke(c,'M-9 0 L-4 .43','#ffaf63',.81);
  const x=4*Math.abs(p.side);
  oval(c,x,3.3,4.17,4.37,'#492539');
  oval(c,x,3.3,3.49,3.72,gradient(c,x-.23,.42,x,6.7,['#fff1a3','#f9b633','#a7501e']));
  oval(c,x-.92,1.72,1.3,.79,rim,-.3);
  stroke(c,`M${x-2.54} 4.32 h5.15 M${x} 4.5 V6`,'#763027',.83);
  c.restore();
}
module.exports={body,flank,ruff};
