# Character battle animation production

This folder defines the asset contract for the next animation-production stage. The current game is still a vanilla JavaScript web app; the combat-motion classes in index.html are a lightweight interim presentation layer, **not** skeletal animation.

## First pilot

- Character ID: 1 — 蒼翼弓使
- Rig target: Spine 2D
- Required clips: idle, attack, skill, ultimate, hit, defend, victory, defeat
- Keep the existing portrait as the fallback until the exported rig is validated.

## Export contract

For each character, export a matched set under animations/characters/<id>/:

- character.json — Spine skeleton JSON export
- character.atlas — atlas metadata
- character.png — atlas texture
- All required animation names must exist in the skeleton.
- Keep character origin, scale and facing direction consistent across clips.
- Use transparent backgrounds; do not bake UI, HP bars or skill effects into the character texture.

The runtime adapter must verify that the JSON, atlas and texture all load before replacing the portrait fallback. If any file is missing or fails to load, the existing image must remain visible.

## Integration order

1. Prepare and rig character 1.
2. Validate all eight clips in a standalone preview.
3. Connect the exported skeleton to the combat action state (idle / attack / skill / ultimate / hit / defend).
4. Add BOSS timing, VFX and camera choreography only after character playback is stable.
5. Expand to the remaining roster using the same manifest contract.

## Licensing and performance

Use a Spine editor/runtime version whose license terms permit the intended distribution. Compress textures, lazy-load non-party characters, and respect prefers-reduced-motion. Never make the game depend on an animation asset to complete combat calculations.
