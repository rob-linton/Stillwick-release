'use strict';
const assert=require('node:assert/strict');
const {frames,bridge,fps}=require('../residents/Delivery.json');
const {sample}=require('../residents/delivery.cjs');
const {delta}=require('../residents/path.cjs');
const visibility=require('../residents/occlusion.cjs');

// Compare the actual playback anchors, following the same shoe through
// a change in facing. Each step must keep at least one contact stationary.
function shoes(f){ return f.facing===1?[f.far,f.near]:[f.near,f.far]; }
const fixed=(a,b)=>a.x===b.x && a.y===b.y && a.size===b.size && a.facing===b.facing;
module.exports=function footwork(){
  const steps=[0,0], contacts=[0,0];
  const near=visibility().getContext('2d'),far=visibility(true).getContext('2d');
  for(const [x,y] of [[718,638],[740,596],[1029,552]]) {
    assert.equal(near.getImageData(x,y,1,1).data[3],255,'Masked on the near path');
    assert.equal(far.getImageData(x,y,1,1).data[3],0,'Missing depth mask');
  }
  for(let i=0;i<frames.length;i++){
    const j=(i+1)%frames.length, a=sample(i),b=sample(j), f=frames[i];
    const feet=shoes(f), next=shoes(frames[j]);
    assert(Math.abs(delta(a.yaw,b.yaw))<.33,'Sudden pivot at frame '+i);
    assert(feet.some((foot,k)=>fixed(foot,next[k])),'No stationary foot at frame '+i);
    for(const [k,foot] of feet.entries()){
      const before=a.feet[k],after=b.feet[k];
      if(before.planted && after.planted){
        assert(fixed(foot,next[k]),'Planted shoe slipped at frame '+i);
        if(a.walk>.9) contacts[k]++;
      }else if(!before.planted && after.planted) steps[k]++;
      if(!before.planted) continue;
      const {x,y}=foot;
      if(x>710 && x<911 && i/fps>=bridge.enter && i/fps<bridge.leave) {
        assert(y<644+.21*(x-710),'Shoe on near fence at frame '+i);
      }
      if(x>470 && x<540) assert(y<775||Math.abs(y-779)<6||Math.abs(y-799)<6||y>813,
        'Shoe on vertical face of stair');
      if(x>1225) assert(y>=918 && y<=938,'Shoe outside forge step');
      if(x<471) assert(y>751 && y<803,'Shoe in bakery furniture or retaining wall');
    }
  }
  assert(contacts.every(n=>n>400) && steps.every(n=>n>30));
  console.log('Shoe contacts verified across',frames.length,'frames including turns, steps and the bridge');
};
