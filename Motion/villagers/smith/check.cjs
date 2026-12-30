'use strict';
const assert=require('node:assert/strict');
const {join}=require('node:path');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {pose,counts,fps}=require('./pose.cjs');
const {frame,plan,w,h}=require('./bake.cjs');
const {footprint,support,travel}=require('./stride.cjs');
const data=require('./Smith.json');
const {tray}=require('../../residents/Delivery.json');

async function check() {
  const image=await loadImage(join(__dirname,'Smith.png'));
  const {columns,rows,clips}=data;
  const {data:expected,poses}=plan();
  assert.deepEqual(data,expected,'Run node bake.cjs after changing the layout');
  assert.deepEqual([image.width,image.height],[columns*w,rows*h]);
  assert(image.width*image.height*4<120*1024**2,'Smith sheet exceeds its 120 MiB budget');
  const sheet=createCanvas(image.width,image.height), cell=createCanvas(w,h);
  sheet.getContext('2d').drawImage(image,0,0);
  const pixels=sheet.data();
  const ctx=cell.getContext('2d');
  let count=0;
  for(const [action,n] of Object.entries(counts)) {
    const clip=clips[action];
    assert.equal(clip.cells.length,n);
    const travels=['stand','turn','walk'].includes(action);
    if(!travels && action!=='vacant' && action!=='arrive')
      assert.equal(clip.cells[0],clips.rest.cells[0],'A work clip must begin at rest');
    assert.equal(clip.fps,fps);
    for(let i=0;i<n;i++){
      const id=clip.cells[i], at=action+' frame '+i;
      assert(Number.isInteger(id) && id>=0 && id<poses.length,at+' invalid index');
      const left=id%columns*w,top=Math.floor(id/columns)*h;
      frame(ctx,action,i);
      const fresh=cell.data();
      let inside=0,edge=0,diff=0;
      for(let y=0;y<h;y++) for(let x=0;x<w;x++){
        const p=4*(y*w+x), q=4*((top+y)*image.width+left+x);
        for(let k=0;k<4;k++) diff=Math.max(diff,Math.abs(pixels[q+k]-fresh[p+k]));
        if(fresh[p+3]){
          inside++;
          if(!x||!y||x===w-1||y===h-1)edge++;
        }
      }
      assert(inside>0 && edge===0,at+' empty or clipped at '+edge+' pixels');
      assert(diff<=2,at+' mismatch by '+diff+' levels against fresh drawing');
      // Anvil pedestal stays in front, and a solid sole stays on its stone.
      const alpha=(x,y)=>fresh[4*(Math.floor(y*h/data.height)*w+Math.floor(x*w/data.width))+3];
      if(!travels) assert.equal(alpha(105,195),0,at+' passed through the anvil');
      if(['rest','work','watch','greet','receive'].includes(action))
        assert.equal(alpha(90,229),255,at+' boot lost contact');
      if(travels) {
        let contact=false;
        for(let x=80;x<180;x++) if(alpha(x,216)>0) contact=true;
        assert(contact,at+' both boots are off the paving');
      }
      count++;
    }
  }
  assert.deepEqual(clips.arrive.cells,clips.depart.cells.slice().reverse());
  assert.equal(clips.depart.cells.at(-1),clips.vacant.cells[0]);
  assert.equal(clips.turn.cells[0],clips.stand.cells[0]);
  assert.equal(clips.walk.cells.length,fps);
  assert.equal(travel,80);
  // The centre of rotation moves from heel to toe. Its world coordinate
  // relative to the corresponding edge must stay still throughout support.
  for(let i=0;i<=fps*support;i++) {
    const boot=footprint(i/fps,109),pivot=boot.angle>0?9:-22;
    const contact=boot.x+pivot*(Math.cos(boot.angle)-1)-travel*i/fps;
    assert(Math.abs(contact+travel*support/2)<.00001);
    assert(Math.abs(boot.y+pivot*Math.sin(boot.angle)-109)<.00001);
  }
  const p=pose('receive',fps);
  assert(p.carry && !pose('receive',fps-1).carry);
  assert.equal(p.wrist.x+data.x-13,tray.x+tray.width/2,'Tray missed the stool');
  assert.equal(p.wrist.y+data.y-111,tray.y+25,'Tray height changed');
  console.log(count,'smith frames verified, including stride, doorway, anvil depth and tray transfer');
}
if(require.main===module) check().catch(e=>{console.error(e);process.exitCode=1;});
module.exports=check;
