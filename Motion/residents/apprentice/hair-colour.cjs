'use strict';

// Jet black at the roots and in the folds. Reserve the brighter, cooler
// reflections for narrow bands, so the tips stay dark against the river.
const ink='#030306', shade='#08090d', black='#0e0f15', strand='#171820';
const reflected='#20222b', sheen='#3a3d4b', shine='#565c70';
const glint='#8d95a8', edge='#dddfe5';

function crownWash(c,x,y,r) {
  const colour=c.createRadialGradient(x,y,0,x,y,r);
  for(const [t,tone] of [[0,reflected],[.42,strand],[.74,black],[1,shade]])
    colour.addColorStop(t,tone);
  return colour;
}

const lengthwise=[shade,reflected,strand,black,strand,reflected];
module.exports={ink,shade,black,strand,reflected,sheen,shine,glint,edge,crownWash,lengthwise};
