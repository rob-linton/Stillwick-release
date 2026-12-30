'use strict';
const {shape,pen,fill,rod,rivet,ink,local,flower,oval,wash,dye}=require('./paint.cjs');
const face=require('./expression.cjs'), hat=require('./headwear.cjs');

function knot(c,p,f) {
  const {r}=p;
  const shade=dye[r.hair], x=-14*f;
  if(!r.skirt) return;
  const y=r.key==='elder'?-17:r.key==='tea'?-28:-30;
  local(c,x,y,p.sway*.08,()=>{
    if(r.key==='fruit') {
      local(c,0,0,.23+.23*p.sway,()=>{
        shape(c,'M0 0C-17 1 -14 17 -11 29Q-15 41 -18 33C-10 49 -2 29 -3 23Q2 28 -1 34Q8 25 5 13Q8 3 0 0Z',
          wash(c,r.hair,14));
        pen(c,'M-5 6Q-11 10 -8 21Q-7 31 -12 35M-2 13Q-1 17 -2 19',shade[0],1.4);
      });
    }
    oval(c,0,0,12,10.9,ink);
    oval(c,0,0,10.94,9.9,wash(c,r.hair,11));
    pen(c,'M-9 -2Q-6 -10 3 -7M-8 2Q-2 7 5 6',shade[0],1.36);
    pen(c,'M-5 -5Q-2 -7 2 -6M-9 0L-8 2',shade[0],.66);
    if(r.key==='tea') {
      rod(c,-12,-7,7,3,1.18,'#ffba56');
      flower(c,-11,-6,4.1,'#ffc5c6');
      rivet(c,-11,-6,1.65);
    }
  });
}

function fringe(c,p,temple) {
  const {r}=p, colour=dye[r.hair];
  const part=(temple+14)*.62;
  local(c,part,-20,0,()=>{
    for(const side of [-1,1]) {
      c.save(); c.scale((side===1?16-part:temple-1-part)/15,1);
      let path='M-.6 -12Q15 -11 15 3Q12 1 9 -5L11 0Q5 -1 2 -6L4 0Q0 -1 -.6 -9';
      if(r.key==='child') path='M-3 -10Q9 -18 16 -3L20 3L13 1L15 6Q8 4 6 -3L7 3Q3 2 -1 -6';
      if(r.skirt) path='M0 -13Q14 -13 16 -1Q16 4 14 8L12 1L12 4Q10 2 8 -5L9 -1Q2 -2 0 -10';
      shape(c,path,wash(c,r.hair,13,-17),ink,.89);
      fill(c,'M2 -10Q7 -13 12 -7L10 -8L11 -6Q6 -8 6 -7Z',colour[0]+'b7');
      pen(c,'M4 -9L5 -8M8 -8L9 -7',colour[0],1.28);
      c.restore();
    }
  });
  if(r.skirt) local(c,temple,-21,.03*p.sway,()=>{
    shape(c,'M0 -2Q5 0 3 8Q2 13 5 16Q1 16 1 10Q0 3 0 -2',colour[2],ink,.6);
    pen(c,'M1 1Q3 3 2 7',colour[0],.62);
    const key=r.key;
    if(key!=='elder') {
      flower(c,-1,-1,3.6,key==='tea'?'#f98c9c':'#fff9a8');
      rivet(c,-1,-1,1.6);
      if(key==='tea') local(c,-1,3,-p.sway*.08,()=>{
        rod(c,0,-2,0,9,.86,'#fed35d','#a95130');
        oval(c,0,10,1.23,2.1,'#ff4950');
      });
    }
  });
  if(r.key==='child') {
    shape(c,'M-8 -29Q-6 -35 -10 -38Q-3 -38 -1 -32Q2 -39 6 -37Q3 -36 3 -30',colour[1],ink,.92);
    pen(c,'M-7 -36Q-4 -35 -4 -33',colour[0],1.18);
  }
}
module.exports=function head(c,p) {
  const {r}=p, yaw=Math.abs(p.yaw), across=Math.sin(yaw*Math.PI/180);
  const s={yaw,across,blink:p.eyes,smile:p.smile,gaze:p.glance*.42,gazeY:p.nod*.55};
  local(c,p.lean-p.side*.7,-r.chin-p.breath,p.pitch,()=>{
    const broad=['baker','merchant','fisher'].includes(r.key);
    c.scale((p.yaw<0?-1:1)*r.head*(broad?1.07:1),r.head);
    knot(c,p,across);
    shape(c,'M-16 -9Q-19 -22 -13 -28Q-2 -38 11 -30Q19 -23 14 -12L7 -5L-6 -3L-9 -5L-12 -1L-13 -5L-16 -3Z',
      wash(c,r.hair,17,-31));
    pen(c,'M-15 -17Q-16 -21 -13 -25M-13 -11L-14 -15',dye[r.hair][0],.97);
    const temple=face(c,p,s);
    fringe(c,p,temple);
    hat(c,r.key,across);
  });
};
