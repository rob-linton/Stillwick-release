// A single immutable, mono sample bank, indexed in whole seconds by NightPost.
const fs=require('fs'), path=require('path'), {voices,air}=require('./effects.cjs');
const rate=48000, bank=new Float32Array(rate*49);
let seed=487;
const noise=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/2147483648)-1;
function add(at,duration,sample) {
  const offset=Math.round(at*rate);
  for(let i=0;i<Math.round(duration*rate);i++) bank[offset+i]+=sample(i/rate);
}
air(add,noise);
const {tap,bell,wash,paper,splash}=voices(add,noise);
paper(30);
tap(31,159,.195); tap(31.071,294,.084); tap(31.106,133,.066);
tap(32,129,.206); tap(32.087,321,.053); wash(32,.285,.081,.25);
bell(33,1487,.113);
splash(35);
for(let i=0;i<6;i++) wash(36+i*.179,.155,.042,.74,.38);
for(let i=0;i<3;i++) wash(38+i*.6,.455,.072,.32,.29);
wash(40,.52,.12,.22,.3); splash(40.24);
paper(41.05); tap(41.55,221,.088);
tap(42,368,.11); tap(42.054,780,.054); wash(42,.186,.124,.5);
require('./places.cjs')({tap,wash},noise,add);
let energy=0,peak=0;
const bytes=Buffer.alloc(44+bank.length*2);
bytes.write('RIFF');bytes.writeUInt32LE(bytes.length-8,4);bytes.write('WAVEfmt ',8);
[16,65537,rate,rate*2,1048578].forEach((word,i)=>bytes.writeUInt32LE(word,16+i*4));
bytes.write('data',36);bytes.writeUInt32LE(bank.length*2,40);
for(let i=0;i<bank.length;i++) {
  const value=bank[i];energy+=value**2; peak=Math.max(peak,Math.abs(value));
  bytes.writeInt16LE(Math.round(value*32767),44+i*2);
}
if (!(peak<.4 && energy>10)) throw Error('Unexpected effects level');
const file=path.join(__dirname,'PostOffice.wav');
if(process.argv.includes('--check')) {
  if(!bytes.equals(fs.readFileSync(file))) throw Error('Rebake PostOffice.wav');
} else fs.writeFileSync(file,bytes);
console.log('49 seconds of mono event samples. Peak',peak,'RMS',Math.sqrt(energy/bank.length));
