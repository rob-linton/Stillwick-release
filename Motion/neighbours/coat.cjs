'use strict';
const {shape,fill,pen,local,flower,wash,dye,rod,rivet,ink,lit}=require('./paint.cjs');
const details=require('./trims.cjs');

// Let the hem brush the advancing knee. Rear panels drag a fraction of a
// beat behind the body. Lengths are from hip to hem, in local coordinates.
function skirt(c,p,length,cloth) {
  const {r,side}=p;
  const swing=Math.abs(p.swing), flare=(p.walk?3+4*swing:1)*side;
  local(c,0,-10,0,()=>{
    c.transform((r.width+3)/18,0,-p.hem*.006,(length+10)/73,0,0);
    shape(c,'M-14 0Q-17 19 -22 49L-26 67Q-11 76 10 72L24 71Q23 58 20 44Q20 18 14 0Z',
      wash(c,cloth,22,17,39));
    fill(c,'M-14 0Q-12 19 -23 66L-12 69L-6 25L-5 62L2 66Q0 31 7 24L9 71L22 70L14 0Z',
      dye[cloth][3]+'82');
    shape(c,'M-6 0Q-5 27 -9 70Q-4 72 5 71L10 18L8 0Z',wash(c,cloth,12,21,29),null);
    pen(c,'M-18 59Q-10 34 -10 13M-4 55L-3 44M17 52L15 26',dye[cloth][0],1.18);
    pen(c,'M-22 65Q-6 71 22 67',dye[r.trim][0],1.46);
    pen(c,'M-22 62Q-7 68 21 64',dye[r.trim][1],.78);
    for(const x of [-15,5,14]) flower(c,x,56+.3*x,3+.08*x,dye[r.trim][0]);
    if(flare>0) {
      c.translate(12,10); c.scale(.83+flare*.05,.94);
      shape(c,'M-1 0C2 17 16 27 14 43L17 58L4 62Q4 42 -4 25',
        wash(c,cloth,12,11,22),null);
      pen(c,'M5 15Q16 28 14 43L17 58L4 62',ink,1.05);
      pen(c,'M6 58L15 55',dye[r.trim][0],1.24);
    }
  });
}

function peplum(c,p) {
  const {r}=p;
  const length={post:20,merchant:38,fisher:24,child:13,baker:12}[r.key]||19;
  local(c,0,-9,.008*p.hem,()=>{
    c.scale((r.width+4)/20,length/26);
    shape(c,'M-15 -2Q-14 5 -21 24Q-2 31 22 23L15 -2Z',wash(c,r.top,21));
    pen(c,'M-17 21Q-1 27 19 20',dye[r.trim][0],1.4);
    fill(c,'M-15 -1L-20 22L-9 25L-7 8Q-1 21 6 22L0 6L16 12L14 -1Z',dye[r.top][3]+'80');
    pen(c,'M-14 20L-12 10M16 15L13 7',dye[r.top][0],1.35);
  });
}
module.exports=function coat(c,p) {
  const {r}=p;
  if(r.skirt) (p.drape||skirt)(c,p,r.skirt,r.bottom);
  if(!r.skirt||r.key==='elder') peplum(c,p);
  c.save();
  c.transform((r.width+3*p.front)/16,0,-p.lean/52,(r.chin-9+p.breath)/51,0,0);
  shape(c,'M-7 -48L-7 -65L6 -65L8 -49Q3 -38 -7 -48Z',wash(c,'russet',7,-60));
  shape(c,'M-7 -52Q-20 -51 -17 -38L-13 -22L-16 -15L-14 -6L15 -6L14 -11L17 -15L14 -21Q22 -37 15 -46L7 -52Z',
    wash(c,r.top,17,-43,26));
  fill(c,'M-17 -41Q-7 -26 10 -27L-3 -22Q4 -18 14 -18L11 -14L-12 -11L-13 -17L-9 -20Z',dye[r.top][3]+'7f');
  pen(c,'M-14 -43Q-15 -48 -9 -48M-13 -16Q-9 -17 -5 -14M13 -23L8 -21',dye[r.top][0],1.58);
  // Crossing lapels on work robes, buttons on tailored coats.
  const x=p.side*12;
  if(['fruit','fisher','elder','tea'].includes(r.key)) {
    c.save(); c.translate(x*.4,0);
    shape(c,'M-12 -48L-5 -53L14 -29L10 -22Z',wash(c,'ivory',11,-48));
    shape(c,'M9 -51L12 -47L-7 -14L-13 -15Z',wash(c,r.trim,10,-45));
    pen(c,'M9 -48L-10 -16',lit,1.18);
    c.restore();
  } else {
    for(const y of [-40,-31,-22]) rivet(c,x,y,1.9);
    rod(c,x+2,-42,x+2,-15,.9,dye[r.trim][1],dye[r.top][2]);
  }
  details(c,p);
  c.restore();
};
