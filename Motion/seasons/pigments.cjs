'use strict';

// Pigment weights from the foliage, flowers, plaster and indigo of the
// original street. The source luminance keeps individual leaf and tile lines.
const unit=x=>Math.max(0,Math.min(1,x));
const ramp=(x,a,b)=>unit((x-a)/(b-a));
const mix=(a,b,k)=>a+k*(b-a);
const paper={
  spring:[255,192,211,17], summer:[255,242,154,10],
  autumn:[255,146,37,33], winter:[125,183,239,54]
};
function plate({w,h,source,hits,map},season){
  const data=new Uint8ClampedArray(source.length);
  const spring=season==='spring',summer=season==='summer',fall=season==='autumn',winter=season==='winter';
  const [red,green,blue,tint]=paper[season];
  const u=1150/w;
  const sinu=Float32Array.from({length:w},(_,x)=>Math.sin(x*u*.036));
  const cosu=Float32Array.from({length:w},(_,x)=>Math.cos(x*u*.145));
  for(let j=0,p=0;j<h;j++){
    const y=j*u;
    const row=Math.sin(y*.052), bands=Math.cos(y*.235), fine=Math.sin(y*.097);
    for(let i=0;i<w;i++,p++){
      const k=p*4;
      const r=source[k], g=source[k+1], b=source[k+2];
      const roof=Math.min(map[k],map[k+1],map[k+2])/255;
      const river=unit(map[k+1]/255-roof),road=unit(map[k+2]/255-roof);
      const l=.28*r+.58*g+.14*b;
      const stable=ramp(hits[p],4,0);
      const field=.5+.29*sinu[i]+.26*row+.13*cosu[i]*fine+.08*bands;
      const saturation=ramp(l,33,89);
      const foliage=ramp(g-b,-3,47)*ramp(g-r,-18,19)*saturation;
      const petals=ramp(r-g,-3,27)*ramp(b-g,-12,21)*ramp(l,76,146);
      const wisteria=ramp(b-g,15,56)*ramp(r-g,-14,19)*ramp(l,57,122);
      let leaf=Math.max(foliage,petals,wisteria);
      // Leave the old garden islands, the canal blue and the little
      // figures on the moving signs to the underlying animation.
      leaf*=1-river*.25;
      let R=red,G=green,B=blue,A=tint;
      if(leaf>0&&stable>0){
        const t=unit(l/230);
        const flower=Math.max(petals,wisteria);
        if(fall){
          // Whole crowns turn at different times. Preserve a few evergreens.
          const amber=unit(field*1.63-.26);
          R=72+242*t; G=9+92*t+amber*114*t; B=27+54*t*t;
          A=248*leaf*(.62+.38*unit(field*7));
        }else if(spring){
          const bloom=Math.max(flower,ramp(field,.33,.64)*ramp(t,.35,.65));
          R=mix(65+130*t,202+87*t,bloom);
          G=mix(76+164*t,9+193*t,bloom);
          B=mix(9+83*t,73+154*t,bloom);
          A=leaf*(60+180*bloom);
        }else if(summer){
          R=1+136*t*t; G=26+201*t; B=25+68*t;
          A=leaf*(144+99*flower);
        }else{
          const white=ramp(t+.083*field,.31,.78);
          R=mix(27+72*t,260,white); G=mix(60+72*t,265,white); B=mix(100+62*t,267,white);
          A=252*leaf;
        }
        A*=stable;
      }
      if(winter&&roof){
        // A small irregular lip on top of the slate. Expose dark valleys,
        // leave the warm edge tiles, brass finials and lit windows showing.
        const slate=ramp(b-r,4,50)*ramp(b-g,0,29)*ramp(l,24,73);
        const snow=slate*stable*roof;
        if(snow>.04){
          R=142+l*.61; G=171+l*.49; B=207+l*.37;
          A=210*snow;
        }
      }
      if(winter&&road&&r-b>-15&&l>105&&petals<.08){
        R=98+l*.66; G=138+l*.52; B=184+l*.35;
        A=203*ramp(l,115,185)*(1-.23*unit(field))*stable*road;
      }
      if(A<=tint){ R=red;G=green;B=blue;A=tint; }
      data[k]=Math.round(R/4)*4; data[k+1]=Math.round(G/4)*4;
      data[k+2]=Math.round(B/4)*4;data[k+3]=Math.round(A/5)*5;
    }
  }
  return data;
}
module.exports=plate;
