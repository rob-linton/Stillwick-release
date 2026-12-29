'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {gradient,disk,line,arc,rivet,TAU}=require('../brass.cjs');
const garden=require('./arcade-garden.cjs');
const ink='#3a3544',shadow='#496080',gold='#e5a037',cream='#fff8cf',sun='#fffde4';
function shape(c,path,fill,edge=ink,weight=.87){
  const p=new Path2D(path);
  if(fill){c.fillStyle=fill;c.fill(p);}
  if(edge){c.strokeStyle=edge;c.lineWidth=weight;c.stroke(p);}
}
const stroke=(c,p,colour,w)=>shape(c,p,null,colour,w);
function cornice(c,x,y,w,h){
  c.fillStyle=shadow;c.fillRect(x+.6,y+h,w-1,1.45);
  c.fillStyle=gradient(c,0,y,0,y+h,[sun,'#efd697','#a87143','#725444']);
  c.fillRect(x,y,w,h);c.lineWidth=.72;c.strokeStyle=ink;c.strokeRect(x,y,w,h);
  line(c,x+.5,y+.32,x+w-3,y+.32,.56,sun);
  line(c,x+w-2,y+.7,x+w-2,y+h-.55,2.45,'#777586');
}

// The recessed arch barrel, followed by thirteen cut stones and a long
// keystone. Each ring has its own offset where the scaffold once stood.
function opening(c,x,y,r){
  const stone=[cream,'#e2b886','#ebd3ad','#fff0c2','#f4c88a','#ded7bf'];
  const depth=r*.21;
  c.save();c.translate(x,y); c.lineCap='butt';
  arc(c,depth*.64,1,r,Math.PI,TAU,depth+1.5,ink);
  arc(c,depth*.64,1,r,Math.PI,TAU,depth,'#657695');
  arc(c,depth*.64,1,r-depth*.36,Math.PI,TAU,.79,'#adc4c9');
  for(let i=0;i<13;i++){
    const a=Math.PI+i*Math.PI/13,b=a+Math.PI/13, crown=i===6;
    const inner=r+(crown?-2.4:0),outer=r+(crown?8:5.25);
    c.beginPath();c.arc(0,0,outer,a,b);c.arc(0,0,inner,b,a,true);c.closePath();
    c.fillStyle=stone[(5*i+1)%stone.length];c.fill();
    c.strokeStyle='#726254';c.lineWidth=.54;c.stroke();
    arc(c,0,0,outer-.66,a+.01,b-.01,.77,sun);
    arc(c,0,0,inner+.52,a+.02,b-.02,.66,'#b38a66');
    if(i%3===0) disk(c,(r+2.2)*Math.cos((a+b)*.5),(r+2.2)*Math.sin((a+b)*.5),.6,'#857663',null);
  }
  arc(c,0,0,r+6.1,Math.PI,TAU,1.18,ink);
  arc(c,0,0,r+6.65,Math.PI,TAU,.86,cream);
  shape(c,`M-3 ${-r-6} L-2 ${-r+1} L0 ${-r+4} L2 ${-r+1} L3 ${-r-6}Z`,gold,'#76472d',.7);
  disk(c,0,-r-2.6,1.6,'#62d2c2',ink,.6);
  c.restore();
}

function pier(c,x,y,w){
  c.save(); c.translate(x,0);
  const l=-w*.5,r=w*.5;
  const light=gradient(c,l,0,r,0,[sun,'#f5e4bd','#e8c495','#b79879','#9695a1','#536b8b']);
  c.fillStyle=light;c.fillRect(l,y,w,-y);c.lineWidth=.94;c.strokeStyle=ink;c.strokeRect(l,y,w,-y);
  for(let j=0;j<3;j++){
    const p=l+2.1+j*(w-5)/3;
    line(c,p,y+2,p,-4,.82,j===2?'#736f71':'#b39162');
    line(c,p-.57,y+2,p-.57,-4,.56,cream);
  }
  for(let k=y+3;k<-4;k+=6.1){
    line(c,l,k,r,k-.55,.59,'#826f5c');
    line(c,l+.5,k+.68,r-3,k+.12,.48,sun);
    line(c,r-3,k-.6,r,k-.4,.7,'#33465f');
  }
  cornice(c,l-1,y-1,w+2,2.1); cornice(c,l-1,-4,w+2,2);
  cornice(c,l-2,-2,w+4,2);
  c.restore();
}

function reveal(c,x,y){
  c.save(); c.translate(x,y);
  shape(c,'M-4 0 H4 L4 19 H-4Z','#465c7b',ink,.92);
  stroke(c,'M2.7 1 L2.7 18','#859eaf',.92);
  for(const h of [2,8,14])line(c,0,h,4,h-.82,.67,'#333b55');
  shape(c,'M0 1 L4 .5 V3 L.5 4Z','#2b3c54',null);
  c.restore();
}

function compass(c){
  c.save();c.translate(0,-40);
  disk(c,1,1.25,10.9,shadow,ink);
  disk(c,0,0,10.55,gradient(c,-6,-8,7,9,[sun,'#da8c22','#ffe5a1','#98502a']),ink,.96);
  disk(c,0,0,8.58,gradient(c,0,-9,0,9,['#152e54','#145777','#67aeb6']),ink,.86);
  for(let j=0;j<16;j++){
    c.rotate(TAU/16);
    line(c,0,-7.5,0,j%2?-6.83:-6.25,.61,'#ecbc55');
    if(j%2===0)rivet(c,0,-9.49,.64);
  }
  c.rotate(.19);
  for(let j=0;j<8;j++){
    const d=(j%2===0?9:5.55);
    shape(c,`M-2 0 L0 ${-d} L2 0Z`,sun,'#783729',.5);
    shape(c,`M0 0 L0 ${-d} L2 0Z`,gold,null);
    c.rotate(TAU/8);
  }
  arc(c,0,0,9.98,3.65,4.41,1.04,sun);
  disk(c,0,0,2.6,'#f2b749',ink,.85);
  disk(c,0,0,1.66,'#36e0e0',ink,.46);disk(c,-.45,-.53,.78,sun,null);
  c.restore();
}

function beacon(c){
  const patina=gradient(c,-7,-78,8,-69,['#a9f1dc','#49aa9e','#1e656f','#143a52']);
  shape(c,'M-10 -55 L-8 -65 H8 L10 -55Z','#e7c89e');
  shape(c,'M3 -55 L4 -65 H8 L10 -55Z',shadow,null);
  cornice(c,-12,-65,24,2.8);
  // Four bronzed ribs, encircling an open lantern with a floating lens.
  for(const x of [-8,8,-5,5]){
    line(c,x,-75,x,-65,2.1,ink); line(c,x-.25,-75,x-.25,-65,.98,gold);
  }
  shape(c,'M-6 -66 V-71 Q0 -79 6 -71 V-66Z',patina);
  const light=c.createRadialGradient(-.62,-70,.3,0,-70,7);
  light.addColorStop(0,'#fffef1');light.addColorStop(.34,'#fdedac');
  light.addColorStop(.66,'#ffb53b9f');light.addColorStop(1,'#ffb53b00');
  disk(c,0,-70,7,light,null);
  shape(c,'M0 -74 L2 -70 L0 -66 L-2 -70Z',sun,'#ffa427',.53);
  shape(c,'M-13 -73 Q-9 -73 -7 -77 Q-5 -80 0 -81 Q7 -80 8 -76 Q10 -73 13 -73 Q2 -71 -13 -73Z',patina);
  for(const x of [-8,-4,1,7])stroke(c,`M0 -81 Q${x*.69} -80 ${x} -73`,'#f6c268',.84);
  stroke(c,'M-13 -73 Q0 -71 13 -73',sun,1.04);
  line(c,0,-87,0,-80,2.1,ink);line(c,-.3,-87,-.3,-80,.87,gold);
  rivet(c,0,-83,2.1);
}

function remains(c){
  const pale=gradient(c,0,-53,0,-20,['#e5c280','#fbebc2','#d6bc9a','#a3836b']);
  shape(c,'M-65 -22 L-65 -53 L-61 -54 L-60 -60 L-50 -60 L-50 -56 L-44 -56 L-41 -52 L-27 -53 L-22 -51 L-17 -56 L-10 -56 L-10 -60 L11 -60 L11 -53 L16 -53 L17 -48 L26 -49 L28 -46 L41 -46 L42 -50 L48 -49 L48 -53 H57 L60 -21 L47 -21 C45 -49 9 -49 8 -20 L-7 -20 C-12 -53 -51 -52 -52 -22Z',pale);
  for(const [x,y,w] of [[-65,-54,23],[-61,-60,11],[-44,-52,22],[-27,-48,13],
    [-22,-53,12],[-9,-55,17],[17,-47,12],[38,-43,20],[47,-53,11],[28,-46,11]]){
    line(c,x,y,x+w,y,.68,'#836958');
    line(c,x+.5,y+.7,x+w-.42,y+.7,.67,sun);
    line(c,x+w*.66,y+.6,x+w*.66,y+3.95,.76,'#826e60');
  }
  shape(c,'M-52 -59 L-50 -59 V-56 L-44 -56 L-41 -52 L-47 -48 L-43 -44 L-55 -33 L-53 -45 L-60 -47 L-55 -50Z','#8a8290',null);
  shape(c,'M4 -58 L10 -59 L11 -53 L16 -53 L16 -48 L32 -48 L10 -39 L2 -22Z','#756e7d',null);
  shape(c,'M52 -52 H57 L60 -21 H51Z','#647391',null);
  stroke(c,'M-39 -52 L-37 -47 L-40 -45 M49 -47 L47 -41 L49 -38 L46 -36 M-11 -54 L-14 -51 L-13 -48','#726255',.86);
  // Broken finial and stairlike ends of the original colonnade.
  shape(c,'M-62 -60 V-68 L-60 -69 L-56 -66 L-53 -68 L-54 -60Z',pale);
  shape(c,'M-56 -66 L-53 -68 L-54 -60 L-56 -60Z',shadow,null);
  cornice(c,-64,-61,15,2.6);
  shape(c,'M47 -51 V-59 L53 -61 L55 -58 V-52Z',pale);
  cornice(c,45,-53,13,2.1);
  reveal(c,-50,-22); reveal(c,8,-20);
  opening(c,-30,-22,22); opening(c,27,-20,19);
  // Twig shadows, cracked blocks and lichen on the old western face.
  shape(c,'M-64 -49 L-53 -47 L-58 -39 L-61 -37 L-60 -31 L-65 -34Z','#3e695f69',null);
  shape(c,'M-45 -42 L-36 -49 L-41 -43 L-41 -41 L-46 -40Z','#3364686b',null);
  shape(c,'M41 -42 L51 -43 L48 -32 L45 -35 L46 -37Z','#4b635973',null);
  shape(c,'M-19 -52 L-6 -51 L-10 -43 L-15 -44Z','#384e6969',null);
  stroke(c,'M-60 -39 L-63 -37 L-60 -32 L-63 -29 M-26 -47 L-21 -50 L-21 -52 M43 -39 L42 -37 L44 -35','#796554',.62);
  for(const [x,y] of [[-62,-40],[-61,-38],[-58,-35],[-47,-42],[-46,-43],[-41,-44],[48,-36],[44,-41]]){
    line(c,x,y,x+.86,y-.51,.84,'#fffed1');
  }

  for(const [x,y,w] of [[-58,-23,13],[0,-29,15],[52,-21,13],[-71,-16,8],[67,-11,10]])
    pier(c,x,y,w);
  cornice(c,-11,-60,22,3);
  cornice(c,-13,-57,26,2);
  cornice(c,-8,-52,16,2);
  shape(c,'M-7 -50 H7 L6 -27 L0 -22 L-6 -27Z','#e9dbb9');
  shape(c,'M3 -50 H7 L6 -27 L0 -22 L2 -28Z','#808695',null);
  shape(c,'M-7 -20 L2 -22 L-4 -15 L-2 -12 L-7 -11Z','#436f6b7b',null);
  stroke(c,'M-4 -26 L-5 -18 L-2 -16 L-4 -10 M-61 -21 L-58 -19 L-60 -15 M53 -17 L54 -12 L51 -10 L51 -6','#625345',.64);
  stroke(c,'M-6 -17 L-4 -16 M-5 -15 L-4 -14 M-2 -19 L0 -20 M-61 -16 L-59 -17',sun,.97);
  compass(c); beacon(c);
  for(const x of [-5,-2,1,4])line(c,x,-62,x-.26,-60,.81,'#6b5150');
  line(c,-7,-62.11,5,-62.11,.6,sun);
  stroke(c,'M-5 -74 Q-8 -72 -11 -73 M4 -80 L7 -77','#71c6a7',.7);
}

module.exports=function arcade(c){
  c.save(); c.lineCap=c.lineJoin='round';
  const {moss,root,flowers,garland}=garden(c);
  remains(c);
  for(const args of [[-60,-51,40,-2],[-56,-23,22,5],[-6,-57,18,-6],[5,-30,29,1],
    [48,-46,19,3],[57,-49,46,-1],[68,-12,12,1]])root(...args);
  garland(-54,-31,47,7.6); garland(6,-35,37,7.5);
  for(const [x,y,l] of [[-65,-51,17],[-62,-50,13],[-57,-49,7],[-52,-49,9],[-49,-48,6],
    [-32,-51,7],[-18,-52,11],[-15,-53,17],[-12,-54,9],[12,-51,12],[16,-48,7],
    [36,-45,10],[39,-45,6],[45,-45,13],[48,-45,8],[58,-44,15],[60,-44,8],
    [-63,-22,12],[-59,-22,7],[6,-23,5],[52,-18,12]])flowers(x,y,l);
  for(const args of [[-63,-60,12,3],[-66,-51,23,5],[-50,-50,19,3],[-37,-51,12,2],
    [-23,-53,13,4],[-13,-56,8,2],[7,-55,10,3],[12,-48,11,3],[33,-45,17,4],
    [45,-52,15,5],[41,-46,21,4],[-67,-23,13,4],[45,-21,17,4],[-8,-25,10,2],
    [-75,-15,12,2],[-76,-2,31,5],[-16,-2,28,4],[39,-2,35,6],[61,-12,12,3]])moss(...args);
  c.restore();
};
