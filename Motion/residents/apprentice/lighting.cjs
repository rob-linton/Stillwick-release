'use strict';
const {clamp,smooth,lerp}=require('../path.cjs');
const {gradient}=require('./paint.cjs');

// A sleeve stays in the sunlight until the coat shades it. The legs
// share the same half-light when seen head on, even as their order flips.
const sleeveLight=exposure=>smooth(clamp((exposure+.75)/.6));
const legLight=exposure=>smooth(clamp(.5+.8*exposure));

function tint(light) {
  return (sun,shadow)=>{
    if(light===1) return sun;
    if(light===0) return shadow;
    const channel=(colour,i)=>parseInt(colour.slice(i,i+2),16);
    return '#'+[1,3,5].map(i=>Math.round(lerp(channel(shadow,i),channel(sun,i),light))
      .toString(16).padStart(2,'0')).join('');
  };
}

// Keep every highlight and fold. The sun and shade paintings have
// different numbers of colour stops, so sample both at each stop.
function cloth(c,axis,light,sun,shadow) {
  if(light===1 || light===0) return gradient(c,...axis,light===1?sun:shadow);
  const paint=c.createLinearGradient(...axis), mix=tint(light);
  const stops=colours=>colours.map((_,i)=>i/(colours.length-1));
  function sample(colours,t) {
    const x=t*(colours.length-1), i=Math.floor(x);
    return i===x?colours[i]:tint(x-i)(colours[i+1],colours[i]);
  }
  for(const t of new Set([...stops(sun),...stops(shadow)]))
    paint.addColorStop(t,mix(sample(sun,t),sample(shadow,t)));
  return paint;
}
module.exports={legLight,sleeveLight,tint,cloth};
