'use strict';
const {hold,work,size,ease,sin,PI,beat}=require('./pose.cjs');
const {fade}=require('../neighbours/jobs/kitchen.cjs');
const {shape,line,rod,pen,local,wash,lit,ink,oval,flower}=require('../neighbours/paint.cjs');

function dig(r,t,load) {
  const p=work(r,false,t,load),y=-53/size(r);
  const jab=beat(t,.1,.45,.53,.86),scoop=beat(t,.39,.74,.74,1);
  const x=51+jab*4-7*scoop,v=y-32+jab*13;
  p.pitch+=.17*jab;
  p.breath-=jab*1.4;
  p.lean+=4*jab-4*scoop;
  p.yaw-=8*scoop;
  return hold(p,load,[x,v,-1.21],[41,y-5],c=>{
    local(c,x,v,-.25+.76*scoop,()=>{
      rod(c,0,-9,0,12,4.5,'#d05c2a');
      line(c,-1,-8,-1,-5,1.5,lit);
      shape(c,'M-5 9Q0 6 5 9L4 17L0 22L-4 17Z',wash(c,'silver',5,8));
      line(c,0,10,0,16,1.63,lit);
    });
    for(let i=0;i<5;i++) {
      const phase=(t-.52-i*.02)/.31;
      if(phase>0&&phase<1)
        oval(c,56-(i+3)*phase*1.6,y-9*sin(phase*PI),1.3,1.9,i%2?'#7b452a':'#d48947',phase);
    }
  });
}

function plant(r,t,load) {
  const p=work(r,false,t,load),y=-53/size(r);
  const set=ease(t,.07,.45),press=beat(t,.43,.63,.67,1),rise=sin(t*PI);
  const x=45+set*11,v=y-21+21*set;
  p.lean+=6*rise;
  p.pitch+=press*.22;
  p.smile+=.65*rise;
  const hand=51-7*press;
  return hold(p,load,[x-3-press*8,v-9+press*4],[hand,v-5,-1.1],c=>{
    fade(c,1-ease(t,.73,1),()=>local(c,x,v,-.23+.23*set,()=>{
      rod(c,0,-3,0,-24,1.7,'#528445');
      shape(c,'M-6 -8H6L5 0H-5Z',wash(c,'umber',7,-5));
      for(const s of [-1,1]) {
        oval(c,5*s,-17,6.1,3.7,s>0?'#5b973a':'#95ce43',-.73*s);
        line(c,0,-13,7*s,-19,.9,'#ffeb73');
      }
      flower(c,0,-26,6.6,'#f34356');
      oval(c,0,-26,2.4,2.4,'#ffeb71');
    }));
  });
}

function can(c) {
  pen(c,'M-12 1Q-12 -12 1 -12Q13 -12 12 1',ink,5.3);
  pen(c,'M-12 1Q-12 -12 1 -12Q13 -12 12 1','#e6ae53',2.6);
  shape(c,'M9 9L24 -4L27 -2L11 18Z',wash(c,'jade',16));
  shape(c,'M21 -4L26 -8L32 -2L26 2Z',wash(c,'gold',11,-4));
  shape(c,'M-12 -1H12L14 17Q0 21 -14 17Z',wash(c,'jade',14));
  for(const y of [0,15]) rod(c,-12,y,12,y,1.72,'#f8ca72');
  flower(c,-3,7,4.45,'#ffea9a');
}

// Both grips rotate with the handle. Drops leave the rose tangentially
// and disappear at the surface of the flower box, including on a slope.
function water(r,t,load) {
  const p=work(r,true,t,load),y=-53/size(r);
  const pour=beat(t,0,.32,.69,1),a=1.03*pour,stream=beat(t,.24,.39,.67,.83);
  const x=19-2*pour,v=-100-4*pour;
  p.lean+=3*pour;
  p.pitch+=.21*pour;
  const pt=(h,k)=>[x+h*Math.cos(a)-k*sin(a),v+k*Math.cos(a)+h*sin(a)];
  const [u,b]=pt(29,-5);
  return hold(p,load,[...pt(-3,-12),a-1.55],pt(6,10),c=>{
    local(c,x,v,a,()=>can(c));
    for(let j=0;j<10;j++) {
      const f=(t*3+j*.1)%1;
      if(f<stream) oval(c,u+6*f+j%3,b+f*f*(y-b-2),.94,1.78,j%2?'#48cbea':'#c0fffe',f-.92);
    }
    if(stream>.7) for(let j=0;j<3;j++) {
      const f=(4*t+j/3)%1;
      oval(c,42+(j-1)*7*f,y-5*sin(f*PI),.92,1.53,lit,j-1);
    }
  });
}
module.exports={dig,plant,water};
