'use strict';
const {sample,blur} = require('./pixels.cjs');

// Compare on the old drawing grid. Average the fine brush strokes within
// each guide pixel so they don't pull the whole building out of alignment.
function channels(image,w,h) {
  const planes = Array.from({length:3},()=>new Float32Array(w*h));
  const sx = image.width/w, sy = image.height/h;
  for(let y=0;y<h;y++) for(let x=0;x<w;x++) {
    const p = y*w+x;
    const x0 = Math.round(x*sx), x1 = Math.round((x+1)*sx);
    const y0 = Math.round(y*sy), y1 = Math.round((y+1)*sy);
    for(let j=y0;j<y1;j++) for(let i=x0;i<x1;i++) {
      const k = (j*image.width+i)*4;
      for(let c=0;c<3;c++) planes[c][p] += image.data[k+c];
    }
    for(let c=0;c<3;c++) planes[c][p] /= (x1-x0)*(y1-y0);
  }
  const luma = planes[0].map((v,i)=>v*.21+planes[1][i]*.72+planes[2][i]*.07);
  return {planes,luma};
}

// Lucas-Kanade registration in overlapping windows. Work from broad shapes
// to fine ones, limiting local deformation in flat sky and new leaf detail.
function register(guide,painting,box={}) {
  const {width:w,height:h} = guide;
  const a = channels(guide,w,h), b = channels(painting,w,h);
  let dx = new Float32Array(w*h), dy = new Float32Array(w*h);
  const terms = Array.from({length:5},()=>new Float32Array(w*h));
  for(const [radius,window,iterations] of [[4,28,5],[2,16,4],[1,10,4],[0,7,3]]) {
    const ref = radius ? blur(a.luma,w,h,radius) : a.luma;
    const img = radius ? blur(b.luma,w,h,radius) : b.luma;
    const at = (x,y)=>sample(img,w,h,x,y);
    for(let step=0;step<iterations;step++) {
      for(let y=1;y<h-1;y++) for(let x=1;x<w-1;x++) {
        const p = y*w+x, i = x+dx[p], j = y+dy[p];
        const err = ref[p]-at(i,j);
        const gx = (ref[p+1]-ref[p-1]+at(i+1,j)-at(i-1,j))*.25;
        const gy = (ref[p+w]-ref[p-w]+at(i,j+1)-at(i,j-1))*.25;
        const weight = 1/(1+err*err/1600);
        terms[0][p] = weight*gx*gx;
        terms[1][p] = weight*gx*gy;
        terms[2][p] = weight*gy*gy;
        terms[3][p] = weight*gx*err;
        terms[4][p] = weight*gy*err;
      }
      const [xx,xy,yy,bx,by] = terms.map(t=>blur(t,w,h,window));
      for(let p=0;p<dx.length;p++) {
        const u = xx[p]+2, v = yy[p]+2;
        const det = u*v-xy[p]*xy[p];
        const x = (bx[p]*v-by[p]*xy[p])/det, y = (by[p]*u-bx[p]*xy[p])/det;
        const k = .85/Math.max(1,Math.sqrt(x*x+y*y)/(1+radius*.5));
        dx[p] += k*x;
        dy[p] += k*y;
      }
      dx = blur(dx,w,h,Math.ceil(window*.45));
      dy = blur(dy,w,h,Math.ceil(window*.45));
    }
  }
  box.paving?.plane(box,dx,dy);
  if(painting.width*h/(painting.height*w)>1.04) {
    dx = blur(dx,w,h,9);
    dy = blur(dy,w,h,9);
  }
  box.paving?.pin(box,dx,dy);
  // Match the original colour only at low frequencies. Preserve new ink
  // and highlights, including details too small for the guide to represent.
  const light = a.planes.map((ref,c)=>{
    const residual = ref.map((v,p)=>v-sample(b.planes[c],w,h,p%w+dx[p],Math.floor(p/w)+dy[p]));
    return blur(blur(residual,w,h,7),w,h,6);
  });
  return {dx,dy,light};
}
module.exports = register;
