'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {writeFileSync}=require('node:fs');
const assert=require('node:assert/strict');
const {join}=require('node:path');
const mender=require('./mender.cjs');
const {engine,bed,spoke,collar}=require('./engine.cjs');
const {flour,grain,fruit,iron,puff,marker,gleam}=require('./load.cjs');
const {anchors}=require('../families/markers.cjs');
const {layout}=require('../neighbours/bake.cjs');
const parts={
  engine,bed,spoke,collar,
  flour:c=>flour(c,0,0,0),grain:c=>grain(c,0,0,0),fruit:c=>fruit(c,0,0,0),iron,
  puff,marker,gleam
};

function bake(name,grid,clips,columns,density,draw) {
  const data={...grid,x:0,y:0,columns,clips:{}};
  const cells=[];
  for(const [key,count] of Object.entries(clips)) {
    const ids=[];
    for(let i=0;i<count;i++) {
      ids.push(cells.length); cells.push({key,i});
    }
    data.clips[key]={fps:24,cells:ids};
  }
  data.rows=Math.ceil(cells.length/columns);
  const w=grid.width*density,h=grid.height*density;
  const cell=createCanvas(w,h),c=cell.getContext('2d');
  const atlas=createCanvas(w*columns,h*data.rows);
  const sheet=atlas.getContext('2d');
  for(const [k,{key,i}] of cells.entries()) {
    c.clearRect(0,0,w,h);
    c.save(); c.lineJoin=c.lineCap='round'; c.scale(density,density); c.translate(grid.pivot,grid.foot);
    const drawing=draw(c,key,i);
    if(drawing) {
      data.neck??=[];
      if(drawing.down!==undefined) {
        for(const {hand,shoulder} of [drawing.near,drawing.far]) {
          assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<60,key+' reach');
        }
        if(key==='drive'&&i===12) {
          const {hand}=drawing.near;
          // The 32-unit mallet ends on the 65-unit rear hub, 35
          // above the paving. The near boot is two units closer.
          assert.equal(drawing.angle,0);
          assert.equal(132-hand.x-32,65);
          assert(Math.abs(2+drawing.p.hip+hand.y+35)<10);
        }
      }
      const [x,y]=anchors(drawing).neck;
      data.neck.push([x+grid.pivot-layout.pivot,y+grid.foot-layout.foot]);
    }
    c.restore();
    // Keep a transparent border against sampling a neighbouring cell.
    for(const [x,y,u,v] of [[0,0,2,h],[w-2,0,2,h],[0,0,w,2],[0,h-2,w,2]]) {
      const pixels=c.getImageData(x,y,u,v).data;
      if(pixels.some((b,index)=>index%4===3&&b>0)) throw Error(key+' '+i+' edge '+[x,y,u,v]);
    }
    sheet.drawImage(cell,k%columns*w,Math.floor(k/columns)*h);
  }
  writeFileSync(join(__dirname,name+'.png'),atlas.toBuffer('image/png'));
  writeFileSync(join(__dirname,name+'.json'),JSON.stringify(data)+'\n');
  console.log(name,cells.length,'paintings',atlas.width,atlas.height,atlas.width*atlas.height*4,'image bytes');
}
if(require.main===module) {
  bake('Cart',{width:256,height:196,pivot:128,foot:188},
    Object.fromEntries(Object.keys(parts).map(k=>[k,1])),4,2,(c,key)=>{
      if(['spoke','puff','collar','gleam'].includes(key)) c.translate(0,-90);
      parts[key](c);
    });
  bake('Family-mender',{...layout,width:148,pivot:56},mender.counts,12,1.5,mender.draw);
}
