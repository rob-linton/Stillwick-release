'use strict';
const {sin,PI}=Math;
const tau=PI*2;
const mix=(a,b,w)=>a+(b-a)*w;
function ease(t,a,b) {
  const v=Math.min(1,Math.max(0,(t-a)/(b-a)));
  return v*v*(3-2*v);
}
function pulse(t,a,b,c,d=b) { return ease(t,a,b)*(1-ease(t,d,c)); }
function blink(t,s) { return pulse(t,s,s+.085,s+.22); }

// Times in seconds. Every action starts and ends perched, except for
// the paired lie/wake and rise/sit clips, and the walking cycle itself.
const durations={watch:4,walk:1,nap:4,startle:1.6,groom:3,
                 lie:1.4,wake:1.4,rise:.8,sit:.8,turn:1.2,rest:.05};
function motion(clip,t) {
  let stride=0, travel=0, curl=0, side=1, head=.42, pitch=0, breath=0, ears=0,
      closed=0, gaze=.32, tail=0, reach=0, lick=0, alert=0, look=0, switchFeet=0;
  switch(clip) {
    case 'watch':
      look=pulse(t,.22,1,3.6,2.64);
      head+=.4*look;
      pitch=-.13*look+.06*pulse(t,1.45,2.2,3);
      gaze+=.54*pulse(t,.04,.29,3.4,2.5);
      breath=sin(tau*t/4);
      closed=blink(t,.42)+blink(t,3.10);
      ears=pulse(t,1.12,1.24,1.50)+pulse(t,1.43,1.52,1.80)*.46;
      tail=.5*sin(tau*t/4)+.85*pulse(t,.95,1.47,2.3);
      break;
    case 'walk': travel=1; stride=t; break;
    case 'rise': travel=ease(t,.06,.8); break;
    case 'sit': travel=1-ease(t,0,.74); break;
    case 'lie':
    case 'wake': {
      const u=clip==='lie'?t:1.4-t;
      curl=ease(u,.1,1.31);
      closed=ease(u,.27,1.05);
      tail=-.33*pulse(u,.05,.44,1.24);
      break;
    }
    case 'nap':
      curl=closed=1;
      breath=sin(tau*t/4);
      ears=.48*pulse(t,2.34,2.47,2.71);
      tail=.38*pulse(t,2.61,2.94,3.6);
      break;
    case 'startle':
      // Ears and eyes lead, shoulders recoil, tail follows the sound.
      alert=pulse(t,0,.2,1.45,.68);
      head+=.56*pulse(t,0,.27,1.54,1);
      pitch=-.18*alert+.29*pulse(t,.3,.6,1.32,.84);
      gaze+=.55*pulse(t,0,.14,1.38,1.12);
      closed=blink(t,1.06);
      ears=-.85*pulse(t,0,.2,.75);
      tail=1.4*pulse(t,.1,.46,1.31)-.1*pulse(t,1.22,1.38,1.6);
      break;
    case 'turn':
      // Change direction on the haunches, placing one forepaw at a time.
      switchFeet=ease(t,.18,1.04);
      side=1-2*switchFeet;
      head=.42-.98*ease(t,0,.71)+.14*ease(t,.71,1.2);
      pitch=-.07*sin(t*PI/1.2);
      closed=blink(t,.32);
      gaze=.32-.91*ease(t,0,.31)+.27*ease(t,.8,1.2);
      break;
    case 'groom':
      reach=pulse(t,.15,.78,2.85,2.32);
      lick=pulse(t,.6,.91,1.23)+pulse(t,1.23,1.55,1.92)+pulse(t,1.93,2.2,2.48);
      head-=.36*reach;
      pitch=.17*reach+.12*lick;
      gaze-=.4*reach;
      closed=pulse(t,.56,.85,2.72,2.45);
      tail=.44*sin(tau*t/3);
      break;
    case 'rest': break;
    default: throw Error('Unknown calico clip '+clip);
  }
  head=mix(mix(head,.16,curl),.98,travel);
  pitch+=.08*travel+.15*curl;
  return {stride,travel,curl,side,head,pitch,breath,ears,closed,gaze,
          tail,reach,lick,alert,look,switchFeet};
}
module.exports={durations,motion,mix,ease,tau};
