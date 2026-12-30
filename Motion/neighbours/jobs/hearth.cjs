'use strict';
const {Path2D}=require('@napi-rs/canvas');
const {shape,fill,pen,oval,local,rod,rivet,line,disk,ink,lit,gradient,dye,flower}=require('../paint.cjs');
const {gold,teal,bronze,hub}=require('../../effects/brass.cjs');

const metal=(c,a,b,colors=gold)=>gradient(c,a,0,b,0,colors);
function carriage(c) {
  for(const x of [56,101]) {
    local(c,x,-13,0,()=>{
      disk(c,0,0,12.5,ink);
      disk(c,0,0,10.4,metal(c,-9,9,bronze));
      disk(c,0,0,8,ink);
      for(let s=0;s<4;s++) {
        line(c,-8,0,8,0,1.6,'#d08845');
        c.rotate(Math.PI/4);
      }
      hub(c,0,0,4.1);
    });
  }
  shape(c,'M45 -95H111V-24L101 -15H52L45 -21Z',metal(c,45,109,teal));
  shape(c,'M51 -78H105V-27H51Z',metal(c,51,106,bronze));
  shape(c,'M55 -71Q79 -87 101 -71V-32H55Z',gradient(c,54,-73,95,-27,dye.scarlet));
  for(const x of [51,105]) {
    rod(c,x,-79,x,-25,2.9,'#fdb450');
    for(const y of [-76,-32]) rivet(c,x,y,2.4);
  }
  pen(c,'M59 -47H97M59 -44H97M59 -41H97',ink,1.65);
  shape(c,'M48 -92H108V-78H48Z',metal(c,48,108));
  for(let x=52;x<108;x+=7) line(c,x,-88,x+2,-81,2.7,ink);
  pen(c,'M49 -26H106L102 -21H53',lit);
  hub(c,78,-27,4.6);
}
function oven(c,i,turn) {
  // Fluted chimney, enamel shell and a warm brass surround.
  shape(c,'M95 -160L96 -180H107L109 -156Z',metal(c,95,108,bronze));
  shape(c,'M91 -181L101 -187L112 -182L110 -178H93Z',metal(c,91,112));
  rod(c,95,-174,108,-174,1.9,'#ffbd63');
  rivet(c,101,-187,2.5);
  shape(c,'M53 -94V-136C53 -180 113 -180 113 -136V-94Z',
    gradient(c,50,-168,112,-102,dye.scarlet));
  fill(c,'M79 -168Q104 -159 103 -136V-97H113V-136Q111 -162 79 -168Z','#5f193b9c');
  pen(c,'M56 -147Q60 -160 74 -164M108 -133V-111','#ffca78',2.8);
  shape(c,'M55 -120V-138C55 -171 108 -171 108 -138V-120Z',metal(c,55,109));
  const opening='M60 -123V-137C60 -163 103 -163 103 -137V-123Z';
  shape(c,opening,gradient(c,0,-157,0,-122,['#241838','#932429','#ff942a','#ffef74']));
  c.save();
  c.clip(new Path2D(opening));
  for(let n=0;n<6;n++) {
    const h=7+6*Math.sin(i*.34+n*2.7);
    local(c,65+n*7,-123,0,()=>{
      fill(c,'M-5 0Q-7 -6 1 -'+(h+6)+'Q0 -7 5 0Z','#ffd85d');
      oval(c,0,-3,2,4,'#ffffae');
    });
  }
  c.restore();
  rod(c,52,-121,109,-121,3.2,'#d99348');
  for(const x of [61,70,93,102]) rivet(c,x,-145-Math.min(8,Math.abs(x-60)*.2),1.5);
  hub(c,81,-162,6.3);
  pen(c,'M76 -161Q62 -173 61 -161M86 -161Q98 -173 100 -161','#ffce75',1.7);
  // The vent below the oven responds to the turning handle.
  disk(c,78,-61,13,metal(c,67,88));
  disk(c,78,-61,10,'#fff4be');
  for(let j=0;j<=6;j++) {
    const a=Math.PI*(1+j/6);
    line(c,78+Math.cos(a)*7,-61+Math.sin(a)*7,78+Math.cos(a)*9,-61+Math.sin(a)*9,1,ink);
  }
  local(c,78,-61,turn*2.2-1.3,()=>pen(c,'M0 0V-8','#c72923',1.8));
  rivet(c,78,-61,2);
  for(const x of [60,96]) flower(c,x,-62,4.1,lit);
  // Shelf is just above the knees and extends far enough to set down the tray.
  shape(c,'M34 -91H112L116 -87L111 -84H34L30 -87Z',metal(c,30,115,bronze));
  pen(c,'M32 -89H113',lit,1.3);
}
function shutter(c,open) {
  c.save();
  c.clip(new Path2D('M59 -122V-138C59 -165 104 -165 104 -138V-122Z'));
  c.translate(0,-32*open);
  shape(c,'M56 -161H107V-124H56Z',metal(c,56,106,teal));
  for(let y=-124;y>=-157;y-=6) {
    line(c,57,y,107,y,1.8,ink);
    line(c,57,y-1,107,y-1,.87,'#e1c58e');
  }
  rod(c,59,-126,105,-126,2,'#ffcc70');
  hub(c,82,-137,6);
  c.restore();
}
module.exports={carriage,oven,shutter};
