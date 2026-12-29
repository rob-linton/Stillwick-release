'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {gradient,disk,line,rivet,arc,hub,TAU}=require('../brass.cjs');
const ink='#321f36',sun='#fff7c5',brass='#e59b39';
const gradients={
  gold:['#fffcd7','#ffdb66','#ce641a','#f2a939','#8c361b'],
  vermilion:['#ff9653','#ff542e','#d51a1c','#9f1927','#571733'],
  glass:['#b7ffed','#3fc6db','#287297','#20385a'],
  mahogany:['#ef833d','#963c22','#4a1c2a']
};
const metal=(c,y,h,material='gold')=>gradient(c,0,y,0,y+h,gradients[material]);
function paint(c,shape,color,stroke=ink,width=1.35){
  const path=new Path2D(shape);
  if(color){c.fillStyle=color;c.fill(path);}
  if(stroke){c.strokeStyle=stroke;c.lineWidth=width;c.stroke(path);}
}
function trace(c,shape,colour,width=1){paint(c,shape,null,colour,width);}
function pipe(c,shape,thickness){
  trace(c,shape,ink,thickness+2);
  trace(c,shape,brass,thickness);
  c.save(); c.translate(-.45,-.55); trace(c,shape,sun,thickness*.28); c.restore();
}
module.exports={paint,trace,pipe,metal,ink,sun,brass,gradient,disk,line,rivet,arc,hub,TAU};
