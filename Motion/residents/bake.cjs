'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {build}=require('./atlas.cjs');
const visibility=require('./occlusion.cjs');
const bread=require('./bread.cjs');
const stone=require('./stone.cjs');
const {atlas,steps,heads,hair,manifest}=build();
for(const [name,image] of [['Apprentice',atlas],['Steps',steps],['Head',heads],['Hair',hair],['MarketMask',visibility()],
  ['BridgeMask',visibility(true)],['Loaves',bread()],['StepsStone',stone()]]){
  writeFileSync(join(__dirname,name+'.png'),image.toBuffer('image/png'));
  console.log(name,image.width,'×',image.height);
}
writeFileSync(join(__dirname,'Delivery.json'),JSON.stringify(manifest)+'\n');
console.log('Baked',manifest.frames.length,'frames');
