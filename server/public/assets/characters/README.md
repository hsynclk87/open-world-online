# Rigged survivor character asset

The browser client now supports an optional rigged humanoid GLB at:

`server/public/assets/characters/player.glb`

## Required asset properties

- A male survival/outdoor character, preferably realistic or ultra-realistic.
- glTF 2.0 binary GLB, with embedded textures.
- Humanoid skeleton and a neutral upright bind/rest pose.
- Approximately 1.7–1.9 m tall after normalization.
- Preferably separate animation clips named with recognizable terms:
  - `Idle`, `Walk`, `Run` or `Jog`, `Sprint`
  - optional `Crouch` and `Sit`
- Mobile-friendly geometry and textures. Target roughly 25k–45k triangles for the first mobile version; use 1K–2K textures where practical.
- License must explicitly permit use in this game and redistribution as part of the game build.

## Install

Obtain the model from its creator or a licensed asset store. Export/download it as a GLB with its skeleton and animations, then add it to this folder using the exact filename `player.glb`.

Do not commit a preview image, an FBX renamed to .glb, or a model whose license is unclear.

## Runtime behavior

The client loads this file with Three.js `GLTFLoader` and clones it with `SkeletonUtils` for remote players. It normalizes the model height to about 1.78 m and uses available clip names to select idle, walk, run, sprint, crouch, and sit animations.

If the file is missing or fails to load, the existing procedural character remains as a fallback. Animation names that are not present are simply skipped.

## Current integration status

The loader and animation state hooks are committed. The actual licensed GLB binary has **not** been added yet; it must be supplied from a verified source before the game can display the realistic survivor model.
