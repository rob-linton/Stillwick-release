// Offline sound effects for physical events in Stillwick. All time in seconds.
const wave = (f, t) => Math.sin(2 * Math.PI * f * t);
const tau = Math.PI * 2;
function voices(add, noise) {
  function tap(at, base, level, hard=0.4) {
    add(at, .39, t => level * Math.min(1,t*1000) *
      (.44 * wave(base,t)*Math.exp(-33*t) + .25 * wave(base*1.72,t)*Math.exp(-42*t)
       + (noise()*hard + .4*wave(base*3.21,t))*Math.exp(-110*t)));
  }
  function bell(at, f, level) {
    add(at, 2, t => level * Math.min(1,t*400) * Math.exp(-3.6*t) *
      (.46*wave(f,t) + .25*wave(f*2.68,t)*Math.exp(-4*t) +
        .22*wave(f*1.012,t) + .07*wave(4.13*f,t)*Math.exp(-7*t)));
  }
  function wash(at, length, level, rate, crinkle=0) {
    let last=0,low=0;
    add(at,length,t => {
      last += rate*(noise()-last);
      low += .018*(last-low);
      const brush = 1-crinkle*(.53+.28*wave(37,t)+.19*wave(101,t));
      return level * Math.sin(Math.PI*t/length)**2 * (last-low)*brush;
    });
  }
  function paper(at) {
    for (let i=0;i<8;i++) {
      wash(at+i*.045,.058+Math.abs(noise())*.116,.067+noise()*.029,.72,.6);
      tap(at+.02+i*.054,845+noise()*268,.025,.64);
    }
    wash(at+.32,.32,.066,.35,.6);
  }
  function splash(at) {
    wash(at,.39,.072,.51,.4);
    for(let i=0;i<10;i++) {
      const f=522+335*noise();
      add(at+i*.019,.13,t=>.025 * Math.min(1,t*450)*Math.exp(-44*t)*wave(f+4000*t,t));
    }
  }
  return {tap,bell,wash,paper,splash};
}

function air(add,noise) {
  const {tap,bell,wash}=voices(add,noise);
  const ease=x=>.5-.5*Math.cos(Math.PI*Math.min(1,Math.max(0,x)));
  let spin=0,air=0;
  add(.5,29,t=>{
    const lift=ease((t-10.9)/1.8)-ease((t-19)/3.8);
    const speed=26+3*wave(.2,t)+10*lift;
    spin += tau*speed/48000;
    const amplitude = ease(t/5)*(1-ease((t-25.7)/3.3))*(1-.55*lift);
    air+=.064*(noise()-air);
    return amplitude*((.024*Math.sin(3*spin)+.021*Math.sin(5.02*spin)+.014*Math.sin(7.9*spin)+
        air*.16)*(.75+.25*Math.sin(spin*.23)) + .012*Math.sin(4.03*spin));
  });
  bell(7.5,1023,.111); bell(23.02,1117,.085);
  for(const [start,length] of [[8.45,3.36],[23.18,1.75]]) {
    add(start,length,t=>Math.sin(Math.PI*t/length) *
      (.018*wave(255+23*wave(.92,t),t) + .015*wave(145,t)));
    for(let i=0;i<length*9;i++) tap(start+i*.105,415+noise()*50,.054,.45);
    tap(start+length,157,.105);
  }
  wash(11.87,1.2,.14,.18); wash(25,.92,.11,.18);
}
module.exports={voices,air};
