'use strict';
const tau=Math.PI*2;
function orb(c,x,y,r,colour,line,width=1) {
  c.beginPath();c.arc(x,y,r,0,tau);
  if(colour){c.fillStyle=colour;c.fill();}
  if(line){c.lineWidth=width;c.strokeStyle=line;c.stroke();}
}
function brass(c,x,y,r) {
  const g=c.createRadialGradient(x-r*.34,y-r*.55,.2,x,y,r);
  g.addColorStop(0,'#fffbd8');g.addColorStop(.37,'#ffe194');
  g.addColorStop(.66,'#efae51');g.addColorStop(.91,'#a95922');g.addColorStop(1,'#ffe79b');
  orb(c,x,y,r,g,'#65310e',1);
}
function sun(c,x,y,a) {
  c.save();
  c.translate(x,y);c.rotate(a);
  c.beginPath();
  for(let i=0;i<32;i++){
    let r=i%2?6.8:i%4===0?13:10;
    c.lineTo(Math.cos(i*tau/32)*r,Math.sin(i*tau/32)*r);
  }
  c.closePath();
  c.fillStyle='#ffdb69';c.fill();c.strokeStyle='#af631f';c.lineWidth=.7;c.stroke();
  c.restore();
  brass(c,x,y,6.8);
  orb(c,x-1,y-1,4.7,'#fff7b8');
}
function face(c,q){
  c.save();
  c.translate(602,232);c.transform(.887,.064,-.05,1.02,0,0);
  // Keep the gilded bezel, painted hour markers and the roof in front.
  const enamel=c.createRadialGradient(-9,-20,1,0,0,46);
  enamel.addColorStop(0,'#435991');enamel.addColorStop(.55,'#203871');enamel.addColorStop(1,'#111e4d');
  orb(c,0,0,43,enamel,'#81501a',1.8);
  for(const r of [13,29,39,43])orb(c,0,0,r,null,'#efbd6d',r===43?1.4:.7);
  for(let i=0;i<36;i++){
    let a=i*tau/36+q;
    orb(c,35*Math.cos(a),35*Math.sin(a),i%3===0?1.65:.7,'#ffdc89');
    if(i%2===0)orb(c,20*Math.sin(a*7),20*Math.cos(a*7),.72,'#b2dbff');
  }
  const a=q-.56;
  const x=Math.cos(a),y=Math.sin(a);
  c.beginPath();c.moveTo(-23*x,-23*y);c.lineTo(26*x,26*y);
  c.lineWidth=2;c.strokeStyle='#f5c275';c.stroke();
  brass(c,-21*x,-21*y,7.8);
  sun(c,23*x,23*y,-q*3);
  brass(c,0,0,4.1);
  c.restore();
}
function orrery(c,q){
  c.save();c.translate(644,55);c.rotate(.21);
  for(let i=0;i<3;i++){
    const orbit = [q*2, -q*3+1.65, q*4+.13][i];
    const x=[65,48,34][i]*Math.cos(orbit);
    const y=[41,29,13][i]*Math.sin(orbit);
    if(y<0&&Math.abs(x)<16)continue;
    brass(c,x,y,5.5-i*.9);
  }
  c.restore();
}
module.exports=function clock(c,t){
  const q=t*tau/45;
  face(c,q);
  orrery(c,q);
};
