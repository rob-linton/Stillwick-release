'use strict';
const assert=require('node:assert/strict');
const {face}=require('../residents/drawings.cjs');
const {attachment}=require('../residents/apprentice/tie.cjs');
const {motion}=require('../residents/hair-motion.cjs');
const {frames,hair}=require('../residents/Delivery.json');

// Project a point on the coat into the moving hair sheet, independent
// of the painter. A front view must never put long hair over the chest.
function coverage(canvas) {
  const pixels=canvas.data(),w=canvas.width/hair.columns,h=canvas.height/hair.rows;
  return (f,x,y)=>{
    const p=f.hair, a=p.angle, scale=160/f.size;
    const dx=(f.torso.x-p.x)*scale+x, dy=(f.torso.y-p.y)*scale+y;
    const u=hair.pivot+dx*Math.cos(a)+dy*Math.sin(a);
    const v=hair.foot-dx*Math.sin(a)+dy*Math.cos(a);
    const col=p.cell%hair.columns*w+Math.floor(u*w/hair.width);
    const row=Math.floor(p.cell/hair.columns)*h+Math.floor(v*h/hair.height);
    return pixels[(row*canvas.width+col)*4+3];
  };
}

module.exports=function checkHair(states,canvas){
  const poses=motion(states),alpha=coverage(canvas);
  const breeze=[];
  let follows=0, fronts=0, backs=0;
  for(const [i,f] of frames.entries()){
    const s=states[i], p=poses[i], prev=poses.at(i-1);
    const a=f.hair;
    assert.equal(a.facing,1,'Hair mirrored on a turn');
    for(const rest of [true,false]) {
      const {restX:x,restY:y}=f.head;
      const tie=attachment(face(s,rest),rest?{x,y}:f.head,f.size/160,rest?0:f.head.angle);
      const dx=tie.x-(rest?a.restX:a.x),dy=tie.y-(rest?a.restY:a.y);
      assert(Math.hypot(dx,dy)<.016,'Hair left the ribbon at '+i);
    }
    assert(Math.abs(a.angle-frames.at(i-1).hair.angle)<.025,'Hair snapped at '+i);
    for(const [j,b] of p.points.entries()) {
      const c=prev.points[j];
      assert(Math.hypot(p.x+b.x-prev.x-c.x,p.y+b.y-prev.y-c.y)<1.5,'Lock jumped at '+i);
    }
    const end=p.x+p.points.at(-1).x;
    if(s.action==='river') breeze.push(end);
    if(s.direction!==states.at(i-1).direction && p.x*end<0) follows++;
    if(Math.abs(p.x)<4 && s.depth>.98) {
      assert.equal(alpha(f,0,-32),0,'Hair across the chest at '+i);
      fronts++;
    }
    if(Math.abs(p.x)<3 && s.depth<-.99 && Math.abs(end)<5) {
      assert(alpha(f,0,-32)>200,'Missing hair over the back at '+i);
      backs++;
    }
  }
  assert(fronts && backs && follows>=4,'Missing turn or follow-through');
  assert(Math.max(...breeze)-Math.min(...breeze)>6,'Still hair in the river breeze');
  console.log('Hair attachment, continuous motion, breeze and shoulder coverage verified');
};
