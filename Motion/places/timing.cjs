'use strict';
// Entire performances share a 192-exposure slot. Store a drawing once,
// then reuse it on a hold, a return or the next stroke. Walking remains
// on ones. Time the centre stroke and lantern exchange to tick 900.
const actions={
  wood:['measure','saw','drive','sand'],
  garden:['dig','plant','water'],
  metal:['measure','gear','wind','polish'],
  signs:['measure','tack','paint','polish']
};
const roles={
  wood:['carpenter','fisher'],garden:['florist'],metal:['clockmaker'],
  signs:['teacher','baker','successor','musician']
};
function books(name) {
  const capable=['elder','retired','grandad','successor'].includes(name);
  return ['visit','stroll',...Object.keys(roles).filter(k=>capable||roles[k].includes(name))];
}

function plan(part) {
  const poses=[],clips={};
  const draw=(action,t,load=1)=>poses.push({action,t,load})-1;
  const seq=(n,f)=>Array.from({length:n},(_,j)=>f(j));
  const expose=(action,cells)=>clips[action]={fps:24,cells};
  const reverse=cells=>cells.slice().reverse();
  const hold=(cell,n)=>seq(n,()=>cell);
  const span=(n,cells)=>seq(n,i=>cells[Math.round(i*(cells.length-1)/(n-1))]);
  const idle=draw('stand',0);
  expose('stand',[idle]);
  expose('walk',seq(24,i=>draw('walk',i)));
  expose('turn',[idle,...seq(11,i=>draw('turn',i+1))]);
  const lower=part==='visit'?'seat':'bend';
  const descent=span(32,[idle,...seq(16,i=>draw(lower,(i+1)/16))]);

  function job(action,n,count,low=false,oneWay=false) {
    const sit=low?descent:hold(idle,10);
    const before=sit.at(-1),steps=low?7:10;
    const reach=t=>span(low?16:24,[before,...seq(steps,i=>draw(action,t,(i+1)/steps))]);
    const lift=reach(0),release=oneWay?reach(1):lift;
    const first=lift.at(-1),last=release.at(-1);
    const line=[first,...seq(n-1,i=>draw(action,(i+1)/n)),last];
    const book=[...sit,...lift];
    const length=192-book.length*2;
    const strokes=seq(count,k=>span(Math.round((k+1)*length/count)-Math.round(k*length/count),line));
    expose(action,[...book,...strokes.flat(),...reverse(release),...reverse(sit)]);
  }

  if(part==='visit') {
    job('rest',19,2,true);
    job('chat',23,2,true);
    const rest=clips.chat.cells;
    expose('listenIn',[...rest.slice(0,48),...hold(rest[48],30),...rest.slice(48,96),
      ...hold(rest[48],18),...rest.slice(144)]);
    for(const name of ['feed','look']) {
      const gesture=[idle,...seq(24,i=>draw(name,(i+1)/25)),idle];
      expose(name,[...span(85,gesture),...hold(idle,12),...span(95,gesture)]);
    }
    const exchange=give=>span(96,[idle,...seq(22,i=>draw('pass',(i+1)/44,give))]);
    const give=exchange(true),take=exchange(false);
    expose('offerLight',[...give,...reverse(take)]);
    expose('takeLight',[...take,...reverse(give)]);
  } else if(part==='stroll') {
    job('read',19,2);
    job('taste',23,2);
    job('butterfly',25,2);
  } else {
    for(const action of actions[part]) {
      const low=['measure','saw','drive','sand','dig','plant'].includes(action);
      const single=['plant','gear'].includes(action);
      const count=single?1:['saw','sand','polish'].includes(action)?4:
        ['drive','tack','dig','wind','paint'].includes(action)?3:2;
      const n=single?28:count===2?24:count===3?18:14;
      job(action,n,count,low,single);
    }
  }
  const used=[...new Set(Object.values(clips).flatMap(({cells})=>cells))];
  for(const clip of Object.values(clips)) {
    if(clip.cells.length>24&&clip.cells.length!==192) throw Error('Broken interval');
    clip.cells=clip.cells.map(i=>used.indexOf(i));
  }
  return {poses:used.map(i=>poses[i]),clips};
}
module.exports={plan,books};
