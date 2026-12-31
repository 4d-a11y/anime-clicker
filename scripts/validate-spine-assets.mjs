#!/usr/bin/env node
import { readFileSync, existsSync } from 'node:fs';
import { join, dirname, basename } from 'node:path';

const root = process.cwd();
const manifestPath = join(root, 'animations/character-manifest.json');
const manifest = JSON.parse(readFileSync(manifestPath, 'utf8'));
const pilot = manifest.characters?.find((entry) => entry.id === manifest.pilotCharacterId);
if (!pilot) throw new Error('Spine pilot character is missing from manifest');
const rigPath = join(root, pilot.rigSpec || 'animations/characters/1/rig-spec.json');
const rig = JSON.parse(readFileSync(rigPath, 'utf8'));
const required = pilot.requiredAnimations || [];
const errors = [];
const warn = (message) => console.warn('[Spine asset gate] ' + message);
const fail = (message) => errors.push(message);

if (pilot.name !== rig.character?.name || pilot.id !== rig.character?.id) fail('Manifest and rig blueprint character identity mismatch');
if (required.length !== 8) fail('Pilot must define exactly eight required animation clips');
for (const name of required) {
  if (!rig.animationClips?.some((clip) => clip.name === name)) fail('Rig blueprint is missing clip: ' + name);
}
for (const name of ['arrow_release', 'skill_release', 'ultimate_release']) {
  if (!rig.events?.some((event) => event.name === name)) fail('Rig blueprint is missing event: ' + name);
}

if (pilot.status !== 'runtime-ready') {
  warn('Blueprint-only state (' + pilot.status + '); no Spine export is expected yet. Runtime loading remains disabled and portrait fallback must remain active.');
} else {
  const assetDir = join(root, pilot.assetDirectory || 'animations/characters/1/');
  const skeletonPath = join(assetDir, pilot.skeletonFile || 'character.json');
  const atlasPath = join(assetDir, pilot.atlasFile || 'character.atlas');
  if (!existsSync(skeletonPath)) fail('Missing skeleton JSON: ' + skeletonPath);
  if (!existsSync(atlasPath)) fail('Missing atlas: ' + atlasPath);
  for (const texture of pilot.textureFiles || []) {
    if (!existsSync(join(assetDir, texture))) fail('Missing texture: ' + texture);
  }
  if (existsSync(skeletonPath)) {
    let skeleton;
    try { skeleton = JSON.parse(readFileSync(skeletonPath, 'utf8')); }
    catch (error) { fail('Skeleton JSON cannot be parsed: ' + error.message); }
    if (skeleton) {
      const exportedAnimations = skeleton.animations || {};
      const bones = skeleton.bones || [];
      if (!bones.length) fail('Exported skeleton has no bones');
      for (const name of required) {
        const animation = exportedAnimations[name];
        if (!animation) {
          fail('Exported skeleton is missing animation: ' + name);
          continue;
        }
        if (!Object.keys(animation.bones || {}).length) {
          fail('Animation ' + name + ' has no bone timeline; empty clips are not accepted as skeletal animation');
        }
      }
      const eventDefinitions = skeleton.events || {};
      const eventBindings = [
        ['attack', 'arrow_release'],
        ['skill', 'skill_release'],
        ['ultimate', 'ultimate_release']
      ];
      for (const [clip, eventName] of eventBindings) {
        if (!Object.hasOwn(eventDefinitions, eventName)) fail('Exported skeleton is missing event definition: ' + eventName);
        const timelineEvents = skeleton.animations?.[clip]?.events || [];
        if (!timelineEvents.some((event) => event.name === eventName)) fail('Animation ' + clip + ' is missing event keyframe: ' + eventName);
      }
    }
  }
  if (existsSync(atlasPath)) {
    const atlas = readFileSync(atlasPath, 'utf8');
    const pages = atlas.split(/\r?\n/).filter((line) => /\.(png|webp)$/i.test(line.trim()));
    if (!pages.length) fail('Atlas does not declare any PNG/WebP texture page');
    for (const page of pages) {
      if (!existsSync(join(assetDir, page.trim()))) fail('Atlas page is missing: ' + page.trim());
    }
  }
  const editorVersion = manifest.runtime?.spineEditorVersion;
  const runtimeVersion = manifest.runtime?.runtimeVersion;
  if (!editorVersion || !runtimeVersion || editorVersion === 'not-locked' || runtimeVersion === 'not-locked') {
    fail('Lock the Spine Editor and Runtime versions before marking assets runtime-ready');
  } else if (editorVersion.split('.').slice(0, 2).join('.') !== runtimeVersion.split('.').slice(0, 2).join('.')) {
    fail('Spine Editor and Runtime major.minor versions do not match');
  }
}

if (errors.length) {
  for (const error of errors) console.error('[Spine asset gate] ERROR: ' + error);
  process.exit(1);
}
console.log('[Spine asset gate] PASS');
