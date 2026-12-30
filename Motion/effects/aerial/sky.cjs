'use strict';
const {TAU}=require('../brass.cjs');
const shrine=require('./shrine.cjs');
const garden=require('./gardens.cjs');
const mill=require('./mill.cjs');
const falls=require('./falls.cjs');

// In the painting's coordinates, from the remotest orchard to the
// nearest terrace. The shrine has a fixed position over its old pedestal.
// Centre, scale, island, opacity, heave, drift, waterfall length.
const routes={
  Skygarden:[
    [shrine.x,shrine.y,shrine.scale,'shrine',1,0,0,97]
  ],
  East:[
    [643,161,.34,'orchard',.71,3,5,89],
    [1094,84,.32,'granary',.8,3,6,120],
    'airship',
    [881,145,1.12,'stoneGarden',1,2,2,99]
  ],
  West:[
    [1452,125,.44,'stoneGarden',.79,3,7,103],
    [998,195,.31,'orchard',.72,1.9,5,83],
    'airship',
    [1149,143,1.17,'granary',1,2,3,99]
  ]
};

module.exports=function sky(c,t,panel='Skygarden',airship){
  const q=TAU*(t%45)/45;
  for(const layer of routes[panel]){
    if(layer==='airship'){
      airship?.(c,t,panel);
      continue;
    }
    const [x,y,s,kind,opacity,rise,drift,length]=layer;
    c.save();
    c.translate(x+drift*Math.sin(q+x),y+rise*Math.cos(3*q+y));
    c.scale(s,s);
    c.globalAlpha*=opacity;
    garden(c,kind);
    if(kind==='granary'||kind==='shrine'){
      c.save();
      if(kind==='shrine'){
        c.translate(-69,0);c.scale(.51,.51);
      }else c.translate(34,0);
      mill(c,(t+x*.07)%45);
      c.restore();
    }
    if(kind!=='orchard')falls(c,q,length,kind!=='granary',kind==='shrine');
    c.restore();
  }
};
