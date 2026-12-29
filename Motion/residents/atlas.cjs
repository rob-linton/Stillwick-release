'use strict';
const { createCanvas }=require('@napi-rs/canvas');
const draw=require('./apprentice/draw.cjs');
const timeline=require('./delivery.cjs');

// One copy of each cel. Travel, scale and facing stay separate from the ink.
const width=136, height=192, foot=176, density=1.25, columns=12;
function pose({view,phase=0,walk=0,blink=0,reach=0,look=0,full},rest=false) {
  if(rest || (walk>0 && walk<=.35) || (!walk && !blink && !reach && !look)) return {view,full};
  if(walk>.35) return {view,full,phase:Math.round(phase*16)%16/16,walk:1};

  return {view,full,blink,reach:Math.round(reach*6)/6,look:Math.round(look*25)/25};
}
function build() {
  const poses=new Map(), frames=[];
  function index(state,rest) {
    const p=pose(state,rest);
    const key=JSON.stringify(p);
    if(!poses.has(key)) poses.set(key,{p,index:poses.size});
    return poses.get(key).index;
  }
  for(let i=0;i<timeline.count;i++) {
    const state=timeline.sample(i);
    const [x,y,size]=state.point.map(n=>Math.round(n*100)/100);
    frames.push({x,y,size,facing:state.direction,cell:index(state,false),rest:index(state,true)});
  }
  const rows=Math.ceil(poses.size/columns);
  const atlas=createCanvas(columns*width*density,rows*height*density);
  const c=atlas.getContext('2d');
  c.scale(density,density);
  for(const {p,index} of poses.values()){
    c.save();
    c.translate((index%columns+.5)*width,Math.floor(index/columns)*height+foot);
    draw(c,p);
    c.restore();
  }
  const {fps,delivery}=timeline;
  const tray={x:1313,y:791,width:56,height:32,arrives:delivery/fps,clears:42};
  const manifest={version:1,fps,width,height,foot,columns,rows,tray,frames};
  return {atlas,manifest};
}
module.exports={build};
