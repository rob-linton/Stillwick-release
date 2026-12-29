'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {TAU,gold,gradient,line,disk,rivet,arc}=require('../brass.cjs');
const {paint,casement}=require('../village/gables.cjs');
const ink='#392d42', light='#fff9cd', brass='#ffcc6a';

function tower(c){
  const lime=gradient(c,-20,-17,20,-17,['#df915c','#fffdd4','#ffecb0','#d89362','#825366','#524362']);
  paint(c,'M-24 -.6 Q-16 -28 -15 -44 H17 L25 -.6Z',lime);
  paint(c,'M-19 -39 H19 L22 -25 L13 -28 L14 -22 L7 -27 L4 -32 L-17 -29Z','#633b559c',null);
  for(const [x,y] of [[-17,-9],[-14,-12],[-15,-24],[-6,-23],[4,-19],[6,-16],[7,-4],[12,-9],[16,-6]]) {
    line(c,x,y,x+3.1,y,1.8,'#a9543d74');line(c,x,y+1,x+3.1,y+1,.63,'#fff5cba0');
  }
  paint(c,'M-26 -.7 L-25 -5 Q0 -3 24 -5 L26 -.7Z',gradient(c,-26,0,26,0,['#765061','#cd9859','#955045','#623846']));
  for(const x of [-20,-12,7,15,21]){
    line(c,x,-4,x*1.06,-1,.77,ink);line(c,x+.65,-3.7,x*1.06+.65,-1,.53,brass);
  }
  line(c,-25,-5,7,-4,.95,brass);
  casement(c,-12,-17,.72,true);
  paint(c,'M-10 -.5 V-12 C-10 -22 5 -22 5 -12 V-.5Z','#a95031');
  paint(c,'M-8 -.5 V-12 Q-3 -22 3 -12 V-.5Z','#313345',brass,.86);
  for(const x of [-6,-3,0])line(c,x,-11,x,-1,.75,'#8d5650');
  disk(c,-2.7,-11,2.1,'#ffa642',ink,.7);disk(c,-3.1,-11.5,1.35,light,null);
  rivet(c,1,-5,.93);
  for(let i=0;i<7;i++){
    const a=Math.PI+i*.45;
    arc(c,-2.5,-12,7.2,a+.03,a+.41,1.84,[light,'#fbcb88','#da8c4d'][i%3]);
  }
  // Copper-clad lantern room and the gallery cantilevered under it.
  paint(c,'M-20 -65 H20 L19 -40 H-18Z',gradient(c,0,-65,3,-40,['#202039','#27445a','#65afba','#ffbf70']));
  paint(c,'M-19 -58 Q4 -54 20 -58 V-61 H-19Z','#25213e',null);
  paint(c,'M-17 -44 L-9 -57 H-4 L-12 -44Z M-8 -44 L0 -57 H2 L-6 -44Z M6 -44 L14 -57 H16 L8 -44Z','#bee5ec60',null);
  for(const x of [-17,-11,-2,8,16,19]){
    line(c,x,-62,x,-41,2.4,ink);line(c,x-.5,-61,x-.5,-41,1.3,brass);
    line(c,x-1,-55,x-1,-47,.6,light);
  }
  paint(c,'M-20 -54 Q0 -52 20 -54',null,ink,1.64);
  paint(c,'M-20 -54 Q0 -52 20 -54',null,'#ffbc69',.85);
  paint(c,'M-20 -41 Q-17 -32 -12 -29 L-9 -33 L12 -31 L19 -36 L23 -41Z','#64343a');
  for(const x of [-21,-12,2,14,22]) {
    line(c,x,-41,x*.71,-30,2.3,ink);line(c,x,-41,x*.71,-30,1.1,brass);
  }
  paint(c,'M-24 -43 Q0 -39 24 -43 V-39 Q0 -35 -24 -39Z','#ab4b2f');
  for(let x=-24;x<=24;x+=6){
    const y=-48-x*x/288;
    line(c,x,y,x,y+7,1.65,ink);line(c,x-.33,y,x-.33,y+7,.73,brass);
  }
  const rails='M-24 -50 Q0 -46 24 -50 M-24 -43 Q0 -39 24 -43';
  paint(c,rails,null,ink,2.1);paint(c,rails,null,brass,1);
}

function cupola(c,phase){
  const roof=gradient(c,-18,-86,21,-77,['#ffee90','#80e1cd','#25999a','#1a626d','#273953']);
  paint(c,'M-24 -63 Q-19 -66 -18 -77 Q-16 -85 0 -93 Q17 -86 19 -75 Q19 -67 25 -63 Q5 -58 -24 -63Z',roof);
  for(const s of [-.98,-.65,-.16,.42,.86]){
    const rib=`M0 -92 Q${17*s} -82 ${15*s} -77 Q${16*s} -64 ${21*s} ${-62-s*s}`;
    paint(c,rib,null,'#4d3441',1.74);paint(c,rib,null,brass,.89);
  }
  const bands='M-18 -75 Q1 -71 19 -75 M-24 -64 Q0 -60 25 -64';
  paint(c,bands,null,ink,2.02);paint(c,bands,null,brass,1.19);
  paint(c,'M-16 -77 Q-14 -82 -9 -84 M-12 -78 L-10 -81 M-22 -64 L-7 -63',null,light,1.4);
  line(c,0,-93,0,-103,1.4,ink);rivet(c,0,-92,2.7);
  const wave=1.2*Math.sin(8*phase)+.5*Math.sin(13*phase);
  paint(c,`M0 -102 Q7 -104 14 ${-101+wave} L9 ${-100+wave} L12 ${-98+wave} Q5 -101 0 -98Z`,'#ec5330',ink,.73);
  paint(c,'M.5 -101.5 Q5 -102.9 8 -101.9',null,brass,.76);
  rivet(c,0,-103,1);
}

function jewel(c,x,y,s){
  c.save();c.translate(x,y);c.scale(s,s);
  paint(c,'M0 -6 L4 -2 L3 3 L0 6 L-4 2 L-4 -2Z','#008692',ink,.7);
  paint(c,'M0 -6 L1 0 L-4 2 L-4 -2Z','#80ffee',null);
  paint(c,'M0 -6 L4 -2 L1 0Z',light,null);
  paint(c,'M1 0 L3 3 L0 6Z','#13f1ed',null);
  disk(c,-1,-2,1.08,'#f7ffff',null);c.restore();
}

// The eccentric drives the pump rod and its crystal inside a glass sleeve.
function pump(c,angle){
  const x=16, y=-32, u=x+3*Math.cos(angle),v=y+3*Math.sin(angle);
  const piston=v+Math.sqrt(121-(u-x)**2);
  const pipe='M15 -5 H22 Q26 -5 26 -9 V-24 Q26 -27 22 -27 H18';
  paint(c,pipe,null,ink,4.6);paint(c,pipe,null,'#bc642f',3);paint(c,pipe,null,brass,1.36);
  disk(c,x,y,4.7,'#95452c',ink,1.1);arc(c,x,y,4,0,TAU,.93,brass);
  line(c,u,v,x,piston,2.7,ink);line(c,u,v,x,piston,1.45,brass);rivet(c,u,v,1.45);
  paint(c,'M10 -23 H22 V-5 H10Z',gradient(c,10,0,22,0,['#166476','#143554','#018d9a','#123458']));
  const glow=c.createRadialGradient(x,piston+6,1,x,piston+6,7);
  glow.addColorStop(0,'#82fffa');glow.addColorStop(1,'#1cffee00');
  disk(c,x,piston+6,7,glow,null);jewel(c,x,piston+6,.92);
  for(const h of [-23,-5]){
    line(c,9,h,23,h,4,ink);line(c,9,h,23,h,2.25,brass);
    line(c,11,h-.5,16,h-.5,1,light);
  }
  line(c,11.5,-20,11.5,-10,1,'#affcfb');
}

function ivy(c){
  paint(c,'M-22 -40 Q-26 -18 -28 -14 M-22 -41 Q-8 -37 -18 -22',null,'#465738',.76);
  const leaf='M0 0 Q3 -2 3 1 L4 4 Q-2 4 0 0Z';
  for(let i=0;i<25;i++){
    const x=i<11?-24+i*1.4:-20-.47*(i-10);
    const y=i<11?-41+Math.sin(i*2.12):-39+(i-10)*1.73;
    const s=1+.17*Math.sin(i*4.3)-Math.max(0,i-16)*.08;
    disk(c,x,y,s*3.1,'#155a51',null);
    for(const sign of [-1,1]){
      c.save();c.translate(x,y-2.1*s);c.scale(sign*s,s);c.rotate(.52*Math.sin(i*2.3));
      paint(c,leaf,sign<0?'#85b125':'#418739','#2a6852',.27);
      line(c,0,0,2,1.7,.68,sign<0?'#fff89c':'#b1d438');c.restore();
    }
  }
  for(const [x,y] of [[-25,-38],[-18,-39],[-16,-37],[-21,-32],[-25,-23]]){
    disk(c,x,y,1.56,'#de4224',null);disk(c,x-.3,y-.46,.78,'#fff999',null);
  }
}

const cloth='M-1 -11 Q6 -17 12 -19 Q14 -29 17 -40 Q12 -39 9 -42 Q5 -41 -1 -44Z';
// Offset the moving shade toward the eaves, clipped to the masonry and lantern.
const shade=new Path2D('M-23 -1 L-16 -39 L-19 -42 V-65 Q-18 -85 0 -92 Q19 -85 19 -65 V-41 L17 -38 L24 -1Z');
function castShadow(c,angle){
  c.save();c.clip(shade);c.translate(-2,-53);c.scale(.93,1);c.rotate(angle);
  for(let i=0;i<4;i++){
    paint(c,cloth,'#22173959',null);line(c,0,-4,0,-43,2,'#30255050');c.rotate(TAU/4);
  }
  c.restore();
}

function sail(c){
  // The curved selvage and scalloped hem pull away from the tapered spar.
  paint(c,cloth,
    gradient(c,-1,-28,15,-24,['#e3ae66','#fff5c5','#fffef0','#ffefbf','#d49750']),ink,1);
  paint(c,'M0 -44 Q4 -41 9 -42 Q13 -39 17 -40 L16 -36 Q12 -35 8 -37 Q5 -36 0 -39Z','#d45230',ink,.54);
  paint(c,'M0 -41 Q7 -38 9 -40 Q12 -38 16 -38',null,brass,.83);
  paint(c,'M0 -34 Q9 -31 15 -32 M0 -25 Q6 -24 13 -26',null,'#9d6139',.7);
  paint(c,'M1 -43 Q5 -40 9 -41 M1 -34 Q8 -31 14 -32',null,light,.77);
  paint(c,'M0 -12 L9 -42 M0 -10 L12 -19',null,'#9b6437',.7);
  line(c,0,-3,0,-44,2.45,ink);line(c,-.1,-3,-.1,-44,1.45,brass);
  line(c,-.5,-12,-.5,-43,.61,light);rivet(c,0,-43,1.12);
}

module.exports=function mill(c,t){
  const phase=TAU*(t%45)/45;
  const angle=.33+3*phase+.12*Math.sin(2*phase);
  c.save();c.lineJoin=c.lineCap='round';
  tower(c);cupola(c,phase);pump(c,angle);ivy(c);castShadow(c,angle);
  c.translate(-7,-57);c.scale(.93,1);
  c.save();c.rotate(angle);
  for(let i=0;i<4;i++){
    sail(c);c.rotate(TAU/4);
  }
  c.restore();
  disk(c,1.3,1.2,8.5,'#64373b',ink,.74);
  disk(c,0,0,8,gradient(c,-4,-8,5,7,gold),ink,1.1);
  disk(c,0,0,5.9,'#174e60',ink,.8);
  arc(c,0,0,7.2,3.35,4.85,1,light);
  jewel(c,0,0,.9);
  c.restore();
};
