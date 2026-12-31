# Runtime adapter contract (Spine pilot)

The game currently uses CSS portrait motion. The Spine pilot is a rig blueprint only; no editable Spine project or exported runtime assets are committed yet. This contract defines the integration seam without pretending that the runtime is active.

## Registration

A separately built, license-compliant runtime bundle may register:

```js
window.GameSpineAdapter = {
  play({ characterId, motion, container, portraitSrc, unit }) {
    // Return true only when a validated Spine animation actually started.
    // Return false without mutating the container when no matching rig/clip is ready.
    return false;
  }
};
```

## Call contract

- characterId: numeric game character ID.
- motion: one of attack, skill, ult, defend, hit.
- container: the live battle-unit DOM element. The adapter owns only its dedicated animation surface; it must not remove game controls or portrait fallback.
- portraitSrc: existing character portrait URL for fallback.
- unit: current combat unit data; treat it as read-only.

The game calls play synchronously during the action and considers the Spine path active only when it returns exactly true. If the adapter is absent, throws, or returns false, the existing CSS portrait animation runs. The adapter must validate manifest status, exported JSON/atlas/texture files, clip existence and compatible Spine Editor/Runtime versions before returning true.

## Required pilot clips and event synchronization

idle, attack, skill, ultimate, hit, defend, victory, defeat.

The attack/skill/ultimate release events must be synchronized with projectile/VFX timing. Damage remains owned by the game combat engine until an explicit event-driven combat contract is implemented and tested; animation callbacks must not independently apply damage.

## Release gate

Do not set character 1 to runtime-ready until:
- a layered source-art file and editable Spine project are delivered;
- JSON, atlas and texture exports exist in animations/characters/1/;
- all eight clips and three release events pass scripts/validate-spine-assets.mjs;
- the exact Editor/Runtime versions are locked and match;
- the adapter passes desktop and mobile visual/performance checks;
- portrait fallback is verified for missing assets, unsupported devices and runtime errors.

Spine runtimes and editor exports have licensing/version requirements. Choose and pin the officially licensed runtime version before bundling it; do not copy an unlicensed runtime into this repository.