const current = require('./current.cjs');
const fish = require('./fish.cjs');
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
  g.moveTo(954,691);g.lineTo(1019,691);g.lineTo(1027,705)
  g.lineTo(1199,726);g.lineTo(1186,761);g.lineTo(1168,770);g.lineTo(1148,818)
  g.lineTo(1101,878);g.lineTo(877,813);g.lineTo(965,782)
  g.lineTo(962,749);g.lineTo(972,732);g.lineTo(970,711)
  g.closePath()
  g.clip()
  fish.below(g,'market',phase*45)
  current(g,phase,'market')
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
  fish.rise(g,'market',phase*45)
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
