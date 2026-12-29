'use strict';
// Footfall centres on the 1584 × 992 route grid. Height gives perspective.
// A heading in degrees overrides the tangent on stairs and tight bends.
const bakery=[350,791,156,162], smith=[1282,927,192,-16];
const lookout=[755,797,145,-35], landing=[680,665,104,-73], crest=[1030,569,84,80];
const reverse=points=>points.slice().reverse().map(([x,y,size,yaw])=>
  yaw==null?[x,y,size]:[x,y,size,yaw+180]);

// Step out from behind the bakery post and curve onto the straight path.
const steps=[[396,778,153,-28],[445,767,151,-16],[478,761,150,14],
  [501,779,153,44],[518,799,156,52],[540,822,162,43],[578,843,170,36]];
const doorstep=[bakery,[338,793,156,126],[336,798,157,80],[353,799,157,24],...steps];
// Four extra contacts in each direction let her take an easy stride on
// the long foreground stretch. Keep the approach to each tread intact.
const towpath=[[611,853,174],[649,862,178],[689,869,181],[730,874,184],
  [773,881,187],[816,888,190],[860,896,193],[905,904,194],[951,912,196],
  [997,920,197],[1043,930,199],[1088,940,200],[1132,949,200],
  [1175,957,199,12],[1218,962,197,-8],[1252,926,192,-25],smith];

// Stay on the smith's narrow tread until she faces down the step. On the
// approach to the river, round the corner before drawing up at the water.
const canal=[smith,[1296,927,192,31],[1300,932,193,82],[1285,934,193,133],
  [1255,931,193,161],[1218,962,197,158],[1174,957,198],[1129,949,198],
  [1084,940,197],[1041,931,194],[1000,920,191],[961,910,187],[925,898,183],
  [891,885,178],[859,871,173],[829,857,168],[801,846,163,-140],
  [774,836,159,-139],[750,826,156,-126],[736,813,151,-92],[741,803,148,-58],lookout];

const approach=[[707,761,132],[688,743,125],[676,725,120],[670,708,116],
  [670,692,112],[673,678,108]];
const bridge=[landing,[691,654,101,-51],[705,644,98,-39],[721,634,96,-30],
  [739,625,95,-25],[758,617,94,-21],[778,609,93,-19],[799,602,92,-16],
  [820,595,91,-14],[841,589,90,-12],[863,584,89,-10],[885,580,88,-9],
  [907,576,87,-7],[929,573,86,-6],[951,571,86,-4],[973,569,85,-3]];
// The feet describe two halves of a shallow U on the bridge deck. She
// watches the water at its midpoint, already facing the near rail.
const climb=[lookout,[765,784,140,-80],[745,771,136,-125],...approach,...bridge,
  [999,565,84,-3],[1019,564,83,21],[1028,566,83,53],crest];
// Stay in stride all the way from the bridge to the bakery, cutting
// across the junction on the inside of the earlier riverside stop.
const deck=reverse(bridge);
const descend=[crest,[1026,573,85,119],[1011,574,85,157],[993,572,85,181],
  ...deck,...reverse(approach),[729,777,138,65],[741,793,145,88],
  [734,806,149,115],[715,814,151,146],[669,824,157],[622,837,165,173],...reverse(steps),bakery];

const crossing={enter:climb.indexOf(landing),leave:descend.indexOf(deck.at(-1))+1};
module.exports={crossing,bakery,smith,lookout,landing,crest,doorstep,towpath,canal,climb,descend};
