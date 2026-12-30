'use strict';
const {local,shape,pen,wash,dye}=require('./paint.cjs');
function behind(c,p) {
  const {r}=p;
  if(['child','baker','post'].includes(r.key)) {
    local(c,p.lean-7*p.side,-r.chin+12,.055*p.hem,()=>{
      const length=r.key==='child'?1.23:.78;
      c.scale(length*(.24+.76*p.side),length);
      shape(c,'M-2 -6C-8 -2 -20 -6 -28 6L-24 6L-28 12Q-20 5 -1 3Z',
        wash(c,r.trim,18,-3));
      pen(c,'M-22 6Q-12 0 -2 0',dye[r.trim][0],1.45);
      shape(c,'M0 -3Q-10 1 -17 16L-13 14L-11 18Q-7 8 1 4Z',
        wash(c,r.trim,14));
      pen(c,'M-11 11L-6 6',dye[r.trim][0],1.3);
    });
  }
}
module.exports={behind};
