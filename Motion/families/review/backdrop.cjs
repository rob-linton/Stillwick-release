'use strict';
// A quiet proofing ground. Native scenes supply their own paving,
// occluders, pins, shared props, cast placement and lighting.
const {createCanvas}=require('@napi-rs/canvas');
const {gradient,fill,pen,oval,local,rivet,line}=require('../../neighbours/paint.cjs');
const width=1440,height=900,header=86,columns=3;
const slot=width/columns,row=(height-header)/2,ground=338;

function label(c,text,x,y,font,colour,align='left') {
  c.font=font; c.fillStyle=colour; c.textAlign=align; c.fillText(text,x,y);
}
function hillside(c,x,y) {
  local(c,x,y,0,()=>{
    fill(c,'M-125 61Q-64 35 -45 6L1 -6Q19 -17 42 9L74 22L88 38L159 61Z','#6dabae');
    fill(c,'M-52 27L-38 8L-3 -3L19 0L23 11L4 6L-4 12L-8 7Z','#d6e6d1');
  });
}
function district(c,n) {
  c.fillStyle=gradient(c,0,0,0,ground,n%2?
    ['#a4d4d2','#ecf0d5','#f8e0b8']:['#a5cbda','#f2edd3','#ecd2af']);
  c.fillRect(0,0,slot,row);
  c.save(); c.globalAlpha=.3;
  for(const x of [21,338]) {
    const y=43+((x+19*n)%73);
    for(let k=0;k<5;k++) oval(c,x+31*k,y-9*Math.sin(k),35+k,7+3*k,'#fffefa');
  }
  hillside(c,68+16*(n%3),177);
  hillside(c,406+15*(n%4),128);
  fill(c,'M0 196Q55 184 144 208T388 174Q422 156 480 151V295H0Z','#81a8a4');
  for(let i=0;i<18;i++) {
    const x=(i*41+n*31)%490,y=237+12*Math.sin(i);
    oval(c,x,y,32,21,'#4d9882');
    oval(c,x-7,y-7,17,8,'#89b880');
  }
  for(let i=-1;i<=8;i++) {
    const y=253-18*Math.cos(i+n);
    local(c,65*i,y,0,()=>{
      c.fillStyle='#e2ad71'; c.fillRect(-34,0,68,62);
      c.fillStyle='#6e6051';
      for(let j=-25;j<26;j+=13) c.fillRect(j,7,8,15);
      fill(c,'M-45 1Q-27 2 -11 -19L12 -19Q20 -4 42 1Q-2 9 -45 1Z','#27677a');
      pen(c,'M-32 2Q-1 7 30 2','#efe6bd',2);
    });
  }
  c.restore();
  c.fillStyle=gradient(c,0,260,0,ground,['#efe1bf00','#f4d7a7','#eac695']);
  c.fillRect(0,254,slot,ground-254);
  c.fillStyle='#f2e6c9'; c.fillRect(0,ground,slot,row-ground);
  line(c,0,ground,slot,ground,2,'#b98d55');
  line(c,0,row,slot,row,3,'#ab794d');
  line(c,0,0,0,row,2,'#4361638f');
  for(const x of [25,slot-25]) rivet(c,x,ground+35,4.3);
}

function backdrop(title,captions) {
  const plate=createCanvas(width,height),c=plate.getContext('2d');
  c.fillStyle='#193548'; c.fillRect(0,0,width,height);
  label(c,'Stillwick',42,57,'bold 39px Georgia','#ffedc4');
  line(c,245,23,245,63,1.7,'#e8b366');
  label(c,'CHARACTER STUDIES',274,51,'bold 20px Helvetica','#a7cfd0');
  label(c,title,width-42,55,'italic 33px Georgia','#f6daa3','right');
  for(const [n,caption] of captions.entries()) {
    const x=n%columns*slot,y=header+Math.floor(n/columns)*row;
    local(c,x,y,0,()=>{
      c.beginPath(); c.rect(0,0,slot,row); c.clip();
      district(c,n);
      label(c,caption,slot/2,ground+43,'24px Georgia','#263749','center');
    });
  }
  return plate;
}
module.exports={width,height,header,columns,slot,row,ground,backdrop};
