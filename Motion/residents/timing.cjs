'use strict';
// One beat per footfall, including the short inside steps at either end
// of the errand. The last beat brings the trailing shoe alongside.
const fps=60;
const outward=[24,22,25,36,32,30,34,37,35,32,31,
  29,29,28,29,27,28,27,28,29,28,29,30,31,33,39,34,32];
const returnTrip=[22,22,25,30,35,32,
  28,27,26,27,26,27,26,27,28,27,28,29,29,29,28,31];
const uphill=[30,30,32,30,29,28,29,30,31,
  33,32,31,30,29,30,29,30,29,28,29,30,29,30,31,32,31,27,25,30];
const downhill=[28,28,30,30,27,26,27,26,27,26,27,26,27,28,27,29,30,31,33,32,31,30,29,30,30,
  31,29,27,26,29,28,30,31,36,38,35,34,32,34,38];
// Match velocity at each footfall, even with different left and right timings.
function rhythm(durations){
  const beats=[0];
  for(const length of durations) beats.push(beats.at(-1)+length);
  const frames=beats.at(-1);
  function at(u){
    const frame=u*frames;
    const i=Math.min(durations.length-1,beats.findLastIndex(t=>t<=frame));
    const n=durations[i], t=(frame-beats[i])/n;
    const left=2*n/(n+(durations[i-1]||n)),right=2*n/(n+(durations[i+1]||n));
    return i+t+t*(1-t)*((left-1)*(1-t)-(right-1)*t);
  }
  return {at,frames,beats};
}
module.exports={fps,outward,returnTrip,uphill,downhill,rhythm};
