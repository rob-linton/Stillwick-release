'use strict';
const {execFileSync} = require('node:child_process');
const {dirname,join} = require('node:path');
const {copyFileSync,existsSync,linkSync,mkdirSync,mkdtempSync,rmSync,utimesSync,writeFileSync} = require('node:fs');

function escape(value) {
  return value.replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;');
}

// OpenRaster lists the top layer first. Stillwick paints from the back.
function stack(panel,{width,height},paint) {
  const items = paint.map(({name,x,y,src})=>{
    if (!Number.isInteger(x) || !Number.isInteger(y)) throw Error('Expected whole-pixel layer offsets');
    return `    <layer name="${escape(name)}" src="${src}" x="${x}" y="${y}" composite-op="svg:src-over"/>`;
  });
  return `<?xml version="1.0" encoding="UTF-8"?>
<image version="0.0.6" name="${escape(panel)}" w="${width}" h="${height}">
  <stack>
${items.reverse().join('\n')}
  </stack>
</image>
`;
}

function writeOpenRaster(file,panel,master,baseFile,layers,mergedFile) {
  if (existsSync(file)) throw Error('Choose a new OpenRaster file: '+file);
  const paint = [{name:'Background',file:baseFile,x:0,y:0},...layers]
    .map((layer,i)=>({...layer,src:`data/layer${i}.png`}));
  const cwd = mkdtempSync(join(dirname(file),'.stillwick-ora-'));
  try {
    mkdirSync(join(cwd,'data'));
    mkdirSync(join(cwd,'Thumbnails'));
    writeFileSync(join(cwd,'mimetype'),'image/openraster');
    writeFileSync(join(cwd,'stack.xml'),stack(panel,master,paint));
    for (const layer of paint) copyFileSync(layer.file,join(cwd,layer.src));
    copyFileSync(mergedFile,join(cwd,'mergedimage.png'));
    const thumb = 'Thumbnails/thumbnail.png';
    const scale = Math.min(1,256/master.width,256/master.height);
    const size = n=>Math.max(1,Math.round(n*scale));
    execFileSync('ffmpeg',['-nostdin','-v','error','-i','mergedimage.png','-frames:v','1',
      '-vf',`scale=${size(master.width)}:${size(master.height)}:flags=lanczos,format=rgba`,thumb],{cwd});

    // Store the MIME marker first. PNGs are already compressed. Fix ZIP
    // timestamps so repeated exports of identical drawings match in Git LFS.
    const paths = ['mimetype','stack.xml',...paint.map(layer=>layer.src),'mergedimage.png',thumb];
    for (const path of paths) utimesSync(join(cwd,path),946684800,946684800);
    execFileSync('/usr/bin/zip',['-q','-0','-X','-MM','painting.zip',...paths],
      {cwd,env:{TZ:'UTC'}});
    // Publish only the complete file, and fail if another writer got there first.
    linkSync(join(cwd,'painting.zip'),file);
  } finally {
    rmSync(cwd,{recursive:true,force:true});
  }
}

module.exports = writeOpenRaster;
