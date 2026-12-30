'use strict';
const {local,rod,disk,rivet,line,ink,lit,wash,dye}=require('../../neighbours/paint.cjs');
const {ease,beat}=require('../../neighbours/pose.cjs');
module.exports=function clockmaker(p,i) {
  const adjust=ease(i,12,17)+.6*ease(i,18,22);
  const rock=beat(i,11,14,14,17)+beat(i,17,20,21,24);
  const far={x:30,y:-14},near={x:12,y:-28+3.2*rock};
  function base(c) {
    local(c,4,-15,0,()=>{
      disk(c,0,-14,3.6,dye.gold[1]);
      disk(c,0,-14,1.94,dye.umber[2]);
      disk(c,0,0,12.6,wash(c,'gold',12,-12,20));
      disk(c,0,0,9.8,wash(c,'ivory',10,-10));
      for(let n=0;n<12;n++) {
        const a=n*Math.PI/6;
        line(c,7.1*Math.cos(a),7.1*Math.sin(a),8.6*Math.cos(a),8.6*Math.sin(a),1,ink);
      }
      local(c,0,0,2.76*adjust,()=>line(c,0,0,0,-7,1.24,dye.scarlet[2]));
      line(c,0,0,4,-2,1.49,ink);
      rivet(c,0,0,1.63);
    });
  }
  function tool(c) {
    local(c,4,0,-.055-.17*rock,()=>{
      rod(c,0,0,18,0,1.33,lit);
      rod(c,-6,0,5,0,4.14,dye.pine[1]);
      rivet(c,6,0,2.46);
    });
  }
  return {near,far,base,tool};
};
