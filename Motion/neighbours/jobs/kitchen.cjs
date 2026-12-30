'use strict';
const {local,pen,lit}=require('../paint.cjs');
const {elbow}=require('../arms.cjs');

// Counter and crockery coordinates stay relative to the street, even as
// the cook bends. Only the arm solver needs the hip as its origin.
function grip(p,side,x,y,angle) {return elbow(p,side,{x,y:y-p.hip,angle});}
const level=(c,p,draw)=>local(c,0,-p.hip,0,()=>draw(c));
const mix=(a,b,t)=>a+(b-a)*t;
function fade(c,t,draw) {
  if(t<=0) return;
  c.save(); c.globalAlpha*=t; draw(); c.restore();
}

function steam(c,x,y,i,power,size=1) {
  if(power<=0) return;
  local(c,x,y,0,()=>{
    c.scale(size,size);
    for(const n of [-1,0,1]) {
      const f=i*.18+n*2.5, dx=3*Math.sin(f), rise=-30+3*Math.cos(f);
      local(c,n*6,0,n*.1,()=>fade(c,power*(.74+.23*Math.cos(f)),()=>{
        const curl='M0 0 C'+(7+dx)+' -8 -7 -12 '+dx+' -17 S'+(7+dx)+' -25 '+dx+' '+rise;
        pen(c,curl,'#a8ecf89e',3.1);
        pen(c,curl,lit,1.12);
      }));
    }
  });
}
module.exports={grip,level,mix,fade,steam};
