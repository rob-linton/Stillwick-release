'use strict';

// Each route has its own headway. Times are in seconds.
function marketRun(t, duration) {
  const outbound = (t+3.5)%45;
  const returning = outbound > duration;
  const time = returning ? duration*(35.5-t%45)/16.6 : outbound;
  if (time < 0 || time > duration) return;
  return { time, returning };
}

// One round trip over two cycles of the river. Both pauses and the film
// boundary fall behind the roofs, with 41 and 49 seconds between departures.
const eastPeriod = 90;
function eastRun(t) {
  const time=t%eastPeriod;
  const uphill=time-2.5, downhill=time-43.5;
  if (uphill>=0 && uphill<28) return { fraction: uphill/28, returning: true };
  if (downhill>=0 && downhill<29) return { fraction: downhill/29, returning: false };
}

// A late run waits longer at the post office. Both dwell times span whole
// stationary frames and the morning stop straddles the movie boundary.
function westStop(t) {
  for (const [start,approach,wait,departure] of [[36.1,7.4,3,5.4],[13,8.7,5.4,6.7]]) {
    const elapsed=(t-start+45)%45;
    if (elapsed<approach) {
      const u=elapsed/approach;
      return { approach: (1-u)*(1-u*u) };
    }
    const moving=elapsed-approach-wait;
    if (moving<0) return { approach: 0 };
    if (moving<departure) {
      const u=moving/departure;
      return { departure: u*u*(2-u) };
    }
  }
}

module.exports = { marketRun, eastPeriod, eastRun, westStop };
