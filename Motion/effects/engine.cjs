// Two steam drives. All rotations close after one 45-second village cycle.
const {TAU,ink,gold,bronze,teal,gradient,finish,disk,line,arc,rivet,hub,wheel}=require('./brass.cjs');
const brass=['#643423','#d78c44','#ffe39a','#c67a2b','#794025','#c9873e'];
const steel=['#45646a','#e4ebe0','#90afaf','#486168'];

function bar(c,x,y,w,h,palette=brass) {
  c.beginPath(); c.roundRect(x,y,w,h,Math.min(2,w/2,h/2));
  finish(c,gradient(c,x,y,x+w,y,palette));
  line(c,x+1,y+1,x+w-1,y+1,.85,'#ffe4a4');
}

function rods(c,t) {
  // Constant-length connecting rod on a vertical crosshead.
  const a=18*TAU*t/45;
  const x=20*Math.cos(a), y=20*Math.sin(a);
  const cross=y+Math.sqrt(70*70-x*x);
  for (const side of [-1,1]) {
    bar(c,side*13-2,37,4,61,steel);
    bar(c,side*13-4,37,8,7);
  }
  bar(c,-4,cross,8,103-cross,steel);
  bar(c,-17,cross-4,34,8);
  for (const side of [-1,1]) rivet(c,side*13,cross,1.6);
  bar(c,-16,98,32,30,teal);
  bar(c,-20,95,40,6); bar(c,-20,124,40,6);
  for (const z of [-12,-8,8,12]) {
    line(c,z,102,z,123,2,'#17313fde');
    line(c,z-.6,102,z-.6,122,.7,'#77aca0');
  }
  bar(c,-18,115,36,3);
  hub(c,0,108.5,6);
  rivet(c,0,108.5,1.5);
  for (const j of [-1,1]) rivet(c,12*j,118,1.6);
  // Gear B touches A at offset (48,36). The 24:16 ratio drives 18:27 turns.
  const phi=Math.atan2(36,48);
  wheel(c,48,36,16,phi+Math.PI+Math.PI/16-(a-phi)*1.5,5);
  wheel(c,0,0,24,a,6,true);
  line(c,0,0,x,y,10,ink); line(c,0,0,x,y,8,'#885336');
  line(c,0,-1,x,y-1,4,'#ebb45f');
  hub(c,0,0,7.5);
  line(c,x+2,y+3,2,cross+3,8,'#1d14149a');
  line(c,x,y,0,cross,8,ink);
  line(c,x,y,0,cross,6,gradient(c,x,y,0,cross,gold));
  line(c,x-1.6,y,-1.6,cross,.95,'#fff1bb');
  line(c,x*.9,y*.9+cross*.1,x*.1,y*.1+cross*.9,1.8,'#9d572a');
  hub(c,0,cross,5.7); hub(c,x,y,6);
}

function forge(c,t) {
  c.save(); c.translate(1369,673); c.transform(.929,-.016,.012,1,0,0);
  c.lineCap='round'; c.lineJoin='round';
  // Curved iron mount fitted to the existing timber frame.
  c.beginPath(); c.arc(1,2,43,Math.PI*.94,Math.PI*1.92);
  c.lineTo(61,10); c.lineTo(72,45); c.lineTo(19,74);
  c.lineTo(17,125); c.lineTo(-17,125); c.lineTo(-24,48);
  c.closePath(); finish(c,'#1b171bc2',null);
  for (const [x,y,r] of [[0,0,41],[48,36,28]]) {
    disk(c,x,y,r+1,'#34292a');
    disk(c,x,y,r,gradient(c,x-r,y-r,x+r,y+r,['#db9954','#664133','#3a2420']));
    disk(c,x,y,r-2,gradient(c,x,y-r,x,y+r,['#221f26','#492d23','#26272a']));
    arc(c,x,y,r-.6,3.46,5.15,1.15,'#edbe76');
  }
  for(const x of [-13,13]) {
    line(c,0,0,x*2,-28,4,'#594130');
    line(c,0,0,x*2,28,4,'#594130');
  }
  bar(c,-23,130,76,6,bronze);
  for(const x of [-17,45]) rivet(c,x,133,1.8);
  // Steam line and regulator linking the smaller wheel to the cylinder.
  for (const [w,color,offset] of [[8,ink,0],[5,'#a95f34',0],[1.5,'#eab065',-1]]) {
    c.beginPath(); c.moveTo(48+offset,56); c.lineTo(48+offset,64);
    c.bezierCurveTo(48+offset,70,35+offset,70,35+offset,78);
    c.lineTo(35+offset,94);
    c.quadraticCurveTo(35+offset,108+offset,25,108+offset);
    c.lineTo(8,108+offset); c.strokeStyle=color; c.lineWidth=w; c.stroke();
  }
  bar(c,42,63,12,6); bar(c,29,92,12,6);
  for(const z of [4,30]) {
    c.beginPath(); c.moveTo(z,136); c.lineTo(z+12,136); c.lineTo(z,151);
    c.closePath(); finish(c,'#885534');
  }
  rods(c,t);
  c.restore();
}

function boiler(c,t) {
  c.save(); c.translate(356,255); c.transform(.445,-.022,0,.437,0,0);
  c.lineCap='round';
  const a=9*TAU*t/45;
  for (const [x,r] of [[0,41],[64,29]]) {
    disk(c,x,1,r+4,'#542e1f');
    disk(c,x,0,r+2,gradient(c,x-r,-r,x+r,r,bronze));
    disk(c,x,0,r,'#44291e');
    arc(c,x,0,r+2,3.45,5.1,1.4,'#ffdb8e');
  }
  for(const x of [-43,98]) {
    bar(c,x-3,-6,7,12,bronze);
    rivet(c,x,0,2.2);
  }
  wheel(c,63,0,18,Math.PI/18-a*4/3,5);
  wheel(c,0,0,24,a,6,true);
  c.restore();
}

module.exports=function engine(ctx,t) {
  t %= 45;
  boiler(ctx,t);
  forge(ctx,t);
};
