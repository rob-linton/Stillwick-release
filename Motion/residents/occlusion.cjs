'use strict';
const {createCanvas,Path2D}=require('@napi-rs/canvas');

function bakery(c) {
  // The lamp, counter and flowers on the near retaining wall.
  c.fillRect(295,490,26,304);
  c.fill(new Path2D('M0 710 L295 706 L295 718 L285 718 L284 793 L241 831 L0 822Z'));
  c.fill(new Path2D('M153 804 L236 783 L277 790 L301 806 L376 810 L406 802 '+
    'L421 795 L436 805 L454 806 L451 815 L475 821 L484 841 L502 838 L495 848 '+
    'L521 843 L511 859 L530 875 L512 883 L513 907 L492 917 L510 992 H0 V839Z'));
}

function bridge(c) {
  // The two curved rails leave room to see the street through each opening.
  c.fill(new Path2D('M730 645 Q861 585 1004 581 Q1080 578 1164 602 V651 H730Z'));
  c.fill(new Path2D('M740 612 Q863 551 1015 550 Q1098 550 1159 568 L1159 576 '+
    'Q1098 557 1015 557 Q863 558 740 621Z'));
  c.fill(new Path2D('M740 631 Q863 569 1015 566 Q1098 567 1159 585 L1159 590 '+
    'Q1098 572 1015 572 Q863 574 740 637Z'));
  for(const [x,y,w,cap] of [[740,603,17,596],[782,584,21,576],[862,557,21,549],
    [970,547,20,536],[1057,545,20,535],[1154,563,19,554]]) {
    c.fillRect(x-w/2,y+2,w,645-y);
    c.fillRect(x-4,cap,8,y+3-cap);
    c.beginPath(); c.arc(x,cap,w*.46,0,2*Math.PI); c.fill();
    c.fillRect(x-1.5,cap-w*.46-3,3,4);
  }
  for(const [x,y] of [[824,587],[895,565],[921,560],[939,557],[1003,554],[1025,554],[1096,560]])
    c.fillRect(x-3.5,y,7,30);
  c.fill(new Path2D('M994 576 Q1020 556 1044 577 L1041 594 H999Z'));
}

function junction(c) {
  // The towpath rail in front of the sloping bridge entrance.
  c.fill(new Path2D('M712 671 V636 Q719 626 729 636 V674Z'));
  c.fill(new Path2D('M727 646 L902 683 V691 L727 654Z'));
  c.fill(new Path2D('M709 671 L910 730 V740 L709 674Z'));
  for(const [x,y,w,h] of [[740,646,6,32],[750,647,6,34],[763,641,16,44],
    [782,660,6,32],[804,654,17,44],[834,673,6,33],[856,665,18,51],
    [881,683,6,41],[901,684,24,54]]) {
    c.fillRect(x-w/2,y,w,h);
  }
  c.beginPath(); c.arc(901,675,11,0,2*Math.PI); c.fill();
}

// On the near towpath her head passes in front of the distant railings.
// Only the bridge crossing should hide her behind the stonework.
module.exports=function visibility(onBridge=false) {
  const layer=createCanvas(1584,992), c=layer.getContext('2d');
  c.fillStyle='#fff'; c.fillRect(0,0,1584,992);
  c.globalCompositeOperation='destination-out';
  bakery(c);
  if(onBridge) {
    bridge(c);
    junction(c);
  }
  return layer;
};
