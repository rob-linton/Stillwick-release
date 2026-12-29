'use strict';
const assert = require('node:assert/strict');
const { createCanvas } = require('@napi-rs/canvas');
const { mkdtempSync, rmSync } = require('node:fs');
const { join } = require('node:path');
const { tmpdir } = require('node:os');
const { execFileSync } = require('node:child_process');
const { effects, duration, makeScene } = require('../build/scene.cjs');
const { makeMix } = require('../audio/mix.cjs');

function checkMotion(id) {
  const draw = require('../effects/' + id + '.cjs');
  function frame(t) {
    const canvas = createCanvas(1585, 992);
    draw(canvas.getContext('2d'), t);
    return Buffer.from(canvas.data());
  }
  const first = frame(0);
  assert(!first.equals(frame(.65)), id + ' appears static');
  assert(first.equals(frame(duration)), id + ' fails to close the loop');
  console.log('Motion and loop verified for', id);
}

function checkAudio() {
  const tmp = mkdtempSync(join(tmpdir(), 'stillwick-test-'));
  try {
    const wav = makeMix(join(tmp,'sound.wav'));
    const audio = execFileSync('ffmpeg', ['-v','error','-i',wav,'-f','s16le','-'],
      {maxBuffer: 10 * 1024 * 1024});
    assert.equal(audio.length, duration * 48000 * 2 * 2);
    let peak = 0;
    for (let i = 0; i < audio.length; i += 2)
      peak = Math.max(peak, Math.abs(audio.readInt16LE(i)));
    assert(peak > 1000 && peak < 30000, 'Check for silence or overload');
    console.log('Verified stereo mix length and headroom');
  } finally {
    rmSync(tmp,{recursive:true,force:true});
  }
}

async function check() {
  effects.forEach(checkMotion);
  const scene = await makeScene();
  const first = Buffer.from(scene(0).data());
  scene(18);
  assert(first.equals(scene(duration).data()), 'Composed image changes after seeking');
  checkAudio();
}
check().catch(error => { console.error(error); process.exitCode = 1; });
