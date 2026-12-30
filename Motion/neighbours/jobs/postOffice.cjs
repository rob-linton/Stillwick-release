'use strict';
const {local,shape,pen,rod,rivet,line,gradient,disk,lit,ink,dye,gold,brass}=require('../paint.cjs');
const {hub}=require('../../effects/brass.cjs');
const {counter}=require('./tradingDesk.cjs');
const {letter}=require('../street.cjs');

function envelope(c,point,cancelled) {
  local(c,point.x,point.y,point.angle,()=>{
    letter(c,{sway:0,work:0});
    if(cancelled) local(c,8,-9,-.15,()=>{
      disk(c,0,0,3.7,null,'#315874',1.3);
      pen(c,'M-5 -2H1M-8 0H1M-6 2H0','#315874',.91);
    });
  });
}

// The scarlet box raises its wing when the dispatch slot takes a letter.
function station(c,flag) {
  counter(c,'navy');
  const red=gradient(c,73,-62,108,-58,dye.scarlet);
  shape(c,'M75 -61Q94 -76 110 -61V-6H75Z',red);
  shape(c,'M73 -56Q76 -72 92 -72Q109 -72 113 -56Z',red);
  rod(c,73,-56,113,-56,2.3,gold);
  pen(c,'M79 -61Q83 -68 92 -68M78 -51V-10',lit,1.46);
  shape(c,'M75 -48H102V-35H75Z',ink,brass,1.54);
  shape(c,'M82 -29H105V-12H82Z',gradient(c,81,-29,105,-12,dye.scarlet),gold,1);
  pen(c,'M85 -25L94 -19L102 -25M93 -18V-15',lit,2);
  disk(c,93.5,-66,2.55,gold);
  rod(c,76,-6,109,-6,2.9,brass);
  local(c,97,-56,1.58+1.56*flag,()=>{
    rod(c,0,0,0,26,2.2,gold);
    shape(c,'M0 12L-16 15L-11 20L-17 24L0 27Z',gradient(c,-14,12,0,28,dye.azure));
    pen(c,'M-10 16L-3 19L-9 23',lit,1.45);
    hub(c,0,0,4.31);
  });
}

// A long stem couples the operator's hand to the cancellation die.
// The return spring compresses by the same amount as the stroke.
function press(c,down) {
  const y=-38+21*down;
  const metal=gradient(c,53,0,65,0,dye.gold);
  shape(c,'M69 -4V-44H52V-49H73V-4Z',gradient(c,65,0,73,0,dye.pine));
  line(c,69,-46,69,-7,1.35,lit);
  for(let n=0;n<5;n++) {
    const k=y-31+(-49-y+31)*n/5;
    rod(c,55,k,63,k-1,1.03,gold);
  }
  rod(c,59,y-34,59,y-3,4,metal);
  shape(c,'M52 -49H66V-43H52Z',metal);
  rivet(c,69,-46,2.48);
  local(c,59,y,0,()=>{
    shape(c,'M-3 -9H3L7 -2V1H-7V-2Z',metal);
    line(c,-6,0,6,0,2,ink);
    rod(c,0,-34,-14,-34,3.3,brass);
    rod(c,-16,-34,-7,-34,5,'#d4472d');
    line(c,-15,-36,-10,-36,.84,lit);
    rivet(c,0,-34,2.4);
  });
}
module.exports={envelope,station,press};
