const mill = require('./mill.cjs')
const tau = Math.PI * 2
const fract = x => x-Math.floor(x)
const seed = n => fract(83.541*Math.sin(n*172.41 + 35))

function streak(g, x1, y1, x2, y2, alpha, width, colour) {
  g.globalAlpha=alpha
  g.lineWidth=width
  g.strokeStyle=colour
  g.beginPath()
  g.moveTo(x1, y1)
  g.lineTo(x2, y2)
  g.stroke()
}

// Cast falling water as short filaments with constant gravity and lateral drift.
function falls(g, phase, x, y, width, drop, reach, slope) {
  for(let i=0;i<42;i++){
    const r=seed(i)
    const p=fract(phase*(68+i%13)+seed(i+55))
    const k=Math.min(1,p+.055+.145*seed(i+77))
    const start=x+r*width
    const lip=y+slope*r
    const length=reach*(.85+seed(i+102)*.3)
    const alpha=Math.sin(Math.PI*p)
    streak(g,start+length*p,lip+drop*p*p,start+length*k,lip+drop*k*k,
      alpha*.78, .75+seed(i+33)*1.25, i%4 ? '#e2fcff' : '#258cba')
  }
  for(let i=0;i<31;i++){
    const u=fract(phase*(82+i%17)+seed(i+89))
    const r=seed(i+12)
    const s=x+width*r+reach
    const h=y+drop+slope*r - (7+seed(i)*9)*4*u*(1-u)
    g.globalAlpha=.84*(1-u)
    g.fillStyle= i%3 ? '#eaffff' : '#a8e4ff'
    g.beginPath()
    g.arc(s+(seed(i+22)-.48)*23*u,h, .52+seed(i+69), 0,tau)
    g.fill()
  }
}

function stream(g, phase) {
  // Follow the two banks, including the island of reflected tree shade.
  g.save()
  g.beginPath()
  g.moveTo(948,690);g.lineTo(1046,690);g.lineTo(1058,706)
  g.lineTo(1213,725);g.lineTo(1180,770);g.lineTo(1142,820)
  g.lineTo(1107,881);g.lineTo(875,812);g.lineTo(954,783)
  g.closePath()
  g.clip()
  for(let i=0;i<190;i++){
    const z=seed(i+300)
    const x=908+seed(i+100)*295
    const a=tau*(phase*(10+i%13)+seed(i+90))
    const y=691+186*z + Math.sin(a)*2
    const w=(3+seed(i+50)*13)*(.38+z)
    const glow=Math.pow((1+Math.cos(a))*.5,3)
    const dark=i%4===0
    const c=x+Math.sin(tau*(phase*(5+i%4)+seed(i+12)))*6
    streak(g,c-w,y,c+w,y+.12,glow*(dark?.4:.68),.7+z, dark?'#006d82':'#d5ffff')
  }
  // Occasional solar glints briefly grow a vertical ray.
  for(let i=0;i<24;i++){
    const a=tau*(phase*(8+i%8)+seed(i))
    const flash=Math.pow(Math.max(0,Math.cos(a)),16)
    if(flash < .02) continue
    const x=967+seed(i)*194+4*Math.sin(a)
    const y=719+seed(i+49)*145
    const r=2.6+4*seed(i+157)
    streak(g,x-r,y,x+r,y,flash,1.8,'#ffffef')
    streak(g,x,y-r*.78,x,y+r*.78,flash*.91,1,'#ffffff')
  }
  g.restore()
}

function skyGarden(g, phase) {
  for(const [x,y,h] of [[867,176,76],[897,179,83],[943,227,46],[1011,169,75]]){
    for(let i=0;i<9;i++){
      const d=seed(i+x)*4-2
      const u=fract(phase*(27+i*2)+seed(i+y))
      streak(g,x+d,y+h*u*u,x+d*.9,y+h*u*u+6+5*u,.61*(1-u),1,'#e5ffff')
    }
  }
}

module.exports = function water(g,t) {
  const phase = fract(t/45)
  g.save()
  g.lineCap='round'
  mill(g,phase*45)
  falls(g,phase,355,437,42,55,25,11)
  falls(g,phase,401,502,48,24,19,9)
  skyGarden(g,phase)
  stream(g,phase)
  g.restore()
}
