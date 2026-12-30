'use strict';
const {shape,pen,rod,line,oval,local,ink,gradient,dye,lit,flower,rivet}=require('../paint.cjs');
const {gold,teal,bronze,hub}=require('../../effects/brass.cjs');

// A folding counter with a short indigo noren and a copper water boiler.
// The raised kettle and brazier sit clear of the tray on the lower shelf.
module.exports=function teaStand(c,i) {
  rod(c,45,-83,105,-4,5.2,'#783b2a');
  rod(c,104,-83,45,-4,5.2,'#a45233');
  for(const x of [45,103]) {
    rod(c,x,-90,x,-4,6.5,gradient(c,x-4,0,x+4,0,bronze));
    rod(c,x-5,-3,x+5,-3,4.3,'#563141');
    rivet(c,x,-8,2);
  }
  hub(c,75,-43,4.7);
  shape(c,'M37 -88H111V-54Q104 -50 94 -53V-81L91 -54Q80 -48 73 -51L72 -77L69 -51Q56 -49 51 -53L50 -74L48 -55Q42 -53 37 -56Z',
    gradient(c,37,-91,111,-40,dye.indigo));
  pen(c,'M39 -59L46 -58M53 -56L67 -54M76 -54L89 -56M96 -56L109 -57',lit,1.35);
  for(const x of [60,82,102]) flower(c,x,-67,x===82?6:4.5,'#ffddac');
  shape(c,'M37 -99H109L115 -93L113 -88Q77 -84 30 -88L29 -93Z',
    gradient(c,29,-99,30,-85,dye.russet));
  pen(c,'M31 -92Q74 -88 113 -92',lit,1.4);
  shape(c,'M76 -99L73 -113H111L108 -99Z',gradient(c,73,0,111,0,teal));
  for(const x of [81,89,97,105]) {
    rod(c,x,-108,x,-104,2.3,'#f77a32');
    oval(c,x,-105,1,1.2+.42*Math.sin(i*.31+x),lit);
  }
  rod(c,72,-113,112,-113,3.3,'#ffbb64');
  local(c,93,-125,0,()=>{
    pen(c,'M-11 -5C-19 -45 18 -45 13 -5',ink,5.3);
    pen(c,'M-11 -5C-19 -45 18 -45 13 -5','#cd6c34',2.6);
    pen(c,'M-9 -28Q0 -36 10 -28','#58332f',4.3);
    pen(c,'M-9 -29Q0 -37 10 -29',lit,1.1);
    shape(c,'M-11 5Q-19 4 -25 -10L-30 -14L-22 -15Q-17 -9 -11 -9Z',gradient(c,-25,-12,-12,1,bronze));
    oval(c,-26,-15,4.8,1.1,ink,-.12);
    shape(c,'M-13 -10Q-24 2 -11 10Q0 13 12 10Q22 0 12 -10Z',gradient(c,-14,-8,15,9,bronze));
    pen(c,'M-17 -3Q0 2 16 -3M-13 7Q0 10 14 7','#ffc96d',1.2);
    shape(c,'M-15 -10Q0 -22 15 -10L14 -8Q0 -6 -14 -8Z',gradient(c,-14,0,14,0,gold));
    rivet(c,0,-16,3.3);
    flower(c,-3,3,4.6,'#ffd080');
  });
};
