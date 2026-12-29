'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const ponytail=require('./apprentice/ponytail.cjs');
const {motion,still}=require('./hair-motion.cjs');
const {ease}=require('./apprentice/profile.cjs');

// At the back the hair lies over the coat. Moving into profile, the
// shoulder and the two ends of the scarf pass in front. Cut those shapes
// from the hair during export so a turn never swaps whole layers at once.
function painter({canvas,layout}) {
  const {width,height,pivot,foot,columns,rows}=layout;
  const w=canvas.width/columns, h=canvas.height/rows;
  // Extract one small cell. Passing the entire torso sheet to every
  // drawImage call would retain a full-size snapshot for each drawing.
  const source=canvas.getContext('2d');
  const cellCanvas=createCanvas(w,h);
  const mask=cellCanvas.getContext('2d');
  return (c,{pose,cell,direction,mirror})=>{
    const {angle,x,y,depth}=pose;
    c.beginPath(); c.rect(-25,-5,50,75); c.clip();
    c.scale(mirror,1); c.rotate(-angle);
    ponytail(c,pose);
    if(depth<=-.68) return;
    c.translate(-x,-y);
    c.scale(direction,1);
    // Move a curved seam across the far shoulder as it rolls into view.
    const seam=-48+78*ease(-depth,.04,.68);
    c.beginPath();
    c.moveTo(seam+14,-58);
    c.bezierCurveTo(seam-11,-43,seam+5,-27,seam-3,-22);
    c.quadraticCurveTo(seam-1,-22,seam,-27);
    c.quadraticCurveTo(seam+4,-18,seam,-10);
    c.lineTo(seam,45); c.lineTo(68,45); c.lineTo(68,-58); c.closePath(); c.clip();
    c.globalCompositeOperation='destination-out';
    mask.putImageData(source.getImageData(cell%columns*w,Math.floor(cell/columns)*h,w,h),0,0);
    c.translate(-pivot,-foot);
    c.drawImage(cellCanvas,0,0,width,height);
  };
}

function hairLayer(sheet,states,frames,upper,pixel) {
  const hair=sheet(50,75,5,1.6,painter(upper));
  const moving=motion(states);
  const rests=new Map();
  for(const [i,f] of frames.entries()) {
    const s=states[i],pose=moving[i],direction=f.facing;
    const key=f.torso.rest+'/'+f.head.rest;
    const held=still(s);
    if(!rests.has(key)){
      rests.set(key,hair.index({pose:held,cell:f.torso.rest,direction,mirror:direction}));
    }
    const fixed=held.tie;
    f.hair={x:pixel(pose.tie.x),y:pixel(pose.tie.y),size:f.size,facing:1,
      angle:Math.round(pose.angle*10000)/10000,
      cell:hair.index({pose,cell:f.torso.cell,direction,mirror:1}),rest:rests.get(key),
      restX:pixel(fixed.x),restY:pixel(fixed.y)};
  }
  return hair.finish();
}
module.exports=hairLayer;
