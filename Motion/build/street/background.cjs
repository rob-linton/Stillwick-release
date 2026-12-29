'use strict';
const {frame} = require('./pixels.cjs');
const join = require('./join.cjs');

// Distant scenery and fill behind the separate objects. Only two overlaps
// can ever meet at a corner. Finish each terrace before joining the next.
module.exports = async function background(paint,{master,section,rows}) {
  const scene = frame(master.width,master.height);
  let bottom = 0;
  for(let row=0;row<rows;row++) {
    const {top,h} = section(5*row);
    const strip = frame(master.width,h);
    let right = 0;
    for(let col=0;col<5;col++) {
      const i = row*5+col, box = section(i);
      const art = await paint(i,box);
      join(strip,art,box.left,right-box.left);
      right = box.left+box.w;
    }
    join(scene,strip,top,bottom-top,true);
    bottom = top+h;
  }
  return scene;
};
