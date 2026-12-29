// Local metalwork primitives. Fixed light from the top left, rotation in object space.
const TAU = Math.PI * 2;
const ink = '#2a1c23';
const bronze = ['#e5a861', '#805036', '#5a352a', '#9b6138', '#452628'];
const gold = ['#ffea9e', '#c08a42', '#f4bb55', '#b47033', '#ebae52'];
const teal = ['#99caba', '#42746c', '#305154', '#44796d', '#2a3941'];
function gradient(c, x0, y0, x1, y1, colors) {
  const g = c.createLinearGradient(x0, y0, x1, y1);
  colors.forEach((color,i) => g.addColorStop(i/(colors.length-1),color));
  return g;
}
function finish(c, paint, edge = ink, width = 1.1) {
  c.fillStyle=paint; c.fill();
  if (edge) { c.strokeStyle=edge; c.lineWidth=width; c.stroke(); }
}
function disk(c,x,y,r,...args) {
  c.beginPath(); c.arc(x,y,r,0,TAU); finish(c,...args);
}
function line(c,x,y,u,v,width,color) {
  c.beginPath(); c.moveTo(x,y); c.lineTo(u,v); c.lineWidth=width;
  c.strokeStyle=color; c.stroke();
}
function arc(c,x,y,r,start,end,width,color) {
  c.beginPath(); c.arc(x,y,r,start,end);
  c.lineWidth=width; c.strokeStyle=color; c.stroke();
}
function rivet(c,x,y,r) {
  disk(c,x,y,r,'#593728',ink,0.7);
  disk(c,x-.1*r,y-.16*r,r*.75,'#e4a753',null);
  disk(c,x-.3*r,y-.36*r,r*.34,'#fff3bc',null);
}
function hub(c,x,y,r) {
  disk(c,x,y+1,r+1,'#4b2c24');
  disk(c,x,y,r,gradient(c,x-r,y-r,x+r,y+r,gold));
  arc(c,x,y,r-.8,3.65,5.27,1.2,'#fff2ae');
  disk(c,x,y,r*.64,gradient(c,x,y-r*.65,x,y+r*.65,teal),ink,.8);
  rivet(c,x,y,r*.37);
}

// Trapezoid tips and relieved roots mesh at pitch radius = 1.5 × tooth count.
function teeth(c,n,r,angle,paint) {
  const size=TAU/n;
  c.beginPath();
  for (let j=0;j<n;j++) {
    for (const [step,h] of [[-.33,-2.9],[-.255,0],[-.15,2.6],[.15,2.6],[.255,0],[.33,-2.9]]) {
      const a=angle+(j+step)*size;
      c.lineTo((r+h)*Math.cos(a),(r+h)*Math.sin(a));
    }
  }
  c.closePath();
  c.moveTo(r-6,0); c.arc(0,0,r-6,0,-TAU,true);
  finish(c,paint,ink,.9);
}

function wheel(c,x,y,n,angle,spokes,counterweight=false) {
  const r=n*1.5;
  c.save(); c.translate(x,y); c.lineJoin='round'; c.lineCap='round';
  const face=gradient(c,-r*.53,-r,r*.52,r,gold);
  const flank=gradient(c,0,-r,0,r,bronze);
  c.save(); c.translate(3,3); teeth(c,n,r,angle,flank);
  arc(c,0,0,r-7,0,TAU,4,'#573021'); c.restore();
  for(let j=0;j<spokes;j++) {
    const a=angle+TAU*j/spokes, u=Math.cos(a), v=Math.sin(a);
    const xx=u*(r-6), yy=v*(r-6), w=r*.133;
    line(c,0,2,xx,yy+2,w+3,ink);
    line(c,0,0,xx,yy,w+1.7,'#5b3020');
    line(c,0,0,xx,yy,w,face);
    line(c,-v*w*.29,u*w*.29,xx-v*w*.29,yy+u*w*.29,1,'#ffdc89');
  }
  if (counterweight) {
    c.beginPath();
    c.arc(0,0,r-6,angle+2.24,angle+4.04);
    c.arc(0,0,r*.44,angle+4.04,angle+2.24,true);
    c.closePath(); finish(c,flank);
    arc(c,0,0,r*.45,angle+2.29,angle+3.99,.92,'#f7c479');
    for (const a of [angle+2.49,angle+3.79]) rivet(c,(r-13)*Math.cos(a),(r-13)*Math.sin(a),1.7);
  }
  teeth(c,n,r,angle,face);
  arc(c,0,0,r-6.1,0,TAU,3.2,'#784528');
  arc(c,0,0,r-5.3,0,TAU,1.15,'#fcd581');
  arc(c,0,0,r-4.3,3.54,4.96,1.25,'#fff4b6');
  for (let j=0;j<n;j++) {
    const a=angle+j*TAU/n;
    const light=Math.cos(a+2.1);
    if(light>0)arc(c,0,0,r+1.6,a-.68/r,a+.68/r,1.0,'#fff3b0');
    if(j%2===0)rivet(c,(r-2.7)*Math.cos(a),(r-2.7)*Math.sin(a),1.04);
  }
  hub(c,0,0,r*.24);
  c.restore();
}

module.exports={TAU,ink,gold,bronze,teal,gradient,finish,disk,line,arc,rivet,hub,wheel};
