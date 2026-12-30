'use strict';
const {spawn}=require('node:child_process');
const {once}=require('node:events');
const {join}=require('node:path');
const {writeFileSync}=require('node:fs');
const {createCanvas}=require('@napi-rs/canvas');
const {frame,plan}=require('../bake.cjs');
const {layout,w,h,density}=require('../../neighbours/bake.cjs');
const {fps,stride}=require('../../neighbours/pose.cjs');
const looks=require('../wardrobe.cjs');
const {width,height,header,columns,slot,row,ground,backdrop}=require('./backdrop.cjs');

const pairs=[
  ['School friends','child','girl','wave'],
  ['Courtship','florist','teacher','bow'],
  ['A wedding','bride','groom','give'],
  ['A new arrival','parent','teacher','teach'],
  ['Passing on the bakery','retired','successor','give'],
  ['Remembrance','maiden','elder','mourn'],
];
const studies=[
  ['Tying a bouquet','florist'],['Setting a peg','carpenter'],['Measuring a remedy','doctor'],
  ['Tracing a line','teacher'],['Winding a watch','clockmaker'],['Playing the flute','musician'],
];
const {data,poses}=plan(),canvas=createCanvas(width,height),c=canvas.getContext('2d');
const cel=createCanvas(w,h),ctx=cel.getContext('2d');
const table=backdrop('Crafts and lessons',studies.map(s=>s[0]));
const family=backdrop('Through the years',pairs.map(s=>s[0]));

function resident(name,action,i,x,face=1) {
  const scale={child:.69,girl:.73,maiden:.87,elder:.92}[name]||1;
  const cells=data.clips[action].cells;
  const pose=poses[cells[Math.min(cells.length-1,Math.max(0,i))]];
  frame(ctx,looks[name],pose.action,pose.i);
  c.save(); c.translate(x,0); c.scale(face*scale,scale);
  c.drawImage(cel,-layout.pivot*density,-layout.foot*density); c.restore();
}
function render(t,still=false) {
  const crafts=t<144;
  c.drawImage(crafts?table:family,0,0);
  for(const [k,[,first,second,action]] of (crafts?studies:pairs).entries()) {
    c.save(); c.translate((k%columns+.5)*slot,header+Math.floor(k/columns)*row+ground);
    if(crafts) {
      const range=stride*density;
      if(t<24) resident(first,'walk',t,range*(t/24-1));
      else if(t<60) resident(first,'teach',t-24,0);
      else if(t<72) resident(first,'turn',t-60,0);
      else if(t<108) resident(first,'teach',t-72,0,-1);
      else if(t<132) resident(first,'walk',t-108,-range*(t-108)/24,-1);
      else resident(first,'turn',t-132,-range,-1);
    } else {
      const gap=action==='give'?70:action==='wave'?68:84;
      const secondAction=action==='teach'?'bow':action;
      const i=still&&action==='mourn'?21:(t-144)%96;
      const scene=i<48?action:'bow',answer=i<48?secondAction:'bow';
      resident(first,scene,i%48-3,-gap);
      resident(second,answer,i%48-(scene==='give'?3:8),gap,-1);
    }
    c.restore();
  }
}
async function reel(folder,video) {
  for(const [label,t] of [['Crafts',38],['Generations',159]]) {
    render(t,true);
    writeFileSync(join(folder,label+'.png'),canvas.toBuffer('image/png'));
  }
  if(!video) return;
  const out=join(folder,'Families.mp4');
  const ff=spawn('ffmpeg',['-y','-loglevel','error','-f','rawvideo','-pixel_format','rgba',
    '-video_size',width+'x'+height,'-framerate',String(fps),'-i','pipe:0','-an',
    '-c:v','libx264','-threads','2','-preset','fast','-crf','15','-pix_fmt','yuv420p',
    '-movflags','+faststart',out],{stdio:['pipe','ignore','inherit']});
  const done=once(ff,'close');
  for(let t=0;t<240;t++) {
    render(t);
    if(!ff.stdin.write(canvas.data())) await once(ff.stdin,'drain');
  }
  ff.stdin.end();
  const [code]=await done;
  if(code!==0) throw new Error('FFmpeg exited '+code);
  console.log(out);
}
module.exports=reel;
