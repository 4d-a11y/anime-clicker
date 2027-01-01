#!/usr/bin/env node
/**
 * Validates the first production layered-art delivery for character 1.
 * This is intentionally separate from the Spine export gate: PNG source layers
 * must be complete and aligned before an editor project can be built.
 */
import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const root = process.cwd();
const dir = join(root, 'animations/characters/1/layers');
const required = [
  '01_body_base.png',
  '02_neck.png',
  '03_head_face.png',
  '04_hair_back.png',
  '05_hair_front.png',
  '06_hair_side_l.png',
  '07_hair_side_r.png',
  '08_cape_back.png',
  '09_cape_tail_l.png',
  '10_cape_tail_r.png',
  '11_cape_front_l.png',
  '12_cape_front_r.png',
  '13_torso_costume.png',
  '14_belt_pouches.png',
  '15_upper_arm_l.png',
  '16_forearm_l.png',
  '17_hand_l.png',
  '18_upper_arm_r.png',
  '19_forearm_r.png',
  '20_hand_r.png',
  '21_thigh_l.png',
  '22_shin_foot_l.png',
  '23_thigh_r.png',
  '24_shin_foot_r.png',
  '25_bow.png',
  '26_bow_string.png',
  '27_arrow.png'
];

const errors = [];
const dimensions = new Set();
for (const file of required) {
  const path = join(dir, file);
  if (!existsSync(path)) {
    errors.push('Missing production layer: ' + file);
    continue;
  }
  const bytes = readFileSync(path);
  const signature = Buffer.from([137,80,78,71,13,10,26,10]);
  if (bytes.length < 26 || !bytes.subarray(0, 8).equals(signature)) {
    errors.push('Not a valid PNG: ' + file);
    continue;
  }
  const width = bytes.readUInt32BE(16);
  const height = bytes.readUInt32BE(20);
  const bitDepth = bytes[24];
  const colorType = bytes[25];
  if (!width || !height) errors.push('PNG dimensions must be greater than zero: ' + file);
  if (![8, 16].includes(bitDepth)) errors.push('PNG must use 8-bit or 16-bit channels: ' + file);
  if (colorType !== 6) errors.push('PNG must be RGBA (color type 6): ' + file);
  dimensions.add(width + 'x' + height);
}
if (dimensions.size > 1) errors.push('Layer canvas dimensions differ: ' + [...dimensions].join(', '));
if (errors.length) {
  console.error('[Character layer gate] BLOCKED: ' + errors.length + ' issue(s)');
  for (const error of errors) console.error('- ' + error);
  process.exit(1);
}
console.log('[Character layer gate] PASS: 27 aligned RGBA layers');
