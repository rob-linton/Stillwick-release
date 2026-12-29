'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {motion,durations}=require('./motion.cjs');
const draw=require('./draw.cjs');

const width=96,height=64,pivot=52,foot=60,density=2;
function build() {
  const poses=new Map(),clips={};
  function index(clip,t) {
    const pose=motion(clip,t);
    // Lie and wake share drawings. So do rise and sit. Only subpixel nap
    // breaths are quantised. Keep exact foot coordinates during locomotion.
    const key=JSON.stringify(pose,(name,v)=>{
      if(typeof v!=='number') return v;
      return Number(v.toFixed(clip==='nap' && name==='breath'?1:6));
    });
    if(!poses.has(key)) poses.set(key,{clip,t,id:poses.size});
    return poses.get(key).id;
  }
  for(const [clip,seconds] of Object.entries(durations)) {
    const fps=clip==='walk'?24:20;
    const n=Math.round(seconds*fps);
    const cells=Array.from({length:n},(_,i)=>index(clip,i/fps));
    clips[clip]={fps,cells};
  }
  const columns=Math.ceil(Math.sqrt(poses.size*height/width));
  const rows=Math.ceil(poses.size/columns);
  const w=width*density,h=height*density;
  if(w*columns>4096 || h*rows>4096) throw Error('Calico sheet exceeds texture limit');
  const sheet=createCanvas(w*columns,h*rows);
  const c=sheet.getContext('2d');
  for(const {clip,t,id} of poses.values()) {
    c.save();
    c.translate(id%columns*w+pivot*density,Math.floor(id/columns)*h+foot*density);
    draw(c,clip,t);
    c.restore();
  }
  return {sheet,manifest:{width,height,pivot,foot,columns,rows,x:347,y:813,clips}};
}

if(require.main===module) {
  const {sheet,manifest}=build();
  writeFileSync(join(__dirname,'Calico.png'),sheet.toBuffer('image/png'));
  writeFileSync(join(__dirname,'Calico.json'),JSON.stringify(manifest)+'\n');
  console.log('Calico',sheet.width+'×'+sheet.height);
}
module.exports=build;
