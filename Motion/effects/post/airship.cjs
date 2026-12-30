'use strict';
const boat=require('./boat.cjs');
const {propeller}=require('./drive.cjs');
const {banner,vapour}=require('./wind.cjs');
const {line,ink,rivet}=require('./enamel.cjs');
const envelope=require('./envelope.cjs');

// The gondola lags the roll of the envelope. Both ends of each suspension
// line follow their own attachment, including the two rails behind the cabin.
module.exports=function airship(c,t,west){
  const sway=2.35*Math.sin(1.48*t-.45)+.62*Math.sin(2.62*t);
  const keel=92;
  c.save();
  c.lineCap=c.lineJoin='round';
  for(const [x,y,u,v] of [[-80,18,-42,-3],[-54,28,-31,3],[-20,38,-16,1],[39,32,24,1],[79,16,48,-5]]){
    line(c,x,y,u+sway,keel+v,2.65,ink);
    line(c,x-.25,y,u+sway-.25,keel+v,1.25,'#f7c769');
    rivet(c,u+sway,keel+v,2.8);
  }
  envelope(c,west);
  c.translate(sway,keel);
  c.scale(.83,.83);
  vapour(c,t);
  banner(c,t);
  propeller(c,t);
  boat(c,t);
  c.restore();
};
