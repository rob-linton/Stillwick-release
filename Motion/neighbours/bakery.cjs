'use strict';
const {shape,pen,fill,oval,local,lit,ink,wash}=require('./paint.cjs');

function loaf(c,x,y,a,scale=1) {
  local(c,x,y,a,()=>{
    c.scale(scale,scale);
    shape(c,'M-14 1C-13 -9 10 -10 14 -2Q17 4 8 6Q-14 9 -14 1Z',wash(c,'gold',12,-6),ink,1.02);
    fill(c,'M-13 2Q-8 7 12 2L10 5Q-9 9 -13 2Z','#9634289f');
    for(const [u,v] of [[-8,-4],[-2,-6],[4,-6]]) local(c,u,v,-.43,()=>{
      oval(c,0,3,1.53,3.29,'#b84a26');
      oval(c,-.59,2.43,1.2,2.87,'#ffedac');
    });
    pen(c,'M-11 0L-10 -2M8 -4L10 -3',lit,1.18);
  });
}
function tray(c) {
  loaf(c,1,-10,0,1.03);
  loaf(c,-7,-6,.08,.76);
  shape(c,'M-19 -6Q-6 -4 19 -6L16 1Q-1 5 -17 0Z',wash(c,'russet',18,-6));
  pen(c,'M-17 -4Q3 -2 17 -4',lit,1.25);
  shape(c,'M-10 -6L6 -6L12 5L5 12L-7 5Z',wash(c,'ivory',12,-5),ink,.87);
  pen(c,'M-6 -3L-3 5L5 9L9 5M-3 -3L0 4L6 6','#dc4334',1.23);
}

function pear(c,x,y,colour) {
  local(c,x,y,0,()=>{
    shape(c,'M-6 -2Q-3 -3 -2 -7Q0 -10 3 -5L6 -1Q10 7 0 8Q-9 7 -6 -2Z',wash(c,colour,7,-5));
    pen(c,'M-4 2Q-5 0 -3 -1',lit,1.47);
    pen(c,'M0 -7L2 -11',ink,1.1);
    oval(c,4,-9,3.44,1.54,'#3f8a42',-.48);
  });
}
function basket(c) {
  pen(c,'M-16 -3Q-17 -34 0 -32Q17 -32 16 -3',ink,4.63);
  pen(c,'M-16 -3Q-17 -34 0 -32Q17 -32 16 -3','#e79653',2.71);
  pear(c,-11,-11,'scarlet');
  pear(c,10,-10,'gold');
  pear(c,1,-10,'scarlet');
  shape(c,'M-20 -10Q0 -6 20 -10L15 3Q0 8 -15 3Z',wash(c,'gold',19,-11));
  for(const x of [-14,-7,0,7,14]) pen(c,'M'+x+' -7l-4 8m2 -8l3 10','#96452c',1.1);
  for(const i of [-5,-1]) pen(c,'M-16 '+i+'q16 4 32 0',lit,1.17);
  pen(c,'M-19 -9Q0 -6 19 -9','#a34e25',3);
  pen(c,'M-19 -10Q0 -7 19 -10','#ffd18d',1.73);
}
module.exports={tray,basket,pear,loaf};
