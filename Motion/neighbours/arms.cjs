'use strict';
const {shape,fill,pen,rod,rivet,bone,local,lit,edge,wash,dye,gradient,line,oval}=require('./paint.cjs');
const bare=['#ffe1af','#ffb47c','#de7050'];
function elbow(p,side,hand) {
  const {r}=p;
  const shoulder={x:p.lean+side*p.front*(r.width+1)-side*2*p.side,y:-r.chin+16-p.breath};
  const dx=hand.x-shoulder.x,dy=hand.y-shoulder.y,d=Math.hypot(dx,dy)||.01;
  const bend=Math.sqrt(Math.max(0,29.7**2-(d/2)**2));
  const x=shoulder.x+.48*dx-p.side*bend*dy/d+side*6*p.front;
  const y=shoulder.y+.48*dy+bend*Math.abs(dx)/d;
  return {shoulder,elbow:{x,y},hand,side};
}

function sleeve(c,p,arm) {
  const {r}=p, far=arm.side===-1, colours=dye[r.top];
  bone(c,arm.shoulder,arm.elbow,h=>{
    c.scale(r.width/16,h/31);
    shape(c,'M-9 3C-10 -14 9 -13 10 -1L8 14L10 21L8 26L9 31Q-1 38 -9 31L-11 23L-9 17Z',
      wash(c,r.top,11,-4,28));
    fill(c,'M-9 4Q-8 19 2 17L-4 21L4 24L-1 26L9 30Q1 36 -8 30L-9 19Z',colours[3]+'a8');
    pen(c,'M-6 0Q-4 -7 2 -6M5 -4Q8 -1 7 2M-6 17L-3 19',colours[0],1.53);
    pen(c,'M-7 21Q-2 25 3 20',colours[3],.8);
    if(r.key==='post') {
      shape(c,'M-6 4L6 4L7 13L0 16L-6 13Z',wash(c,'navy',6,5),lit,.8);
      pen(c,'M-4 8L0 10L4 8M0 10L0 13',lit,1.1);
      rivet(c,0,8,1.7);
    } else if(r.key==='baker'||r.key==='fisher') {
      shape(c,'M-10 17Q-3 15 10 18L11 22L9 24L10 27Q0 25 -10 29L-12 22Z',
        wash(c,'ivory',11,17));
      pen(c,'M-9 23Q-6 20 9 22M2 24L5 24','#a8654e',.89);
      pen(c,'M-7 19L5 19','#fffdec',1.63);
    }
    if(far) fill(c,'M-8 -2Q2 -14 9 -1L6 29H-7Z','#3119452a');
  });
}
function forearm(c,p,arm) {
  const {r}=p;
  const rolled=r.key==='baker'||r.key==='fisher';
  bone(c,arm.elbow,arm.hand,h=>{
    c.scale(1,h/31);
    if(rolled) {
      shape(c,'M-7 0Q0 -7 7 0Q7 12 4 29L-4 29Q-10 4 -7 0Z',
        gradient(c,-6,0,8,4,bare),edge);
      pen(c,'M-5 1L-5 9M3 8L3 13',lit,.82);
      rod(c,-5,23,5,23,2,dye[r.trim][1]);
      rivet(c,-1,23,1.41);
    } else {
      const kimono=r.skirt||r.key==='merchant';
      const drape=kimono?-15:-8;
      shape(c,'M-8 0Q0 -6 8 0Q7 13 5 29L-5 29L'+drape+' 21L-8 5Z',wash(c,r.top,10,1,17));
      fill(c,'M-7 2Q-4 14 4 15L-6 17L1 23L-5 26L'+(drape+2)+' 20Z',dye[r.top][3]+'8b');
      pen(c,'M5 6L4 13M-6 8L-8 18',dye[r.top][0],1.4);
      shape(c,'M-7 22Q-2 20 6 22L6 28L-6 30Z',wash(c,r.trim,8,22));
      pen(c,'M-5 25L4 24',lit,1.24);
    }
  });
}

function hand(c,p,{hand,elbow,side}) {
  const angle=hand.angle??Math.atan2(elbow.x-hand.x,hand.y-elbow.y);
  local(c,hand.x,hand.y,angle,()=>{
    const skin=gradient(c,-4,-3,4,3,bare);
    if(side===1&&p.pass>.32) {
      shape(c,'M-4 -4L3 -4Q4 0 3 3L3 8Q2 11 0 10L-3 4Q-5 1 -4 -4Z',skin,edge,.84);
      shape(c,'M2 -2Q5 -1 6 2Q6 3 4 3L2 2',skin,edge,.75);
      pen(c,'M-2 3L0 8M0 3L2 7','#b35a34',.63);
      pen(c,'M2 4L2 8',lit,.86);
      return;
    }
    shape(c,'M-4 -3L3 -4Q7 -1 5 4L2 8L-2 8Q-6 5 -4 -3Z',skin,edge,.85);
    pen(c,'M-2 7L-2 4M.4 7L1 4M3 6L3 4','#ad5434',.66);
    shape(c,'M4 -2Q8 -1 5 4L3 5Q1 4 3 1L2 -1',skin,edge,.74);
    line(c,-2,0,-2,2,.86,lit);
    oval(c,4,-.1,.74,.95,'#ffdda2');
  });
}
module.exports={elbow,sleeve,forearm,hand};
