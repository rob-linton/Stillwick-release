'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {local,shape,pen,dye,rod,rivet,gradient,flower,oval,ink,lit}=require('../paint.cjs');
const {fade,steam}=require('../jobs/kitchen.cjs');
const {density}=require('../bake.cjs');

function leg(c) {
  shape(c,'M-5 -38H4L3 -32Q7 -30 3 -26L1 -17L2 -7Q7 -3 1 -1H-6Q-8 -4 -5 -7L-5 -24Q-9 -30 -4 -32Z',
    gradient(c,-7,-32,3,-30,dye.umber));
  pen(c,'M-5 -29Q-2 -33 2 -30M-3 -24V-14M-5 -4L-4 -6','#ffb460',1.04);
  for(const y of [-26,-8]) rod(c,-5,y,2,y,2,'#d77a33');
}

// Paint the varnish, cushion and carved stretcher as one layer. A single
// exposure ramp keeps the legs from showing through the inlay as it fades.
function stool() {
  const layer=createCanvas(60*density,60*density),c=layer.getContext('2d');
  c.scale(density,density); c.translate(30,60); c.lineCap=c.lineJoin='round';
  rod(c,-19,-16,19,-16,4.35,'#8c412b');
  pen(c,'M-19 -17H19','#e3a055',1.05);
  for(const side of [-1,1]) local(c,side*18,0,0,()=>{c.scale(-side,1); leg(c);});
  shape(c,'M-20 -38H20L19 -28Q11 -35 5 -27Q0 -22 -5 -27Q-10 -35 -19 -28Z',
    gradient(c,-17,-36,17,-30,dye.russet));
  pen(c,'M-15 -31Q-9 -35 -4 -29Q0 -25 4 -29Q8 -35 15 -31','#ffc264',1.34);
  rivet(c,0,-31,2.33);
  shape(c,'M-26 -43Q0 -46 26 -43L25 -38Q0 -35 -25 -38Z',gradient(c,-16,-43,17,-38,dye.umber));
  pen(c,'M-23 -40Q0 -38 23 -40','#ffd977',1.25);
  shape(c,'M-25 -43Q-27 -52 -15 -52H15Q27 -51 25 -43Q0 -40 -25 -43Z',
    gradient(c,-18,-53,20,-40,dye.scarlet));
  pen(c,'M-23 -45Q0 -43 23 -45M-22 -49Q-21 -51 -13 -51','#ffdc7a',1.15);
  for(const x of [-19,-8,8,19]) rivet(c,x,-39,1.3);
  return layer;
}
const chair=stool();
function seat(c,p) {
  fade(c,p.chair,()=>c.drawImage(chair,-46,-60,60,60));
}

// Rim at (0,0), foot at y=13. The same rim coordinate drives the hand
// grips, the steam and the final point of contact at the profile's lips.
function porcelain(c,key,tip) {
  const glaze={baker:'jade',fisher:'jade',fruit:'navy',tea:'jade',post:'navy',elder:'plum'}[key];
  shape(c,'M-5 9H5L5 12Q0 14 -5 12Z',dye[glaze][2],ink,.86);
  shape(c,'M-10 0Q-9 12 0 11Q9 12 10 0Z',gradient(c,-8,0,9,5,
    ['#f9efc6','#fffbdf','#d7f0e2','#8b9ba9']),ink,1.13);
  pen(c,'M-8 4Q0 7 8 4M-6 8Q0 11 6 8',dye[glaze][2],1.36);
  oval(c,2,6.7,3.44,3.52,dye[glaze][1]);
  flower(c,2,6.7,2.54,lit);
  oval(c,0,0,10.54,3.13,ink);
  oval(c,0,0,9.62,2.45,lit);
  oval(c,0,.34,8.38,1.95,'#874327');
  oval(c,-2.4*tip,.68,7.62-2.4*tip,1.35,'#ee8d2d',.1*tip);
  pen(c,'M-4 .67L-.45 .28',lit,1.12);
  pen(c,'M-7 3L-6 5','#fffdec',1.1);
}
function cup(c,p) {
  const {x,y,angle}=p.cup;
  fade(c,p.serve,()=>{
    steam(c,x,y-2,p.curl,.78-.51*p.sip,.59);
    local(c,x,y,angle,()=>porcelain(c,p.r.key,-angle*1.9));
  });
}
module.exports={cup,seat};
