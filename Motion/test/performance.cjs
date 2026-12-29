'use strict';
const assert=require('node:assert/strict');
const {performance}=require('../residents/acting.cjs');
const {frames,tray,fps}=require('../residents/Delivery.json');
const {journey}=require('../residents/delivery.cjs');
const {delta}=require('../residents/path.cjs');
const {handoff}=require('../residents/apprentice/handoff.cjs');

module.exports=function checkPerformance(hair){
  const states=performance();
  require('./turns.cjs')(states);
  require('./hair.cjs')(states,hair);
  const timings=journey.filter(s=>s.beats).map(s=>s.beats.slice(1).map((b,i)=>b-s.beats[i]));
  assert(timings.every(times=>new Set(times).size>=4),'A walk reverted to a fixed metronome');
  const contact=[false,false],push=[false,false];
  for (const [i,s] of states.entries()){
    const last=states.at(i-1), f=frames[i], prev=frames.at(i-1);
    for (const [k,foot] of s.feet.entries()){
      if(!foot.planted) continue;
      if(foot.pitch<-.1) contact[k]=true;
      if(foot.pitch>.35) push[k]=true;
    }
    // Measure the displayed pitch through a flip, including the loop seam.
    const pitch=p=>p.head.facing*p.head.angle;
    assert(Math.abs(pitch(prev)-pitch(f))<.03,'Sudden nod at '+i);
    assert(Math.abs(delta(last.headYaw,s.headYaw))<.08,'Head snapped at '+i);
    for(const key of ['head','torso']){
      const a=prev[key],b=f[key];
      assert(Math.hypot(b.x-a.x,b.y-a.y)*fps<f.size,'Sudden '+key+' shift at '+i);
    }
  }
  assert([...contact,...push].every(Boolean),'Missing heel contact or toe-off');
  assert(states.some(s=>s.walk>.35 && Math.abs(delta(s.yaw,s.headYaw))>.45),
    'Eyes and shoulders are locked together');
  // A bend belongs to the stride. A pose changing on the spot used to
  // pass the foot contact test even though her hips stayed motionless.
  for(const [i,s] of states.entries()){
    const prev=states.at(i-1), f=frames[i];
    if(Math.abs(delta(prev.yaw,s.yaw))>.01){
      const p=frames.at(i-1);
      assert(Math.hypot(f.x-p.x,f.y-p.y)*fps>f.size*.025,'Turn without travel at '+i);
    }
    if(f.facing===frames.at(i-1).facing) continue;
    const a=frames.at(i-12),b=frames[(i+12)%frames.length];
    assert(s.walk>.3 && Math.hypot(a.x-b.x,a.y-b.y)>.03*f.size,'Pivot on the spot at '+i);
  }
  const still=states.filter(s=>s.action==='river');
  assert(still.every(s=>s.feet.every(f=>f.planted)) && still.some(s=>s.smile>.9) &&
    still.some(s=>s.blink===1) && still.some(s=>s.breeze>.25),'Missing riverside pause');

  // The last moving tray and the first static one must meet on the stool.
  const i=Math.round(tray.arrives*fps)-1, waist=frames[i].torso;
  const last=handoff({...states[i],lean:0});
  assert(last.holding && !states[i+1].full);
  const x=waist.x+last.tray.x*waist.size/160;
  const y=waist.y+last.tray.y*waist.size/160;
  assert(Math.hypot(x-tray.x-tray.width/2,y-tray.y-25)<.5,'Rolls jumped at the handoff');
};
