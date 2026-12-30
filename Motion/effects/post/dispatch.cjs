'use strict';
const sample=require('./path.cjs');
const airship=require('./airship.cjs');

// Seconds, envelope centre, scale and nose pitch on the 1942 × 809 grid.
// Keep the outward crossing continuous through the eastern movie seam.
// On the return the pilot flies higher over the orchard, further away.
const outward=[
  [-8,418,-156,.71,.15],[-4,476,-1,.78,.11],[0,560,63,.79,.018],
  [4,663,79,.72,.034],[8,777,103,.61,.062],[12,895,134,.55,.071],
  [16,1022,141,.57,-.011],[20,1142,116,.68,-.063],[24,1224,51,.79,-.102],
  [27,1270,-22,.8,-.13],[31,1337,-145,.74,-.16]
];
const homeward=[
  [40,1343,-130,.49,.13],[44,1273,51,.58,.092],[48,1159,121,.58,.046],
  [53,1006,135,.52,-.028],[58,855,89,.46,-.05],[63,688,52,.46,-.013],
  [67,563,46,.51,-.049],[70,486,3,.52,-.11],[73,433,-106,.46,-.135]
];
// Pass behind the mill, then climb clear of the moored postal balloon.
const western=[
  [6,1568,-138,.68,.13],[10,1496,1,.7,.112],[14,1402,51,.75,.081],
  [18,1314,100,.75,.029],[22,1226,103,.68,-.017],[26,1124,102,.58,-.024],
  [30,1030,82,.55,-.082],[33,986,36,.49,-.111],[37,955,-102,.4,-.14]
];

function position(time,panel){
  const west=panel==='West';
  const clock=west ? time%45 : (time+8)%90-8;
  const route=west ? western : clock<40 ? outward : homeward;
  if(clock<route[0][0] || clock>=route.at(-1)[0])return;
  const [x,y,size,pitch]=sample(route,clock);
  const direction=route===outward ? 1 : -1;
  const t=clock-route[0][0];
  return {x,y:y+size*(2.1*Math.sin(t*1.32)+.71*Math.sin(t*2.5)),
    pitch:pitch+.013*Math.sin(1.32*t+.87),size,direction,t};
}

function dispatch(c,time,panel){
  const p=position(time,panel);
  if(!p)return;
  c.save();
  c.translate(p.x,p.y);
  c.scale(p.size*p.direction,p.size);
  c.rotate(p.pitch);
  airship(c,p.t,panel==='West');
  c.restore();
}
module.exports={position,dispatch};
