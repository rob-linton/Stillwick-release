'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {counts,fps}=require('./pose.cjs');
const draw=require('./draw.cjs');

const layout={width:200,height:240,pivot:128,foot:220,x:1444,y:860};
const density=1.75;
const w=layout.width*density,h=layout.height*density;

// Independently clear and mask one frame at a time. Never draw a mask over
// an adjacent cell. The reference point is on the landing, below the anvil.
function frame(c,action,i) {
  c.clearRect(0,0,w,h);
  c.save();
  c.scale(density,density);
  c.translate(layout.pivot,layout.foot-110);
  draw(c,action,i);
  c.restore();
}

// Share the ready pose and the still portions of the glance. Each cell
// index is independent of duration in the schedule.
function plan() {
  const clips={}, poses=[];
  for(const [action,length] of Object.entries(counts)) {
    const cells=[];
    for(let i=0;i<length;i++) {
      const ready=i===0 && ['work','watch','greet','receive','depart'].includes(action)
        || action==='work' && i<=2;
      if(ready && poses.length) cells.push(0);
      else if(action==='turn' && i===0) cells.push(clips.stand.cells[0]);
      else if(action==='depart' && i>=25) cells.push(clips.vacant.cells[0]);
      else if(action==='arrive') cells.push(clips.depart.cells[length-1-i]);
      else if(action==='watch' && ((i>=9&&i<=22)||i===27||i===28)) cells.push(cells[8]);
      else {
        cells.push(poses.length);
        poses.push({action,i});
      }
    }
    clips[action]={fps,cells};
  }
  const columns=13,rows=Math.ceil(poses.length/columns);
  return {data:{...layout,columns,rows,clips},poses};
}
function bake() {
  const {data,poses}=plan();
  const canvas=createCanvas(data.columns*w,data.rows*h), ctx=canvas.getContext('2d');
  const cell=createCanvas(w,h), c=cell.getContext('2d');
  for(let i=0;i<poses.length;i++) {
    frame(c,poses[i].action,poses[i].i);
    ctx.drawImage(cell,i%data.columns*w,Math.floor(i/data.columns)*h);
  }
  writeFileSync(join(__dirname,'Smith.png'),canvas.toBuffer('image/png'));
  writeFileSync(join(__dirname,'Smith.json'),JSON.stringify(data)+'\n');
  console.log('Smith',poses.length,'drawings',canvas.width,canvas.height,
    (canvas.width*canvas.height*4/1024**2).toFixed(2),'MiB RGBA');
}
if(require.main===module) bake();
module.exports={plan,frame,w,h};
