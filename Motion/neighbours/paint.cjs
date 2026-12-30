'use strict';
// Local palette beside the existing draughtsmanship and clockwork details.
const primitives=require('../villagers/smith/paint.cjs');
const {gradient,oval,disk,ink}=primitives;
const dye={
  ivory:['#fffbe2','#f7e2bd','#d69979','#835362'],
  indigo:['#647cb2','#344476','#21244a','#211a36'],
  navy:['#567d90','#244163','#192b4f','#191934'],
  scarlet:['#ffad64','#e24b31','#ab2530','#721b37'],
  plum:['#cf889e','#99528a','#592e64','#352245'],
  lilac:['#fae0df','#d6a7c5','#a56b9d','#603a6a'],
  jade:['#8ad5af','#309881','#156568','#163650'],
  pine:['#7db2a2','#2c706b','#144453','#1c213a'],
  gold:['#fff498','#fbb349','#dc632a','#8e312c'],
  moss:['#e7ed90','#91b565','#547054','#254144'],
  russet:['#ffbe73','#bc5a2c','#873129','#4c2432'],
  umber:['#ca9169','#8a5240','#562e32','#322036'],
  azure:['#bbfff3','#44b9ef','#146bca','#283486'],
  silver:['#fff9e1','#c8d0d1','#807f9a','#443955'],
  raven:['#75627c','#38344d','#211c33','#140f26'],
};
function wash(c,name,w,y=0,h=10) {
  return gradient(c,-w,y,w,y+h,dye[name]);
}
function local(c,x,y,angle,draw) {
  c.save(); c.translate(x,y); c.rotate(angle); draw(); c.restore();
}
function flower(c,x,y,r,colour) {
  local(c,x,y,0,()=>{
    for(let i=0;i<5;i++) {
      oval(c,0,-r*.55,r*.31,r*.52,colour);
      c.rotate(2*Math.PI/5);
    }
    disk(c,0,0,r*.25,'#ffbd52',ink,.46);
  });
}
module.exports={...primitives,dye,wash,local,flower};
