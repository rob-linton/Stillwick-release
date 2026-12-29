// The mill sits behind the stone lip of the leat. Geometry is in the
// original 1585 by 992 plate, with a foreshortened face and a deeper drum.
const tau = Math.PI * 2

function ellipse(g, x, y, w, h, color) {
  g.fillStyle = color
  g.beginPath()
  g.ellipse(x, y, w, h, 0, 0, tau)
  g.fill()
}

function spoke(g, angle, length, width) {
  g.save()
  g.rotate(angle)
  g.fillStyle = '#291e19'
  g.fillRect(4, -width / 2 - 1, length, width + 2)
  g.fillStyle = '#784525'
  g.fillRect(4, -width/2, length, width)
  g.fillStyle = '#bd7e41'
  g.fillRect(4, 1-width/2, length, width * .5)
  g.fillStyle = '#f6c46d'
  g.fillRect(4, -width/2, length, .85)
  g.restore()
}

function face(g, angle) {
  g.save()
  g.translate(405.25, 450.6)
  g.scale(.748, 1)
  g.beginPath()
  g.arc(0, 0, 59.8, 0, tau)
  g.clip()
  const shade = g.createLinearGradient(-30, -40, 38, 48)
  shade.addColorStop(0, '#204545')
  shade.addColorStop(.55, '#10343c')
  shade.addColorStop(1, '#092129')
  g.fillStyle = shade
  g.fillRect(-64,-64,128,128)
  g.save()
  g.translate(31,-1)
  g.globalAlpha = .32
  for(let i = 0; i < 10; i++) spoke(g, angle + i*tau/10, 65, 6)
  g.restore()
  for(let i = 0; i < 10; i++) spoke(g, angle + i*tau/10, 65, 8)
  const brass = g.createLinearGradient(0, -21, 0, 21)
  brass.addColorStop(0, '#ffe598')
  brass.addColorStop(.18, '#cc8f40')
  brass.addColorStop(.63, '#775026')
  brass.addColorStop(1,'#4e2c18')
  for(const [radius,colour] of [[22,'#1b1c1d'],[20.7,brass],[16,'#5a3724'],[14.5,'#21201e'],[8,brass]]) {
    ellipse(g, 0, 0, radius, radius, colour)
  }
  for(let i=0; i<6; i++) {
    const a = angle + i * tau/6
    ellipse(g,18.1*Math.cos(a),18.1*Math.sin(a),1.2,1.2,'#5e3a20')
  }
  g.beginPath()
  g.arc(0,0,59,0,tau)
  g.lineWidth=4
  g.strokeStyle='#291e1b80'
  g.stroke()
  g.restore()
}

function paddles(g, angle) {
  g.save()
  // Preserve the original sunlit rim. The paddles pass behind the front face.
  g.beginPath()
  g.moveTo(418, 381)
  g.bezierCurveTo(442,381,469,390,482,429)
  g.bezierCurveTo(491,461,482,486,467,511)
  g.lineTo(440,504)
  g.bezierCurveTo(476,456,460,399,418,381)
  g.clip()
  g.fillStyle = '#30221c'
  g.fillRect(410,377,82,141)
  g.strokeStyle='#a46833'
  g.lineWidth=3
  g.beginPath(); g.ellipse(424, 451, 50, 66, 0, 0, tau);g.stroke()
  for(let i = 0; i<16; i++) {
    const a = (angle + tau + i*tau/16) % tau
    const x = 404 + 53.5 * Math.cos(a)
    const y = 450.5 + 68.5 * Math.sin(a)
    if (Math.cos(a) < 0) continue
    const height = 2.2 + 5.7 * Math.cos(a)
    g.save()
    g.translate(x, y)
    g.transform(1,.09,0,1,0,0)
    g.fillStyle = '#190e0b'
    g.fillRect(-3,-height/2-1,29,height+2)
    g.fillStyle = '#945428'
    g.fillRect(-3,-height/2,28,height)
    g.fillStyle = y < 456 ? '#efb45b' : '#bf7c3a'
    g.fillRect(-3,-height/2,25,height*.64)
    g.fillStyle = y < 455 ? '#fff4ae' : '#efb561'
    g.fillRect(-3,-height/2,25,1.45)
    g.fillStyle='#693f24'
    g.fillRect(19,-.6,1.25,1.25)
    g.restore()
  }
  g.restore()
}

module.exports = function mill(g, t) {
  // One turn in 11.25 seconds. A brief speed change repeats with the stream.
  const a = tau*t/45
  const angle = -4*a + .028*Math.sin(7*a)
  g.save()
  g.beginPath()
  g.moveTo(339,360); g.lineTo(498,360); g.lineTo(498,518)
  g.lineTo(431,503); g.bezierCurveTo(411,439,414,448,346,436)
  g.closePath()
  g.clip()
  paddles(g,angle)
  face(g,angle)
  g.restore()
}
