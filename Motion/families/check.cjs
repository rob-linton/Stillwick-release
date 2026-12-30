'use strict';
const assert=require('node:assert/strict');
const {readFileSync,readdirSync}=require('node:fs');
const {join}=require('node:path');
const {createCanvas,loadImage}=require('@napi-rs/canvas');
const {w,h,density,layout}=require('../neighbours/bake.cjs');
const {step}=require('../neighbours/legs.cjs');
const {stride}=require('../neighbours/pose.cjs');
const {frame,plan,path}=require('./bake.cjs');
const {anchors,neighbours,file}=require('./markers.cjs');
const looks=require('./wardrobe.cjs');
const {inspect}=require('./inspect.cjs');
const json=name=>JSON.parse(readFileSync(name,'utf8'));
const lengths={stand:1,walk:24,turn:12,wave:24,give:24,bow:24,mourn:36,teach:36};

function legacyMarkers() {
  const dir=join(__dirname,'../neighbours'),stored=json(file);
  assert.deepEqual(stored,neighbours(),'Rebuild the neighbour markers');
  const files=readdirSync(dir).filter(f=>/^Neighbour-.+\.json$/.test(f)&&!f.endsWith('-station.json'));
  assert.equal(files.length,Object.keys(stored).length);
  for(const name of files) {
    const marks=stored[name.slice(0,-5)],{clips}=json(join(dir,name));
    const ids=new Set(Object.values(clips).flatMap(c=>c.cells));
    assert.equal(marks.length,ids.size,name+' missing markers');
    for(const i of ids) {
      const [x,y]=marks[i];
      assert(x>15&&x<100&&y>15&&y<145,name+' invalid collar '+i);
    }
  }
  return files.length;
}

function continuity(at,before,after,turn) {
  let change=0;
  for(let k=0;k<after.alpha.length;k++) change+=Math.abs(after.alpha[k]-before.alpha[k]);
  assert(change/after.ink<.26,at+' silhouette jump');
  assert(Math.abs(after.ink/before.ink-1)<.11,at+' abrupt area change');
  for(const side of ['near','far']) for(const joint of ['elbow','hand']) {
    const a=after[side][joint],b=before[side][joint];
    assert(Math.hypot(a.x-b.x,a.y-b.y)<(turn?14:12),at+' sudden '+joint+' jump');
  }
}

function anatomy(at,{p,near,far}) {
  for(const {hand,shoulder,side} of [near,far]) {
    assert(Math.hypot(hand.x-shoulder.x,hand.y-shoulder.y)<59.4,at+' overreach');
    const {x,y,roll}=step(p,side);
    if(!p.turning&&!p.walk) assert.deepEqual([x,y,roll],[18*side,-8,0],at+' sliding foot');
    if(!p.walk) continue;
    const phase=(p.t+.03+(side===1?0:.5))%1;
    if(phase>.56) continue;
    const edge=roll<0?-7:15;
    const sole=x+edge*(Math.cos(roll)-1)-8*Math.sin(roll);
    assert(Math.abs(sole+stride*(phase-.28))<1e-6,at+' walk drift');
  }
}

function sequence(name,drawings,clips) {
  const used=new Set();
  for(const [action,n] of Object.entries(lengths)) {
    const {fps,cells}=clips[action];
    assert.deepEqual([fps,cells.length],[24,n]);
    if(action!=='walk') assert.equal(cells[0],0);
    if(action!=='turn'&&action!=='walk') assert.equal(cells.at(-1),0);
    if(action==='turn') assert.equal(drawings[cells.at(-1)].p.flip,-1);
    if(action==='walk') {
      continuity(name+' leaving',drawings[0],drawings[cells[0]]);
      continuity(name+' stopping',drawings[cells.at(-1)],drawings[0]);
    }
    let previous=action==='walk'?drawings[cells.at(-1)]:null;
    let blink=0,speech=0,high=0;
    for(const [i,id] of cells.entries()) {
      const at=[name,action,i].join(' '),now=drawings[id];
      used.add(id);
      assert(now,at+' missing drawing');
      if(previous) continuity(at,previous,now,action==='turn');
      const {p,near}=now;
      if(p.eyes>.8) blink++;
      if(p.voice>.5&&!(previous?.p.voice>.5)) speech++;
      if(p.open>.9&&near.hand.y<-p.r.chin-6) high++;
      if(action==='give'&&i>=10&&i<=13&&!looks[name].carrier) {
        assert.equal(near.hand.x+8,48);
        assert.equal(p.hip+near.hand.y,-102);
        assert.equal(near.hand.angle,-Math.PI/2);
      }
      previous=now;
    }
    if(!['stand','walk','turn'].includes(action)) assert(blink,name+' '+action+' missing blink');
    if(action==='wave'&&!looks[name].carrier) assert(high>=3,name+' shallow wave');
    if(action==='teach'&&name!=='musician') assert(speech>=3,name+' unclear speech');
    if(action==='mourn') assert(drawings[cells[17]].p.smile<0,name+' smiling during mourning');
  }
  assert.equal(used.size,drawings.length,name+' unreferenced cels');
}

async function book(name,sheet,cell) {
  const stored=json(path(name)+'.json'),{poses,data}=plan();
  const image=await loadImage(path(name)+'.png');
  assert.deepEqual([image.width,image.height],[data.columns*w,data.rows*h]);
  assert(image.width*image.height*4<=25*1024**2,'Review decoded footprint in '+name);
  const ctx=sheet.getContext('2d'),c=cell.getContext('2d');
  ctx.clearRect(0,0,sheet.width,sheet.height);
  ctx.drawImage(image,0,0);
  const pixels=sheet.data();
  const drawings=poses.map(({action,i},id)=>{
    const at=[name,action,i].join(' '),drawing=frame(c,looks[name],action,i);
    const {neck,palm}=anchors(drawing);
    data.neck.push(neck); data.palm.push(palm);
    const fresh=cell.data();
    for(const [x,y] of [neck,palm]) {
      const ix=Math.floor(x*density),iy=Math.floor(y*density);
      assert(fresh[4*(iy*w+ix)+3]>127,at+' floating marker');
    }
    anatomy(at,drawing);
    const left=id%data.columns*w,top=Math.floor(id/data.columns)*h;
    return {...drawing,...inspect(at,pixels,image.width,left,top,fresh)};
  });
  assert.deepEqual(stored,data,name+' stale page metadata');
  sequence(name,drawings,data.clips);
}
async function check() {
  const count=legacyMarkers(),{data,poses}=plan();
  assert.deepEqual([w,h,density,layout.pivot,layout.foot,stride],[168,324,1.5,56,208,80]);
  const sheet=createCanvas(w*data.columns,h*data.rows),cell=createCanvas(w,h);
  const names=Object.keys(looks);
  for(const name of names) await book(name,sheet,cell);
  console.log(names.length,'family books,',names.length*poses.length,'drawings and',count,'neighbour registrations verified');
  await require('./successor/check.cjs')();
}
if(require.main===module) check().catch(error=>{console.error(error);process.exitCode=1;});
module.exports=check;
