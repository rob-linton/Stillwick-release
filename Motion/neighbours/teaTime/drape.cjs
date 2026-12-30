'use strict';
const {shape,pen,flower,dye,ink,lit,gradient}=require('../paint.cjs');
const {mix}=require('../jobs/kitchen.cjs');

// Draw each panel from the sash to the lower border. Near folds turn
// over the knee first, the back folds gather against the cushion.
function skirt(c,p,length,cloth) {
  const {r,depth,hem,knees}=p;
  const side=(r.width+3)/18, height=(length+10)/73;
  const knee=knees.near.knee;
  const train=39+(length-72)*.69+hem*.17;
  function point(x,y,u,v) {
    return mix(side*x-.006*hem*y,u,depth)+' '+mix(height*y-10,v,depth);
  }
  const k=knee.x+6, top=knee.y-12, shade=dye[cloth], gold=dye[r.trim];
  const surface=gradient(c,-16,-3,19+depth*30,33,shade);
  const edge=point(24,71,k-4,train-4);
  shape(c,'M'+point(-14,0,-15,-10)+'Q'+point(-17,19,-19,11)+' '+point(-22,49,-6,16)+
    'L'+point(-26,67,-2,train-4)+'Q'+point(-11,76,8,train)+' '+point(10,72,26,train)+
    'L'+edge+'Q'+point(23,58,k-3,train-12)+' '+point(20,44,k,top+11)+
    'Q'+point(20,18,k+1,top-2)+' '+point(14,0,14,-10)+'Z',surface);
  shape(c,'M'+point(-14,0,-15,-10)+'Q'+point(-12,19,-15,10)+' '+point(-23,66,1,train-4)+
    'L'+point(-12,69,11,train-2)+'L'+point(-6,25,8,5)+'L'+point(-5,62,17,train-9)+
    'L'+point(2,66,21,train-8)+'Q'+point(0,31,13,7)+' '+point(7,24,26,6)+
    'L'+point(9,71,29,train-1)+'L'+point(22,70,k-4,train-5)+'L'+point(14,0,14,-10)+'Z',
    shade[3]+'82',null);
  shape(c,'M'+point(-6,0,-6,-10)+'Q'+point(-5,27,17,0)+' '+point(-9,70,16,train-2)+
    'Q'+point(-4,72,21,train)+' '+point(5,71,30,train-1)+'L'+point(10,18,26,1)+
    'L'+point(8,0,8,-10)+'Z',gradient(c,-10,12,12+depth*21,37,shade),null);
  pen(c,'M'+point(-18,59,6,train-9)+'Q'+point(-10,34,1,11)+' '+point(-10,13,-7,1)+
    'M'+point(-4,55,22,train-11)+'L'+point(-3,44,20,train-21)+
    'M'+point(17,52,37,train-16)+'L'+point(15,26,33,2),shade[0],1.18);
  for(const a of [0,3]) pen(c,'M'+point(-22,65-a,2,train-7-a)+
    'Q'+point(-6,71-a,15,train-2-a)+' '+point(22-a/3,67-a,k-6,train-8-a),
    gold[a?1:0],a?.78:1.46);
  for(const x of [-15,5,14]) flower(c,mix(x*side,18+x*.77,depth),
    mix((56+.3*x)*height-10,train-13,depth),3+.08*x,gold[0]);
  // A final, brighter overlapping fold catches light on the front shin.
  const fold='Q'+point(26,36,k-9,top)+' '+point(24.32,50.42,k-1,top+13)+
    'L'+point(26.96,64.52,k-3,train-9)+'L'+point(15.52,68.28,k-15,train-5);
  shape(c,'M'+point(11.12,10,10,-8)+'C'+point(13.76,25.98,23,top-2)+' '+
    point(26.08,35.38,k-1,top-2)+' '+point(24.32,50.42,k-1,top+13)+
    'L'+point(26.96,64.52,k-3,train-9)+'L'+point(15.52,68.28,k-15,train-5)+
    'Q'+point(15.52,49.48,k-10,top+8)+' '+point(8.48,33.5,k-22,top+4),surface,null);
  pen(c,'M'+point(16.4,24.1,k-18,top+1)+fold,ink,1.05);
  pen(c,'M'+point(17.28,64.52,k-13,train-9)+'L'+point(25.2,61.7,k-5,train-13),gold[0],1.24);
}

// Called inside the same torso coordinate system as the apron bib.
function apron(c,p,cloth) {
  const {r,depth,lean,breath}=p;
  const front=r.width/16;
  function point(x,y,u,v) {
    const h=v*51/(r.chin-9+breath);
    return [mix(.67*x+8.7,(u+h*lean/52)/front,depth),mix(y,h,depth)];
  }
  const surface=gradient(c,2,-6,15+23*depth,19,dye[cloth]);
  shape(c,'M'+point(-12,-11,1,-10)+'L'+point(12,-11,15,-10)+
    'Q'+point(13,8,53,-11)+' '+point(22,38,50,8)+
    'Q'+point(4,43,40,16)+' '+point(-18,39,24,12)+'Z',surface);
  pen(c,'M'+point(-16,34,23,8)+'Q'+point(-4,37,38,11)+' '+point(20,33,48,5)+
    'M'+point(-15,37,25,10)+'Q'+point(1,40,38,14)+' '+point(19,36,48,8),dye[cloth][0],1.27);
  shape(c,'M'+point(-11,8,13,-3)+'Q'+point(-2,11,19,1)+' '+point(8,7,24,-3)+
    'L'+point(9,20,32,5)+'Q'+point(-3,28,28,9)+' '+point(-11,21,20,6)+'Z',surface,ink,.94);
  pen(c,'M'+point(-10,10,15,-1)+'Q'+point(-3,13,20,3)+' '+point(7,10,24,-1),lit);
  flower(c,...point(0,17,23,4),3.6,cloth==='indigo'?'#e7e0cd':'#ef413a');
}
module.exports={skirt,apron};
