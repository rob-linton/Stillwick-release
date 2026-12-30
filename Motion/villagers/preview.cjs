'use strict';
// node Motion/villagers/preview.cjs snapshot.json still.png
// node Motion/villagers/preview.cjs snapshots.json preview.mp4
// One snapshot yields a full-size frame. An array plays in order at 24 fps.
const {readFileSync,writeFileSync}=require('node:fs');
const {once}=require('node:events');
const {spawn}=require('node:child_process');
const {createCanvas}=require('@napi-rs/canvas');
const {compositor}=require('./composite.cjs');

async function movie(render,frames,file) {
  if(!frames.length || !file.endsWith('.mp4')) throw Error('Use a nonempty array and MP4 output');
  const view=createCanvas(1584,992),c=view.getContext('2d');
  const encoder=spawn('ffmpeg',[
    '-nostdin','-v','error','-n','-f','rawvideo','-pixel_format','rgba',
    '-video_size',view.width+'x'+view.height,'-framerate','24','-i','pipe:0','-an',
    '-vf','scale=out_color_matrix=bt709,format=yuv420p','-colorspace','bt709',
    '-color_primaries','bt709','-color_trc','bt709','-c:v','libx264','-preset','veryfast',
    '-threads','4','-crf','15','-movflags','+faststart',file
  ],{stdio:['pipe','ignore','inherit']});
  const finished=once(encoder,'close');
  encoder.stdin.on('error',()=>{}); // Report the encoder exit code below.
  try {
    for(const [index,sample] of frames.entries()) {
      const frame=await render(sample);
      const rss=process.memoryUsage.rss();
      if(rss>2_600_000_000) throw Error('Review renderer exceeded 2.6 GB');
      if(index%120===0) console.log(sample.panel,index,'of',frames.length,
          Math.round(rss/1024**2),'MiB RSS');
      // Keep the same width for all panels. Letterbox wide streets.
      const h=frame.height*view.width/frame.width;
      c.fillRect(0,0,view.width,view.height);
      c.drawImage(frame,0,(view.height-h)/2,view.width,h);
      // Wait for the pipe to finish reading before reusing the pixel buffer.
      if(encoder.stdin.destroyed) break;
      if(!await new Promise(done=>encoder.stdin.write(view.data(),error=>done(!error)))) break;
    }
  } finally {
    encoder.stdin.end();
  }
  const [status]=await finished;
  if(status!==0) throw Error('Video encoder failed with status '+status);
}

async function main([input,output]) {
  if(!input || !output) throw Error('Expected an input snapshot JSON and output PNG or MP4');
  const frames=JSON.parse(readFileSync(input,'utf8')),render=compositor();
  if(Array.isArray(frames)) return movie(render,frames,output);
  if(!output.endsWith('.png')) throw Error('Use PNG output for one snapshot');
  const canvas=await render(frames);
  writeFileSync(output,canvas.toBuffer('image/png'));
}
main(process.argv.slice(2)).catch(error=>{console.error(error);process.exitCode=1;});
