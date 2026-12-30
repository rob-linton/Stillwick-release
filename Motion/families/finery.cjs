'use strict';
const {shape,pen,oval,local,flower,wash,rivet,dye,lit,ink}=require('../neighbours/paint.cjs');
const {profile}=require('../residents/apprentice/profile.cjs');

function veil(c,p) {
  if(p.r.name!=='bride') return;
  local(c,p.lean-11*p.side,-p.r.chin-27-p.breath,.07*p.sway-.07*p.side,()=>{
    c.save(); c.globalAlpha*=.71;
    shape(c,'M-6 -3Q-22 19 -17 56T-28 104Q-26 110 -20 106Q-17 113 -10 108Q-4 115 1 108Q9 110 8 103L8 0Z',
      wash(c,'ivory',24,16,52),'#875060',1);
    pen(c,'M-9 5C-22 41 -6 76 -23 102M-6 30L-3 82M-3 4Q-16 50 -12 83',lit,1.6);
    c.restore();
    for(const x of [-21,-13,-4]) flower(c,x,104,2.6,lit);
  });
}

function crown(c,p) {
  pen(c,'M-17 -24Q0 -38 15 -25','#865c1d',4.1);
  pen(c,'M-17 -25Q0 -38 15 -25',lit,2.7);
  for(let n=-2;n<=2;n++) {
    const x=n*6.9,y=-32+n*n*1.6;
    flower(c,x,y,4.1,n%2?'#fff8c3':'#ffad95');
    rivet(c,x,y,1.45);
  }
  local(c,-16,-24,.06*p.sway,()=>{
    for(let k=0;k<6;k++) oval(c,-k*.24,2.2*k,1.18,1.24,'#fffde3');
    flower(c,-1,13,3.7,'#ff6052');
  });
}

function whiskers(c,p) {
  const {mouth,turn,x,w,far,fw,temple}=profile(Math.abs(p.yaw));
  if(p.r.name==='retired') local(c,mouth,-7.4,0,()=>{
    for(const d of [1,-1]) {
      c.save(); c.scale(d*(d===1?1-.58*turn:1),1);
      shape(c,'M0 0Q3 -3 6 0Q9 2 10 -2Q10 7 3 3L0 1Z',wash(c,'silver',9),ink,.69);
      pen(c,'M1 0Q5 3 7 2',lit,1);
      c.restore();
    }
  });
  pen(c,'M'+temple+' -13L'+x+' -13',ink,1);
  for(const [u,width] of [[x,w],[far,fw]]) if(width>.05) {
    local(c,u,-12.2,0,()=>{
      c.scale(width,1);
      shape(c,'M-5 -2Q0 -4 5 -2Q5 3 0 3Q-5 3 -5 -2Z','#c0effb6d','#853827',.91);
      pen(c,'M-4 -1Q0 -3 4 -2',lit,.78);
    });
  }
}
function headpiece(c,p) {
  const {r}=p;
  local(c,p.lean-p.side*.7,-r.chin-p.breath,p.pitch,()=>{
    c.scale((p.yaw<0?-1:1)*r.head,r.head);
    if(r.name==='bride') crown(c,p);
    if(['retired','teacher','groom','grandad','father'].includes(r.name)) whiskers(c,p);
    if(r.name==='florist') for(const [x,y,size] of [[-20,-22,5],[-13,-27,5.6],[-5,-31,4.3]]) {
      oval(c,x-3,y-5,2.3,5,dye.moss[1],-.51);
      flower(c,x,y,size,x===-13?'#ff7553':'#fffeb1');
    }
    if(r.name==='grandad') {
      const {chin}=profile(Math.abs(p.yaw));
      local(c,chin,-1,0,()=>{
        shape(c,'M-7 -4Q-2 0 5 -2Q6 5 3 10L2 8L-1 12Q-6 7 -7 -4Z',wash(c,'silver',6),ink,.78);
        pen(c,'M-4 1Q-3 6 -1 7M2 1L2 5',lit,1.14);
      });
    }
    if(r.name==='carpenter') {
      shape(c,'M-17 -19Q-1 -29 17 -24L17 -20Q1 -25 -17 -15Z',wash(c,'scarlet',18,-29));
      pen(c,'M-16 -17Q0 -26 16 -22',lit,1.42);
      local(c,-16,-18,-.28+.25*p.sway,()=>{
        shape(c,'M0 0Q-13 -4 -13 9L-7 6Q-6 2 0 0ZM0 0Q-10 4 -8 14L-3 11Q-5 6 0 0Z',
          wash(c,'scarlet',8));
        rivet(c,-2,1,2.6);
      });
    }
  });
}

function collar(c,p) {
  const {r}=p;
  const x=p.lean+8*p.side,y=-r.chin+11-p.breath;
  local(c,x,y,0,()=>{
    if(r.name==='groom') {
      shape(c,'M0 1L-9 6L-8 -5L0 -1L8 -5L9 6Z',wash(c,'scarlet',7));
      rivet(c,0,0,2.54);
      flower(c,-4,13,5.8,lit);
      flower(c,-7,16,3.72,'#ff805c');
    } else if(['youth','adult','retired'].includes(r.name)) {
      const tone=r.name==='retired'?'scarlet':'azure';
      shape(c,'M-7 -3L4 0Q6 10 2 21L-1 17L-6 21Q-3 10 -7 -3Z',wash(c,tone,7));
      pen(c,'M-3 1Q0 12 -2 15',dye[tone][0],1.4);
      shape(c,'M-19 -7Q-9 -2 6 -7L9 0Q-3 5 -20 0Z',wash(c,tone,11,-7));
      pen(c,'M-15 -4Q-6 -2 3 -4',lit,1.25);
      rivet(c,3,0,2.8);
    }
  });
}
module.exports={veil,headpiece,collar};
