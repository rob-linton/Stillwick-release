'use strict';
const {hipHeight}=require('./apprentice/proportions.cjs');
// Work in the local axes of the shoe. Roll about the toe as the heel lifts
// and about the heel during landing. The sole therefore keeps contact even
// when the ankle is several pixels above the pavement.
function joints(p){
  const pitch=p.pitch*p.across;
  const pivot=(pitch<0?-5:13)*(.55+.45*p.across);
  const ankle={x:pivot*(1-Math.cos(pitch))+8*Math.sin(pitch),
    y:-pivot*Math.sin(pitch)-8*Math.cos(pitch)};
  const dx=ankle.x-p.hipX,dy=ankle.y-p.hipY,dist=Math.hypot(dx,dy);
  // The authored flexion cycle supplies the knee bend on flat ground.
  // Fold further when the foot steps onto a riser or clears the other shin.
  const clearance=Math.max(0,hipHeight-17-dist);
  const flex=Math.min(24,p.flex+clearance*.44);
  const knee={x:p.hipX+dx*.5+dy/dist*flex*p.across,
              y:p.hipY+dy*.5-dx/dist*flex*p.across+p.depth*flex*.31};
  return {pitch,pivot,ankle,knee};
}

// Share cels only within a small drawing tolerance. The ankle, knee and
// upper attachment have independent tolerances. Never alter the footprint.
function library(){
  const groups=new Map();
  return p=>{
    const {pitch,pivot,ankle,knee}=joints(p);
    // Keep the original clearance bands for pose matching so the same
    // knees and ankles are chosen as a shoe lifts from the paving.
    const {lift,...pose}=p;
    const clearance=Math.round(Math.min(1,lift/5)*3);
    // Thirteen levels include a shared middle tone at the depth reversal.
    // Quantise only this paint choice, never the shoe anchor.
    const light=Math.round(p.light*12)/12;
    const key=[light,p.across<.76?Math.sign(p.depth):0,clearance,Math.round(p.x),Math.round(p.y)].join('/');
    if(!groups.has(key)) groups.set(key,[]);
    const group=groups.get(key);
    let best, error=1;
    for(const q of group) {
      const dx=q.hipX-p.hipX,dy=q.hipY-p.hipY;
      const x=q.knee.x-knee.x,y=q.knee.y-knee.y;
      const angle=q.pitch-pitch,width=q.across-p.across;
      const cost=(dx*dx+dy*dy)/11+(x*x+y*y)/1.6+angle*angle*155+width*width*36;
      if(cost<error) { best=q; error=cost; }
    }
    if(best) return best;
    const drawing={...pose,light,knee,ankle,pitch,pivot};
    group.push(drawing);
    return drawing;
  };
}
module.exports={library};
