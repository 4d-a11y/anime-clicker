#!/usr/bin/env node
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const root = process.cwd();
const rigSpec = JSON.parse(readFileSync(join(root, 'animations/characters/1/rig-spec.json'), 'utf8'));
const hierarchy = JSON.parse(readFileSync(join(root, 'animations/characters/1/stage-02-rig-hierarchy.json'), 'utf8'));
const characterData = JSON.parse(readFileSync(join(root, 'data.json'), 'utf8'));
const pilotData = characterData.find((character) => character.id === 1);
const errors = [];
const fail = (message) => errors.push(message);
const unique = (values) => new Set(values).size === values.length;

const bones = hierarchy.rig?.bones || [];
const slots = hierarchy.rig?.slots || [];
const boneNames = bones.map((bone) => bone.name);
const slotNames = slots.map((slot) => slot.name);

if (!pilotData) fail('data.json is missing character ID 1');
if (pilotData && pilotData.name !== rigSpec.character?.name) fail('data.json and rig-spec character names do not match');
if (pilotData && pilotData.gender !== rigSpec.character?.gender) fail('data.json and rig-spec character gender do not match');
if (pilotData && pilotData.image !== rigSpec.character?.sourceOriginal) fail('data.json and rig-spec original portrait paths do not match');
if (pilotData && pilotData.imageWebp !== rigSpec.character?.sourcePortrait) fail('data.json and rig-spec optimized portrait paths do not match');
if (!bones.length || !slots.length) fail('Stage-02 hierarchy must define bones and slots');
if (!unique(boneNames)) fail('Bone names must be unique');
if (!unique(slotNames)) fail('Slot names must be unique');
if (bones.filter((bone) => bone.name === hierarchy.rig.rootBone).length !== 1) fail('Hierarchy must contain exactly one root bone');
for (const bone of bones) {
  if (bone.name !== hierarchy.rig.rootBone && !bone.parent) fail('Non-root bone has no parent: ' + bone.name);
  if (bone.parent && !boneNames.includes(bone.parent)) fail('Unknown parent ' + bone.parent + ' for bone ' + bone.name);
}
for (const slot of slots) {
  if (!boneNames.includes(slot.bone)) fail('Slot ' + slot.name + ' references unknown bone ' + slot.bone);
  if (!slot.attachment) fail('Slot ' + slot.name + ' has no attachment name');
}
const requiredArt = hierarchy.attachmentStatus?.requiredIndependentArt || [];
if (requiredArt.length !== 27) fail('Stage-02 must declare exactly 27 required independent art attachments');
if (!unique(requiredArt)) fail('Required independent art attachment names must be unique');
for (const attachment of requiredArt) {
  if (slots.filter((slot) => slot.attachment === attachment).length !== 1) {
    fail('Every required art attachment must map to exactly one Spine slot: ' + attachment);
  }
}
if (slots.length !== requiredArt.length) fail('Spine slot count must match the 27 required independent art attachments');

for (const constraint of hierarchy.rig.constraints || []) {
  for (const boneName of constraint.bones || []) {
    if (!boneNames.includes(boneName)) fail('Constraint ' + constraint.name + ' references unknown bone ' + boneName);
  }
  if (constraint.target && !boneNames.includes(constraint.target)) fail('Constraint ' + constraint.name + ' references unknown target ' + constraint.target);
}

if (JSON.stringify(rigSpec.skeleton?.bones || []) !== JSON.stringify(boneNames)) {
  fail('rig-spec.json bone list is not synchronized with stage-02-rig-hierarchy.json');
}
if (JSON.stringify(rigSpec.skeleton?.slots || []) !== JSON.stringify(slotNames)) {
  fail('rig-spec.json slot list is not synchronized with stage-02-rig-hierarchy.json');
}
if (rigSpec.skeleton?.root !== hierarchy.rig.rootBone) fail('Rig-spec root bone does not match hierarchy root');
if (rigSpec.skeleton?.boneCount !== boneNames.length) fail('Rig-spec boneCount metadata is stale');
if (rigSpec.skeleton?.slotCount !== slotNames.length) fail('Rig-spec slotCount metadata is stale');

const expectedClips = ['idle', 'attack', 'skill', 'ultimate', 'hit', 'defend', 'victory', 'defeat'];
const clipNames = (rigSpec.animationClips || []).map((clip) => clip.name);
if (JSON.stringify(clipNames) !== JSON.stringify(expectedClips)) fail('Rig blueprint must define the eight standard clips in canonical order');

for (const [clip, eventNames] of Object.entries(hierarchy.clipEvents || {})) {
  for (const eventName of eventNames) {
    const declared = (rigSpec.events || []).some((event) => event.name === eventName && event.clip === clip);
    if (!declared) fail('Event contract mismatch: ' + clip + ' -> ' + eventName);
  }
}
for (const event of rigSpec.events || []) {
  if (!(hierarchy.clipEvents?.[event.clip] || []).includes(event.name)) {
    fail('Rig-spec event has no matching hierarchy binding: ' + event.clip + ' -> ' + event.name);
  }
}

if (errors.length) {
  for (const error of errors) console.error('[Cangyi rig contract] ERROR: ' + error);
  process.exit(1);
}
console.log('[Cangyi rig contract] PASS: ' + boneNames.length + ' bones, ' + slotNames.length + ' slots / 27 mapped art attachments, ' + (hierarchy.rig.constraints || []).length + ' constraints, 8 clips, synchronized event contract');
