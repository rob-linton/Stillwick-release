'use strict';
const {createCanvas,Path2D} = require('@napi-rs/canvas');

// Sharp edges used when someone is on the steps, independent of the soft
// edges used to join the paintings. Coordinates refer to 3440 × 1440 frames.
// A visitor on the pavement in front of the steps needs neither mask.
const stairs = {
  East: {
    x:1792, y:816, width:480, height:300,
    path:'M260 249 L260 198 L261 185 L270 184 C255 179 261 165 277 165 C289 165 294 177 284 184 L294 184 L296 188 L296 153 L323 126 L323 101 L331 99 C317 86 329 74 338 74 C349 74 354 87 345 94 L348 98 L352 101 L352 141 L401 142 L401 237 L380 252 Z'
  },
  West: {
    x:1496, y:760, width:520, height:380,
    path:'M390 187 L402 187 C391 172 404 158 416 158 C429 158 438 176 425 186 L434 193 L440 197 L440 226 L481 263 L489 263 C470 251 484 230 499 230 C512 230 519 241 519 250 L520 380 L461 380 L461 341 L443 341 L443 313 L420 313 L420 279 L390 279 Z'
  }
};

function stairForeground(panel,scene) {
  const area = stairs[panel];
  if(!area || scene.width!==3440 || scene.height!==1440) throw Error('Expected a full side street');
  const {x,y,width,height,path} = area;
  const layer = createCanvas(width,height), ctx = layer.getContext('2d');
  ctx.clip(new Path2D(path));
  ctx.drawImage(scene,-x,-y);
  return {layer,x,y};
}
module.exports = {stairs,stairForeground};
