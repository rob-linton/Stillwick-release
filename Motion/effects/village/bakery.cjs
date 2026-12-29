'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {TAU,gradient,disk,line,hub,rivet,gold,bronze,ink}=require('../brass.cjs');
const dark='#251e27', light='#fff3a9';
const paths=new Map();
function paint(c,d,fill,edge=dark,width=1) {
  if(!paths.has(d)) paths.set(d,new Path2D(d));
  const p=paths.get(d);
  if(fill){ c.fillStyle=fill; c.fill(p); }
  if(edge){ c.strokeStyle=edge; c.lineWidth=width; c.stroke(p); }
}

function curl(c,d,width) {
  paint(c,d,null,'#1a1824',width+2.1);
  paint(c,d,null,'#345459',width);
  c.save(); c.translate(0,-.72);
  paint(c,d,null,'#e5a756',.85); c.restore();
}

function bracket(c) {
  const glaze=gradient(c,168,0,182,0,bronze);
  paint(c,'M176 469 L183 476 L182 526 L178 534 L172 526 L172 478Z','#1b131b66',null);
  paint(c,'M174 466 L180 473 L179 523 L175 531 L169 523 L169 475Z',glaze);
  for(const y of [476,518]) rivet(c,174,y,2.6);
  line(c,169.9,481,169.9,506,1.08,'#facb81');
  curl(c,'M172 512 C158 512 163 493 143 489 M172 515 L172 481',3);
  curl(c,'M154 491 C179 494 165 465 147 474 C138 479 146 487 151 482',2.35);
  curl(c,'M77 481 C65 482 65 493 73 493 Q80 493 77 488',2);
  curl(c,'M173 492 L82 481 C74 480 75 470 83 470 C92 470 91 480 86 476',3.1);
  curl(c,'M92 482 C109 484 108 459 125 463 Q139 465 134 476 Q130 482 125 477',1.9);
  for(const [x,y] of [[151,482],[86,476],[77,488],[125,477]]) rivet(c,x,y,1.85);
  for(const x of [87,154,164]){
    const y=481+(x-82)*.12;
    c.save(); c.translate(x,y); c.rotate(.12);
    paint(c,'M-2.2 -3.6 H2.2 V3.6 H-2.2Z',gradient(c,0,-4,0,4,gold),ink,.75);
    line(c,-1.5,-2,1.5,-2,1,light);
    c.restore();
  }
  // A small pointed leaf at the heel of the scroll.
  paint(c,'M107 474 Q99 477 95 465 Q107 465 107 474Z','#44937b','#552e25',.93);
  paint(c,'M110 470 Q106 462 114 457 Q118 466 110 470Z','#78a94e','#382523',.9);
  paint(c,'M97 467 L106 474 M111 468 L113 460',null,'#ffdc79',.81);
  paint(c,'M106 474 C89 481 87 464 97 461 Q104 460 102 466',null,'#ffbf62',.84);
  hub(c,121,486,5);
}

function wheat(c) {
  c.save();c.translate(0,3.1);c.scale(.935,.94);
  paint(c,'M-2 17 C7 18 19 15 28 8',null,'#904727',2.2);
  paint(c,'M-2 16.5 C7 17.5 19 14.5 28 7.5',null,'#ffca57',1.1);
  for(let j=0;j<6;j++) {
    c.save(); c.translate(4+3.82*j,16.7-.2*j-.212*j*j);
    c.rotate(-.09-.098*j);
    for(const k of [1,-1]) {
      c.save(); c.scale(1,k);
      paint(c,'M0 .23 Q1.4 4.1 6 3.4 Q4.4 -.19 0 .23Z',k>0?'#efb544':'#ffe484','#80351e',.56);
      line(c,1.7,1.31,4.2,2.66,.58,light);
      c.restore();
    }
    c.restore();
  }
  c.restore();
}

// Seven overlapping folds catch the upper light. Each baked edge casts a
// warm shadow on the roll beneath it, with a broken stripe of reflected sky.
function croissant(c) {
  const rim='#77311b';
  for(const side of [1,-1]) {
    c.save(); c.scale(side,1);
    paint(c,'M20 -7 Q36 0 24 8 Q18 11 12 9 Q11 8 14 8 Q21 7 16 2Z',
      gradient(c,26,-2,20,13,['#ffc652','#ed7d1c','#ad471b','#ffbd40']),rim,1.5);
    paint(c,'M14 -13 Q26 -10 28 -3 Q29 3 19 7 Q15 5 11 1Z',
      gradient(c,14,-12,23,6,['#ffc84b','#fff096','#eba128','#c65413','#f8a224']),rim,1.15);
    paint(c,'M4 -15 C8 -20 17 -15 21 -9 Q22 -5 14 3 Q9 4 6 0Z',
      gradient(c,10,-15,15,3,['#e38222','#ffda6e','#ffe496','#f89920','#aa3913','#ffac27']),rim,1.2);
    paint(c,'M13 -13 Q17 -11 18 -8 M22 -7 Q25 -5 25 -2 M28 2 Q28 4 26 6',null,light,1.23);
    paint(c,'M13 -1 Q19 -6 19 -9 M20 4 Q25 1 26 -2 M21 10 L24 8',null,'#ffcd49',.92);
    paint(c,'M17 -5 L18 -6 M25 1 L24 2 M24 7 L23 8',null,'#913d18',.75);
    paint(c,'M13 -10 C17 -8 14 -3 11 0 Q14 -8 13 -10Z M19 -6 Q24 -3 19 4Z','#b9501975',null);
    line(c,17,8.73,20.3,8.1,.82,'#fff59c');
    c.restore();
  }
  paint(c,'M-11 -15 Q-10 -19 -2 -19 C5 -20 12 -18 11 -14 L7 .4 Q4 3 -6 1 Q-8 0 -11 -15Z',
    gradient(c,-4,-19,0,2,['#ffbd31','#ffea8b','#ffce4e','#e96f0f','#a53a16','#ffc132']),rim,1.4);
  paint(c,'M-8 -14 Q-4 -17 2 -16 L4 -14 L1 -14 L0 -12 L-2 -14 L-6 -12Z','#fff4ae',null);
  paint(c,'M-7 -11 Q-7 -5 -5 -2 M-5 -7 L-5 -6 M4 -15 L6 -14 M4 -4 L3 -2',null,'#ffdb69',.92);
  paint(c,'M8 -14 Q8 -2 4 -2 Q6 -5 8 -14Z','#8d321956',null);
  for (const [x,y] of [[-6,-15],[-3,-13],[0,-15],[6,-14],[-15,-10],[24,-4]])
    disk(c,x,y,.77,'#fffbd6',null);
}

function pendant(c) {
  const edge='M-41 -5 C-39 -20 -15 -20 -10 -23 Q0 -31 10 -23 C15 -20 38 -20 41 -5 '+
    'L45 0 L41 5 C36 20 12 21 7 24 Q0 30 -7 24 C-12 21 -36 20 -41 5 L-45 0Z';
  c.save(); c.translate(2,2.4);
  paint(c,edge,gradient(c,0,-24,0,24,bronze),dark,2); c.restore();
  paint(c,edge,gradient(c,-8,-25,3,25,['#fffab2','#f4b953','#975225','#efaf54','#7e3420']),dark,1.4);
  c.save(); c.scale(.93,.88);
  paint(c,edge,gradient(c,0,-24,0,23,['#173444','#1e615f','#1e4748','#122c3b']),dark,1.3);
  c.scale(.94,.9); paint(c,edge,null,'#eeba5b',.8); c.restore();
  paint(c,'M-39 -8 Q-36 -16 -15 -20 M12 -21 L23 -19 M-36 12 Q-24 19 -13 20',null,light,1.18);
  for(const s of [1,-1]) {
    c.save();c.scale(s,1);
    rivet(c,39,0,2.1);
    paint(c,'M35 4 Q32 9 27 10 Q26 6 35 4 M35 0 Q29 -2 30 -7 Q36 -4 35 0Z','#90bd75','#ffce6d',.82);
    wheat(c);
    c.restore();
  }
  paint(c,'M-31 3 C-30 -24 30 -20 31 3 C27 15 13 15 11 12 Q16 10 8 7 Q0 3 -8 7 Q-16 10 -11 12 Q-26 15 -31 3Z','#08151e9c',null);
  croissant(c);
  hub(c,0,18,3.36);
  rivet(c,0,-23,1.45);
}

module.exports=function bakery(c,t) {
  const phase=TAU*(t%45)/45;
  // The fixed hinge carries the plaque and both short chains. Wind alters
  // the arc of successive swings, with a slower twist about the hanger.
  const sway=.067*Math.sin(phase*14+.34)*(.72+.28*Math.sin(phase*3))+.022*Math.sin(phase*6);
  c.save();c.lineCap=c.lineJoin='round';
  c.save(); c.translate(128-43*Math.sin(sway),535); c.rotate(sway+.04);
  c.scale(48,29);
  const shade=c.createRadialGradient(0,0,0,0,0,1);
  shade.addColorStop(0,'#160d20a2');
  shade.addColorStop(.78,'#160d207f');
  shade.addColorStop(1,'#160d2000');
  disk(c,0,0,1,shade,null);
  c.restore();
  bracket(c);
  c.translate(121,486); c.rotate(sway);
  for(const side of [-1,1]){
    const x=side*21;
    line(c,0,0,x,24,3.6,dark);
    line(c,0,0,x,24,1.64,'#e09e3a');
    for(let j=1;j<5;j++) rivet(c,x*j/5,24*j/5,1.53);
  }
  rivet(c,0,0,2.1);
  c.translate(0,43);
  c.transform(.957+.019*Math.cos(phase*8),.042+.01*Math.sin(phase*8),0,1,0,0);
  pendant(c);
  c.restore();
};
