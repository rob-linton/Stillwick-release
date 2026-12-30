'use strict';
const { execFileSync } = require('node:child_process');
const { join } = require('node:path');
const { landings } = require('../effects/splashes.cjs');

// Three cuts of the same splash recording, in landing order. The short MP3
// has the initial click softened. Trim and fade before changing the pitch.
const splashes = [
  { start: .925, length: .71, speed: .94, gain: 1.23 },
  { start: 1.70, length: .39, speed: 1.10, gain: 1.19 },
  { start: .063, length: .51, speed: 1.03, gain: 1.36 }
];

function splashFilters() {
  return splashes.map(({start,length,speed,gain}, i) =>
    `[cut${i}]atrim=start=${start}:duration=${length},asetpts=PTS-STARTPTS,` +
    `afade=t=in:d=0.009,afade=t=out:st=${length-.12}:d=0.12,` +
    `asetrate=${Math.round(48000*speed)},aresample=48000,volume=${gain},` +
    `adelay=${Math.round(landings[i]*48000)}S:all=1[fish${i}]`);
}

// The three continuous beds run for 45 seconds after gapless decoding.
function makeMix(target, night = false) {
  const filters = [
    '[0:a]highpass=f=55,lowpass=f=12500,acompressor=threshold=0.065:ratio=2.7:attack=6:release=150:makeup=1.25[creek]',
    night ? '[1:a]volume=0[forge]' : '[1:a]volume=1.1[forge]',
    night ? '[2:a]volume=0.56[glass]' : '[2:a]volume=1.1[glass]',
    '[3:a]asplit=3[cut0][cut1][cut2]',
    ...splashFilters(),
    '[creek][forge][glass][fish0][fish1][fish2]amix=inputs=6:normalize=0:duration=first,volume=1.35,' +
      'alimiter=limit=0.80:attack=4:release=100:level=false:latency=true,atrim=end_sample=2160000[mix]'
  ];
  execFileSync('ffmpeg', [
    '-v','error','-n',
    '-i',join(__dirname,night ? '../../ASSETS/Stillwick-Dusk.mp3' : '../../ASSETS/Stillwick-Morning.mp3'),
    '-i',join(__dirname,'workshop.mp3'),
    '-i',join(__dirname,'wind-bells.mp3'),
    '-i',join(__dirname,'splash.mp3'),
    '-filter_complex',filters.join(';'),'-map','[mix]',
    '-ar','48000','-ac','2','-c:a','pcm_s16le',...(night ? ['-bitexact'] : []),target
  ], {stdio:'inherit'});
  return target;
}
if (require.main === module) makeMix(process.argv[2] || 'Skygarden.wav', process.argv[3] === '--night');
module.exports = { makeMix };
