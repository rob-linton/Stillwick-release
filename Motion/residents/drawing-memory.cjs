'use strict';

// Canvas pixels live outside V8's managed heap. Sample the process between
// drawings so a retained sheet per frame stops the exporter early. This is
// an offline build safeguard, independent of playback on the Mac.
const MiB=1024*1024;
const limit=4096*MiB;

function checkDrawingMemory(cell,bytes=process.memoryUsage.rss()) {
  if(bytes>=limit) {
    throw Error('Stopping resident export at drawing '+cell+' with '+
      Math.ceil(bytes/MiB)+' MiB resident. Check for retained canvases or full-sheet copies.');
  }
}
module.exports=checkDrawingMemory;
