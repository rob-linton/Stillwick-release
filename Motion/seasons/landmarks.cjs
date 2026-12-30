'use strict';
const {createCanvas,Path2D}=require('@napi-rs/canvas');

// Broad areas of interest on 1150-wide studies. Roofs share indigo with
// the river and shop aprons. Only snow on the actual sky-facing pitches.
// The thresholds and direction of brushwork are in pigments.cjs.
const streets={
  Skygarden:{
    roofs:[
      'M0 0 L130 91 239 205 228 254 130 213 4 155Z',
      'M0 172 L90 219 176 310 175 338 0 254Z',
      'M140 113 L245 96 284 85 313 22 363 4 438 82 464 135 400 125 321 153 253 201 221 178Z',
      'M188 207 L264 166 292 143 358 204 418 189 509 195 482 244 343 249 207 248Z',
      'M767 121 L829 83 880 128 932 112 1062 46 1150 35 1150 185 1020 198 975 168 870 205 799 158Z',
      'M904 247 L1015 155 1150 178 1150 267 957 300Z',
      'M932 344 L1084 256 1150 266 1150 327 962 381Z'
    ],
    water:'M134 302 L310 342 465 437 759 362 814 421 717 467 676 700 147 705Z',
    sky:'M205 0 H954 L954 247 809 244 681 298 500 289 475 220 286 220Z',
    ground:'M0 576 L187 540 360 565 435 501 575 445 797 427 933 486 998 574 1150 593 V725 H0Z'
  },
  East:{
    roofs:[
      'M0 100 L88 128 135 201 28 163 0 169Z',
      'M0 198 L174 128 244 202 169 178 33 248 0 250Z',
      'M163 192 L265 169 328 211 253 199 182 224Z',
      'M633 143 L694 119 875 163 935 164 981 205 902 189 821 217 721 179 643 195Z',
      'M468 213 L654 171 769 219 826 262 691 251 584 226 477 248Z',
      'M979 148 L1150 77 V160 L1068 189Z'
    ],
    water:'M277 328 L555 295 897 341 914 413 752 432 401 408Z',
    sky:'M117 0 H1010 L962 134 731 132 591 177 375 154 215 103 98 114Z',
    ground:'M174 363 L270 355 433 398 780 414 908 369 1038 416 1121 490 H146Z'
  },
  West:{
    roofs:[
      'M0 57 L185 149 160 181 0 113Z',
      'M116 185 L246 142 304 196 394 145 456 202 384 186 329 218 251 195 161 222Z',
      'M183 255 L237 204 268 229 415 201 474 247 354 231 232 256Z',
      'M599 160 L801 170 874 222 741 199 651 209 603 230Z',
      'M1055 145 L1150 127 V205 L1052 234Z'
    ],
    water:'M715 372 L1052 331 1036 426 848 445Z',
    sky:'M105 0 H1054 V147 L945 124 847 193 556 209 384 161 232 122 111 143Z',
    ground:'M139 269 L231 277 271 348 513 342 597 360 715 322 830 390 953 440 1053 486 H56Z'
  }
};
module.exports=function landmarks(panel,width,height){
  const c=createCanvas(width,height).getContext('2d');
  c.scale(width/1150,width/1150);
  const {roofs,sky,water,ground}=streets[panel];
  // red, green, blue, white respectively denote sky, water, road and roof.
  for(const [pigment,paths] of [['#f00',[sky]],['#00f',[ground]],['#0f0',[water]],['#fff',roofs]]){
    c.fillStyle=pigment;
    for(const path of paths)c.fill(new Path2D(path));
  }
  const soft=createCanvas(width,height).getContext('2d');
  soft.filter='blur('+Math.round(7*width/1150)+'px)';
  soft.drawImage(c.canvas,0,0);
  return soft.canvas.data();
};
