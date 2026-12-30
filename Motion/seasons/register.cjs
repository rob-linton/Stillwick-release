'use strict';
// Offline only. Measure which parts of the street hold still through an
// entire movie. Protect detailed moving silhouettes, including the trams,
// rather than painting a duplicate boat or waterfall into a season.
const {spawn}=require('node:child_process');
const {join}=require('node:path');
const {writeFileSync,mkdirSync}=require('node:fs');
const {createCanvas,loadImage}=require('@napi-rs/canvas');

async function register(panel,folder){
  const file=join(__dirname,'..',panel);
  const image=await loadImage(panel==='Skygarden'?join(__dirname,'../sky.jpg'):file+'.jpg');
  const w=image.width,h=image.height,n=w*h;
  const paper=createCanvas(w,h), c=paper.getContext('2d');
  c.drawImage(image,0,0);
  const source=paper.data();
  const hits=new Uint8Array(n);
  // Two samples per second catch both rail journeys. Use several different
  // pixels as evidence so a lone flying petal does not punch a hole in a tree.
  const film=spawn('ffmpeg',['-nostdin','-v','error','-threads','3','-i',file+'.mp4',
    '-vf','fps=2','-an','-f','rawvideo','-pix_fmt','rgba','pipe:1'],{stdio:['ignore','pipe','inherit']});
  const done=new Promise((resolve,reject)=>film.on('close',code=>code?reject(Error('Decode '+panel)):resolve()));
  let bytes=0, count=0;
  const frame=Buffer.alloc(n*4);
  for await(const chunk of film.stdout){
    let cursor=0;
    while(cursor<chunk.length){
      const size=Math.min(frame.length-bytes,chunk.length-cursor);
      chunk.copy(frame,bytes,cursor,cursor+size);
      cursor+=size; bytes+=size;
      if(bytes!==frame.length) continue;
      for(let i=0,p=0;p<n;p++,i+=4){
        const delta=Math.abs(frame[i]-source[i])+Math.abs(frame[i+1]-source[i+1])+Math.abs(frame[i+2]-source[i+2]);
        if(delta>97)hits[p]++;
      }
      bytes=0; count++;
    }
  }
  await done;
  if(count!==(panel==='East'?180:90)||bytes)throw Error('Incomplete motion samples');
  mkdirSync(folder,{recursive:true});
  writeFileSync(join(folder,panel+'.hits'),hits);
  console.log(panel,w,h,count,'motion samples');
}

if(require.main===module)(async()=>{
  if(!process.argv[2])throw Error('Specify a scratch folder for motion maps');
  for(const panel of ['Skygarden','East','West'])await register(panel,process.argv[2]);
})();
