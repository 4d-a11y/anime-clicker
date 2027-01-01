#!/usr/bin/env node
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { dirname, resolve } from 'node:path';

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
const temp = mkdtempSync(join(tmpdir(), 'character-layer-gate-'));

function png(width = 1024, height = 1536, bitDepth = 8, colorType = 6) {
  const bytes = Buffer.alloc(26);
  Buffer.from([137,80,78,71,13,10,26,10]).copy(bytes, 0);
  bytes.writeUInt32BE(width, 16);
  bytes.writeUInt32BE(height, 20);
  bytes[24] = bitDepth;
  bytes[25] = colorType;
  return bytes;
}
function fixture() {
  const dir = join(temp, 'case-' + Math.random().toString(16).slice(2));
  const layers = join(dir, 'animations/characters/1/layers');
  mkdirSync(layers, { recursive: true });
  for (const file of required) writeFileSync(join(layers, file), png());
  return { dir, layers };
}
function run(dir) {
  return spawnSync(process.execPath, [validator], { cwd: dir, encoding: 'utf8' });
}

try {
  const valid = fixture();
  const pass = run(valid.dir);
  assert.equal(pass.status, 0, '27 aligned RGBA PNG layer fixture should pass');
  assert.match(pass.stdout, /PASS: 27 aligned RGBA layers/);

  const missing = fixture();
  rmSync(join(missing.layers, required[0]));
  const missingResult = run(missing.dir);
  assert.notEqual(missingResult.status, 0, 'missing production layer must fail');
  assert.match(missingResult.stderr, /Missing production layer/);

  const invalid = fixture();
  writeFileSync(join(invalid.layers, required[1]), Buffer.from('not png'));
  const invalidResult = run(invalid.dir);
  assert.notEqual(invalidResult.status, 0, 'invalid PNG must fail');
  assert.match(invalidResult.stderr, /Not a valid PNG/);

  const rgb = fixture();
  writeFileSync(join(rgb.layers, required[2]), png(1024, 1536, 8, 2));
  const rgbResult = run(rgb.dir);
  assert.notEqual(rgbResult.status, 0, 'non-RGBA PNG must fail');
  assert.match(rgbResult.stderr, /must be RGBA/);

  const dimensions = fixture();
  writeFileSync(join(dimensions.layers, required[3]), png(2048, 1536));
  const dimensionsResult = run(dimensions.dir);
  assert.notEqual(dimensionsResult.status, 0, 'misaligned canvas dimensions must fail');
  assert.match(dimensionsResult.stderr, /dimensions differ/);

  const zero = fixture();
  writeFileSync(join(zero.layers, required[4]), png(0, 1536));
  const zeroResult = run(zero.dir);
  assert.notEqual(zeroResult.status, 0, 'zero-sized PNG must fail');
  assert.match(zeroResult.stderr, /greater than zero/);

  const depth = fixture();
  writeFileSync(join(depth.layers, required[5]), png(1024, 1536, 4, 6));
  const depthResult = run(depth.dir);
  assert.notEqual(depthResult.status, 0, 'unsupported channel bit depth must fail');
  assert.match(depthResult.stderr, /8-bit or 16-bit/);

  console.log('[Character layer gate tests] PASS: 27-layer success, missing/invalid PNG, RGBA, canvas alignment, dimensions and bit-depth rejection');
} finally {
  rmSync(temp, { recursive: true, force: true });
}
