'use strict';
const {shape,pen,oval,rivet,line,local,ink,lit,wash,dye,flower}=require('./paint.cjs');
const {beat}=require('./pose.cjs');
function tray(c) {
  shape(c,'M-20 -5Q0 -2 20 -5L18 -1Q0 4 -18 -1Z',wash(c,'scarlet',20,-5));
  pen(c,'M-18 -4Q2 0 18 -4',lit,.92);
  local(c,11,-7,0,()=>{
    shape(c,'M-6 -5L6 -5Q6 4 0 3Q-5 4 -6 -5Z',wash(c,'ivory',6,-4));
    pen(c,'M-4 -2Q0 0 4 -2',dye.pine[1],1.2);
    oval(c,0,-5,5.37,1.38,'#904a2a');
  });
}
function pot(c) {
  shape(c,'M4 -1Q9 2 14 -7L17 -6Q14 1 7 5Z',wash(c,'jade',11,-8));
  oval(c,15.7,-6.5,2,1,ink,.26);
  pen(c,'M-8 -3Q-7 -22 0 -20Q8 -19 8 -2',ink,3.47);
  pen(c,'M-8 -3Q-7 -22 0 -20Q8 -19 8 -2','#dc9449',1.79);
  shape(c,'M-7 -7L6 -7Q16 5 5 8H-5Q-16 5 -7 -7Z',wash(c,'jade',11,-5));
  shape(c,'M-8 -7Q0 -13 8 -7L8 -5H-8Z',wash(c,'jade',9,-11));
  pen(c,'M-6 -8Q0 -11 6 -8M-8 4L-6 6',lit,.94);
  flower(c,0,1,3.17,lit);
  rivet(c,0,-10,1.6);
}
function pour(c,p,spout,load) {
  const run=beat(p.job,.41,.49,.58,.67)*p.side;
  if(run>.01) {
    const x=load.x+11,y=load.y-12;
    c.save();
    c.globalAlpha=run;
    line(c,spout.x,spout.y,x,y,1.78,'#9b4026');
    line(c,spout.x+.36,spout.y,x+.36,y,.86,'#ffdb71');
    c.restore();
  }
  const wisp=beat(p.job,.52,.67,.85,.98)*p.side;
  if(wisp>.01) local(c,load.x+10,load.y-12,0,()=>{
    c.globalAlpha=wisp*.93;
    const y=-13*(p.job-.52)*2;
    pen(c,'M0 0Q5 -6 0 -10t0 '+y,'#fffed8',1.65);
    pen(c,'M-3 -2Q-7 -6 -4 -10',lit,.88);
  });
}
module.exports={tray,pot,pour};
