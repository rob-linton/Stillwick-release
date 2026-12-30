'use strict';
// The working interval runs from 11 s to 19 s. Expose selected drawings
// for different lengths. A moving stride always retains all 24 drawings.
function plan(child,life) {
  const poses=[],clips={},cache={};
  function id(action,t) {
    const key=action+' '+t;
    if(!Object.hasOwn(cache,key)) cache[key]=poses.push({action,t})-1;
    return cache[key];
  }
  const expose=(action,cells)=>clips[action]={fps:24,cells};
  const list=(n,f)=>Array.from({length:n},(_,i)=>f(i));
  const idle=id('stand',0);
  expose('stand',[idle]);
  for(const [name,n] of [['walk',24],['turn',12]]) expose(name,list(n,i=>id(name,i)));
  if(life&&!child) {
    expose('wave',[idle,...list(22,i=>id('wave',i+1)),idle]);
    const nod=[idle,...list(5,i=>id('bow',i+1))];
    expose('bow',[...nod,...nod.slice().reverse()]);
    expose('linked',list(24,i=>id('linked',i)));
    expose('unlink',[...list(8,i=>id('unlink',i)),idle]);
  }
  const hold=(n,cell=idle)=>list(n,()=>cell);
  function repeat(n,cells) { return list(n,i=>cells[Math.round(i*(cells.length-1)/(n-1))]); }
  const arc=(action,steps)=>list(steps+1,i=>id(action,i/steps));
  function move(action,n,steps) {
    const cells=arc(action,steps);
    cells[0]=idle;
    cells[steps]=idle;
    return repeat(n,cells);
  }
  const sit=arc('seat',16);
  sit[0]=idle;
  const seat=repeat(35,sit),rise=seat.slice().reverse();
  const write=repeat(36,arc('pen',16));
  const fold=repeat(50,arc('fold',22));
  expose('write',[...seat,...write,...write,...fold,...rise]);
  const lift=repeat(13,arc('book',6)),page=repeat(42,arc('turnPage',18));
  expose('book',[...seat,...lift,...page,...hold(12,page.at(-1)),...page,...lift.slice().reverse(),...rise]);
  expose('post',[...hold(30),...move('post',124,30),...hold(38)]);
  const sort=move('sort',60,20);
  expose('sort',[...hold(6),...sort,...sort,...sort,...hold(6)]);
  expose('read',[...hold(11),...move('read',170,36),...hold(11)]);
  expose('garden',[...hold(18),...move('garden',76,21),...hold(6),...move('garden',76,21),...hold(16)]);
  const sweep=move('sweep',48,17);
  expose('sweep',[...sweep,...sweep,...sweep,...sweep]);
  expose('look',[...hold(5),...move('look',107,22),...hold(11),...move('look',64,22),...hold(5)]);
  expose('shop',[...hold(16),...move('shop',84,18),...move('shop',74,18),...hold(18)]);
  for(const action of child?['feed','play']:['feed']) {
    const toss=move(action,78,25);
    expose(action,[...hold(12),...toss,...hold(12),...toss,...hold(12)]);
  }
  for(const clip of Object.values(clips)) if(clip.cells.length>24&&clip.cells.length!==192)
    throw Error('Broken interval');
  // Remove unexposed end cells. A turn finishes with the other profile.
  const mail=['write','post','read','sort','book'];
  for (const key of Object.keys(clips)) {
    if (['stand','walk','turn'].includes(key)) continue;
    if ((child&&['book','sort','sweep','feed','garden','shop'].includes(key))||mail.includes(key)===life) delete clips[key];
  }
  const used=new Set(Object.values(clips).flatMap(clip=>clip.cells));
  const map=[...used];
  for(const clip of Object.values(clips)) clip.cells=clip.cells.map(i=>map.indexOf(i));
  return {clips,poses:map.map(i=>poses[i])};
}
module.exports=plan;
