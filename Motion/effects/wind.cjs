'use strict';
const tau=Math.PI*2;
const {sin,cos}=Math;
function paint(c,fill,stroke,width=1) {
  if(fill){c.fillStyle=fill;c.fill();}
  if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke();}
}
function line(c,x,y,u,v,colour,w){
  c.beginPath();c.moveTo(x,y);c.lineTo(u,v);paint(c,null,colour,w);
}
function oval(c,x,y,r,s,fill,stroke,w) {
  c.beginPath();c.ellipse(x,y,r,s,0,0,tau);paint(c,fill,stroke,w);
}

// Koinobori. The head pivots at the bridle and the trailing tail catches each gust later.
function carp(c,phase,x,y,scale,gust,colours) {
  c.save(); c.translate(x,y);
  c.rotate(.24-.23*gust+.047*sin(phase*9));
  c.scale(scale*(.94+.06*gust),scale);
  const lift=u=>u*(3*sin(phase*7+u)+(.5+gust)*5*sin(phase*26-6*u)+2*sin(phase*45-10*u));
  const [base,light,deep]=colours;
  line(c,0,0,10,-8,'#4f3928',1.1);line(c,0,0,10,8,'#4f3928',1.1);
  c.translate(10,0);
  const row=(u,s)=>[u*74,lift(u)+s*(7.5+2.4*sin(u*5.1)-u*3)];
  c.beginPath();
  for(let i=0;i<=18;i++)c.lineTo(...row(i/24,-1));
  c.lineTo(79,lift(1.06)-10);c.lineTo(72,lift(.98));c.lineTo(80,lift(1.07)+10);
  for(let i=18;i>=0;i--)c.lineTo(...row(i/24,1));
  c.closePath();
  const shade=c.createLinearGradient(0,-7,0,8);
  shade.addColorStop(0,light);shade.addColorStop(.4,base);shade.addColorStop(1,deep);
  paint(c,shade,'#302737',1.25);
  c.save();c.clip();
  for(let j=0;j<8;j++)for(let i=-1;i<=1;i++){
    const u=(17+j*5.2+(i===0?0:2.6))/74;
    const [x1,y1]=row(u,i*.57);
    c.beginPath();c.moveTo(x1,y1-2.9);c.quadraticCurveTo(x1+7,y1,x1,y1+2.9);
    paint(c,null,'#fff3c6',1.1);
  }
  c.beginPath();for(let i=0;i<21;i++)c.lineTo(...row(i/24,.86));paint(c,null,'#ffe3af',1.3);
  c.restore();
  oval(c,0,0,2,8,'#fff0bd','#543925',1);
  oval(c,9,lift(.12)-1,5.3,5.3,'#fff2cd','#49342b',1);
  oval(c,9,lift(.12)-1,3.2,3.2,'#192633');
  oval(c,8,lift(.12)-2,1.1,1.1,'#ffffea');
  c.restore();
}

function bell(c,x,y,s,p,gust,colour) {
  c.save();c.translate(x,y);c.scale(s,s);
  const angle=-.17*gust+.135*sin(p*21+.52*sin(p*3));
  c.rotate(angle);
  line(c,0,0,0,14,'#56381d',1.4);
  oval(c,0,14,2.7,2.7,'#f8d67f','#61352a',1);
  c.beginPath();c.moveTo(-9,28);c.bezierCurveTo(-10,11,10,11,9,28);
  c.closePath();paint(c,'#80e3e6bf','#294749',1.4);
  oval(c,0,28,9,2.6,'#346f79','#f1d997',1.2);
  oval(c,-4,21,1.4,2.9,'#f6fff6');
  c.translate(0,26);c.rotate(-.41*gust+.39*sin(p*21-.77)+.22*sin(p*30));
  line(c,0,0,0,16,'#472a17',1.3);
  oval(c,0,5,2.4,2.4,'#ed9936','#593723',.9);
  c.translate(0,15);c.rotate(.17*sin(29*p)-.29*gust);
  c.scale(.76+.24*cos(p*16),1);
  const tail=3*sin(p*32);
  c.beginPath();c.moveTo(-5,0);c.lineTo(5,0);c.lineTo(5+tail,32);c.lineTo(tail-5,31);c.closePath();
  paint(c,colour,'#604032',1);
  c.rotate(-tail/32);
  for(const h of [4,25,28])line(c,-4,h,4,h,'#ffebb0',1);
  oval(c,0,14,3.3,3.3,'#ffdb81');
  c.restore();
}
module.exports=function wind(c,t){
  const p=t*tau/45, gust=.55+.23*sin(5*p)+.15*sin(p*8+1)+.07*sin(19*p);
  line(c,712,174,712,116,'#352632',3.3);
  line(c,711,174,711,116,'#ffc466',1.25);
  oval(c,712,116,2.8,2.8,'#f7c768','#7d4627',1);
  carp(c,p,713,121,.97,gust,['#247b9e','#61d7d9','#193661']);
  carp(c,p+.077,713,147,.71,gust,['#df492d','#ff9d48','#922637']);
  bell(c,243,364,1.08,p,gust,'#cb482e');
  bell(c,1080,228,.67,p+.44,gust,'#2f8097');
  bell(c,1309,551,.86,p-.78,gust,'#db6235');
};
