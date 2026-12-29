'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const checkDrawingMemory=require('./drawing-memory.cjs');
const {performance}=require('./acting.cjs');
const {torso,face}=require('./drawings.cjs');
const hairLayer=require('./hair-layer.cjs');
const head=require('./apprentice/head.cjs');
const {draw,joints}=require('./apprentice/draw.cjs');
const {placement,leg}=require('./apprentice/stride.cjs');
const {library}=require('./leg-poses.cjs');
const timeline=require('./delivery.cjs');

// Share similar drawings. Only the artwork is quantised. Each planted shoe
// keeps its own scene coordinate down to a hundredth of a market pixel.
const pixel=n=>Math.round(n*100)/100;

function sheet(width,height,foot,density,paint,pivot=width/2){
  const poses=new Map();
  function index(p){
    const key=JSON.stringify(p);
    if(!poses.has(key)) poses.set(key,{p,id:poses.size});
    return poses.get(key).id;
  }
  function finish(){
    const side=8192;
    // Resolve integral cell pixels before packing. A decimal density can
    // otherwise truncate a whole row or column at the far edge of a sheet.
    const w=Math.round(width*density),h=Math.round(height*density);
    if(w*height!==h*width) throw Error('Non-uniform pixel density');
    const columns=Math.min(Math.floor(side/w),Math.ceil(Math.sqrt(poses.size*height/width)));
    const rows=Math.ceil(poses.size/columns);
    if(rows*h>side) throw Error('Too many drawings for one sheet of '+width+' × '+height);
    checkDrawingMemory(0);
    const canvas=createCanvas(columns*w,rows*h);
    const c=canvas.getContext('2d');
    c.scale(w/width,h/height);
    for(const {p,id} of poses.values()){
      c.save();
      c.translate(id%columns*width+pivot,Math.floor(id/columns)*height+foot);
      paint(c,p);
      c.restore();
      checkDrawingMemory(id+1);
    }
    return {canvas,layout:{width,height,pivot,foot,columns,rows}};
  }
  return {index,finish};
}

function build(){
  // Reserve space in front of the waist for an outstretched arm and tray.
  const body=sheet(110,102.5,57.5,1.2,draw,42.5);
  const heads=sheet(54,50,46,2.5,head,28);
  const lower=library();
  const legs=sheet(90,120,110,1.4,leg,38.5);
  function limb(s,near) {
    const {x,y,size,facing,pose}=placement(s,near);
    return {x:pixel(x),y:pixel(y),size:pixel(size),facing,
      cell:legs.index(lower(pose)),rest:legs.index(lower(placement(s,near,true).pose))};
  }
  const states=performance();
  const frames=states.map(state=>{
    const [x,y,size]=state.point.map(pixel);
    const moving=joints(state),rest=joints(state,true),portrait=face(state);
    function piece(a,b,sheet,cel,still){
      return {x:pixel(a.x),y:pixel(a.y),size,facing:cel.direction,
        cell:sheet.index(cel),rest:sheet.index(still),restX:pixel(b.x),restY:pixel(b.y)};
    }
    // Nodding in profile projects to a smaller screen rotation as she turns.
    const angle=Math.round(state.pitch*Math.abs(Math.cos(state.headYaw))*10000)/10000||0;
    return {x,y,size,facing:state.direction,
      torso:piece(moving.hip,rest.hip,body,torso(state),torso(state,true)),
      head:{...piece(moving.chin,rest.chin,heads,portrait,face(state,true)),angle},
      far:limb(state,false),near:limb(state,true)};
  });
  const upper=body.finish(), lowerBody=legs.finish(), portraits=heads.finish();
  const hair=hairLayer(sheet,states,frames,upper,pixel);
  const {fps,delivery,bridge}=timeline;
  const tray={x:1313,y:791,width:56,height:32,arrives:delivery/fps,clears:42};
  const manifest={version:4,fps,...upper.layout,legs:lowerBody.layout,heads:portraits.layout,hair:hair.layout,tray,bridge,frames};
  return {atlas:upper.canvas,steps:lowerBody.canvas,heads:portraits.canvas,hair:hair.canvas,manifest};
}
module.exports={build};
