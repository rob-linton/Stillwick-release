'use strict';
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { join, resolve } = require('node:path');
const { writeFile } = require('node:fs/promises');
const { duration, makeScene } = require('./scene.cjs');
const { tmpdir } = require('node:os');
const { mkdtempSync, rmSync } = require('node:fs');
const { makeMix } = require('../audio/mix.cjs');

async function renderMovie() {
  const fps = 24;
  const frame = await makeScene();
  if (process.argv[2] === '--still') {
    const t = Number(process.argv[3] ?? 0);
    await writeFile(process.argv[4] || 'frame.png', frame(t).toBuffer('image/png'));
    return;
  }
  const target = resolve(process.argv[2] || 'Skygarden.mp4');
  if (!target.endsWith('.mp4')) throw Error('Choose an MP4 path');
  const tmp = mkdtempSync(join(tmpdir(),'stillwick-'));
  process.on('exit',()=>rmSync(tmp,{recursive:true,force:true}));
  const sound = makeMix(join(tmp,'morning.wav'));
  const cmd = spawn('ffmpeg', [
    '-v','error','-n','-f','rawvideo','-pixel_format','rgba','-video_size','1585x992',
    '-framerate',String(fps),'-i','pipe:0','-i',sound,
    '-map','0:v','-map','1:a','-t',String(duration),
    // Omit one rightmost column for even-sized 4:2:0 video. Artwork stays untouched.
    '-vf','crop=1584:992:0:0,scale=out_color_matrix=bt709,format=yuv420p',
    '-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',
    '-c:v','libx264','-crf','20','-preset','medium','-threads','4','-g',String(15*fps),
    '-c:a','aac','-b:a','160k','-ar','48000','-movflags','+faststart',
    '-metadata','title=Stillwick | Skygarden at work',target
  ],{stdio:['pipe','ignore','inherit']});
  const finished = once(cmd,'close');
  cmd.stdin.on('error',()=>{}); // An encoder error is reported by its exit code below.
  for (let i=0; i<duration*fps; i++) {
    const pixels = frame(i/fps).data();
    if (cmd.stdin.destroyed) break;
    if (!cmd.stdin.write(pixels)) {
      const ok = await new Promise(done => {
        function release() {
          cmd.stdin.off('drain',release);
          cmd.stdin.off('close',release);
          done(!cmd.stdin.destroyed);
        }
        cmd.stdin.once('drain',release);
        cmd.stdin.once('close',release);
      });
      if (!ok) break;
    }
    if (!(i%(fps*5))) console.log('Rendered', i/fps,'of',duration,'seconds');
  }
  cmd.stdin.end();
  const [status] = await finished;
  if (status !== 0) throw Error('The video encoder failed, exit '+status);
  console.log('Saved',target);
}
renderMovie().catch(err=>{ console.error(err); process.exitCode=1; });
