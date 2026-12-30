'use strict';
const assert = require('node:assert/strict');
const { createCanvas } = require('@napi-rs/canvas');
const { mkdtempSync, rmSync } = require('node:fs');
const { join } = require('node:path');
const { tmpdir } = require('node:os');
const { execFileSync } = require('node:child_process');
const { effects, duration, makeScene } = require('../build/scene.cjs');
const { makeMix } = require('../audio/mix.cjs');
const { makeStreet } = require('../build/street.cjs');
const { eastPeriod } = require('../effects/rail/timetable.cjs');
const checkVillage = require('./village.cjs');
const checkAerial = require('./aerial.cjs');
const checkAirships = require('./airship.cjs');
const checkRiver = require('./river.cjs');
const checkTrams = require('./tram.cjs');
const checkResident = require('./resident.cjs');
const {checkMasters,checkDepth} = require('./masters.cjs');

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
  checkVillage();
  checkAerial();
  checkAirships();
  checkRiver();
  checkTrams();
  checkMasters();
  await checkResident();
  const scene = await makeScene();
  const opening = scene(0);
  assert.deepEqual([opening.width,opening.height], [3168,1984], 'Skygarden output size');
  const first = Buffer.from(opening.data());
  scene(18);
  assert(first.equals(scene(duration).data()), 'Composed image changes after seeking');
  for (const panel of ['West','East']) {
    const paint = await makeStreet(panel);
    const firstFrame = paint(0);
    checkDepth(panel,firstFrame);
    assert.deepEqual([firstFrame.width, firstFrame.height], [3440, 1440], panel+' output size');
    const start = Buffer.from(firstFrame.data());
    assert(!start.equals(paint(.65).data()), panel+' appears static');
    const period = panel === 'East' ? eastPeriod : duration;
    assert(start.equals(paint(period).data()), panel+' fails to close the loop');
    if (panel === 'East') {
      // The market soundtrack repeats twice. Keep the koi in phase while
      // allowing the tram to make a different journey in the second half.
      const firstTrip = Buffer.from(paint(12).data());
      const secondTrip = paint(12+duration).data();
      const river = firstFrame.width * 900 * 4;
      assert(firstTrip.subarray(river).equals(secondTrip.subarray(river)), 'East river drift');
      assert(!firstTrip.equals(secondTrip), 'East tram repeated after only one market loop');
    }
    console.log('Motion and loop verified for', panel);
  }
  checkAudio();
}
check().catch(error => { console.error(error); process.exitCode = 1; });
