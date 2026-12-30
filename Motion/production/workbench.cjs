'use strict';
const {shape,pen,rod,line,local,lit,dye,rivet,oval,wash,flower,disk}=require('../neighbours/paint.cjs');

function mill(c,angle,turned) {
  // Brass hand quern. A copper funnel feeds the two stones, with a
  // short white stream falling into the cloth bag tied below the lip.
  shape(c,'M-14 -5L-19 -27L15 -27L11 -5Z',wash(c,'russet',15,-26,24));
  for(const x of [-10,-5,0,5,10])line(c,x,-24,.72*x,-7,1.3,dye.gold[0]);
  rod(c,-19,-27,15,-27,3.5,dye.gold[1]);
  shape(c,'M-11 14H12Q19 23 12 31Q-7 35 -13 31Q-18 26 -11 14Z',wash(c,'ivory',14,14,18));
  pen(c,'M-9 21Q-12 22 -10 27M-5 30L5 29','#b46238',1.6);
  rod(c,-11,17,11,17,4,dye.scarlet[1]);
  for(const y of [-6,1,9])rod(c,-18,y,17,y,6,dye.navy[1]);
  if(turned) for(let i=0;i<4;i++)oval(c,10+i,12+4*Math.sin(i+angle),1,2,lit);
  disk(c,0,0,13,wash(c,'gold',13,-12));
  disk(c,0,0,10,dye.pine[2]);
  local(c,0,0,angle,()=>{
    for(let i=0;i<6;i++) {
      line(c,0,0,10,0,1.3,lit);
      c.rotate(Math.PI/3);
    }
    rod(c,0,0,11,0,3.1,dye.gold[1]);
    rivet(c,11,0,3.5);
  });
  rivet(c,0,0,3);
}

function silk(c,bridal,t) {
  const trim=bridal?'scarlet':'pine';
  const wave=2.8*Math.sin(t*Math.PI*4);
  shape(c,'M-14 -7Q0 -12 17 -6L16 7L21 30Q5 41 -16 29L-12 10Z',wash(c,bridal?'ivory':'gold',15,-6,34));
  pen(c,'M-11 -2Q-1 2 14 -3M-12 25Q3 35 18 26',dye[trim][1],3);
  pen(c,'M-7 5L-10 19M10 3Q9 13 13 21',lit,1.6);
  local(c,1,wave*.45,0,()=>{
    if(bridal) {
      for(const [x,y] of [[-1,13],[-6,20],[7,6]])flower(c,x,y,4.9,'#cc3350');
      pen(c,'M-3 27Q0 10 9 4',dye.gold[1],1.23);
    } else {
      shape(c,'M-5 4L8 7L6 20L-7 17Z',wash(c,'pine',8,6,9));
      for(let i=0;i<4;i++)line(c,-4+i*3,6+i*.67,-4+i*3,8+i*.67,1.25,lit);
    }
  });
}
function stitch(c,hand,grip,t) {
  const x=grip.x+6,y=grip.y-6;
  const gap=Math.abs(x-hand.x);
  const arc=(1-t)*Math.max(0,18-gap*.6);
  pen(c,'M'+x+' '+y+'Q'+(x+hand.x)/2+' '+(hand.y+arc)+' '+hand.x+' '+hand.y,'#d44334',1.25);
  rod(c,hand.x-1,hand.y-3,hand.x+5,hand.y+6,1.3,lit);
}
module.exports={mill,silk,stitch};
