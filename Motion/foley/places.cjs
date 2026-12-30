// Five seconds of dry, close sounds. The tap places each attack at the
// scheduled point of contact, including repetitions on the return stroke.
module.exports = function places({tap,wash},noise,add) {
  tap(44,184,.18,.64); tap(44.012,401,.058);
  wash(44,.075,.095,.76);
  wash(45,.43,.14,.42,.64);
  let rasp=0;
  add(45,.43,t=>{
    rasp+=.27*(noise()-rasp);
    return Math.sin(Math.PI*t/.43)**2*.061*rasp*(1+Math.sin(550*t));
  });
  wash(46,.37,.155,.24,.25); tap(46.027,127,.084,.55);
  for (let i=0;i<5;i++) tap(47+.049*i,731+38*noise(),.068-.007*i,.48);
  wash(48,.19,.072,.44,.38); tap(48.02,257,.054);
};
