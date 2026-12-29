'use strict';
const {pipe,ink,sun,disk,rivet}=require('./enamel.cjs');

function banner(c,t){
  pipe(c,'M-60 -9 L-63 -32',1.9);
  rivet(c,-63,-33,2.3);
  c.save();
  c.translate(-63,-31);
  const y=x=>.14*x+2.8*Math.sin(8*t-.22*x)*Math.sin(.035*x);
  const width=x=>5-.036*x;
  c.beginPath();
  for(let i=0;i<=38;i++) c.lineTo(-i,y(i)-width(i));
  c.lineTo(-28,y(28));
  for(let i=38;i>=0;i--) c.lineTo(-i,y(i)+width(i));
  c.closePath(); c.fillStyle='#e23424'; c.fill(); c.strokeStyle=ink;c.lineWidth=1.2;c.stroke();
  for(const edge of [-1,1]){
    c.beginPath();
    for(let i=0;i<=36;i++) c.lineTo(-i,y(i)+edge*(width(i)-1.15));
    c.strokeStyle='#ffd16a'; c.lineWidth=1.3; c.stroke();
  }
  disk(c,-10,y(10),2.5,sun,null);
  c.restore();
}

function vapour(c,t){
  for(let i=0;i<16;i++){
    const u=((t*.73+i/16)%1+1)%1;
    const x=-32-72*u, y=-43-14*Math.sin(u*2.52)-5*Math.sin(t*3.6-u*9)*u;
    c.save();
    c.globalAlpha*=.68*(1-u)**1.36;
    disk(c,x,y,2.1+7.4*u,'#effcff',null);
    disk(c,x-3*u,y-4*u,1.9+4*u,'#fffcf2',null);
    disk(c,x+5*u,y+3*u,1.8+3*u,'#fffdf9',null);
    c.restore();
  }
}
module.exports={banner,vapour};
