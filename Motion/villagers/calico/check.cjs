'use strict';
const assert=require('node:assert/strict');
const {join}=require('node:path');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const build=require('./atlas.cjs');
const {durations,motion}=require('./motion.cjs');
const {step,distance}=require('./stride.cjs');
const saved=require('./Calico.json');

function checkCells(sheet,{clips,columns,rows,width,height}) {
  const w=sheet.width/columns,h=sheet.height/rows;
  assert.deepEqual([w,h],[width*2,height*2]);
  const data=sheet.data();
  const used=new Set();
  for(const [name,{fps,cells}] of Object.entries(clips)) {
    assert.equal(cells.length/fps,durations[name],name+' duration');
    assert.equal(fps,name==='walk'?24:20);
    if(name!=='rest') assert(new Set(cells).size>5,name+' lacks movement');
    for(const id of cells) {
      if(used.has(id)) continue;
      assert(Number.isInteger(id) && id>=0 && id<columns*rows,name+' outside atlas');
      used.add(id);
      const x0=id%columns*w,y0=Math.floor(id/columns)*h;
      let covered=0;
      for(let i=0;i<h;i++) for(let j=0;j<w;j++) {
        const a=data[4*((y0+i)*sheet.width+x0+j)+3];
        if(a===0) continue;
        if(i<1 || i>=h-1 || j<1 || j>=w-1) assert.fail(name+' frame '+id+' touches border at '+j+','+i);
        if(a>170) covered++;
      }
      assert(covered>1350,name+' empty or incomplete');
    }
  }
  assert.equal(used.size,Math.max(...used)+1);
  assert(data.length<=32*1024**2,'Calico decoded memory budget');
  return used.size;
}

// Test paw positions in the street, including the seam across two strides.
function pawContacts(){
  assert.equal(distance/2,32);
  for(const front of [true,false]) for(const near of [true,false]){
    let held,plants=0;
    for(let f=0;f<48;f++) {
      const t=f/24;
      const p=step(t,front,near);
      if(!p.grounded){ held=undefined;continue; }
      const x=p.x+t*distance;
      if(held===undefined) held=x;
      assert(Math.abs(held-x)<1e-6,'Sliding paw at frame '+f);
      assert(p.y===(near?0:-3),'Ground contact changed');
      plants++;
    }
    assert(plants>=26 && plants<=30,'Unexpected paw duty cycle');
  }
}

function handoffs(clips) {
  for(const [end,start] of [['watch','rest'],['startle','watch'],['groom','watch'],
    ['rise','walk'],['sit','watch'],['lie','nap'],['wake','watch'],['nap','nap']]) {
    const last=motion(end,durations[end]),first=motion(start,0);
    for(const [key,n] of Object.entries(first))
      assert(Math.abs(last[key]-n)<1e-8,end+' to '+start+' pose mismatch '+key);
  }
  assert.equal(clips.rest.cells[0],clips.watch.cells[0]);
  assert.equal(clips.sit.cells[0],clips.walk.cells[0]);
  assert.equal(clips.wake.cells[0],clips.nap.cells[0]);
  for(const clip of ['startle','groom','turn','rise','lie'])
    assert.equal(clips[clip].cells[0],clips.rest.cells[0],clip+' must start seated');
  const turned=motion('turn',durations.turn),rest=motion('rest',0);
  for(const [key,value] of Object.entries(rest)) {
    const expected=['side','head','gaze'].includes(key)?-value:key==='switchFeet'?1:value;
    assert(Math.abs(turned[key]-expected)<1e-8,'Turn must end facing left at rest, '+key);
  }
}

async function checkCalico() {
  const {sheet,manifest}=build();
  assert.deepEqual(saved,manifest,'Rebuild Calico.json');
  const count=checkCells(sheet,manifest);
  handoffs(manifest.clips);
  pawContacts();
  const image=await loadImage(join(__dirname,'Calico.png'));
  assert.deepEqual([image.width,image.height],[sheet.width,sheet.height]);
  const baked=createCanvas(image.width,image.height);
  baked.getContext('2d').drawImage(image,0,0);
  assert(baked.data().equals(sheet.data()),'Rebuild Calico.png');
  console.log(count,'calico drawings, paw contacts and clip transitions verified');
}
if(require.main===module) checkCalico().catch(e=>{console.error(e);process.exitCode=1;});
module.exports=checkCalico;
