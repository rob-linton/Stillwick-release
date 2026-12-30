'use strict';
const {ease}=require('../pose.cjs');
const {local,shape,fill,pen,rod,line,rivet,gradient,dye,lit,gold,brass,ink}=require('../paint.cjs');

// Keep the desk and its contents in one space, 93 above the soles.
// Convert only the hands into the moving shoulder frame before solving elbows.
function desk(c,p,draw) {
  local(c,0,-93-p.hip,0,draw);
}
function wrist(p,{x,y}) {return {x,y:y-93-p.hip};}
function reach(i,marks) {
  let [start,x,y,angle=0]=marks[0];
  for(const [end,u,v,tilt=0] of marks.slice(1)) {
    if(i<=end) {
      const t=ease(i,start,end);
      return {x:x+(u-x)*t,y:y+(v-y)*t,angle:angle+(tilt-angle)*t};
    }
    start=end; x=u; y=v; angle=tilt;
  }
  return {x,y,angle};
}

function counter(c,finish) {
  const enamel=dye[finish], wood=gradient(c,34,0,113,12,dye.russet);
  for(const x of [44,102]) local(c,x,0,0,()=>{
    shape(c,'M-5 8H6L4 90H-3Z',gradient(c,-5,0,5,0,dye.umber));
    pen(c,'M-3 25L-2 70','#efab67',1);
    rod(c,-4,80,5,80,3,brass);
    shape(c,'M-4 86H5L7 92H-6Z',enamel[2]);
    line(c,-4,87,3,87,1,lit);
  });
  rod(c,44,69,102,69,4,'#89462f');
  pen(c,'M45 67H98','#e89950',1.2);
  shape(c,'M35 4H107V25Q97 24 94 16H49Q46 24 35 25Z',gradient(c,36,3,36,25,enamel));
  pen(c,'M36 21Q43 22 46 13H96Q99 21 105 21',gold,1.5);
  for(const x of [41,101]) rivet(c,x,13,2.1);
  shape(c,'M32 -6H110L114 1V7H29V1Z',wood);
  fill(c,'M33 -5H109L113 1H30Z','#ffbd70');
  pen(c,'M31 1H112',lit,1.2);
  for(const x of [34,108]) rivet(c,x,4,1.6);
  pen(c,'M40 4H75M87 4H103',ink,.6);
}

module.exports={desk,wrist,reach,counter};
