'use strict';
const {createCanvas}=require('@napi-rs/canvas');
const {join}=require('node:path');
const {writeFileSync}=require('node:fs');
const {frame}=require('./pages.cjs');

module.exports=function proof(folder) {
  const shots=[['road','walk',14],['shop','pass',12],['social','wave',17],['salon','sip',24],
    ['prepare','prepare',36],['action','action',11],['action','action',32],['finish','finish',2]];
  const plate=createCanvas(264*4,356*2),g=plate.getContext('2d');
  for(const [n,[page,action,i]] of shots.entries()) {
    const x=n%4*264,y=Math.floor(n/4)*356;
    const cell=createCanvas(n<4?168:264,324);
    frame(cell.getContext('2d'),page,action,i);
    g.fillStyle=n%2?'#e8e3c8':'#e5e7d6'; g.fillRect(x,y,264,356);
    g.drawImage(cell,x+(264-cell.width)/2,y);
    g.fillStyle='#293f47'; g.font='18px Georgia'; g.textAlign='center';
    const xLabel=page===action?page:page+' · '+action;
    g.fillText(xLabel+' '+i,x+132,y+341);
  }
  writeFileSync(join(folder,'Bakery.png'),plate.toBuffer('image/png'));
};
