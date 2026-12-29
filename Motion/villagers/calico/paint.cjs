'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {shape,oval,gradient,line}=require('../../residents/apprentice/paint.cjs');

// Ink and highlights picked to sit against the indigo awning and pale stone.
const ink='#332435', shade='#9992aa', pearl='#fff8dc', rim='#fffde8';
function paint(c,d,colour,edge=ink,weight=1.55) {
  shape(c,d,colour,edge,weight);
}
function fill(c,d,colour) { paint(c,d,colour,null); }
function stroke(c,d,colour=ink,weight=1) { paint(c,d,null,colour,weight); }
function within(c,d,draw) {
  c.save();
  c.clip(new Path2D(d));
  draw();
  c.restore();
}
function fur(c,y,depth,kind='milk') {
  const tones={
    milk:[rim,pearl,'#ffecce','#d8c2ba','#aaa0b1'],
    apricot:['#ffcd73','#f69a3f','#e2732d','#bd4823','#823544'],
    charcoal:['#777186','#534e65','#35364a','#27283e','#211b31']
  };
  return gradient(c,0,y,0,y+depth,tones[kind]);
}
module.exports={paint,fill,stroke,within,oval,gradient,line,fur,ink,shade,pearl,rim};
