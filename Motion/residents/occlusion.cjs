'use strict';
const {createCanvas,Path2D}=require('@napi-rs/canvas');

// One static visibility mask in market coordinates. Leave openings between
// the bridge rails so the coat and feet remain visible through the stonework.
module.exports=function visibility(){
  const layer=createCanvas(1584,992), c=layer.getContext('2d');
  c.fillStyle='#fff'; c.fillRect(0,0,1584,992);
  c.globalCompositeOperation='destination-out';
  const path=d=>c.fill(new Path2D(d));
  path('M296 490 L322 490 L319 792 L294 793Z');
  path('M0 710 L295 706 L295 718 L285 718 L284 793 L241 831 L0 822Z');
  path('M153 804 L236 783 L277 790 L301 806 L375 809 L435 819 L524 844 L511 893 L511 992 L0 992 L0 839Z');
  // The parapet and the top of the near arch.
  path('M734 640 C847 581 962 574 1021 577 Q1093 581 1161 601 L1161 649 L735 653Z');
  path('M727 619 C849 553 994 528 1161 571 L1160 580 C995 537 853 560 727 627Z');
  path('M733 632 C850 570 991 544 1161 585 L1160 590 C990 549 852 576 733 638Z');
  for (const [x,y,w] of [[740,604,16],[782,589,19],[862,564,20],[971,549,17],[1057,549,16],[1153,567,16]]){
    c.fillRect(x-w/2,y,w,648-y);
    c.beginPath();c.arc(x,y-7,w*.51,0,Math.PI*2);c.fill();
  }
  for(const [x,y] of [[772,600],[822,581],[897,563],[921,560],[939,558],[1003,553],[1024,554],[1095,561]])
    c.fillRect(x-3,y,6,34);
  path('M996 578 Q1020 557 1044 578 L1042 592 L1000 603Z');
  return layer;
};
