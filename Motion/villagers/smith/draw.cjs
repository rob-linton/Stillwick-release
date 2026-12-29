'use strict';
const {pose}=require('./pose.cjs');
const {stance,coat}=require('./coat.cjs');
const portrait=require('./smith-face.cjs');
const arm=require('./arms.cjs');
const tools=require('./tools.cjs');
const traveller=require('./traveller.cjs');
const passage=require('./passage.cjs');

function draw(c,action,frame) {
  const p=pose(action,frame);
  c.save();
  c.lineJoin='round';
  c.lineCap='round';
  if(['walk','stand','turn'].includes(action)) {
    traveller(c,action,frame);
    c.restore();
    return;
  }
  if(action==='vacant'||action==='depart'&&frame>0||action==='arrive'&&frame<35) {
    passage(c,action,frame);
    c.restore();
    return;
  }
  stance(c,p);
  arm.upper(c,p.far,p.lead,1);
  coat(c,p);
  portrait(c,p);
  arm.upper(c,p.near,p.back,-1);
  arm.fore(c,p.back,p.tool,1);
  arm.fore(c,p.lead,p.wrist,-1);
  const collecting=p.take && p.t>=7 && p.t<57;
  if(collecting) arm.collect(c,p);
  tools.block(c);
  tools.pin(c,p);
  tools.tongs(c,p);
  arm.grip(c,p.tool,-.26);
  tools.hammer(c,p);
  if(p.wave>.36) arm.palm(c,p);
  else if(!collecting) arm.grip(c,p.wrist,p.swing);
  tools.spark(c,p);
  c.restore();
}
module.exports=draw;
