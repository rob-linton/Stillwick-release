'use strict';
const {collarHeight,shoulderRise}=require('./proportions.cjs');
const {coat,kerchief,tails}=require('./costume.cjs');
const {freeArm,deliveryArm}=require('./arms.cjs');
const {shape}=require('./paint.cjs');

// A full stride begins with her right heel down. The shoulders oppose
// the hips and the loaded side stays a little lower. Positive effort
// pitches the torso uphill. Negative effort brakes it on the descent.
function balance({
  view,phase=0,walk=0,reach=0,adjust=0,full=false,across,depth,direction=1,
  swing=direction*walk*Math.cos(2*Math.PI*phase),effort=0,twist=0,breeze=0
}) {
  const t=2*Math.PI*phase;
  const weight=full?1-reach:0;
  const yaw=.135*swing+.13*twist;
  const side=depth*Math.cos(yaw)+across*Math.sin(yaw);
  const advance=across*Math.cos(yaw)-depth*Math.sin(yaw);
  const tilt=.023*swing+.014*walk*direction*Math.sin(t)+direction*(.021*weight-.023*adjust);
  const bend=.175*reach+.019*adjust+walk*(.022+.014*weight+.065*effort+.009*Math.sin(2*t-.85));
  const lean=bend*across+tilt*depth;
  return {view,t,walk,reach,adjust,full,weight,across,depth,direction,effort,twist,breeze,side,advance,lean};
}

// The head is a separate drawing. Its chin follows the rolled collar even
// as the apprentice turns her head or leans in to offer the basket.
function neck(pose) {
  const {lean,across}=balance(pose);
  const x=.9*across, y=-collarHeight;
  return {x:x*Math.cos(lean)-y*Math.sin(lean),y:x*Math.sin(lean)+y*Math.cos(lean)};
}

// Roll the sleeve around the silhouette over a range of headings. The
// shoulder can still be behind the coat as the forearm clears the seam.
function sleeve(c,motion,hand,draw,front) {
  const {advance,depth}=motion;
  const visible=hand*advance+.68*depth;
  if (!front) {
    if (visible<.42) draw(c,motion);
    return;
  }
  if (visible<=-.42) return;
  c.save();
  if (visible<.42) {
    const edge=-Math.sign(hand*depth);
    const seam=-visible*81;
    c.beginPath();
    c.moveTo(80*edge,-55);
    c.lineTo((seam+1)*edge,-55);
    c.bezierCurveTo((seam-6)*edge,-26,(seam+3)*edge,-9,(seam-3)*edge,13);
    c.lineTo(seam*edge,64);
    c.lineTo(80*edge,64);
    c.clip();
  }
  draw(c,motion);
  c.restore();
}

function upper(c,pose) {
  c.save();
  // At the axis of a turn the same lapel and grip must face the camera
  // from either local coordinate system.
  if (pose.across<.001 && pose.direction<0) {
    c.scale(-1,1);
    pose={...pose,direction:1,twist:-(pose.twist||0),swing:pose.swing==null?undefined:-pose.swing};
  }
  const motion=balance(pose);
  const {view,direction,depth,lean}=motion;
  const back=view==='back'||view==='away';

  c.rotate(lean);
  if (depth>=0) tails(c,motion);
  sleeve(c,motion,-direction,freeArm,false);
  sleeve(c,motion,direction,deliveryArm,false);
  coat(c,back,motion);
  c.save();c.translate(0,-shoulderRise);
  shape(c,'M-5 -50 L5 -50 L6 -39 L-7 -38Z','#d98453');
  c.restore();
  sleeve(c,motion,-direction,freeArm,true);
  kerchief(c,motion);
  if (depth<0) tails(c,motion);
  sleeve(c,motion,direction,deliveryArm,true);
  c.restore();
}
module.exports=upper;
module.exports.neck=neck;
