'use strict';
const {shape,oval,line,bone,gradient,disk,rod}=require('../../residents/apprentice/paint.cjs');
const {rivet}=require('../../effects/brass.cjs');

const ink='#24182b',edge='#683533';
const lit='#fff5c4',gold='#ffbc4e',brass='#b66a30',leather='#713727';
const sea=['#54b8b0','#226878','#18405a','#192a42'];
const hide=['#e89450','#ac562b','#84402a','#562631'];
const skin=['#ffcf90','#e9975e','#c36246'];
const metal=['#e5ecdf','#8ea6b0','#445264','#302941'];
function fill(c,path,tone) {shape(c,path,tone,null);}
function pen(c,path,colour=ink,width=.85) {shape(c,path,null,colour,width);}
function at(c,{x,y},angle,draw) {
  c.save();
  c.translate(x,y);
  c.rotate(angle);
  draw();
  c.restore();
}
module.exports={shape,oval,line,bone,gradient,disk,rod,rivet,ink,edge,lit,gold,brass,
  leather,sea,hide,skin,metal,fill,pen,at};
