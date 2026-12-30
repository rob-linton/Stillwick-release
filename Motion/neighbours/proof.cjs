'use strict';
// Offline drawing review. This uses the same vector layers as bake.cjs.
// The native host reads the finished books and adds the river tackle.
const {spawn}=require('node:child_process');
const {once}=require('node:events');
const {mkdirSync,writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {gradient,line,rivet}=require('./paint.cjs');
const {stride,fps,clips}=require('./pose.cjs');
const cast=require('./cast.cjs');
const draw=require('./draw.cjs');

const output=join(__dirname,'../../Build/Stage06/art');
const width=1600,height=920;
const canvas=createCanvas(width,height),c=canvas.getContext('2d');
const roles=['baker','fruit','post','fisher','elder','child','merchant','tea'];
const labels=['Baker','Fruit seller','Postman','Fisherman','Elder','Child','Merchant','Tea keeper'];
const sequence=['walk','turn','walk','turn','greet','work','idle','pass'];
const caption={walk:'Walking',turn:'Turning',greet:'Greeting',work:'At work',idle:'Looking around',pass:'Reaching to trade'};

function label(text,x,y,font,colour,align='left') {
  c.fillStyle=colour; c.font=font; c.textAlign=align; c.fillText(text,x,y);
}

function render(action,i,back=false) {
  c.fillStyle='#183647'; c.fillRect(0,0,width,height);
  label('Stillwick',43,51,'bold 37px Georgia','#f7edd2');
  line(c,230,20,230,54,1.5,'#cea85d');
  label('VILLAGE RESIDENTS',256,46,'bold 21px Helvetica','#b8ded4');
  label(caption[action],1556,48,'italic 29px Georgia','#f4cd87','right');
  for(const [n,key] of roles.entries()) {
    const x=n%4*400,y=76+Math.floor(n/4)*422;
    const light=(n+Math.floor(n/4))%2;
    c.fillStyle=gradient(c,x,y,x+260,y+400,light?
      ['#c6dbd2','#e6ebd7','#ede4bf']:['#a4c9cc','#d4e2d9','#efe1c9']);
    c.fillRect(x,y,400,422);
    c.fillStyle='#f3e6ca'; c.fillRect(x,y+350,400,72);
    line(c,x,y+350,x+400,y+350,1.6,'#b78a55');
    const offset=action==='walk'?stride*i/fps:0;
    const dx=action==='turn'?(back?0:stride):back?stride-offset:offset;
    c.save();
    c.translate(x+200+(dx-16)*1.5,y+350);
    c.scale(back?-1.5:1.5,1.5);
    draw(c,cast[key],action,i);
    c.restore();
    label(labels[n],x+200,y+395,'bold 26px Georgia','#243849','center');
    if(n%4) line(c,x,y,x,y+422,1.24,'#6f8c8a57');
    if(n>=4) line(c,x,y,x+400,y,2,'#b78a55');
    rivet(c,x+28,y+386,4.48);
    rivet(c,x+372,y+386,4.48);
  }
}
async function video() {
  const ff=spawn('ffmpeg',['-hide_banner','-loglevel','error','-y','-f','rawvideo',
    '-pixel_format','rgba','-video_size',width+'x'+height,'-framerate',String(fps),
    '-i','pipe:0','-an','-c:v','libx264','-threads','3','-preset','fast',
    '-crf','15','-pix_fmt','yuv420p','-movflags','+faststart',join(output,'Neighbours.mp4')],
    {stdio:['pipe','ignore','inherit']});
  const done=once(ff,'close');
  let back=false;
  for(const action of sequence) {
    for(let i=0;i<clips[action];i++) {
      render(action,i,back);
      if(!ff.stdin.write(canvas.data())) await once(ff.stdin,'drain');
    }
    if(action==='turn') back=!back;
  }
  ff.stdin.end();
  const [code]=await done;
  if(code!==0) throw new Error('ffmpeg exited '+code);
}
if(require.main===module) {
  mkdirSync(output,{recursive:true});
  render('work',24);
  writeFileSync(join(output,'Neighbours.png'),canvas.toBuffer('image/png'));
  if(process.argv.includes('--video')) video().catch(e=>{console.error(e);process.exitCode=1;});
}
