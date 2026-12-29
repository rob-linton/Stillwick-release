'use strict';

// The bow and the first lock meet at the nape. Use projected head angles
// so the tie follows a nod and stays on the same spot through a mirror.
function knot({direction,across,depth}) {
  return {x:-15.6*across*direction,y:-16.2-5.1*depth};
}

function attachment(heading,chin,scale,angle) {
  const {x,y}=knot(heading);
  const a=angle*heading.direction;
  return {x:chin.x+scale*(x*Math.cos(a)-y*Math.sin(a)),
    y:chin.y+scale*(x*Math.sin(a)+y*Math.cos(a))};
}

module.exports={knot,attachment};
