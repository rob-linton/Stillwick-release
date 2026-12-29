'use strict';
// Distant streets. Cut the foot of each terrace against the nearer roofs,
// flowers and hedges. All positions are in the artist's original coordinates.
const {createCanvas,Path2D}=require('@napi-rs/canvas');
const {gable}=require('./gables.cjs');
const {bough}=require('./foliage.cjs');
const belfry=require('./belfry.cjs');

function market(row){
  row(.25,'M732 318 H946 V470 L912 463 L899 472 L880 463 L861 458 L850 448 L837 433 L817 447 L799 449 L776 437 L759 447 L747 434 L732 431Z',[
    [844,444,.64,0],[874,443,.47,2,true],[898,470,.6,0,true],[919,471,.52,1],
    [789,436,.51,3],[761,458,.6,1,true],[813,455,.63,4,true],[867,469,.54,3],
    [835,459,.48,0,true]
  ],[[771,442,.67,true]],[[789,422,8],[797,425,10,true],[872,437,12],[899,447,11],[924,452,8],[933,452,7]]);
  row(.16,'M716 341 H928 V497 L901 495 L879 490 L871 486 L858 482 L843 465 L825 475 L807 480 L781 484 L767 496 L751 477 L750 454 L763 449 L740 438 L731 436 L716 429Z',[
    [797,493,.77,0,true],[741,463,.58,3],[761,483,.72,1,true],
    [820,484,.44,2],[858,486,.81,3,true],[893,505,.72,1],[909,502,.46,0,true]
  ],[[823,477,.76,false]],[[742,437,10],[752,441,8],[784,472,10],[793,475,8,true],[861,477,12],[874,481,7],[905,462,9],[918,460,12],[925,469,7,true],[919,490,11]]);
}

function east(row){
  // Upper street on the hill. Leave the baths' entire tramway in front.
  row(.29,'M322 77 H623 V281 Q601 278 592 290 L569 289 L548 276 L523 282 L490 276 L470 285 Q452 298 446 289 L425 289 L404 296 L383 273 L360 284 L341 282 L322 264Z',[
    [374,281,.72,2,true],[415,293,.83,0],[450,298,.66,1,true],
    [508,275,.86,0],[548,286,.64,3,true],[588,301,.7,4],
    [535,289,.58,1],[403,307,.59,3,true]
  ],[[428,266,.82,true],[521,280,.65,false]],[[352,264,17],[366,271,10],[401,275,11,true],[413,288,8],[437,282,9],[466,275,15],[480,283,15],[489,267,11],[545,277,13],[562,270,16,true],[575,272,10,true],[605,286,14]]);
  row(.19,'M625 287 H1000 V383 L951 416 L933 400 L921 393 L909 376 L887 397 L867 402 L891 407 L880 423 L870 438 L840 454 L810 458 L787 473 L770 454 L748 457 L723 453 L699 436 L675 440 L664 411 L652 408 L625 391Z',[
    [712,438,.81,0],[747,426,.89,1,true],[827,425,.74,0],
    [869,415,.75,2,true],[907,397,.77,3],[957,409,.61,0,true],
    [690,459,.7,4],[776,466,.79,2],[843,466,.83,3,true],
    [801,472,.68,0],[726,484,.98,3,true]
  ],[[827,455,.82,true]],[[684,425,11],[701,437,9],[720,451,13],[736,457,14],[750,464,12],[760,449,12],[777,456,10],[793,447,13,true],[809,450,10,true],[841,441,12],[849,432,13],[864,422,13],[872,403,8],[926,389,9],[946,393,15],[967,376,11],[984,381,13]]);
}

function west(row){
  row(.18,'M805 164 H1065 V412 L1044 422 L1011 439 L970 430 L950 454 Q934 455 923 447 L908 437 L890 452 L870 445 L855 427 L828 420 L805 380Z',[
    [856,392,.64,1,true],[913,414,.94,0],[958,424,.81,3,true],[1021,430,.75,2],
    [866,447,.68,0],[912,453,.66,2,true],[974,456,.62,4],[991,456,.72,3]
  ],[[866,411,.97,false]],[[829,369,12],[845,391,12],[855,403,15],[889,445,13],[908,430,7],[1022,439,16],[1037,417,12],[1049,413,12]]);
  row(.25,'M1494 150 H1717 V330 L1660 339 L1634 364 L1614 369 L1597 356 L1586 344 L1562 331 L1548 323 L1527 311 L1494 315Z',[
    [1526,327,.67,0],[1569,344,.92,2],[1612,375,.93,3,true],
    [1671,364,.78,1],[1643,373,.76,0,true]
  ],[[1572,345,.89,true]],[[1519,309,11],[1541,323,15],[1580,334,17,true],[1591,342,9],[1604,354,9],[1614,360,13],[1625,362,9],[1642,353,7],[1675,319,12],[1694,308,14]]);
}

// Haze one street at a time, so it recedes as a silhouette. Painting the
// houses translucent individually would show the neighbours through them.
module.exports=function roofs(context,panel){
  const marketPanel=panel==='Skygarden';
  const w=marketPanel?1585:1942,h=marketPanel?992:809;
  const canvas=createCanvas(w*2,h*2);
  const c=canvas.getContext('2d');
  c.scale(2,2);
  function row(haze,cut,houses,towers,trees){
    c.clearRect(0,0,w,h);
    c.save();
    c.clip(new Path2D(cut));
    for(const tower of towers)belfry(c,...tower);
    for(const house of houses)gable(c,...house);
    c.restore();
    c.save();
    for(const tree of trees)bough(c,...tree);
    c.globalCompositeOperation='source-atop';
    c.fillStyle='#88d9ff';c.globalAlpha=haze*.78;
    c.fillRect(0,0,w,h);
    c.restore();
    context.save();
    context.filter=marketPanel?'blur(0.4px)':'blur(0.86px)';
    context.drawImage(canvas,0,0,w,h);
    context.restore();
  }
  ({Skygarden:market,East:east,West:west})[panel](row);

  // Apricot sun behind the hill and cool air in the near shadows.
  const wash=context.createLinearGradient(0,0,0,h);
  for(const [y,ink] of [[0,'#ffd9a50c'],[.36,'#ffe8a91e'],[.7,'#f8bc7111'],[1,'#64406512']])
    wash.addColorStop(y,ink);
  context.fillStyle=wash;
  context.fillRect(0,0,w,h);
};
