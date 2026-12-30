'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const assert=require('node:assert/strict');
const {createCanvas}=require('@napi-rs/canvas');
const {density,layout}=require('../neighbours/bake.cjs');
const cast=require('../families/wardrobe.cjs');
const draw=require('../families/draw.cjs');
const {anchors}=require('../families/markers.cjs');
const act=require('./acting.cjs');
const jobs={
  sower:{...cast.florist,top:'moss',bottom:'pine',trim:'gold'},
  reaper:{...cast.florist,top:'moss',bottom:'pine',trim:'gold'},
  miller:{...cast.clockmaker,top:'indigo',bottom:'umber',trim:'ivory'},
  tailor:{...cast.musician,top:'plum',bottom:'navy',trim:'gold'},
  embroiderer:{...cast.musician,top:'plum',bottom:'navy',trim:'gold'},
  apron:{...cast.musician,top:'plum',bottom:'navy',trim:'gold'},
  joiner:{...cast.carpenter},
};
const clips={stand:1,walk:24,turn:12,teach:48};

function bake(name,proof,row) {
  const path=join(__dirname,'Family-'+name);
  const data={...layout,width:148,columns:11,rows:8,clips:{},neck:[],palm:[]};
  const w=data.width*density,h=data.height*density;
  const atlas=createCanvas(w*data.columns,h*data.rows), sheet=atlas.getContext('2d');
  const cell=createCanvas(w,h),c=cell.getContext('2d'),r={...jobs[name],name};
  let k=0;
  for(const [action,count] of Object.entries(clips)) {
    const cells=[];
    for(let i=0;i<count;i++) {
      c.clearRect(0,0,w,h);
      c.save();c.scale(density,density);c.translate(data.pivot,data.foot);
      const pose=draw(c,r,action==='teach'?'stand':action,i,
        p=>act(p,action,i));
      c.restore();
      const {neck,palm}=anchors(pose);
      data.neck.push(neck);data.palm.push(palm);
      const pixels=c.getImageData(0,0,w,h).data;
      const inside=j=>pixels[4*j+3]===0;
      for(let x=0;x<w;x++)assert(inside(x)&&inside(w*(h-1)+x),name+' '+action+' vertical '+i);
      for(let y=0;y<h;y++)assert(inside(w*y)&&inside(w*(y+1)-1),name+' '+action+' horizontal '+i);
      if(proof&&action==='teach'&&[0,12,21,27,33].includes(i))
        proof.drawImage(cell,w*[0,12,21,27,33].indexOf(i),h*row);
      sheet.drawImage(cell,k%data.columns*w,Math.floor(k/data.columns)*h);
      cells.push(k++);
    }
    data.clips[action]={fps:24,cells};
  }
  assert(k<=data.columns*data.rows);
  writeFileSync(path+'.png',atlas.toBuffer('image/png'));
  writeFileSync(path+'.json',JSON.stringify(data)+'\n');
  console.log(name,k,'drawings',w*data.columns,h*data.rows);
}
const proof=createCanvas(5*148*density,Object.keys(jobs).length*layout.height*density);
const ctx=proof.getContext('2d');
ctx.fillStyle='#ffeccd';ctx.fillRect(0,0,proof.width,proof.height);
Object.keys(jobs).forEach((name,row)=>bake(name,ctx,row));
if(process.argv[2]) writeFileSync(process.argv[2],proof.toBuffer('image/png'));
