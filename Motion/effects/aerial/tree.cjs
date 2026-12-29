'use strict';
const { Path2D } = require('@napi-rs/canvas');
const { TAU, gradient } = require('../brass.cjs');

const leaves=['#133c49','#0a5352','#096960','#1e8858','#449d41','#7ab934','#afd436','#e5ec51','#fff694'];
const bark='#3e3340';

function limb(c,path,fill,edge=bark,width=.85) {
  const p=new Path2D(path);
  if(fill){ c.fillStyle=fill; c.fill(p); }
  if(edge){ c.lineWidth=width; c.strokeStyle=edge; c.stroke(p); }
}

function wood(c) {
  const cedar=gradient(c,-8,-16,9,-11,['#d79249','#945135','#683936','#49323b']);
  // The leader leans into the wind first, then breaks back over the water.
  limb(c,'M-25 0 Q-19 -4 -14 -4 C-3 -9 -14 -21 -7 -35 Q-14 -43 -27 -46 L-40 -62 L-24 -50 Q-4 -45 -10 -56 L-18 -70 L-6 -61 L-5 -71 L-2 -58 Q-3 -38 10 -54 L22 -76 L18 -58 L38 -75 L27 -60 Q19 -55 14 -45 Q39 -46 48 -69 L46 -56 L62 -63 Q50 -54 44 -54 Q39 -43 22 -41 C6 -36 4 -31 7 -19 Q7 -8 20 -5 L28 0 L12 -2 L14 0 L6 -1 L1 0 L-3 -2 L-10 0 L-9 -3 L-18 0Z',cedar);
  limb(c,'M-7 -35 Q-10 -24 -6 -18 Q-6 -4 -16 -3 Q-7 -7 -9 -16 Q-12 -25 -7 -35 M-4 -25 Q-5 -33 3 -41 Q-3 -31 -4 -25 M-9 -39 Q-17 -45 -24 -46 L-29 -51 Q-17 -45 -9 -39 M2 -43 Q11 -51 17 -64 Q15 -51 2 -43 M-12 -1 Q0 -8 -1 -19 Q4 -11 -12 -1 M8 -4 Q3 -9 3 -19 Q3 -5 18 -3Z','#f7be6a',null);
  limb(c,'M-6 -9 C-1 -20 -11 -23 3 -37 M-3 -3 C7 -15 -3 -20 6 -34 Q9 -42 22 -43 M-4 -51 Q-5 -39 -18 -45 M-4 -36 Q-5 -43 9 -50 M6 -10 Q8 -6 16 -5',null,bark,.9);
  limb(c,'M-2 -24 Q-1 -29 1 -29 Q4 -22 -2 -24Z','#442d38','#b57841',.81);
  limb(c,'M-4 -21 Q-3 -27 1 -31 Q4 -26 3 -23 Q3 -19 0 -17 Q3 -22 2 -24 L1 -30 Q-1 -29 -4 -21 M-9 -3 Q-1 -5 1 -14 Q1 -6 -9 -3 M5 -14 Q7 -6 13 -5 Q6 -5 5 -14 M-3 -37 Q1 -43 13 -49 Q4 -46 -3 -37 M13 -45 Q28 -44 42 -55 Q32 -45 19 -45Z','#ce8342',null);
  limb(c,'M-7 -19 Q-8 -25 -6 -28 M-4 -7 Q-1 -10 -2 -14 M2 -6 Q4 -11 4 -17 M18 -44 Q28 -43 36 -49 M-8 -39 Q-9 -41 -13 -42',null,'#fff3a0',.59);
  limb(c,'M-14 -45 Q-8 -42 -5 -39 L-6 -45 L1 -48 Q5 -45 4 -42 L9 -47 L5 -46 L-7 -49Z M2 -34 Q6 -37 10 -37 L20 -44 Q10 -43 2 -34 M5 -6 Q11 -2 20 -3 Q9 -5 5 -11Z','#352d377d',null);
  for(const d of ['M-21 -46 L-29 -58 L-29 -66','M-15 -43 L-23 -55 L-35 -57',
    'M24 -42 Q36 -41 46 -45 L59 -42','M42 -44 L50 -52 L57 -52',
    'M-2 -42 Q7 -60 5 -75','M22 -43 Q33 -51 32 -65','M-7 -18 Q-14 -28 -21 -29 L-25 -35'])
    limb(c,d,null,bark,1.6);
  limb(c,'M-9 -23 Q-14 -28 -18 -28 M27 -42 Q35 -41 43 -44 M23 -44 Q33 -49 32 -57',null,'#bc7a40',.58);
}

function lichen(c) {
  // Green cushions collect in the fork and along the north face of the roots.
  for(const [x,y,s] of [[-9,-42,1.5],[-7,-40,1.15],[-6,-38,.88],[-7,-36,.53],
    [24,-46,1.35],[28,-47.3,1.03],[30,-48.5,.72],[21,-45.3,.86],[18,-45,.67],
    [-10,-24,.89],[-9,-23,.58],[-8,-22,.39],[-8,-20.5,.28],[6,-8,.6],[7,-6,.79],[9,-5,.47]]) {
    c.save(); c.translate(x,y); c.scale(s,s);
    limb(c,'M-1 1 Q-3 -.5 -1 -2 Q1 -2 2 -.5 L1 0 Q1.4 1.8 -.3 2Z','#387446',null);
    limb(c,'M-2 -.2 Q-2 -2.4 .2 -2 L1.6 -.9 L.4 -.8 L0 .2Z','#9ac632',null);
    limb(c,'M-1.6 -1.3 Q-.9 -2.5 .3 -1.6 L-.5 -.9Z','#ffef73',null);
    c.restore();
  }
}

// Each tuft has a single sunlit shoulder. Group the smaller leaf strokes
// into families, keeping the pendulous undersides cool and dark.
function tuft(c,x,y,rx,ry,tone,random) {
  const dye=n=>leaves[Math.min(8,Math.max(0,Math.round(n)))];
  const oval=(u,v,w,h,angle,colour)=>{
    c.beginPath(); c.ellipse(u,v,w,h,angle,0,TAU); c.fillStyle=colour; c.fill();
  };
  oval(x,y,rx*.92,ry*.92,.095,dye(tone-1.2));
  const sprays=Array.from({length:Math.ceil(rx*1.5)},()=>{
    const angle=random()*TAU, r=Math.sqrt(random());
    return [r*Math.cos(angle),r*Math.sin(angle)];
  }).sort((a,b)=>b[1]-a[1]);
  for(const [u,v] of sprays) {
    const px=x+rx*u, py=y+ry*v+rx*u*.085;
    const base=tone-2.3*v-u*.85+1.65*(random()-.5);
    const w=3.2+random()*2.45;
    oval(px,py,w,w*.65,.18,dye(base-.5));
    for(let k=0;k<10;k++) {
      const lean=random()-.48, lift=random()-.5;
      const a=lean*1.1+lift*.21+.38;
      const length=1.1+random()*1.7;
      const scale=length*(.4+.29*random());
      oval(px+lean*w*2,py+lift*w*1.48,length,scale,a,dye(base-lift*2+1.25*(random()-.43)));
    }
  }
}

module.exports=function tree(c) {
  let seed=39361;
  const random=()=> (seed=seed*16807%2147483647)/2147483647;
  const crown=(x,y,w,h,tint)=>tuft(c,x,y,w,h,tint,random);
  c.save(); c.lineJoin=c.lineCap='round';
  crown(-10,-65,22,16,1.8);
  crown(9,-64,22,18,2);
  crown(29,-64,19,12,2.3);
  crown(50,-61,16,8,2.8);
  wood(c);
  lichen(c);
  for(const tuft of [[-37,-58,14,8,3.8],[-24,-67,22,10,4],[-11,-78,17,13,4.9],
    [19,-80,27,14,4.5],[4,-90,20,10,5.7],[32,-86,12,6,5.3],[47,-76,17,9,4.6],
    [63,-67,10,6,4.7],[20,-69,18,8,3.8],[0,-55,16,7,3.4],[-24,-54,12,6,3],
    [49,-49,13,6,3.4],[65,-45,8,4,4.2],[-24,-35,9,4,3.8]])
    crown(...tuft);
  c.restore();
};
