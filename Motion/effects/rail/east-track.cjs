'use strict';
const { createCanvas } = require('@napi-rs/canvas');
const { gradient, line, rivet } = require('../brass.cjs');

// In painting coordinates, fit the running surface to the original pier tops.
// A shallow parabola carries the climb. Blend the slope into the descent
// over the last three piers, without a join under the carriage.
function grade(x) {
  const d = x-800;
  const crest = 28*Math.log1p(Math.exp((x-1058)/28));
  return 302.5 - .1974*d + .000122*d*d + .533*crest;
}

function stroke(c,from,to,offset,width,paint) {
  c.beginPath();
  c.moveTo(from,grade(from)+offset);
  for (let x=from+2; x<to; x+=2) c.lineTo(x,grade(x)+offset);
  c.lineTo(to,grade(to)+offset);
  c.lineWidth=width; c.strokeStyle=paint; c.stroke();
}

function bridge() {
  const layer=createCanvas(1160,240), c=layer.getContext('2d');
  c.scale(2,2); c.translate(-550,-258);
  c.lineJoin='round'; c.lineCap='butt';
  // Continue the same brass beam right through the gap in the painting.
  const wash = colours => gradient(c,555,0,1120,0,colours);
  const beam = (y,width,paint) => stroke(c,555,1120,y,width,paint);
  beam(5.5,11.5,wash(['#342627','#53342a','#2b2830','#553b2d','#21465a']));
  beam(5.2,9.5,wash(['#cf8b32','#895123','#efbc50','#8e5426','#b39045']));
  beam(4.8,8.2,'#fff0a1');
  beam(5.4,6.4,'#14606b');
  beam(4.3,4.7,wash(['#41c7d5','#81e1ed','#2cb4c2','#8beae7','#2caec8','#82dce4']));
  beam(3.1,1.6,wash(['#d1efe4','#ffffff','#adffe9','#f8fff3','#ceefea']));
  beam(8.35,1.5,wash(['#fab948','#fff696','#db8121','#fff48d','#e79922','#ffe88a']));
  beam(9.6,.9,'#623720');
  // Reflections break up the long strip of tinted glass.
  for (let x=570; x<1100; x+=17) {
    const u=x+6*Math.sin(x);
    line(c,u,grade(u)+5.6,u+3,grade(u+3)+2.4,1.35,'#ffffff77');
    line(c,u+1.9,grade(u)+5.4,u+4.9,grade(u+3)+2.2,.54,'#ffffff9c');
  }
  // Put deep collars over the supports and finer joints between them.
  const spans=[551,609,678,790,905,986,1015,1066,1110];
  for(let i=1;i<spans.length;i++) {
    const a=spans[i-1], b=spans[i], count=Math.round((b-a)/30);
    for(let j=1;j<=count;j++) {
      const x=a+(b-a)*j/count, wide=j===count;
      c.save();
      c.translate(x,grade(x));
      c.rotate(Math.atan((grade(x+1)-grade(x-1))/2));
      line(c,0,.6,0,10.1,wide?3.5:1.25,'#614025');
      line(c,-.3,.65,-.3,9.7,wide?2.1:.65,'#f5b749');
      line(c,-.58,.6,-.58,7.3,wide?1.1:.44,'#fffbc6');
      if (wide) rivet(c,0,8.5,1.45);
      c.restore();
    }
  }
  beam(.2,1.1,'#5a3722');
  beam(1,1.05,wash(['#ffeca6','#fffada','#f4b54a','#fff9b7','#ffc463','#fff3ac']));
  return layer;
}

// Keep the ink a little softer than the moving carriage, like the piers.
const track=bridge();
function drawRail(c) {
  c.save();
  c.filter='blur(0.62px)';
  c.drawImage(track,550,258,580,120);
  c.restore();
}

function shadow(c,x,length) {
  c.save();
  c.lineCap='round';
  stroke(c,x-.43*length,x+.43*length,.95,2.2,'#12334dac');
  c.restore();
}

module.exports = { grade, drawRail, shadow };
