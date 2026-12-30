'use strict';
const {hold,work,size,ease,sin,PI,beat}=require('./pose.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');
const {shape,line,rod,pen,local,wash,lit,ink,disk,rivet}=require('../neighbours/paint.cjs');

function wheel(c) {
  for(let j=0;j<12;j++) local(c,0,0,j*PI/6,()=>{
    shape(c,'M-2 -9V-12H2V-9Z','#e89b31',ink,.85);
    if(j%2) line(c,0,0,0,-9,2.26,'#d8842c');
  });
  c.beginPath(); c.arc(0,0,8,0,2*PI); c.lineWidth=4.2;
  c.strokeStyle=ink; c.stroke(); c.lineWidth=2.68;
  c.strokeStyle='#ffca4e'; c.stroke();
  rivet(c,0,0,4.64);
}

function gear(r,t,load) {
  const p=work(r,true,t,load),y=-110/size(r);
  const seat=ease(t,.06,.42),spin=ease(t,.47,.8);
  const x=27+13*seat,v=y+11*(1-seat);
  p.lean+=5*sin(PI*t);
  p.pitch-=seat*.09;
  p.yaw-=14*spin;
  p.smile+=spin*.48;
  return hold(p,load,[x-6,v+4-10*spin],[x+5,v+3],c=>{
    fade(c,1-ease(t,.8,1),()=>local(c,x,v,spin*PI*1.5,()=>wheel(c)));
  });
}

function wind(r,t,load) {
  const p=work(r,true,t,load),y=-110/size(r);
  const a=2*PI*ease(t,0,1),x=40;
  p.lean+=sin(PI*t)*3;
  p.pitch+=sin(a)*.07;
  p.breath-=sin(a);
  return hold(p,load,[x-8*Math.cos(a),y-8*sin(a),-1.1-.55*sin(a)],[33,y+10],c=>{
    local(c,x,y,a,()=>{
      rod(c,-10,0,10,0,3,'#cf6b2a');
      for(const h of [-8,8]) {
        disk(c,h,0,4.8,'#f6b636',ink,.94);
        disk(c,h,0,2.5,'#7b4030');
      }
      rivet(c,0,0,3.3);
    });
  });
}

function paint(r,t,load) {
  const p=work(r,true,t,load),y=-110/size(r);
  const arc=sin(2*PI*t),stroke=sin(PI*t)**2;
  const x=35+9*stroke,v=y+10-20*stroke;
  p.pitch+=arc*.1;
  p.lean+=stroke*3;
  return hold(p,load,[x-7,v+9],[30,y+6],c=>local(c,x,v,.59+.23*arc,()=>{
    rod(c,0,0,0,20,3,'#e89133');
    shape(c,'M-5 -9H5L4 3H-4Z',wash(c,'ivory',4,-8));
    pen(c,'M-4 -7H4','#bf3f32',3.2);
    pen(c,'M-4 -9H4',lit,.9);
    rod(c,-3,1,3,1,3,'#d3cfbe');
  }));
}
module.exports={gear,wind,paint};
