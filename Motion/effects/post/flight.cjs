'use strict';
const boat=require('./boat.cjs');
const {wings,propeller}=require('./drive.cjs');
const {banner,vapour}=require('./wind.cjs');

// Seconds, centre, apparent size, pitch. The skiff descends between the
// orrery and the island, then banks through the gap above the rope bridge.
const route=[
  [-8,701,-142,1.16,.22],[-5,758,-18,1.02,.2],[-2,782,69,.94,.069],
  [0,793,75,.90,.005],[2,804,76,.81,.14],[4,818,130,.56,.23],
  [6,815,192,.44,.25],[8,848,231,.43,.109],[11,928,263,.49,-.02],
  [12.7,978,261,.47,-.055],[15,1035,222,.43,-.17],[17,1084,215,.39,-.03],[20,1194,222,.32,-.04]
];
function sample(t){
  const i=route.findIndex(p=>p[0]>t)-1;
  const a=route[Math.max(0,i-1)], b=route[i], d=route[i+1], e=route[Math.min(i+2,route.length-1)];
  const span=d[0]-b[0],u=(t-b[0])/span;
  return b.slice(1).map((v,index)=>{
    const k=index+1;
    const m=(d[k]-a[k])*span/(d[0]-a[0]),n=(e[k]-b[k])*span/(e[0]-b[0]);
    return v+(d[k]-v)*u*u*(3-2*u)+u*(1-u)*(m*(1-u)-n*u);
  });
}

module.exports=function flight(c,time){
  const t=((time+8)%45+45)%45-8;
  if(t>=20)return;
  const [x,y,size,pitch]=sample(t);
  c.save();
  // The tea house roof and its swept finial pass in front on departure.
  if(t>12){
    c.beginPath(); c.moveTo(0,0); c.lineTo(1210,0); c.lineTo(1210,158);
    c.quadraticCurveTo(1120,203,1118,158);
    c.quadraticCurveTo(1106,162,1123,184);
    c.bezierCurveTo(1118,202,1073,226,1065,201);
    c.quadraticCurveTo(1054,205,1069,219);
    c.lineTo(1078,229); c.lineTo(1078,315); c.lineTo(0,315);
    c.closePath(); c.clip();
  }
  c.translate(x,y+size*(2.06*Math.sin(2.1*t)+.63*Math.sin(7.6*t)));
  c.rotate(pitch+.018*Math.sin(3*t));
  c.scale(size,size);
  c.lineCap=c.lineJoin='round';
  vapour(c,t); banner(c,t); propeller(c,t); wings(c,t,false);
  boat(c,t); wings(c,t,true);
  c.restore();
};
