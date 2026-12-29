'use strict';
const {TAU,gradient,line,rivet}=require('../brass.cjs');

// Pegs on the market gate and gallery, the smithy and hill shop, and
// either side of the short lane beneath the post office.
const spans={
  Skygarden:[653,410,970,424,40,15,1.9],
  East:[364,420,555,407,24,10,.4],
  West:[218,313,393,354,28,8,3.3]
};
const linen=[
  ['#f47843','#c33322','#8a2225'],
  ['#fff3b5','#ffe395','#e69f46'],
  ['#437a9d','#2a4677','#203e5f'],
  ['#6dbfa3','#288477','#19595c']
];

function pennant(c,colour,wind) {
  // A short folded sleeve stays sewn to the line while the free end lifts.
  const [lit,dye,dusk]=linen[colour];
  const tip=4.9*wind, length=17.5-1.9*wind*wind;
  c.beginPath(); c.moveTo(-6.5,0);
  c.lineTo(6.5,0);
  c.quadraticCurveTo(4.2+tip*.2,8,tip,length);
  c.quadraticCurveTo(-1.85+tip*.18,11,-6.5,0);
  c.closePath();
  c.fillStyle=gradient(c,-5,8,5,6,[dye,lit,dye,dusk]);
  c.fill(); c.strokeStyle='#442232'; c.lineWidth=.69; c.stroke();
  c.save(); c.clip();
  line(c,-6,1.38,6,1.38,.97,'#ffeab1');
  line(c,-5.2,2.2,tip,length,.63,colour===1?'#c87b36':'#ffc879');
  line(c,5.2,2.2,tip,length,.68,'#ffe397');
  if(colour===1) {
    c.translate(tip*.28,6.4); c.rotate(-.21*wind);
    c.beginPath(); c.moveTo(0,-3.15); c.lineTo(2.3,0);
    c.lineTo(0,3.36); c.lineTo(-2.3,0); c.closePath();
    c.fillStyle='#df8628'; c.fill();
    c.lineWidth=.61; c.strokeStyle='#a85420'; c.stroke();
    line(c,0,-1.3,0,1.1,.98,'#ffef9e');
  }
  c.restore();
}

module.exports=function bunting(c,t,panel='Skygarden') {
  const [x,y,u,v,sag,n,shift]=spans[panel];
  const phase=TAU*(t%45)/45, span=u-x;
  const breeze=Math.sin(3*phase+shift);
  const drop=sag+.75*Math.sin(6*phase+shift)+.44*breeze;
  c.save(); c.lineJoin=c.lineCap='round';
  c.beginPath(); c.moveTo(x,y); c.quadraticCurveTo((u+x)/2,(v+y)/2+2*drop,u,v);
  c.lineWidth=1.74; c.strokeStyle='#322234'; c.stroke();
  c.lineWidth=.73; c.strokeStyle='#c78e4b'; c.stroke();
  rivet(c,x,y,1.8); rivet(c,u,v,1.8);
  for(let i=0;i<n;i++){
    const f=(i+1)/(n+1);
    const cloth=shift-f*5;
    const wind=.32+.47*Math.sin(16*phase+cloth)+.22*Math.sin(23*phase+2*cloth)+.13*breeze;
    const scale=span/(n+1)/20*(1.12-.24*f);
    c.save();
    c.translate(x+span*f,y+(v-y)*f+4*drop*f*(1-f));
    c.transform(scale,scale*((v-y)+4*drop*(1-2*f))/span,0,scale);
    pennant(c,[0,1,2,0,3,1,0,2,1,3][(i+Math.floor(shift*2))%10],wind);
    c.restore();
  }
  c.restore();
};
