'use strict';
// A plume is a string of overlapping, sunlit billows. Each drifts and dissolves
// on its own clock. Draw the older, cooler puffs behind the fresh vapour.
const tau = Math.PI*2;
const fract = x=>x-Math.floor(x);

function billow(ctx,x,y,r,phase,alpha) {
  const n=12;
  ctx.save();
  ctx.translate(x,y);
  ctx.scale(r*.94,r*1.12);
  ctx.rotate(.28*Math.sin(phase));
  const tone = ctx.createRadialGradient(-.22,-.24,.09,0,0,1.19);
  tone.addColorStop(0,'#fffef7');
  tone.addColorStop(.58,'#f4f9ff');
  tone.addColorStop(.84,'#dcf0ffcf');
  tone.addColorStop(1,'#c5e2ff08');
  ctx.fillStyle=tone;
  ctx.globalAlpha=alpha;
  ctx.beginPath();
  for(let i=0;i<n;i++){
    const a=tau*i/n;
    const k=.82+.11*Math.cos(3*a+phase)+.07*Math.sin(5*a-phase*2);
    ctx.moveTo(.61*k*Math.cos(a)+.45,.61*k*Math.sin(a));
    ctx.arc(.61*k*Math.cos(a),.61*k*Math.sin(a),.45,0,tau);
  }
  ctx.fill();
  ctx.restore();
}

function plume(ctx,t,x,y,cycles,plugs,size,speed) {
  const u=t/45;
  const cloud=[];
  for(let i=0;i<plugs;i++){
    const age=fract(u*cycles+i/plugs);
    const seed=i*2.39996;
    const eddy=Math.sin(tau*6*u+seed)*.8+Math.sin(tau*3*u+age*4);
    const drift=age*age*64+age*(8+6*eddy)+age*Math.sin(tau*3*u+seed)*7;
    const pressure=.8+.19*Math.cos(tau*12*u-5*age+seed*.16);
    const high=(age*1.12-.12*age*age)*speed;
    const rad=size*(3.4+age*19.6)*pressure;
    const alpha=Math.min(1,age*17)*Math.pow(1-age,1.25)*.89;
    cloud.push({age,x:x+size*drift,y:y-high,r:rad,phase:seed+age*4,alpha});
  }
  cloud.sort((a,b)=>b.age-a.age);
  for(const p of cloud) {
    billow(ctx,p.x,p.y,p.r,p.phase,p.alpha);
    billow(ctx,p.x+p.r*.6,p.y+p.r*.32,p.r*.58,p.phase+3,p.alpha*.6);
  }
}

module.exports = function steam(ctx,t) {
  plume(ctx,t,317.5,92,15,21,1.02,118);
  plume(ctx,t,360.5,69,18,14,.75,93);
  // A smaller flue lets off a short breath only on every other pressure stroke.
  const age = fract(t/9+.79);
  if(age<.43) {
    ctx.save();
    ctx.beginPath();
    ctx.rect(217,75,84,88);
    ctx.clip();
    for(let j=0;j<7;j++){
      const a=(age-j*.014)/.31;
      if(a<0||a>1)continue;
      billow(ctx,248+38*a*a+3*a*Math.sin(5*a+j),164-78*a,4+13*a,5*a+j,
         Math.min(1,14*a)*Math.pow(1-a,1.6)*.82);
    }
    ctx.restore();
  }
};

// Neighbouring districts place their own vents using the same wind model.
module.exports.plume = plume;
