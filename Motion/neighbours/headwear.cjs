'use strict';
const {shape,fill,pen,local,rod,rivet,ink,lit,wash,dye,line}=require('./paint.cjs');

// Theatre silhouettes remain legible even at the far end of the street.
function toque(c) {
  shape(c,'M-16 -20Q-18 -24 -18 -28C-26 -29 -21 -42 -11 -39Q-6 -48 4 -42Q15 -44 16 -37Q25 -33 17 -27L16 -22Z',
    wash(c,'ivory',19,-37),ink,1.19);
  fill(c,'M-18 -28Q-15 -25 -12 -27L-15 -34Q-9 -27 -6 -28L-6 -40Q-1 -26 2 -27Q10 -27 10 -37Q11 -31 9 -28Q15 -28 19 -34L17 -23H-16Z','#c07f5860');
  shape(c,'M-17 -25Q-3 -30 17 -26L17 -21Q2 -24 -16 -19Z',wash(c,'ivory',16,-27));
  pen(c,'M-16 -23Q2 -27 15 -24','#b16746',.82);
  pen(c,'M-17 -34Q-15 -38 -10 -37M-6 -39Q-4 -43 1 -41','#fffef5',1.64);
}
function postal(c,f) {
  shape(c,'M-15 -21L-19 -26Q-25 -33 -13 -36Q-5 -40 7 -38Q23 -37 18 -29L14 -23Z',wash(c,'navy',18,-37));
  pen(c,'M-17 -31Q-3 -39 14 -34',dye.azure[0],1.32);
  shape(c,'M-16 -27Q0 -31 17 -28L16 -23Q-1 -25 -16 -20Z',wash(c,'scarlet',18,-29));
  shape(c,'M-14 -22Q3 -27 16 -24L'+(17+6*f)+' -21Q8 -22 -13 -19Z',wash(c,'navy',18,-26));
  pen(c,'M-8 -20Q4 -23 '+(15+4*f)+' -21',lit,1.13);
  local(c,11.8*f,-27,-.08,()=>{
    c.scale(1-.3*f,1);
    shape(c,'M-8 -3L-2 -1L0 -3L3 -1L8 -3L5 1L0 3L-4 1Z','#ffc74b',ink,.82);
    rivet(c,0,0,2.39);
  });
}
function straw(c) {
  shape(c,'M-18 -17L-17 -25Q-1 -32 16 -26L16 -20Q-1 -25 -18 -17Z',wash(c,'jade',17,-25));
  shape(c,'M-30 -18Q-28 -23 -6 -38Q0 -42 6 -38Q15 -34 30 -21Q19 -23 7 -22Q-9 -22 -30 -18Z',
    wash(c,'gold',30,-39));
  for(let k=-4;k<=4;k++) line(c,k*.8,-38,k*5.89,-23+.5*Math.abs(k),.84,'#81402c');
  pen(c,'M-16 -30Q1 -36 14 -31M-20 -26Q1 -31 22 -27','#ffed97',1.12);
  pen(c,'M-28 -21Q-10 -27 28 -23','#754333',1.56);
  pen(c,'M-25 -20Q-4 -24 23 -22','#fff2b6',1.15);
  rod(c,-3,-38,3,-38,3,'#675030');
}
function turban(c) {
  shape(c,'M-17 -20Q-24 -25 -16 -34Q-9 -42 1 -38Q18 -42 19 -29L15 -21Q-1 -27 -17 -20Z',wash(c,'gold',17,-38));
  fill(c,'M-15 -25L-8 -26Q-13 -28 -14 -35Q-6 -28 0 -30L15 -35Q9 -30 5 -30L11 -23Z','#b03722');
  pen(c,'M-17 -23Q5 -29 12 -35M-11 -35Q-2 -32 4 -33',lit,1.39);
  local(c,7,-29,.31,()=>{
    shape(c,'M0 -6L5 0L0 6L-5 0Z',wash(c,'pine',5),ink,.96);
    rivet(c,0,0,2.61);
  });
}
module.exports=function hat(c,key,f) {
  const draw={baker:toque,post:postal,fisher:straw,merchant:turban}[key];
  if(draw) draw(c,f);
};
