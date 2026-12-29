'use strict';
const {TAU,line,disk}=require('../brass.cjs');
const {foundation}=require('./shrine.cjs');

// Thin into mist before the high walk. Each bright thread accelerates
// as it drops, and starts a fresh pass under the lip of the cistern.
function spill(c,q,x,y,w,h){
  c.save();c.translate(x,y);
  const wind=(u)=>u*u*(5+3*Math.sin(q*3+x-u));
  const body=c.createLinearGradient(0,0,0,h);
  body.addColorStop(0,'#165b79');
  body.addColorStop(.12,'#64eaf9');
  body.addColorStop(.62,'#abfafe96');
  body.addColorStop(1,'#e7ffff00');
  c.beginPath();
  c.moveTo(-w*.5,0);c.quadraticCurveTo(-w*.25,h*.6,wind(1)-w*.8,h);
  c.lineTo(wind(1)+w*.8,h);c.quadraticCurveTo(w*.28,h*.6,w*.5,0);
  c.closePath();c.fillStyle=body;c.fill();
  for(let i=0;i<24;i++){
    const t=((q/TAU*(24+i%5)+i*.651+x)%1+1)%1;
    const u=.28*t+.72*t*t,v=Math.min(1,u+.061+t*.18);
    const xx=w*(Math.sin(i*1.94)*.41+Math.sin(q*9+i)*.08);
    c.save(); c.globalAlpha*=(1-u)*.95;
    line(c,xx+wind(u),h*u,xx+wind(v),h*v,w*(.034+(i%3)*.029),'#efffff');
    disk(c,xx*(1.1+.9*u)+wind(u),u*h,.56+i%4*.2,'#ffffff',null);
    c.restore();
  }
  c.restore();
}
module.exports=function falls(c,q,h,crystal,shallow){
  c.save();c.lineCap='round';
  spill(c,q,-52,8,7,h);
  spill(c,q,54,7,10,h*1.08);
  if(crystal){
    if(shallow)c.translate(0,Math.round(54*(foundation-1)));
    const glow=c.createRadialGradient(0,54,1,0,54,27);
    glow.addColorStop(0,'#ebffff');glow.addColorStop(.32,'#38fff0a0');glow.addColorStop(1,'#36bfff00');
    c.globalAlpha*=.58+.23*Math.cos(q*6);
    disk(c,0,54,27,glow,null);
    for(const side of [-1,1])line(c,0,53,side*19,53+side*3,.68,'#dbfffe');
  }
  c.restore();
};
