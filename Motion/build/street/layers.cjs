'use strict';
const {region} = require('./layout.cjs').East;

// Paintings for single objects cross the underlying joins. Paths are local
// to each 418 × 295 registration guide. Draw in order from far to near.
const layer = (name,x,y,outline)=>({name,box:region(x,y),outline});
const East = [
  // The empty railway was painted against the assembled high-resolution
  // street. Don't try to align it to the removed, parked carriage.
  {...layer('Pass',593,140,
    'M121 162 L157 123 L206 104 L255 111 L281 130 L274 161 L214 180 L130 201 Z'),clean:true},
  layer('Boiler',1140,16,
    'M66 216 L102 175 L135 152 L145 95 L181 83 L211 109 L266 112 L276 39 L335 39 L345 145 L348 43 L399 43 L406 232 L355 257 L320 272 L250 285 L209 285 L146 255 L89 237 Z'),
  layer('Bathhouse',962,293,
    'M71 119 Q109 118 151 70 L182 47 L201 17 L232 36 L298 61 L345 80 L397 111 L382 124 L360 132 L322 156 L317 228 L287 232 L256 231 L227 277 L104 277 L137 229 L111 222 L108 200 L95 181 L96 151 L84 141 Z'),
  layer('Quay',410,456,
    'M12 117 L17 73 L93 69 L138 87 L204 95 L325 123 L337 177 L380 196 L397 211 L398 235 Q193 201 12 117 Z')
];
const West = [
  {...layer('Station',991,236,
    'M74 137 L99 98 L148 69 L213 55 L285 83 L293 47 L345 42 L339 101 L325 152 L332 224 L310 241 L208 229 L117 226 L67 204 Z'),clean:true},
  layer('Airship',553,0,
    'M74 131 L94 91 L162 97 L205 52 L314 41 L382 80 L384 144 L370 204 L341 255 L204 261 L178 228 L128 202 L71 177 Z'),
  layer('PostOffice',364,206,
    'M25 84 L43 27 L92 22 L119 17 L129 60 L215 62 L287 21 L353 76 L399 109 L389 133 L360 149 L388 187 L340 201 L222 184 L137 160 L79 193 L28 214 L11 122 Z'),
  layer('Stairs',720,423,
    'M35 193 L83 163 L110 114 L154 74 L205 95 L242 51 L295 31 L398 119 L408 271 L293 268 L125 228 L38 207 Z')
];
module.exports = {East,West};
