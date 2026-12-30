'use strict';
const {createCanvas,loadImage,ImageData}=require('@napi-rs/canvas');
const {join}=require('node:path');
const {readFileSync,writeFileSync,mkdirSync}=require('node:fs');
const landmarks=require('./landmarks.cjs');
const pigments=require('./pigments.cjs');

async function paint(panel,cache,dest,proof){
  const image=await loadImage(join(__dirname,'..',panel==='Skygarden'?'sky.jpg':panel+'.jpg'));
  const w=image.width,h=image.height;
  const base=createCanvas(w,h),c=base.getContext('2d');
  c.drawImage(image,0,0);
  const source=Buffer.from(base.data()),hits=readFileSync(join(cache,panel+'.hits'));
  if(hits.length!==w*h)throw Error('Refresh registration for '+panel);
  const map=landmarks(panel,w,h);
  const raw=createCanvas(w,h),pen=raw.getContext('2d');
  const overlay=createCanvas(w/2,h/2),brush=overlay.getContext('2d');
  const sheet=createCanvas(1680,2*Math.round(840*h/w)),review=sheet.getContext('2d');
  const seasons=['spring','summer','autumn','winter'];
  for(const [i,season] of seasons.entries()){
    const data=pigments({w,h,source,hits,map},season);
    pen.putImageData(new ImageData(data,w,h),0,0);
    brush.clearRect(0,0,w/2,h/2);
    brush.imageSmoothingQuality='high';
    brush.drawImage(raw,0,0,w/2,h/2);
    const file='Season-'+panel+'-'+season+'.png';
    writeFileSync(join(dest,file),overlay.toBuffer('image/png'));
    c.drawImage(image,0,0);
    c.drawImage(overlay,0,0,w,h);
    review.imageSmoothingQuality='high';
    review.drawImage(base,i%2*840,Math.floor(i/2)*sheet.height/2,840,sheet.height/2);
    console.log(file);
  }
  writeFileSync(join(proof,panel+'-year.jpg'),sheet.toBuffer('image/jpeg',94));
}

if(require.main===module)(async()=>{
  const [cache,dest,proof]=process.argv.slice(2);
  if(!proof)throw Error('Supply registration, destination and proof folders');
  for(const dir of [dest,proof])mkdirSync(dir,{recursive:true});
  for(const panel of ['Skygarden','East','West'])await paint(panel,cache,dest,proof);
})();
