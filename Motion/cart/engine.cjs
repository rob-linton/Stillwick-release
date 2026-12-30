'use strict';
const {shape,fill,pen,line,gradient,rod,disk,oval,local,rivet,ink,lit,dye}=require('../neighbours/paint.cjs');
const {wheel,arc,hub,TAU}=require('../effects/brass.cjs');
const brass=['#a24a25','#fda342','#fff2ab','#e68932','#753127'];
const wash=(c,x,y,u,v,key)=>gradient(c,x,y,u,v,dye[key]);

// A little self-driving tea kettle. The travelling insignia is the
// same ginkgo leaf that's painted on the town's shop curtains.
function ginkgo(c,x,y,r) {
  local(c,x,y,-.13,()=>{
    c.scale(r,r);
    shape(c,'M0 0L-1 -.29Q-.86 -1.28 -.15 -1.06L0 -.72L.15 -1.06Q.95 -1.21 1 -.28L0 0Z',
      gradient(c,-.1,-1.1,0,.18,brass),ink,.059);
    pen(c,'M0 0Q-.4 -.5 -.7 -.7M0 0Q-.15 -.69 -.38 -.93M0 0Q.12 -.6 .43 -.92M0 0Q.4 -.57 .69 -.69M0 0L.05 .36',
      lit,.075);
  });
}

function chassis(c) {
  // Far running gear seen through the open spokes.
  for(const x of [-65,65]) {
    disk(c,x+7,-39,31.7,wash(c,x,-66,x,-16,'umber'),ink,2);
    arc(c,x+7,-39,25.5,0,TAU,3.2,'#be6033');
    disk(c,x+7,-39,21,'#322230');
  }
  shape(c,'M-101 -53L-39 -33H50L106 -51V-66H-104Z',wash(c,-7,-68,3,-29,'pine'));
  for(const x of [-36,29]) {
    rod(c,x,-47,x+7,-32,5.4,'#d99543');
    rivet(c,x+7,-32,3);
  }
  shape(c,'M-112 -49L-122 -50V-58H116V-49H108L93 -40H-93Z',gradient(c,0,-59,0,-40,brass));
  pen(c,'M-114 -55H113M-48 -47H48',lit,1);
  for(let x=-97;x<115;x+=17) rivet(c,x,-51,2.1);
  local(c,-9,-43,0,()=>{c.scale(.63,.63);wheel(c,0,0,14,.14,6);});
  // Horn and pilot over the front axle.
  shape(c,'M-105 -64L-124 -33L-121 -28L-96 -41Z',wash(c,-112,-61,-104,-35,'scarlet'));
  for(let n=0;n<3;n++) pen(c,'M'+(-111+5*n)+' -50l-9 16','#f2b350',1.3);
  // The bed is open at the back to take separate harvests.
  shape(c,'M-14 -112H96L108 -99V-61L-10 -60Z',wash(c,41,-117,38,-56,'umber'));
  for(let i=0;i<3;i++) pen(c,'M-10 '+(-107+i*14)+'h109','#cf8652',2);
  for(const x of [-8,92]) rod(c,x,-112,x,-66,4,'#eba44a');
  shape(c,'M-23 -86H111V-58H-23Z',wash(c,0,-90,0,-56,'russet'));
  rod(c,-17,-85,111,-85,4,'#ed9a49');
}

function boiler(c) {
  // Copper stack and fluted lip, opening centred at (-92, -149).
  shape(c,'M-101 -142H-83L-82 -101H-102Z',gradient(c,-103,-127,-82,-127,brass));
  shape(c,'M-107 -149Q-106 -145 -101 -143H-83L-78 -149Z',gradient(c,-107,-147,-77,-147,brass));
  oval(c,-92,-149,14.4,2.9,ink);
  oval(c,-92,-149,10.9,1.69,'#803330');
  for(const y of [-139,-122,-115]) rod(c,-103,y,-81,y,2.9,'#e79e39');
  // Porcelain pressure cylinder.
  shape(c,'M-114 -58V-85Q-111 -111 -95 -111H-52V-56Z',
    gradient(c,-94,-109,-95,-52,['#ffeb90','#e47331','#b23b22','#81252a','#522330']));
  pen(c,'M-109 -96Q-103 -107 -94 -107H-65',lit,2.1);
  for(const x of [-97,-77]) {
    shape(c,'M'+x+' -111h7v53h-7Z',gradient(c,x,-109,x,-57,brass));
    for(let y=-104;y<-57;y+=14) rivet(c,x+3.3,y,1.55);
  }
  for(const y of [-89,-82,-75]) rod(c,-106,y,-99,y,1.9,'#573035');
  // Scaled milky-blue inspection glass.
  disk(c,-86,-85,9.9,wash(c,-94,-91,-80,-75,'gold'));
  disk(c,-86,-85,7.1,wash(c,-92,-89,-81,-79,'jade'));
  line(c,-86,-85,-83,-89,1.45,lit);
  rivet(c,-86,-85,2);
  oval(c,-89,-87,1.2,2.3,lit,.61);
  rod(c,-113,-83,-113,-98,4,'#ef9936');
  disk(c,-114,-86,9.3,gradient(c,-117,-96,-111,-78,brass));
  disk(c,-114,-86,6.8,'#ffeb68',ink,1.1);
  disk(c,-115,-87,4.12,'#fffde5',null);
  pen(c,'M-122 -91Q-115 -102 -106 -91','#fed65f',2.43);
}

function cab(c) {
  const brassLine='M-70 -126H-23V-80H-70Z';
  shape(c,brassLine,wash(c,-72,-119,-15,-69,'pine'),ink,2);
  shape(c,'M-66 -123H-25V-99Q-46 -106 -66 -94Z',
    gradient(c,-62,-123,-37,-87,['#102959','#0e5b7d','#60c2bd','#ffecaa']),'#fdba54',1.59);
  fill(c,'M-61 -121H-55L-64 -109V-116ZM-49 -121H-36L-56 -100L-64 -99V-104Z','#c9fff899');
  for(const x of [-69,-46,-22]) {
    rod(c,x,-130,x,-88,3.1,'#db813d');
    line(c,x-.65,-128,x-.65,-90,1,lit);
  }
  shape(c,'M-69 -97Q-52 -104 -18 -99L-14 -57H-68Z',wash(c,-67,-103,-26,-53,'jade'),ink,2);
  pen(c,'M-65 -95Q-49 -101 -23 -96L-21 -70H-43','#f9ad41',2);
  ginkgo(c,-42,-76,15);
  rivet(c,-59,-89,2.41);
  // A curved roof with raised ends, ridge finials and glazed tiles.
  shape(c,'M-78 -139Q-62 -134 -51 -150Q-43 -154 -35 -150Q-22 -134 -10 -140Q-14 -124 -40 -129Q-67 -122 -78 -139Z',
    wash(c,-48,-150,-45,-122,'navy'),ink,2);
  for(const x of [-30,-23,-16,-9,0,9,16,23]) {
    pen(c,'M'+(-43+x*.21)+' -148q'+(x*.1)+' 8 '+(x*.91)+' 15','#76baca',1.55);
  }
  pen(c,'M-78 -137Q-71 -122 -42 -130Q-22 -124 -10 -137',ink,5.14);
  pen(c,'M-78 -137Q-71 -122 -42 -130Q-22 -124 -10 -137','#f7a631',2.93);
  pen(c,'M-77 -138Q-70 -123 -42 -131Q-22 -125 -11 -138',lit,.89);
  for(const [x,y,r] of [[-78,-139,2.73],[-10,-139,2.73],[-43,-154,3.93]]) rivet(c,x,y,r);
  shape(c,'M-42 -98L-28 -94V-84L-44 -90Z','#24182b12',null);
}

function bed(c) {
  for(let j=0;j<3;j++) {
    const y=-91+j*11;
    local(c,0,y,-.016,()=>{
      shape(c,'M-19 0H111L110 10H-19Z',gradient(c,0,-4,0,10,['#ffca67','#cc7533','#8c4223']));
      line(c,-16,1,109,1,.92,'#ffdc88');
      pen(c,'M-8 3Q14 8 36 5M56 8Q61 4 67 6T103 5','#783122a8',.94);
      oval(c,29+j*17,4.9,5.1,1.62,'#7e2c2e80');
    });
  }
  for(const x of [-16,11,78,104]) {
    shape(c,'M'+(x-3)+' -96v38h7v-38Z',gradient(c,x-3,-90,x+4,-90,brass));
    rivet(c,x,-91,1.9); rivet(c,x,-65,1.9);
  }
  rod(c,-20,-93,113,-93,3.4,dye.gold[1]);
  shape(c,'M25 -96L64 -96L64 -70Q47 -58 25 -70Z',wash(c,41,-93,45,-68,'scarlet'),ink,1.83);
  pen(c,'M29 -94V-73Q47 -63 60 -73V-94','#ffbc51',1.52);
  ginkgo(c,45,-74,15);
  for(const x of [29,60]) rivet(c,x,-93,2.2);
  for(const x of [-65,65]) {
    arc(c,x,-35,39,3.86,5.68,6.71,ink);
    arc(c,x,-35,39,3.86,5.68,4.43,'#c93628');
    arc(c,x,-35,40.3,3.86,5.68,1.33,'#ffca62');
  }
}

function spoke(c) {
  // Rim contact radius is exactly 35. The wheel angle is integrated
  // from distance along the road, with both hubs on the same axle line.
  for(let i=0;i<10;i++) local(c,0,0,i*TAU/10,()=>{
    rod(c,0,-30,0,-7,3.45,'#d9893e');
    line(c,-.9,-29,-.9,-7,.88,'#ffd477');
  });
  arc(c,0,0,30.9,0,TAU,8.2,ink);
  arc(c,0,0,31.44,0,TAU,4.69,'#533533');
  arc(c,0,0,28.53,0,TAU,3.41,'#bd6030');
  arc(c,0,0,27,0,TAU,1.44,'#ffd263');
  for(let i=0;i<10;i++) rivet(c,30*Math.cos(i*TAU/10),30*Math.sin(i*TAU/10),1.79);
  hub(c,0,0,11);
  disk(c,0,0,5.8,'#201728');
}

function collar(c) {
  shape(c,'M-4 -9H4L2 -4V5L4 9H-4L-2 4V-4Z',gradient(c,-4,-7,4,-7,brass));
  disk(c,0,0,5.64,wash(c,-4,-5,3,4,'scarlet'));
  rivet(c,0,0,3.52);
}

module.exports={engine(c){chassis(c);boiler(c);cab(c);},bed,spoke,collar};
