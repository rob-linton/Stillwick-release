'use strict';

// Convert guide coordinates to master pixels. Bake the side trim once.
// The central route ends at x=1584, before the guides' spare right column.
function layout({grid,master,inset=0,rows,tile,stride,visibleWidth=grid.width,paving}) {
  const scaleX = (master.width+2*inset)/visibleWidth;
  const scaleY = master.height/grid.height;
  const {width:sw,height:sh} = tile;
  function region(x,y) {
    const left = Math.max(0,Math.round(x*scaleX)-inset);
    const top = Math.round(y*scaleY);
    return {x,y,width:sw,height:sh,left,top,scaleX,scaleY,inset,
      w:Math.min(master.width,Math.round((x+sw)*scaleX)-inset)-left,
      h:Math.round((y+sh)*scaleY)-top};
  }
  function section(i) {
    const area = region(i%5*stride.x,Math.floor(i/5)*stride.y);
    if(paving && i>=16) area.paving = paving;
    return area;
  }
  return {grid,master,rows,scaleX,scaleY,inset,region,section};
}
const wing = layout({
  grid:{width:1942,height:809},master:{width:6880,height:2880},inset:16,
  rows:3,tile:{width:418,height:295},stride:{x:381,y:257}
});
const market = width=>layout({
  grid:{width,height:992},master:{width:6336,height:3968},visibleWidth:1584,
  rows:4,tile:{width:349,height:275},stride:{x:309,y:239},paving:require('./market-paving.cjs')
});
module.exports = {East:wing,West:wing,Skygarden:market(1585),Morning:market(1586)};
