'use strict';
const {region} = require('./layout.cjs').Skygarden;
const layer = (name,x,y,outline)=>({name,box:region(x,y),outline});

// Independent architectural paintings. Paths are in each local guide,
// behind the animated clock hands, steam, machinery, bridge and tram.
const Skygarden = [
  layer('Shrine',778,1,'M35 111 L67 75 L152 24 L223 33 L295 97 L259 183 L194 210 L173 248 L120 213 L57 177 Z'),
  layer('Bend',911,252,'M64 153 L195 85 L278 69 L304 88 L295 140 L276 156 L264 240 L158 263 L122 214 L76 188 Z'),
  layer('Orrery',426,60,'M73 100 L159 36 L235 79 L252 116 L238 223 L200 234 L167 214 L121 220 L81 165 Z'),
  layer('Wheel',241,291,'M101 148 L124 96 L157 74 L234 86 L254 153 L236 215 L198 239 L119 187 Z'),
  layer('Bridge',837,442,'M10 101 L69 75 L203 64 L317 77 L341 130 L334 186 L269 235 L236 207 L119 178 L64 192 L8 186 Z'),
  layer('Forge',1235,530,'M151 94 L299 49 L311 143 L274 197 L183 206 L141 183 Z')
];
const Morning = [
  layer('Mill',356,5,'M56 129 L110 26 L174 9 L247 6 L334 17 L328 132 L274 141 L235 175 L150 203 L58 167 Z'),
  layer('Lift',492,152,'M73 71 L135 12 L200 9 L253 47 L249 135 L236 222 L171 234 L141 157 L91 153 Z'),
  layer('OldBridge',796,470,'M11 100 L130 63 L288 64 L341 83 L337 153 L277 180 L90 183 L23 169 Z')
];
module.exports = {Skygarden,Morning};
