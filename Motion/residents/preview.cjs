'use strict';
// Review a whole errand with the existing sound and movies. This export
// is for viewing only. Both Mac hosts use the independent layers directly.
const {spawn}=require('node:child_process');
const {once}=require('node:events');
const {join,resolve}=require('node:path');
const {renderer}=require('./render.cjs');
const {fps,frames}=require('./Delivery.json');

async function preview() {
  const file=resolve(process.argv[2] || 'Delivery.mp4');
  if (!file.endsWith('.mp4')) throw Error('Supply an MP4 output path');
  // Sample the sprite sheets directly at movie size, including the face
  // and small props which contain detail finer than the route grid.
  const paint=await renderer({scale:2}), seconds=frames.length/fps;
  const {width,height}=paint(0);
  const encoder=spawn('ffmpeg',[
    '-nostdin','-v','error','-n','-stream_loop','-1','-i',join(__dirname,'../Skygarden.mp4'),
    '-f','rawvideo','-pix_fmt','rgba','-s',width+'x'+height,'-r',String(fps),'-i','pipe:0',
    // Rebuild video timestamps at the loop boundary, independent of AAC padding.
    '-filter_complex','[0:v]setpts=N/(24*TB),fps='+fps+'[street];'+
      '[street][1:v]overlay=shortest=1:format=yuv420[v]',
    '-map','[v]','-map','0:a:0','-af','atrim=end_sample=2160000,aloop=loop=-1:size=2160000,afade=t=out:st='+(seconds-.7)+':d=0.7',
    '-t',String(seconds),'-c:a','aac','-b:a','160k','-c:v','libx264','-r',String(fps),'-crf','15',
    '-preset','veryfast','-threads','6','-movflags','+faststart',file
  ],{stdio:['pipe','ignore','inherit']});
  const finished=once(encoder,'close');
  encoder.stdin.on('error',()=>{});
  // Wait until the encoder has consumed the data before reusing the layer.
  for(let i=0;i<frames.length;i++) {
    const rgba=paint(i/fps).data();
    const ok=await new Promise(done=>encoder.stdin.write(rgba,error=>done(!error)));
    if(!ok) break;
  }
  encoder.stdin.end();
  const [status]=await finished;
  if(status!==0) throw Error('Preview export failed');
  console.log('Saved',file);
}
preview().catch(error=>{ console.error(error); process.exitCode=1; });
