'use strict';
const {line}=require('../brass.cjs');

// The same leaf silhouettes and freckles of sun on every visit.
module.exports=function garden(c) {
  let seed=1583;
  const random=()=>((seed=seed*16807%2147483647)/2147483647);
  function dab(x,y,w,h,angle,colour){
    c.fillStyle=colour;
    c.beginPath();c.ellipse(x,y,w,h,angle,0,Math.PI*2);c.fill();
  }
  function moss(x,y,width,height=4) {
    const beds=['#103c42','#166058','#37834e','#72a945','#bbc84a','#e4e86f'];
    for(let row=0;row<beds.length;row++){
      for(let i=0;i<width*.84;i++){
        const u=random(),tip=Math.sin(Math.PI*u);
        const dx=x+u*width-.21*row;
        const dy=y+tip*height*(.55-.22*row)+(random()-.5)*height*.67;
        dab(dx,dy,.58+random()*1.2,.65+random()*.69,random()-.76,beds[row]);
      }
    }
    for(let i=0;i<width*.64;i++){
      const u=random();
      const dy=y-height*Math.sin(u*Math.PI)*(.43+random()*.5);
      dab(x+width*u,dy,1,.48,random()*2-1.2,random()<.5?'#dce75f':'#fff5a0');
    }
  }

  function root(x,y,length,lean=2){
    for(const [width,tone] of [[1.8,'#343538'],[1.05,'#8c643a'],[.39,'#eac278']]){
      c.strokeStyle=tone; c.lineWidth=width;
      c.beginPath();c.moveTo(x,y);
      c.bezierCurveTo(x-6,y+length*.26,x+lean+4,y+.55*length,x+lean,y+length);
      c.stroke();
    }
    for(let i=0;i<length*.76;i++){
      const u=random(),s=random()>.52?1:-1;
      const xx=x-5*Math.sin(u*Math.PI*2)*.35+u*lean;
      dab(xx+.72*s,y+u*length,1.5,.83,s*.71,['#145244','#397d3d','#99b832'][i%3]);
    }
  }
  function flowers(x,y,length){
    line(c,x,y,x+.5,y+length,.51,'#3b4b66');
    for(let j=0;j<length*2;j++){
      const u=j/(length*2),s=(j%2?1:-1);
      const w=1.25-u*.8, dx=x+s*w*(.6+random()*.74)+.45*Math.sin(u*8);
      const dy=y+length*u;
      dab(dx+.28,dy+.53,w*1.19,.81*w,.6*s,'#504487');
      dab(dx,dy,w,.71*w,.6*s,['#735daf','#a081d7','#c4a1e4','#dcbeff'][j%4]);
      if(j%5===0)dab(dx-.52,dy-.16,w*.49,.41,.2,'#fff4fc');
    }
  }
  function garland(x,y,w,drop) {
    for(const [weight,ink] of [[1.35,'#194744'],[.48,'#acb531']]){
      c.strokeStyle=ink;c.lineWidth=weight;
      c.beginPath();c.moveTo(x,y);c.quadraticCurveTo(x+w*.43,y+2*drop,x+w,y);c.stroke();
    }
    for(let i=0;i<w*1.36;i++){
      const u=random();
      dab(x+w*(.86*u+.14*u*u),y+4*drop*u*(1-u)+random()-.5,1.46,.65,random()*2.8,
        ['#185045','#4b8a3b','#bad541'][i%3]);
    }
  }
  return {moss,root,flowers,garland};
};
