#!/usr/bin/env node
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const validator = join(root, 'scripts/validate-spine-assets.mjs');
const baseManifest = JSON.parse(readFileSync(join(root, 'animations/character-manifest.json'), 'utf8'));
const rig = readFileSync(join(root, 'animations/characters/1/rig-spec.json'), 'utf8');
const required = baseManifest.characters.find((entry) => entry.id === baseManifest.pilotCharacterId).requiredAnimations;
const temp = mkdtempSync(join(tmpdir(), 'spine-asset-gate-'));

function fixture() {
  const dir = join(temp, 'case-' + Math.random().toString(16).slice(2));
  const assetDir = join(dir, 'animations/characters/1');
  mkdirSync(assetDir, { recursive: true });
  writeFileSync(join(dir, 'animations/character-manifest.json'), JSON.stringify(baseManifest, null, 2));
  writeFileSync(join(dir, 'animations/characters/1/rig-spec.json'), rig);
  return { dir, assetDir, manifest: JSON.parse(JSON.stringify(baseManifest)) };
}
function run(dir) {
  return spawnSync(process.execPath, [validator], { cwd: dir, encoding: 'utf8' });
}
function writeRuntimeAssets(test) {
  const pilot = test.manifest.characters.find((entry) => entry.id === test.manifest.pilotCharacterId);
  pilot.status = 'runtime-ready';
  test.manifest.runtime.spineEditorVersion = '4.2.36';
  test.manifest.runtime.runtimeVersion = '4.2.36';
  const animations = Object.fromEntries(required.map((name) => [name, {
    bones: {
      root: {
        rotate: [{ time: 0, value: 0 }, { time: 0.12, value: 2 }]
      }
    }
  }]));
  animations.attack.events = [{ name: 'arrow_release', time: 0.3 }];
  animations.skill.events = [{ name: 'skill_release', time: 0.5 }];
  animations.ultimate.events = [{ name: 'ultimate_release', time: 0.8 }];
  writeFileSync(join(test.assetDir, 'character.json'), JSON.stringify({
    bones: [{ name: 'root' }],
    events: {
      arrow_release: { int: 0, float: 0, string: '' },
      skill_release: { int: 0, float: 0, string: '' },
      ultimate_release: { int: 0, float: 0, string: '' }
    },
    animations
  }));
  writeFileSync(join(test.assetDir, 'character.atlas'), 'character.png\nsize: 1024,1024\nformat: RGBA8888\n');
  writeFileSync(join(test.assetDir, 'character.png'), 'fixture texture');
  writeFileSync(join(test.dir, 'animations/character-manifest.json'), JSON.stringify(test.manifest, null, 2));
}
try {
  const blueprint = fixture();
  const blueprintResult = run(blueprint.dir);
  assert.equal(blueprintResult.status, 0, 'blueprint-only manifest should pass');
  assert.match(blueprintResult.stdout, /PASS/);

  const valid = fixture();
  writeRuntimeAssets(valid);
  const validResult = run(valid.dir);
  assert.equal(validResult.status, 0, 'complete runtime-ready fixture should pass');

  const missingTexture = fixture();
  writeRuntimeAssets(missingTexture);
  rmSync(join(missingTexture.assetDir, 'character.png'));
  const missingResult = run(missingTexture.dir);
  assert.notEqual(missingResult.status, 0, 'missing atlas texture must fail');
  assert.match(missingResult.stderr, /Missing texture|Atlas page is missing/);

  const emptyClip = fixture();
  writeRuntimeAssets(emptyClip);
  const emptySkeletonPath = join(emptyClip.assetDir, 'character.json');
  const emptySkeleton = JSON.parse(readFileSync(emptySkeletonPath, 'utf8'));
  delete emptySkeleton.animations.victory.bones;
  writeFileSync(emptySkeletonPath, JSON.stringify(emptySkeleton));
  const emptyClipResult = run(emptyClip.dir);
  assert.notEqual(emptyClipResult.status, 0, 'an animation without bone timelines must fail');
  assert.match(emptyClipResult.stderr, /has no bone timeline/);

  const wrongVersion = fixture();
  writeRuntimeAssets(wrongVersion);
  wrongVersion.manifest.runtime.runtimeVersion = '4.3.0';
  writeFileSync(join(wrongVersion.dir, 'animations/character-manifest.json'), JSON.stringify(wrongVersion.manifest, null, 2));
  const versionResult = run(wrongVersion.dir);
  assert.notEqual(versionResult.status, 0, 'mismatched Spine major.minor versions must fail');
  assert.match(versionResult.stderr, /versions do not match/);

  console.log('[Spine asset gate tests] PASS: blueprint fallback, valid bone timelines, empty clip rejection, missing texture rejection, version mismatch rejection');
} finally {
  rmSync(temp, { recursive: true, force: true });
}
