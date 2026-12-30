'use strict';
const {shape,pen,line,oval,local,flower,rod,wash,dye,ink,lit}=require('../paint.cjs');
const {pear}=require('../bakery.cjs');

// A dwarf espalier grown in a half-barrel. The flexible stem follows the
// pear down to the moment the stalk parts, then the leaves spring back.
function leaf(c,x,y,angle,size) {
  local(c,x,y,angle,()=>{
    c.scale(size,size);
    shape(c,'M0 0Q6 -11 18 -4Q12 7 0 0Z',wash(c,'moss',11,-5),dye.pine[2],.85);
    pen(c,'M1 0L14 -3','#e4ec95',.86);
  });
}

function barrel(c) {
  local(c,83,-33,0,()=>{
    shape(c,'M-26 -5L26 -5L21 30Q0 36 -22 30Z',wash(c,'russet',23,-4,33));
    for(const x of [-19,-10,0,10,19]) {
      line(c,x,-3,x*.8,30,1.5,'#642e29');
      line(c,x+2,-2,x*.8+2,29,.95,'#df9455');
    }
    for(const y of [5,23]) local(c,0,y,0,()=>{
      c.scale(1-y*.006,1);
      shape(c,'M-26 -3Q0 3 26 -3L26 3Q0 9 -26 3Z',wash(c,'jade',24));
      pen(c,'M-24 -1Q0 4 24 -1',lit,1.1);
      for(const x of [-20,-4,16]) oval(c,x,2-x*x*.004,1.4,1.3,'#ffb642');
    });
    oval(c,0,-6,27,6,ink);
    oval(c,0,-6,25.6,4.9,'#f6bf70');
    oval(c,0,-6,22,3.6,'#583034');
  });
}
module.exports=function tree(c,tip,breeze,fruit) {
  barrel(c);
  rod(c,101,-42,101,-180,3,'#c18647');
  for(const [x,y,side] of [[83,-137,-1],[87,-117,1],[85,-99,-1],[87,-69,1],[84,-163,-1],[87,-154,1]]) {
    const a=breeze*side;
    for(const j of [-1,0,1]) leaf(c,x,y,(side===1?0:Math.PI)+side*(j*.63-.15)+a,1.12);
  }
  shape(c,'M76 -39Q94 -76 78 -112L84 -151L85 -137L86 -107Q100 -59 86 -39Z',wash(c,'umber',95));
  pen(c,'M81 -44Q91 -73 83 -96','#c87644',2.1);
  for(const [x,y,side] of [[85,-135,-1],[82,-115,1],[89,-77,-1],[82,-62,1],[85,-162,1]]) {
    const u=x+side*18;
    rod(c,x,y,u,y-15,2.2,'#915038');
    for(let j=-1;j<=1;j++) leaf(c,u,y-14,side*(j*.84-.38)+breeze,.73);
    if(y!==-135) pear(c,u,y-4,y===-62?'moss':y===-115?'scarlet':'gold');
    if(y===-162||y===-77) flower(c,u-4,y-18,5,'#fff7d9');
  }
  for(const y of [-88,-128]) {
    rod(c,84,y,102,y-5,2,'#e3ad67');
    pen(c,'M99 '+(y-8)+'l5 6m-5 0l5 -6','#fff7bb',1.47);
  }
  const stem='M84 -135Q91 -193 65 -178L'+tip.x+' '+(tip.y-10);
  pen(c,stem,ink,4.2); pen(c,stem,'#b66a30',2.2);
  for(let j=-1;j<=1;j++) leaf(c,65,-178,Math.PI+j*.8+breeze,.96);
  leaf(c,tip.x,tip.y-10,Math.PI+breeze,.82);
  flower(c,71,-180,5,'#fff1dc');
  if(fruit) pear(c,tip.x,tip.y,'gold');
};
