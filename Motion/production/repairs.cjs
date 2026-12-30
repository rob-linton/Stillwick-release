'use strict';
const {shape,pen,rod,rivet,wash,dye,lit,local}=require('../neighbours/paint.cjs');
const {beat}=require('../neighbours/pose.cjs');

function apron(c) {
  pen(c,'M-7 -6C-17 -34 20 -34 7 -6',dye.umber[2],4);
  pen(c,'M-7 -6C-17 -34 20 -34 7 -6',lit,2.4);
  shape(c,'M-9 -9L10 -9L11 4Q13 13 23 31Q5 39 -20 30L-10 4Z',wash(c,'ivory',19,-10,38));
  pen(c,'M-7 -5L8 -5M-10 7L11 7M-16 28Q4 35 20 28',dye.scarlet[1],2.6);
  shape(c,'M-7 13L8 11L9 19L2 24L-6 21Z',wash(c,'russet',8,11,9));
  pen(c,'M-4 14L6 13M-2 20L5 19',lit,1.1);
  rivet(c,2,15,1.86);
}

function counter(c) {
  shape(c,'M-18 -6L18 -9L18 13L-18 15Z',wash(c,'russet',18,-8,25));
  for(const x of [-15,-8,0,8,15])rod(c,x,0,x,12,1.8,dye.gold[1]);
  shape(c,'M-21 -7L-15 -11H23L19 -6V-2L-21 0Z',wash(c,'gold',20,-9,9));
  pen(c,'M-19 -6L16 -8',lit,1.25);
  rivet(c,-12,-4,1.86);
  rivet(c,11,-5,1.86);
}
function hammer(c,hold) {
  local(c,0,0,Math.PI/2*hold,()=>{
    rod(c,0,6,0,-20,3.9,dye.umber[0]);
    shape(c,'M-7 -25H8V-15H-7Z',wash(c,'silver',7,-25));
    pen(c,'M-3 -24L-3 -16',lit,1.25);
    rivet(c,0,-20,2.1);
  });
}
const impact=t=>beat(t,.27,.36,.36,.45)+beat(t,.49,.60,.6,.73);
module.exports={apron,counter,hammer,impact};
