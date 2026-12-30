'use strict';
const {shape,pen,oval,local,flower,wash,dye,rod,rivet,ink,lit}=require('./paint.cjs');
function apron(c,p) {
  const baker=p.r.key==='baker', base=baker?'indigo':'gold';
  c.save();
  c.transform(.95-.28*p.side,0,-.007*p.hem,1,8.7*p.side,0);
  if(baker) {
    rod(c,-16,-48,-7,-30,4,dye.indigo[1]);
    shape(c,'M-10 -34L11 -36L12 -11H-10Z',wash(c,base,10,-35));
    pen(c,'M-8 -31L10 -33M-5 -18Q-6 -23 3 -30',lit,1.12);
    for(let n=0;n<4;n++) {
      oval(c,-4+n*1.5,-22-n*2,1,2.4,'#ffce69',-.34);
      oval(c,1+n*1.5,-21-n*2,1,2.4,'#ffce69',.92);
    }
  }
  if(p.apron) {
    c.restore();
    p.apron(c,p,base);
    return;
  }
  shape(c,'M-12 -11L12 -11Q13 8 22 38Q4 43 -18 39Z',wash(c,base,17,0,20));
  pen(c,'M-16 34Q-4 37 20 33M-15 37Q1 40 19 36',dye[base][0],1.27);
  shape(c,'M-11 8Q-2 11 8 7L9 20Q-3 28 -11 21Z',wash(c,base,12,9),ink,.94);
  pen(c,'M-10 10Q-3 13 7 10',lit);
  flower(c,0,17,3.8,baker?'#e7e0cd':'#ef413a');
  c.restore();
}
function scarf(c,p) {
  const {r}=p;
  shape(c,'M-12 -56Q-1 -50 11 -56L14 -48Q10 -42 -12 -46Z',wash(c,r.trim,13,-55));
  pen(c,'M-10 -53Q-7 -49 6 -50M-1 -47L4 -48',dye[r.trim][0],1.46);
  local(c,-9*p.side,-48,0,()=>{
    shape(c,'M0 -4Q-7 0 -2 5Q4 6 5 0L3 -4Z',wash(c,r.trim,6));
    pen(c,'M-2 -1L0 2',lit,1.2);
  });
}
module.exports=function trims(c,p) {
  const {r}=p;
  const sash=!!r.skirt;
  if(r.key==='fruit'||r.key==='baker') apron(c,p);
  const top=sash?-20:-15;
  local(c,0,-8,0,()=>{
    c.scale(1,(-top-5)/9);
    shape(c,'M-15 -6Q-2 -3 15 -6L16 1Q0 5 -16 1Z',wash(c,r.belt,17,-8));
    pen(c,'M-13 -4Q0 -1 13 -4M-13 0L7 0',dye[r.belt][0],.89);
    rivet(c,12*p.side,-1.9,3.33);
  });
  if(['child','baker','post'].includes(r.key)) scarf(c,p);
  if(r.key==='tea'||r.key==='elder') {
    flower(c,-3,-30,5,lit); flower(c,3,-25,2.8,dye[r.trim][0]);
  }
  if(r.key==='fisher') {
    for(let n=0;n<3;n++) pen(c,'M-14 '+(-19-n*2)+'q4 -6 8 0t8 0t8 0',dye.jade[0],1.3);
  }
};
