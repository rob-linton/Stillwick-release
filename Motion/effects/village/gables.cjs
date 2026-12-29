'use strict';
// Cut stone, limewashed gables and old slate. All distances are local to
// one house. Its footing sits on the profile of the near roof or hedge.
const {gradient,line,disk}=require('../brass.cjs');
const {Path2D}=require('@napi-rs/canvas');
const ink='#413043',timber='#774032',lit='#ffeba6';
const palettes=[
  ['#ffe9b0','#fffcea','#ba704e','#ff8335','#792d35','#502234'],
  ['#fff2ce','#ffe5a4','#a9685b','#5c9ec8','#234364','#182947'],
  ['#ffe5be','#fffcce','#a78368','#77ccc2','#35616c','#2a3b50'],
  ['#ffe3a2','#fff8cd','#b57b60','#ff5231','#802c2d','#502132'],
  ['#ffdcba','#ffdbb1','#ab6652','#579ac7','#254068','#252542']
];

function paint(c,d,fill,stroke=ink,width=1){
  const p=new Path2D(d);
  if(fill){c.fillStyle=fill;c.fill(p);}
  if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke(p);}
}

function casement(c,x,y,s,green){
  c.save();c.translate(x,y);c.scale(s,s);
  paint(c,'M-5 1 V-9 Q0 -15 5 -9 V1Z','#98604d',timber,1.1);
  paint(c,'M-3.7 0 V-8 Q0 -13 3.7 -8 V0Z',gradient(c,0,-10,2,0,['#182e49','#4a8292','#ffd774']),ink,.6);
  for(const side of [-1,1]){
    c.save();c.scale(side,1);
    paint(c,'M5 0 V-10 L8 -9 L9 0Z',green?'#307875':'#8e3832',ink,.65);
    line(c,6,-9,6,0,.85,'#ffeda184');
    c.restore();
  }
  line(c,0,-10,0,0,.9,lit);line(c,-4,-6,4,-6,.76,lit);
  line(c,-6,1,6,1,2,timber);line(c,-5,0,6,0,.9,lit);
  c.restore();
}

function chimney(c,x,y){
  c.save();c.translate(x,y);
  paint(c,'M-3 3 L-3 -21 L3 -21 L4 4Z','#f6b071');
  paint(c,'M0 -20 L4 -21 L4 2 H0Z','#7f4138',null);
  paint(c,'M-5 -22 L4 -22 L5 -18 H-4Z','#ca5237');
  line(c,-4,-21,4,-21,1,lit);
  for(let i=0;i<5;i++)line(c,-3,-15+i*3,1,-15+i*3,.75,'#ad5e3c');
  c.restore();
}

function gable(c,x,y,scale,style,mirror=false){
  const [wall,sun,shade,slate,dusk,eave]=palettes[style];
  c.save();c.translate(x,y);c.scale((mirror?-scale:scale)*(1+.17*Math.sin(x)),scale);
  c.lineJoin=c.lineCap='round';
  if(style!==2)chimney(c,16,-56);
  paint(c,'M-29 0 V-40 L-9 -77 L11 -39 V0Z',gradient(c,-20,-57,-8,-4,[shade,sun,wall]));
  paint(c,'M11 -42 L30 -47 V0 H11Z',gradient(c,10,-41,30,-23,[ink,shade,'#9a6253']));
  paint(c,'M-29 -37 L-9 -68 L10 -35 L10 -41 L-9 -77 L-30 -40Z','#9c554ba8',null);
  for(const v of [-27,-9]){
    line(c,-28,v,10,v,1.9,timber);line(c,-28,v+.8,10,v+.8,.65,sun);
  }
  for(const v of [-27,-9,9]){
    line(c,v,-41,v,0,2,timber);
    for(const sign of [-1,1]){
      if(v+sign*6>-29 && v+sign*6<10)line(c,v,-20,v+sign*6,-27,1.5,timber);
    }
  }
  for(const v of [-18,0]) for(const h of [-30,-12])
    casement(c,v,h,.82,style%2===0);
  casement(c,-9,-46,.84,true);
  for(const v of [17,25]) for(const h of [-28,-10]) casement(c,v,h,.52,true);
  const roof='M-10 -77 L11 -81 Q23 -59 35 -45 L12 -39 Q-1 -52 -10 -77Z';
  paint(c,roof,gradient(c,15,-82,8,-40,[slate,slate,dusk,eave]));
  c.save();c.clip(new Path2D(roof));
  for(let i=0;i<11;i++) {
    const y=-77+3.8*i;
    line(c,-10,y,36,y-10,.88,'#26143575');
    for(let k=0;k<5;k++){
      const x=-9+2.1*i+4.8*k+1.6*(i%2);
      line(c,x,y-k,x+2,y-k+2.8,.65,'#441d307d');
      line(c,x+1,y-k+2.9,x+4,y-k+2.2,.73,'#fffab277');
    }
  }
  c.restore();
  paint(c,'M-34 -38 Q-20 -58 -11 -79 L-8 -79 Q0 -58 15 -39 L10 -39 L-10 -73 L-30 -38Z',dusk);
  paint(c,'M-33 -39 Q-20 -58 -10 -79 L11 -82 M-9 -77 Q1 -55 13 -40',null,lit,1.55);
  line(c,12,-39,35,-45,2,ink);
  disk(c,-10,-79,2.3,'#f0a247',ink,.6);
  disk(c,-10,-80,1,lit,null);
  c.restore();
}
module.exports={paint,gable,casement,chimney};
