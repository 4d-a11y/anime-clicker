#!/usr/bin/env node
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { deflateSync } from 'node:zlib';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const validator = join(root, 'scripts/validate-character-layer-delivery.mjs');
const required = [
  '01_body_base.png','02_neck.png','03_head_face.png','04_hair_back.png','05_hair_front.png',
  '06_hair_side_l.png','07_hair_side_r.png','08_cape_back.png','09_cape_tail_l.png',
  '10_cape_tail_r.png','11_cape_front_l.png','12_cape_front_r.png','13_torso_costume.png',
  '14_belt_pouches.png','15_upper_arm_l.png','16_forearm_l.png','17_hand_l.png',
  '18_upper_arm_r.png','19_forearm_r.png','20_hand_r.png','21_thigh_l.png',
  '22_shin_foot_l.png','23_thigh_r.png','24_shin_foot_r.png','25_bow.png',
  '26_bow_string.png','27_arrow.png'
];
const signature = Buffer.from([137,80,78,71,13,10,26,10]);
const crcTable = new Uint32Array(256);
for (let n=0;n<256;n++) { let c=n; for(let k=0;k<8;k++) c=(c&1)?(0xedb88320^(c>>>1)):(c>>>1); crcTable[n]=c>>>0; }
function crc32(buffer) { let c=0xffffffff; for(const b of buffer)c=crcTable[(c^b)&255]^(c>>>8); return (c^0xffffffff)>>>0; }
function chunk(type, data) {
  const name=Buffer.from(type), out=Buffer.alloc(12+data.length);
  out.writeUInt32BE(data.length,0); name.copy(out,4); data.copy(out,8);
  out.writeUInt32BE(crc32(Buffer.concat([name,data])),8+data.length);
  return out;
}
function png(width=2,height=1,bitDepth=8,colorType=6,alphaMode='mixed') {
  const channels=colorType===2?3:4, sampleBytes=bitDepth===16?2:1;
  const ihdr=Buffer.alloc(13);
  ihdr.writeUInt32BE(width,0); ihdr.writeUInt32BE(height,4);
  ihdr[8]=bitDepth; ihdr[9]=colorType;
  const row=Buffer.alloc(1+width*channels*sampleBytes);
  if(colorType===6&&(bitDepth===8||bitDepth===16)){
    for(let x=0;x<width;x++){
      const alpha=alphaMode==='opaque'?255:alphaMode==='empty'?0:x===0?255:0;
      const offset=1+x*channels*sampleBytes+3*sampleBytes;
      if(bitDepth===8)row[offset]=alpha;
      else row.writeUInt16BE(alpha*257,offset);
    }
  }
  const rows=Buffer.concat(Array.from({length:height},()=>row));
  return Buffer.concat([signature,chunk('IHDR',ihdr),chunk('IDAT',deflateSync(rows)),chunk('IEND',Buffer.alloc(0))]);
}
const temp=mkdtempSync(join(tmpdir(),'character-layer-gate-'));
function fixture() {
  const dir=join(temp,'case-'+Math.random().toString(16).slice(2));
  const layers=join(dir,'animations/characters/1/layers');
  mkdirSync(layers,{recursive:true});
  for(const file of required) writeFileSync(join(layers,file),png());
  return {dir,layers};
}
function run(dir) { return spawnSync(process.execPath,[validator],{cwd:dir,encoding:'utf8'}); }
try {
  const valid=fixture(), pass=run(valid.dir);
  assert.equal(pass.status,0,'27 valid RGBA PNG layers should pass');
  assert.match(pass.stdout,/PASS: 27 valid, aligned RGBA PNG layers/);

  const missing=fixture(); rmSync(join(missing.layers,required[0]));
  const missingResult=run(missing.dir);
  assert.notEqual(missingResult.status,0); assert.match(missingResult.stderr,/Missing production layer/);

  const invalid=fixture(); writeFileSync(join(invalid.layers,required[1]),Buffer.from('not png'));
  const invalidResult=run(invalid.dir);
  assert.notEqual(invalidResult.status,0); assert.match(invalidResult.stderr,/PNG signature/);

  const crc=fixture(), crcPath=join(crc.layers,required[2]), crcBytes=png();
  crcBytes[crcBytes.length-1]^=0xff; writeFileSync(crcPath,crcBytes);
  const crcResult=run(crc.dir);
  assert.notEqual(crcResult.status,0); assert.match(crcResult.stderr,/CRC mismatch/);

  const rgb=fixture(); writeFileSync(join(rgb.layers,required[3]),png(1,1,8,2));
  const rgbResult=run(rgb.dir);
  assert.notEqual(rgbResult.status,0); assert.match(rgbResult.stderr,/must be RGBA/);

  const dimensions=fixture(); writeFileSync(join(dimensions.layers,required[4]),png(2,1));
  const dimensionsResult=run(dimensions.dir);
  assert.notEqual(dimensionsResult.status,0); assert.match(dimensionsResult.stderr,/dimensions differ/);

  const zero=fixture(); writeFileSync(join(zero.layers,required[5]),png(0,1));
  const zeroResult=run(zero.dir);
  assert.notEqual(zeroResult.status,0); assert.match(zeroResult.stderr,/greater than zero/);

  const depth=fixture(); writeFileSync(join(depth.layers,required[6]),png(1,1,4,6));
  const depthResult=run(depth.dir);
  assert.notEqual(depthResult.status,0); assert.match(depthResult.stderr,/8-bit or 16-bit/);

  const truncated=fixture(), truncatedPath=join(truncated.layers,required[7]);
  writeFileSync(truncatedPath,png().subarray(0,25));
  const truncatedResult=run(truncated.dir);
  assert.notEqual(truncatedResult.status,0); assert.match(truncatedResult.stderr,/Truncated|exceeds file bounds/);

  const opaque=fixture(); writeFileSync(join(opaque.layers,required[8]),png(2,1,8,6,'opaque'));
  const opaqueResult=run(opaque.dir);
  assert.notEqual(opaqueResult.status,0); assert.match(opaqueResult.stderr,/must include transparent pixels/);

  const empty=fixture(); writeFileSync(join(empty.layers,required[9]),png(2,1,8,6,'empty'));
  const emptyResult=run(empty.dir);
  assert.notEqual(emptyResult.status,0); assert.match(emptyResult.stderr,/has no visible pixels/);

  console.log('[Character layer gate tests] PASS: valid PNGs, transparency, visible pixels, missing/corrupt files, CRC, RGBA, alignment, dimensions, bit depth and truncation');
} finally { rmSync(temp,{recursive:true,force:true}); }
