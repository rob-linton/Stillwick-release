'use strict';
const {motion}=require('./motion.cjs');
const {skeleton}=require('./stride.cjs');
const {body,flank,ruff}=require('./coat.cjs');
const {fore,hind,washing}=require('./legs.cjs');
const tail=require('./tail.cjs');
const head=require('./face.cjs');

module.exports=function draw(c,clip,time) {
  const p=motion(clip,time), bones=skeleton(p);
  const {hip,chest,front,back,farFront,farBack,face}=bones;
  c.save();
  c.lineCap=c.lineJoin='round';
  tail(c,p,hip);
  hind(c,p,hip,farBack,false);
  fore(c,p,chest,farFront,false);
  body(c,p,bones);
  hind(c,p,hip,back,true);
  flank(c,p,bones);
  if(p.reach>0) washing(c,p,chest,front,false);
  else fore(c,p,chest,front,true);
  ruff(c,p,bones);
  head(c,face,p);
  if(p.reach>0) washing(c,p,chest,front,true);
  c.restore();
};
