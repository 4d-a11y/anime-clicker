#!/usr/bin/env node
/**
 * Validates the first production layered-art delivery for character 1.
 * Checks real PNG chunk structure, CRCs, RGBA format, pixel stream and alignment.
 */
import { readFileSync, existsSync } from 'node:fs';
import { inflateSync } from 'node:zlib';
import { join } from 'node:path';

const root = process.cwd();
const dir = join(root, 'animations/characters/1/layers');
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
for (let n = 0; n < 256; n++) {
  let c = n;
  for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
  crcTable[n] = c >>> 0;
}
function crc32(buffer) {
  let c = 0xffffffff;
  for (const byte of buffer) c = crcTable[(c ^ byte) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function inspectPng(bytes, file) {
  const fail = (message) => { throw new Error(message + ': ' + file); };
  if (bytes.length < 8 || !bytes.subarray(0, 8).equals(signature)) fail('Not a valid PNG signature');
  let offset = 8, header = null, seenData = false, seenEnd = false;
  const imageData = [];
  while (offset < bytes.length) {
    if (offset + 12 > bytes.length) fail('Truncated PNG chunk');
    const length = bytes.readUInt32BE(offset);
    const type = bytes.toString('ascii', offset + 4, offset + 8);
    const end = offset + 12 + length;
    if (end > bytes.length) fail('PNG chunk exceeds file bounds');
    const data = bytes.subarray(offset + 8, offset + 8 + length);
    const storedCrc = bytes.readUInt32BE(offset + 8 + length);
    const calculatedCrc = crc32(bytes.subarray(offset + 4, offset + 8 + length));
    if (storedCrc !== calculatedCrc) fail('PNG chunk CRC mismatch (' + type + ')');
    if (!header && type !== 'IHDR') fail('PNG IHDR must be the first chunk');
    if (type === 'IHDR') {
      if (header || length !== 13) fail('Invalid PNG IHDR chunk');
      header = {
        width: data.readUInt32BE(0), height: data.readUInt32BE(4),
        bitDepth: data[8], colorType: data[9], compression: data[10],
        filter: data[11], interlace: data[12]
      };
    } else if (type === 'IDAT') {
      if (seenEnd) fail('PNG image data appears after IEND');
      seenData = true;
      imageData.push(data);
    } else if (type === 'IEND') {
      if (length !== 0 || !seenData) fail('Invalid PNG IEND or missing image data');
      seenEnd = true;
      offset = end;
      if (offset !== bytes.length) fail('Unexpected bytes after PNG IEND');
      break;
    }
    offset = end;
  }
  if (!header || !seenEnd) fail('PNG is missing IHDR or IEND');
  if (!header.width || !header.height) fail('PNG dimensions must be greater than zero');
  if (header.colorType !== 6) fail('PNG must be RGBA (color type 6)');
  if (![8, 16].includes(header.bitDepth)) fail('PNG must use 8-bit or 16-bit channels');
  if (header.compression !== 0 || header.filter !== 0 || header.interlace !== 0) {
    fail('PNG must use standard compression/filter and non-interlaced layout');
  }
  let raw;
  try { raw = inflateSync(Buffer.concat(imageData)); }
  catch { fail('PNG image data is not valid zlib/deflate data'); }
  const bytesPerSample = header.bitDepth / 8;
  const rowBytes = header.width * 4 * bytesPerSample;
  const expectedLength = header.height * (rowBytes + 1);
  if (!Number.isSafeInteger(expectedLength) || raw.length !== expectedLength) {
    fail('PNG pixel data length does not match IHDR dimensions');
  }
  const bytesPerPixel = 4 * bytesPerSample;
  let previous = Buffer.alloc(rowBytes);
  let hasVisiblePixel = false, hasTransparentPixel = false;
  const paeth = (a, b, c) => {
    const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
    return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
  };
  for (let row = 0; row < header.height; row++) {
    const rowOffset = row * (rowBytes + 1);
    const filterType = raw[rowOffset];
    if (filterType > 4) fail('PNG row uses an invalid filter type');
    const filtered = raw.subarray(rowOffset + 1, rowOffset + 1 + rowBytes);
    const decoded = Buffer.alloc(rowBytes);
    for (let i = 0; i < rowBytes; i++) {
      const left = i >= bytesPerPixel ? decoded[i - bytesPerPixel] : 0;
      const up = previous[i];
      const upperLeft = i >= bytesPerPixel ? previous[i - bytesPerPixel] : 0;
      let predictor = 0;
      if (filterType === 1) predictor = left;
      else if (filterType === 2) predictor = up;
      else if (filterType === 3) predictor = Math.floor((left + up) / 2);
      else if (filterType === 4) predictor = paeth(left, up, upperLeft);
      decoded[i] = (filtered[i] + predictor) & 0xff;
    }
    for (let x = 0; x < header.width; x++) {
      const alphaOffset = x * bytesPerPixel + 3 * bytesPerSample;
      const alpha = header.bitDepth === 8 ? decoded[alphaOffset] : decoded.readUInt16BE(alphaOffset);
      const alphaMax = header.bitDepth === 8 ? 255 : 65535;
      if (alpha > 0) hasVisiblePixel = true;
      if (alpha < alphaMax) hasTransparentPixel = true;
    }
    previous = decoded;
  }
  if (!hasVisiblePixel) fail('PNG layer has no visible pixels');
  if (!hasTransparentPixel) fail('PNG layer must include transparent pixels');
  return header.width + 'x' + header.height;
}

const errors = [];
const dimensions = new Set();
for (const file of required) {
  const path = join(dir, file);
  if (!existsSync(path)) {
    errors.push('Missing production layer: ' + file);
    continue;
  }
  try { dimensions.add(inspectPng(readFileSync(path), file)); }
  catch (error) { errors.push(error.message); }
}
if (dimensions.size > 1) errors.push('Layer canvas dimensions differ: ' + [...dimensions].join(', '));
if (errors.length) {
  console.error('[Character layer gate] BLOCKED: ' + errors.length + ' issue(s)');
  for (const error of errors) console.error('- ' + error);
  process.exit(1);
}
console.log('[Character layer gate] PASS: 27 valid, aligned RGBA PNG layers');
