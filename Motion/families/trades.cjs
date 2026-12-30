'use strict';
const {local,shape,pen,line,rod,disk,rivet,oval,flower,lit,ink,wash,dye}=require('../neighbours/paint.cjs');
const {wheel}=require('../effects/brass.cjs');

// Hard cases and instruments ride with the shoulders. Softer baskets
// and scabbards tip a fraction behind each step.
function posy(c) {
  for(const [x,y,tone] of [[-4,-23,'#ff9d92'],[6,-19,lit],[-1,-15,'#e33461'],[-10,-16,'#ffcb43']]) {
    pen(c,'M0 -3Q0 -15 '+x+' '+y,'#336243',1.6);
    for(const side of [-1,1]) oval(c,x+5*side,y+4,2.6,5.7,dye.moss[side+1],side*.79);
    flower(c,x,y,5.6,tone);
    rivet(c,x,y,1.82);
  }
  shape(c,'M-14 -11L13 -11L9 10Q0 13 -10 10Z',wash(c,'gold',13));
  for(let x=-10;x<=10;x+=4) line(c,x,-8,x*.74,9,1.32,'#a44227');
  for(let y=-6;y<=7;y+=4) line(c,-11+y*.17,y,11-y*.17,y,1.2,'#fff5a5');
  rod(c,-13,-11,12,-11,3,dye.russet[0]);
}

function timber(c) {
  for(const dx of [-3,4]) {
    rod(c,dx,-35,dx,2,3.8,'#c7773c');
    pen(c,'M'+(dx-1)+' -32v21',lit,1.01);
  }
  shape(c,'M-13 -38L-8 -41L2 -40L1 -34L-8 -35L-12 -32Z',wash(c,'silver',6,-41));
  shape(c,'M1 -32L6 -43L9 -42L7 -28Z',wash(c,'silver',7,-39));
  shape(c,'M-12 -17H12L8 14L-5 19L-11 8Z',wash(c,'russet',11,-16,26));
  pen(c,'M-10 -13L10 -13M-7 -10L-5 10L3 11','#ffc367',1.35);
  rivet(c,-5,-8,2.8);
}

function caseBag(c) {
  shape(c,'M-6 -9Q-7 -20 0 -20Q7 -20 7 -9Z',null,ink,4);
  shape(c,'M-5 -11Q-6 -18 0 -18Q6 -18 5 -11Z',null,'#f5af74',1.38);
  shape(c,'M-14 -8Q-14 -12 -11 -12H11Q14 -12 14 -8V8Q13 12 9 12H-10Q-14 12 -14 7Z',
    wash(c,'umber',16,-11,22));
  rod(c,-11,-10,11,-10,1.6,dye.gold[1]);
  shape(c,'M-11 -3Q-2 -5 10 -3V8H-10Z',wash(c,'russet',12,-3));
  disk(c,0,1,6,lit);
  pen(c,'M-3 1H3M0 -2V4','#cd3032',2.55);
  rivet(c,0,-10,2.5);
}
function books(c) {
  for(const [x,y,tone] of [[3,1,'moss'],[-2,-3,'scarlet'],[-6,1,'indigo']]) {
    local(c,x,y,.06*x,()=>{
      shape(c,'M-6 -14L2 -15L6 -12V12L-2 14L-6 11Z',wash(c,tone,5,-10));
      pen(c,'M-4 -13L2 -14L5 -12L-1 -11Z',lit,2);
      pen(c,'M-5 -8L-1 -6L5 -7M-4 6L-1 8L5 7',dye.gold[0],1.22);
    });
  }
  rod(c,-13,2,9,2,3.2,dye.umber[1]);
  rivet(c,-5,2,2.23);
}
function movement(c) {
  disk(c,0,0,14,wash(c,'russet',14,-10));
  disk(c,0,0,12,wash(c,'pine',10));
  local(c,0,0,0,()=>{
    c.scale(.54,.54);
    wheel(c,0,0,12,-.23,6);
  });
  rivet(c,0,0,3.8);
}
function lute(c) {
  rod(c,1,-4,2,-64,4.3,dye.umber[1]);
  for(let y=-62;y<-49;y+=5) {
    rod(c,-2,y,6,y,.78,dye.gold[0]);
    for(const x of [-2,6]) rivet(c,x,y,1.92);
  }
  shape(c,'M-4 -32C-5 -18 -18 -14 -17 2C-16 17 14 21 16 2C18 -11 8 -22 6 -32Z',
    wash(c,'russet',17,-13,28));
  shape(c,'M-3 -29C-4 -16 -16 -12 -14 1C-13 15 12 16 14 2C16 -12 6 -17 5 -29Z',
    wash(c,'gold',16,-26,34));
  disk(c,0,-6,5.4,dye.umber[3]);
  rod(c,-6,6,6,6,1.2,dye.russet[1]);
  for(let i=-1;i<=1;i++) line(c,i*1.4,6,1+i*1.4,-55,.55,lit);
  pen(c,'M-12 -3Q-11 -9 -8 -11M-10 5L-8 7',lit,1.4);
}

const kit={florist:posy,carpenter:timber,doctor:caseBag,teacher:books,clockmaker:movement,musician:lute};
function behind(c,p) {
  const draw=kit[p.r.name];
  if(!draw) return;
  const y=p.r.name==='florist'?-8:p.r.name==='musician'?-13:0;
  local(c,-27*p.side,y+1.27*p.sway,.072*p.sway-.11*p.side,()=>{
    c.scale(.73+.27*p.side,1);
    draw(c);
  });
}

function strap(c,p) {
  const name=p.r.name;
  if(!kit[name]) return;
  local(c,0,-8,0,()=>{
    const x=p.lean-4,y=-p.r.chin+17;
    rod(c,-21*p.side,-1,x,y,4.5,dye.umber[1]);
    line(c,-21*p.side-1,-1,x-1,y,1,dye.gold[0]);
    rivet(c,-16*p.side,-8,2.68);
    if(name==='doctor') {
      local(c,p.lean,-p.r.chin+20,0,()=>{
        pen(c,'M-8 -3Q-17 15 -7 19Q4 21 3 1Q19 7 10 21',ink,2.65);
        pen(c,'M-8 -3Q-17 15 -7 19Q4 21 3 1Q19 7 10 21',dye.jade[0],.75);
        disk(c,10,21,3.9,wash(c,'silver',4,18));
      });
    }
  });
}
module.exports={behind,strap};
