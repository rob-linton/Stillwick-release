'use strict';
const {join}=require('node:path');
const {writeFileSync}=require('node:fs');
const cast=require('../neighbours/cast.cjs');
const {pose}=require('../neighbours/pose.cjs');
const {layout,plan,booksFor}=require('../neighbours/bake.cjs');
const {fishing}=require('../neighbours/fishing.cjs');
const jobs=require('../neighbours/jobs/pages.cjs');
const social=require('../neighbours/social/bake.cjs');
const {acting}=require('../neighbours/social/acting.cjs');
const salon=require('../neighbours/teaTime/bake.cjs');
const {performance}=require('../neighbours/teaTime/motion.cjs');

// Small lapel or hand accents share the cel's transform. A seated resident
// slides towards the back of the chair as their knees fold.
function point(p,x,y) {
  const round=x=>Math.round(100*x)/100;
  return [round(layout.pivot+(p.shift||0)+p.flip*x),round(layout.foot+p.hip+y)];
}
function neck(p) {
  return point(p,p.lean+8*p.side,-p.r.chin+11-p.breath);
}
function anchors({p,near}) {
  const {hand,elbow}=near;
  const a=hand.angle??Math.atan2(elbow.x-hand.x,hand.y-elbow.y);
  return {neck:neck(p),palm:point(p,hand.x-4*Math.sin(a),hand.y+4*Math.cos(a))};
}

// Keep the older books byte-identical. Ask each animation for its actual
// hip, collar, head and turn instead of estimating the lift in Swift.
function neighbours() {
  const data={};
  for(const [key,r] of Object.entries(cast)) {
    const prefix='Neighbour-'+key+'-';
    for(const page of booksFor(r)) {
      data[prefix+page]=plan(page).poses.map(({action,i})=>
        neck(page==='river'?fishing(action,i):pose(r,action,i)));
    }
    data[prefix+'social']=social.plan().poses.map(({action,i})=>neck(acting(r,action,i)));
    if(salon.roles.includes(key)) {
      data[prefix+'salon']=salon.plan().poses.map(({action,i})=>neck(performance(r,action,i)));
    }
    if(jobs.roles.includes(key)) for(const [j,part] of jobs.parts.entries()) {
      const perform=require('../neighbours/jobs/'+key+'.cjs');
      data[prefix+part]=jobs.metadata(part).clips[part].cells.map(i=>{
        const p=pose(r,'stand',0);
        perform(p,48*j+i);
        return neck(p);
      });
    }
  }
  return data;
}

const file=join(__dirname,'Neck.json');
function bake() {
  writeFileSync(file,JSON.stringify(neighbours())+'\n');
}
if(require.main===module) bake();
module.exports={anchors,neighbours,bake,file};
