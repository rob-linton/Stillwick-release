'use strict';
const { shape, oval, line, bone, gradient, ink, cream } = require('./paint.cjs');
const tau=2*Math.PI;

// Phase zero is heel strike. The sole travels backwards at the speed of
// the ground for half a cycle. The passing foot clears the stones on return.
function foot(phase,side,walk,across,depth) {
  const p=(phase+(side<0?.5:0))%1;
  const u=Math.max(0,2*p-1);
  const swing=Math.sin(Math.PI*u);
  const stride=p<.5 ? 25-100*p : 50*(u-Math.sin(tau*u)/Math.PI)-25;
  const forward=walk*stride+(1-walk)*side*5;
  return {
    x:across*forward-side*(depth*9+2),
    y:-walk*(12+4*Math.cos(Math.PI*u))*swing*swing+depth*.31*forward+side*1.1,
    pitch:walk*across*(.39*Math.sin(tau*u)+.27*swing)
  };
}

function shoe(c,f,across,near) {
  c.save();
  c.translate(f.x,f.y); c.rotate(f.pitch); c.scale(.68+.32*across,1);
  shape(c,'M-6 -12 L4 -12 L5 -8 Q7 -6 13 -5 Q17 -3 14 -1 L-6 -1Z',
    near?'#fff1c6':'#c99984');
  shape(c,'M-6 -4 Q-1 -1 3 -4 L8 -8 L11 -6 L9 -4 L15 -4 Q18 0 11 0 L-6 0Z',
    near?'#943c26':'#57242a');
  line(c,-5,-1.6,13,-1.6,1.1,'#ed9e54');
  line(c,1,-7,7,-3,1.8,'#c75631');
  c.restore();
}

function leg(c,f,hip,near,across) {
  // Two nearly equal lengths. Bend the knee forward in the plane of travel.
  const ankle={x:f.x,y:f.y-9};
  const dx=ankle.x-hip.x,dy=ankle.y-hip.y,dist=Math.hypot(dx,dy);
  const flex=Math.sqrt(Math.max(0,34*34-dist*dist/4))*across;
  const knee={ x:(ankle.x+hip.x)*.5+dy/dist*flex, y:(ankle.y+hip.y)*.5-dx/dist*flex };
  shoe(c,f,across,near);
  bone(c,knee,ankle,h=>{
    c.scale(1,h/32);
    shape(c,'M-7 -3 Q-10 6 -6 19 L-5 32 L5 32 Q6 24 7 11 L7 0Z',near?'#3e516b':'#24304e');
    for(const y of [18,22,26,30]) {
      line(c,-5,y,5,y-2,2.5,near?'#ecce9d':'#9b8075');
      line(c,1,y-1.2,5,y-2,.8,cream);
    }
    line(c,-5,6,-3,15,1.4,'#637893');
  });
  bone(c,hip,knee,h=>{
    c.scale(1,h/32);
    shape(c,'M-10 -2 L10 -2 Q15 14 11 25 L12 31 L7 36 Q1 39 -8 36 L-12 29 Q-14 19 -10 -2 Z',
      gradient(c,-10,4,10,8,near?['#243055','#455779','#273455']:['#1b203e','#293556','#151b32']));
    shape(c,'M-10 12 L-2 31 L-8 26 L-5 35 L-11 31Z','#171c38',null);
    line(c,6,18,2,31,1.2,near?'#66708a':'#485268');
    line(c,-7,35,7,34,1.7,near?'#b27339':'#694743');
  });
}

function ground(c,feet) {
  for (let i=0;i<5;i++) oval(c,2,1,34-i*3,8-i*.75,'#25204019',-.045);
  for(const f of feet) if(f.y>-5) oval(c,f.x+2,f.y+1,11,2.3,'#21173162');
}
module.exports={ foot,leg,ground };
