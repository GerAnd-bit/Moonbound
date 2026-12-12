# Moonbound — Cave Guardian asset package

## Contents

- `frames/` — 30 individual animation frames:
  - `idle_01.png` ... `idle_06.png`
  - `move_01.png` ... `move_06.png`
  - `attack_01.png` ... `attack_06.png`
  - `hit_01.png` ... `hit_06.png`
  - `defeat_01.png` ... `defeat_06.png`
- `source/cave_guardian_sprite_sheet_rgba.png` — 6-column × 5-row source atlas.
- `source/cave_guardian_trimmed.png` — trimmed visual reference.

## Godot project placement

Copy the entire `Moonbound_Cave_Guardian_Assets` folder contents into:

`res://art/characters/cave_guardian/`

Recommended resulting structure:

```text
res://art/characters/cave_guardian/
    frames/
        idle_01.png
        ...
        defeat_06.png
    source/
        cave_guardian_sprite_sheet_rgba.png
        cave_guardian_trimmed.png
```

If the project already has an established character-art directory convention, preserve that convention and use a dedicated `cave_guardian` subfolder.

## Technical notes

- Individual frame canvas: 229 × 229 px.
- PNG frames use RGBA.
- Animation groups contain 6 frames each.
- The atlas is 1374 × 1145 px, arranged as 6 columns × 5 rows.
- This package does NOT include a Godot `.tres` SpriteFrames resource or a preview scene; those should be created inside the project by Kilo Code after inspecting the project's existing conventions.
- Do not resize, redraw, or alter frame artwork during import.
- Before finalizing, visually inspect frame alignment and transparency in Godot. The frame set is an initial generated asset set, not yet a production-approved animation.
