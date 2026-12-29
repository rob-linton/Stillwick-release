'use strict';
const { execFileSync } = require('node:child_process');
const { join } = require('node:path');

// Each track is exactly 45 seconds after gapless decoding. Keep birds in front.
function makeMix(target) {
  const filters = [
    '[0:a]highpass=f=55,lowpass=f=12500,acompressor=threshold=0.065:ratio=2.7:attack=6:release=150:makeup=1.25[creek]',
    '[1:a]volume=1.1[forge]',
    '[2:a]volume=1.1[glass]',
    '[creek][forge][glass]amix=inputs=3:normalize=0:duration=first,volume=1.35,' +
      'alimiter=limit=0.80:attack=4:release=100:level=false:latency=true,atrim=end_sample=2160000[mix]'
  ];
  execFileSync('ffmpeg', [
    '-v','error','-n',
    '-i',join(__dirname,'../../ASSETS/Stillwick-Morning.mp3'),
    '-i',join(__dirname,'workshop.mp3'),
    '-i',join(__dirname,'wind-bells.mp3'),
    '-filter_complex',filters.join(';'),'-map','[mix]',
    '-ar','48000','-ac','2','-c:a','pcm_s16le',target
  ], {stdio:'inherit'});
  return target;
}
if (require.main === module) makeMix(process.argv[2] || 'Skygarden.wav');
module.exports = { makeMix };
