'use strict';
const {gradient}=require('./paint.cjs');
const {ink,shade,edge}=require('./hair.cjs');

// Coordinates follow the locks from the ribbon down to the tapered ends.
// Warp the ink, broad washes and fine broken highlights together. The
// finer strands have less weight and follow the last bend a little later.
function brush(c,{points,loose,depth,forward}) {
  function at(x,y,drift){
    const u=y/12.6, i=Math.max(0,Math.min(4,Math.floor(u))), t=u-i;
    const a=points[i], b=points[i+1];
    const shift=(y/63)**2;
    const width=1+.18*Math.abs(depth);
    const wind=drift*loose*shift;
    const curl=forward*shift*(y-46)*.19;
    return [a.x+(b.x-a.x)*t+x*width+wind-curl, a.y+(b.y-a.y)*t];
  }
  // A two-coordinate instruction draws a line, four a quadratic, six
  // a cubic. No dynamic path strings enter the head's static art cache.
  return (fill,stroke,width,drift,...ops)=>{
    c.beginPath();
    for(const [i,v] of ops.entries()){
      const point=k=>at(v[k],v[k+1],drift);
      if(i===0) c.moveTo(...point(0));
      else if(v.length===2) c.lineTo(...point(0));
      else if(v.length===4) c.quadraticCurveTo(...point(0),...point(2));
      else c.bezierCurveTo(...point(0),...point(2),...point(4));
    }
    if(fill){c.fillStyle=fill;c.fill();}
    if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke();}
  };
}

function ponytail(c,p) {
  const paint=brush(c,p);
  c.lineJoin=c.lineCap='round';
  // Wisp on the far shoulder. Leave a sliver of open sky through the curl.
  paint(shade,ink,.7,1.2,[1,3],[14,10,4,20,10,32],[14,42,11,50,6,52],
    [11,46,10,42,7,38],[7,42,6,44],[5,28,0,14,1,3]);
  paint(null,'#a35539',.7,1.2,[7,16],[6,32,14,36,10,46]);
  paint(null,ink,.52,-1,[-4,6],[-14,13,-7,24,-11,34],[-15,44,-8,52,-6,53]);
  const base=gradient(c,0,1,0,63,['#41202a','#904b34','#602f2c','#45242b','#67312a','#a65636']);
  paint(base,'#2a1a28',1.12,0,[-2,-.6],[-12,6,-7,15,-9,24],
    [-12,36,-6,42,-9,49],[-5,47,-5,44],[-6,51,-2,55,-6,60],
    [-3,60,0,58,1,54],[3,58,1,62,-1,65],[5,63,6,58,6,54],
    [8,56,9,57],[7,51,11,44,8,33],[6,24,11,17,7,7],[5,2,2,0],[-2,-.6]);
  // The dark inner turn is cool in the shade of the scarf.
  paint('#361f2c',null,0,0,[3,1],[6,11,-1,13,2,25],[3,22,6,20],
    [4,29,9,38,3,46],[3,43,1,40],[0,48,5,55,1,62],
    [8,55,5,50,8,43],[11,31,5,31,8,16],[9,6,3,1]);
  paint('#462932',null,0,0,[-7,12],[-8,21,-3,19,-6,33],[-4,31,-3,26],
    [-1,34,-6,44,-2,50],[-3,47,-5,42,-5,40],[-6,45,-7,45],
    [-6,35,-11,31,-7,12]);
  paint('#773b31',null,0,0,[-1,8],[2,21,-4,24,0,33],[0,29,2,27],
    [0,37,4,39,3,42],[-5,34,2,26,-3,19]);
  // Sunlight moves over the convex surface a little as the locks turn.
  c.save(); c.translate(p.light*.42,p.light);
  paint('#ab603e',null,0,0,[-1,2],[-8,9,-5,13,-8,18],
    [-5,15,-4,11],[-4,14,-3,15],[0,12,0,9],[2,11,4,12],[4,9,6,8],[1,4,-1,2]);
  paint('#eeab64',null,0,0,[-7,12],[-5,9,-3,9],[-4,11],[-1,10],
    [-2,12],[-5,12],[-6,14]);
  paint(null,edge,.8,0,[-6,11],[-4,10]);
  paint(null,'#e89c56',.72,0,[0,9],[1,9.6],[2,9]);
  paint(null,'#f7a869',.55,0,[-1,13],[-.6,12]);
  c.restore();
  paint(null,'#bb643d',.9,0,[-7,18],[-11,33,-5,33,-7,41]);
  paint(null,'#ffc476',.68,0,[-8.3,24],[-9,27,-8,30]);
  paint(null,'#935037',.72,0,[6,11],[7,21,3,24,7,33]);
  paint(null,ink,.64,0,[1,3],[-5,14,1,16,-3,27]);
  paint(null,ink,.6,0,[6,14],[2,22,5,30,5,32],[10,45,1,50,5,55]);
  // Fine locks pick up the copper light at their tips.
  paint('#63312d',ink,.66,.7,[-6,32],[-4,42,-8,53,-11,55],
    [-6,55,-3,51,-2,42],[-2,38,-3,35]);
  paint(null,'#cf7748',.72,.7,[-5,39],[-5,48,-8,52]);
  paint('#75332d',ink,.61,1.15,[7,29],[11,39,8,52,11,55],
    [7,54,9,52,6,48],[9,43,7,39,7,38]);
  paint(null,'#c67943',.68,1.15,[8,35],[10,46,7,46,9,52]);
  paint(null,ink,.49,1.45,[6,33],[15,43,7,51,12,57]);
  paint(null,'#bd643c',.66,0,[-3,47],[0,51,-2,56]);
  paint(null,'#f9b65d',.6,0,[-3,56],[-4,58]);
  paint('#70342c',ink,.6,.86,[1,39],[3,49,9,57,-3,66],[2,59,-2,52,0,46]);
  paint(null,'#c26e43',.75,.86,[1,50],[4,58,0,62]);
  paint(null,'#763732',.5,-.65,[2,46],[6,56,1,65,-4,66]);
}
module.exports=ponytail;
