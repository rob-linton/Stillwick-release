'use strict';
const { gradient, line, disk } = require('../brass.cjs');

// In local coordinates the wheels rest on y=0 and the cab faces left.
// The cab keeps its width as the carriage turns away from the viewer.
function drawCar(c, length, height, variant) {
  const scale = height/64;
  const w = length/scale;
  const cab = Math.min(w,Math.max(29,54.4-(w-54.4)*.32));
  const side = w-cab;
  const ink = '#392525', rim = '#a36b2c', cream = '#fff4b5', gold = '#e6ab48';
  const east = variant === 'east';
  const body = east ? ['#fff1a1','#e2a034','#985321'] : ['#169f9c','#007576','#003344'];
  const sky = gradient(c,0,-44,0,-22,['#0d1c31','#18415d','#69b7cc','#d9faf3']);
  function panel(x,y,b,h,r,fill,edge=ink,weight=.9) {
    if (b<=0) return;
    c.beginPath();
    c.roundRect(x,y,b,h,Math.min(b/2,r));
    c.fillStyle=fill; c.fill();
    if (edge) { c.strokeStyle=edge; c.lineWidth=weight; c.stroke(); }
  }
  function pane(x,b,i) {
    if (b<.25) return;
    panel(x,-42.6,b,18,1.12,sky,ink,.85);
    if (b>4) {
      const p=x+b*(.18+.09*(i%3));
      line(c,p,-25,p,-31-i%4,1.4,'#2e5378b0');
      line(c,x+b*.67,-25,x+b*.67,-29+i%3,1.8,'#fff8c9b0');
      line(c,x+.54,-41,x+.54,-25,.8,cream);
      line(c,x+b*.79,-36,x+b*.55,-27,Math.min(1.8,b*.2),'#efffff90');
      line(c,x+b*.48,-41,x+b*.43,-38,.76,'#9edff683');
    }
    line(c,x,-36,x+b,-36,.76,gold);
  }

  c.save();
  c.scale(scale,scale);
  c.translate(-w*.5,0);
  c.lineJoin=c.lineCap='round';
  // The shorter gold chassis needs clearance between the axles at the crest.
  panel(4,-11,w-8,east?6:8,2,'#221c24');
  for (const x of [w*.19,w*.81]) {
    disk(c,x,-4.1,3.65,'#281e21',rim,.9);
    disk(c,x,-4.1,1.64,'#584139',cream,.55);
  }
  if (side>1) {
    // Roof ventilator and sunlit carriage flank.
    panel(cab-1,-57,side*.86,10,4,'#17434b',ink,1.3);
    for (let i=0; i<7; i++)
      panel(cab+side*(.04+i*.114),-55,side*.071,4,.8,'#042c3b',gold,.7);
    panel(cab-4,-46,side+3,38,2,gradient(c,0,-30,0,-7,body),ink,1.4);
    panel(cab-2,-45,side+1,22,0,gold);
    for (let i=0; i<7; i++) pane(cab+side*(i+.1)/7,side*.80/7,i);
    for (const i of [1,6]) line(c,cab+side*i/7,-44,cab+side*i/7,-9,1.05,ink);
    if (side>15) {
      panel(cab+side*.18,-21,side*.64,10,1.4,gradient(c,0,-21,0,-11,body),gold,.64);
      for (const p of [.025,.86]) {
        const door=cab+side*p;
        panel(door,-22,side*.123,12,1,gradient(c,door,0,door+side*.12,0,body),rim,.6);
        line(c,door+1,-19,door+1,-13,.7,cream);
      }
      for (const p of [.21,.38,.62,.79]) {
        const joint=cab+side*p;
        line(c,joint,-20,joint,-12,.4,'#002731a0');
        disk(c,joint,-19,.54,cream,null);
      }
      // Ginkgo leaf insignia on the side panel.
      c.save(); c.translate(cab+.5*side,-12);
      c.scale(Math.min(1,side/29),1);
      for (let i=-3; i<=3; i++) {
        const a=i*.31;
        line(c,0,0,7*Math.sin(a),-7*Math.cos(a),2,i%2?cream:gold);
      }
      c.restore();
    }
  }
  // Rounded driver's bay and a shallow brass visor.
  panel(1,-46,cab,38,3,gradient(c,0,-28,0,-7,['#057d80','#004758','#002638']),ink,1.2);
  for (let i=0; i<3; i++) {
    const x=1+cab*(i+.07)/3;
    pane(x,(cab-1)*.26,i);
    line(c,x-.46,-43,x-.46,-10,1.25,gold);
  }
  for (const y of [-23,-9]) {
    line(c,2,y,w-1,y,1.7,rim);
    line(c,2,y-.48,w-1,y-.48,.83,cream);
  }
  panel(.65,-52,w-1.3,7,3.4,gradient(c,0,-53,0,-45,['#fff5bb','#55bfb1','#044c56']),ink,1.4);
  c.beginPath();
  c.moveTo(.8,-46.4);
  c.bezierCurveTo(1,-55.4,cab*.8,-58,cab+1,-46.4);
  c.fillStyle=gradient(c,0,-54,0,-46,['#fffdd6','#1eafab','#024951']);
  c.fill(); c.strokeStyle=ink; c.lineWidth=1; c.stroke();
  for (let j=0; j<7; j++) {
    const x=cab+side*j/7;
    c.beginPath(); c.moveTo(x-2,-52); c.quadraticCurveTo(x,-51.5,x+1,-46);
    c.strokeStyle='#453f26'; c.lineWidth=.7; c.stroke();
  }
  line(c,2,-44,w-2,-44,1.75,'#45251d');
  panel(1,-47,w-2,2.65,1,gradient(c,0,-47,0,-44,[cream,gold,rim]),rim,.5);
  for (const x of [cab*.39, cab*.61+side*.74]) {
    line(c,x,-54,x,-60,1.4,ink);
    disk(c,x,-60,2.25,gold,ink,.8);
    disk(c,x-.5,-60.7,1,cream,null);
  }
  const lamp=cab*(.5-.11*Math.min(1,side/50));
  for (const x of [cab*.19,cab*.84]) {
    disk(c,x,-15.5,2.6,'#073c43','#ca8f37',.56);
    disk(c,x-.4,-16,.96,'#80cdba',null);
  }
  disk(c,lamp,-22,5.1,rim,ink,1.15);
  disk(c,lamp,-22,3.8,cream,gold,.85);
  disk(c,lamp-.68,-22.5,2.9,'#ffffee',null);
  c.restore();
}

module.exports = { drawCar };
