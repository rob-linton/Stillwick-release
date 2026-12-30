'use strict';
const {mkdirSync,writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas}=require('@napi-rs/canvas');
const {w,h}=require('../neighbours/bake.cjs');
const {plan,frame}=require('./bake.cjs');
const looks=require('./wardrobe.cjs');
const folder=join(__dirname,'../../Build/Stage08/art');

function plate(name,shots,columns) {
  const {data,poses}=plan(),rows=Math.ceil(shots.length/columns);
  const cell=createCanvas(w,h),plate=createCanvas(w*columns,(h+26)*rows);
  const g=plate.getContext('2d'),c=cell.getContext('2d');
  g.fillStyle='#ebdfbe'; g.fillRect(0,0,plate.width,plate.height);
  g.textAlign='center'; g.font='15px Georgia';
  for(const [k,[look,action,i]] of shots.entries()) {
    const x=k%columns*w,y=Math.floor(k/columns)*(h+26);
    const pose=poses[data.clips[action].cells[i]];
    frame(c,looks[look],pose.action,pose.i);
    g.fillStyle=k%2?'#efe8cd':'#e7e4cc'; g.fillRect(x,y,w,h);
    g.drawImage(cell,x,y);
    g.fillStyle='#33243c'; g.fillText(look+' · '+action+' '+i,x+w/2,y+h+18);
  }
  mkdirSync(folder,{recursive:true});
  const out=join(folder,name+'.png');
  writeFileSync(out,plate.toBuffer('image/png'));
  console.log(out);
}
if(require.main===module) {
  plate('Wardrobe',Object.keys(looks).map(key=>[key,'stand',0]),5);
  plate('Life',[
    ['child','walk',5],['youth','wave',12],['adult','turn',5],['successor','give',10],['retired','teach',11],
    ['florist','walk',15],['bride','bow',11],['groom','give',12],['parent','stand',0],['elder','mourn',17],
    ['carpenter','teach',12],['doctor','bow',9],['clockmaker','turn',7],['musician','wave',14],['teacher','give',11],
  ],5);
  require('./successor/proof.cjs')(folder);
  require('./review/reel.cjs')(folder,process.argv.includes('--video'))
    .catch(error=>{console.error(error);process.exitCode=1;});
}
module.exports={plate,folder};
