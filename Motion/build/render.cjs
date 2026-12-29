'use strict';
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { join, resolve } = require('node:path');
const { writeFile } = require('node:fs/promises');
const { duration: marketPeriod, makeScene } = require('./scene.cjs');
const { eastPeriod } = require('../effects/rail/timetable.cjs');
const { makeStreet } = require('./street.cjs');
const { tmpdir } = require('node:os');
const { mkdtempSync, rmSync } = require('node:fs');
const { makeMix } = require('../audio/mix.cjs');
const { createCanvas } = require('@napi-rs/canvas');

async function renderMovie() {
  const args = process.argv.slice(2);
  const side = args[0] === '--panel';
  const panel = side ? args.splice(0,2)[1] : 'Skygarden';
  // The 50 Hz ultrawide can hold each East frame for exactly two refreshes.
  const fps = panel === 'East' ? 25 : 24;
  const duration = panel === 'East' ? eastPeriod : marketPeriod;
  const frame = side ? await makeStreet(panel) : await makeScene();
  if (args[0] === '--still') {
    const t = Number(args[1] ?? 0);
    const path = args[2] || 'frame.png';
    const still = frame(t);
    const poster = path.endsWith('.jpg');
    // JPEG posters must have the same even crop and origin as the movie.
    // Keep the whole canvas for lossless artwork checks.
    if (poster && (still.width % 2 || still.height % 2)) {
      const cropped = createCanvas(still.width - still.width%2, still.height - still.height%2);
      cropped.getContext('2d').drawImage(still,0,0);
      await writeFile(path, cropped.toBuffer('image/jpeg',94));
    } else {
      await writeFile(path, still.toBuffer(poster ? 'image/jpeg' : 'image/png',94));
    }
    return;
  }
  const target = resolve(args[0] || panel+'.mp4');
  if (!target.endsWith('.mp4')) throw Error('Choose an MP4 path');
  const tmp = mkdtempSync(join(tmpdir(),'stillwick-'));
  process.on('exit',()=>rmSync(tmp,{recursive:true,force:true}));
  // Only the central market has an audio stream, even on three displays.
  const audio = side ? ['-map','0:v','-an'] :
    ['-i', makeMix(join(tmp,'morning.wav')), '-map','0:v','-map','1:a','-c:a','aac','-b:a','160k','-ar','48000'];
  const { width, height } = frame(0);
  const cmd = spawn('ffmpeg', [
    '-v','error','-n','-f','rawvideo','-pixel_format','rgba','-video_size',width+'x'+height,
    '-framerate',String(fps),'-i','pipe:0',...audio,'-t',String(duration),
    // H.264 4:2:0 needs even dimensions. Preserve the landmarks' origin.
    '-vf','crop=trunc(iw/2)*2:trunc(ih/2)*2:0:0,scale=out_color_matrix=bt709,format=yuv420p',
    '-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',
    '-c:v','libx264','-crf','17','-preset','medium','-threads','4','-g',String(15*fps),
    '-movflags','+faststart','-metadata','title=Stillwick | '+panel+' at work',target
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
