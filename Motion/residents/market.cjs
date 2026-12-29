'use strict';
// Feet x, feet y and apparent height, on the original 1584 × 992 market.
// The route bends around the hydrangea planter and steps down to the towpath.
const bakery=[255,782,157], step=[527,840,174], smith=[1302,893,181];
const lookout=[758,802,142], landing=[684,658,98], crest=[1030,569,84];
const doorstep=[bakery,[368,784,159],[433,786,160],[470,809,167],step];
const towpath=[step,[633,879,184],[816,908,194],[1016,928,198],[1172,943,200],
  [1253,925,194],smith];
const canal=[smith,[1242,927,193],[1166,938,197],[1024,916,190],[890,877,175],
  [801,841,160],lookout];
const bend=[lookout,[717,756,129],[668,706,114],[663,676,103],landing];
const bridge=[landing,[725,644,96],[790,614,93],[865,588,89],[940,573,86],crest];
const home=[lookout,[662,831,160],[576,853,172],step,...doorstep.slice(0,-1).reverse()];

module.exports={ bakery,smith,lookout,landing,crest,doorstep,towpath,canal,bend,bridge,home };
