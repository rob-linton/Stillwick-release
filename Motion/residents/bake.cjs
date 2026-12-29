'use strict';
const {writeFileSync}=require('node:fs');
const {join}=require('node:path');
const {build}=require('./atlas.cjs');
const visibility=require('./occlusion.cjs');
const bread=require('./bread.cjs');
const {atlas,manifest}=build();
for(const [name,image] of [['Apprentice',atlas],['MarketMask',visibility()],['Loaves',bread()]])
  writeFileSync(join(__dirname,name+'.png'),image.toBuffer('image/png'));
writeFileSync(join(__dirname,'Delivery.json'),JSON.stringify(manifest)+'\n');
console.log('Baked',manifest.frames.length,'poses from',atlas.width,'×',atlas.height,'atlas');
