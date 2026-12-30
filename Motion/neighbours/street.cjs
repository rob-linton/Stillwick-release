'use strict';
const {shape,pen,fill,rod,rivet,oval,line,local,ink,lit,wash,dye}=require('./paint.cjs');
const {beat}=require('./pose.cjs');

// Each implement is registered at its grip, in upright local space.
function letter(c,p) {
  local(c,2,-5,-.15+.19*p.sway-.21*p.work,()=>{
    shape(c,'M-12 -8H12V8H-12Z',wash(c,'ivory',13,-9));
    pen(c,'M-11 -7L0 2L11 -7M-11 7L-3 0M11 7L3 0','#9a5541',.92);
    oval(c,0,1,3.49,3.56,'#a21d2a');
    oval(c,0,.45,2.84,2.76,'#f14432');
    pen(c,'M-2 0Q-1 -2 1 -1','#ffda75',1.19);
  });
}
function pinwheel(c,p) {
  const lean=.28*p.side+.056*p.sway+.16*p.work+.78*p.stow;
  local(c,0,0,lean,()=>{
    rod(c,0,-24,0,12,1.77,'#daa159');
    const spin=p.walk?p.t*4*Math.PI:p.job*10*Math.PI;
    local(c,0,-24,spin,()=>{
      for(const shade of ['scarlet','gold','azure','jade']) {
        shape(c,'M0 0Q-6 -5 -1 -11L9 -10Q3 -8 0 0Z',wash(c,shade,6,-11),ink,.76);
        pen(c,'M-2 -7Q-2 -10 2 -10',lit,1.25);
        c.rotate(Math.PI/2);
      }
      rivet(c,0,0,2.61);
    });
  });
}
function crumbs(c,p) {
  local(c,-3,-5,-.15,()=>{
    shape(c,'M-7 -7L7 -7L6 6L-7 5Z',wash(c,'gold',7,-7));
    pen(c,'M-6 -5L6 -4M-5 -2L1 -2',lit,1.16);
    oval(c,0,-7,6.81,1.39,'#874226');
  });
}
function feed(c,p) {
  for(let i=0;i<8;i++) {
    const t=(p.job-.31-.023*i)/.46;
    if(t<=0||t>=1) continue;
    local(c,4+t*(7+i%3),-1+t*(69+5*(i%4))-12*Math.sin(t*Math.PI),0,()=>{
      c.globalAlpha*=Math.min(1,t*12,(1-t)*8);
      oval(c,0,0,1.52,1.86,'#893923',t*4);
      oval(c,-.1,-.26,1.29,1.36,'#ffe081',t*4);
    });
  }
}
function map(c,p) {
  const w=6+5*p.work;
  local(c,0,-6,-.22+.09*p.sway,()=>{
    c.scale(w/11,1);
    shape(c,'M-12 -10L-4 -12L4 -10L12 -12V8L4 10L-4 8L-12 10Z',wash(c,'ivory',12,-10));
    fill(c,'M-4 -11L4 -9V9L-4 7Z','#d9905248');
    pen(c,'M-10 7Q-9 1 -6 1Q1 5 1 -3Q3 -8 9 -7','#5e9a75',2.9);
    pen(c,'M-8 -7L-4 -2M-4 -7L-8 -2M4 -2L9 3M4 3L9 -2','#b14b2a',1.36);
    pen(c,'M-10 -9V-1M-3 0V7',lit,.89);
  });
}
function fishing(c,p) {
  const pull=beat(p.job,.13,.47,.57,.95);
  const tip=13*p.side+3*p.sway;
  // A supple, short river rod and a small catch that turns in the light.
  const curve='M0 14Q-1 -45 '+tip+' -57';
  pen(c,curve,ink,3.82); pen(c,curve,'#cc8151',2.21);
  line(c,.48*tip,-46,.59*tip,-49,1.24,lit);
  rod(c,0,10,0,15,3.21,dye.russet[2]);
  rivet(c,3,4,3.61);
  const drop=25+3*p.sway-6*pull;
  line(c,tip,-57,tip-2,drop,1.6,'#39212a');
  line(c,tip,-57,tip-2,drop,.74,'#fff3b6');
  local(c,tip-2,drop,.14*p.sway+.23*pull*Math.sin(18*Math.PI*p.job),()=>{
    shape(c,'M0 0Q-8 9 -1 16L-5 21Q0 19 4 22L1 16Q9 7 0 0Z',wash(c,'jade',6,0),ink,.92);
    fill(c,'M0 2Q-7 10 0 15Q-1 8 2 4Z','#d4ecde');
    pen(c,'M0 8L4 11L1 12','#cd713c',1.19);
    oval(c,0,5,1.28,1.42,ink);
    oval(c,-.27,4.6,.55,.56,lit);
  });
}
module.exports={letter,pinwheel,crumbs,feed,map,fishing};
