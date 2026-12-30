'use strict';
const {profile,ease}=require('../../residents/apprentice/profile.cjs');
const {local,shape,fill,pen,oval,lit,edge,gradient}=require('../paint.cjs');

// Match the mouth registration of both face painters. The speaking
// shape opens downwards from the smile, clear of a moustache or glasses.
function mouth(c,p) {
  if(!p.voice) return;
  const {r,voice,round,yaw}=p;
  const broad=['baker','merchant','fisher'].includes(r.key);
  const soft=r.skirt||r.key==='child';
  const {mouth,turn}=profile(yaw);
  const x=soft?mouth-.54*ease(yaw,76,101):mouth;
  local(c,p.lean-.7,-r.chin-p.breath,p.pitch,()=>{
    c.scale(r.head*(broad?1.07:1),r.head);
    c.translate(x,soft?-6.1:-5.75);
    c.scale((round?.68:1)*(1-.38*turn),voice*(round?.8:1));
    shape(c,'M-3 -.2Q-.2 -.84 3 .14Q2.36 3.18 .04 2.87Q-2 2.79 -3 -.2Z','#6b2830','#57232a',.57);
    fill(c,'M-1.54 2.02Q-.1 1 1.33 2.08Q.14 3.2 -1.54 2.02Z','#fa8273');
    if(!round) fill(c,'M-2.51 -.12Q-.1 -.39 2.59 .17L2 .72L-1.92 .53Z','#ffefc8');
  });
}

// The cuff is the origin. Turn the palm towards the viewer, unfurl
// the fingers in sequence and part the thumb for a readable silhouette.
function palm(c,{x,y,angle},open) {
  local(c,x,y,angle,()=>{
    const thumb=3.2+2.4*open;
    const a=7.3+3.3*open,b=7.7+5.1*open,d=8+5.9*open,e=7.5+5.2*open;
    const skin=gradient(c,-4,-3,4,7,['#ffe1af','#ffb47c','#de7050']);
    shape(c,'M-4 -3L3 -4Q4 -2 4.5 1L'+(5.6+2*open)+' '+thumb+
      'q.7 2.7 -1.48 1.95L4.28 5.4L4.2 '+(e-1)+
      'q-.66 2.04 -2.07 .77L2 '+(d-1)+'q-.85 1.98 -2.23 .44L-.39 '+(b-.6)+
      'q-1.38 1.52 -2.14 -.48L-2.64 '+(a-.28)+'q-1.77 1.51 -2.1 -1.41Q-5.47 1 -4 -3Z',
      skin,edge,.83);
    pen(c,'M-2.65 '+a+'L-2.36 5.7M-.24 '+b+'L-.31 5.9M2 '+e+'L1.94 5.68','#a95031',.58);
    pen(c,'M4.4 5.31Q1.43 3.38 1.83 1.89M-2.98 2.44Q-.92 1.56 .19 2','#c96c41',.68);
    pen(c,'M-3.1 -.62L-3.02 .67M.78 6.04L.94 '+(d-1.42),lit,.82);
    oval(c,4.6,2.7,.7,.94,'#ffdda2');
  });
}
module.exports={mouth,palm};
