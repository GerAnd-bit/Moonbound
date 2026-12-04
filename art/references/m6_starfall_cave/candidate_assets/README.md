# Moonbound M6 — Starfall Cave Candidate Art Pack

This is a **candidate visual pack**, not approved production parallax layers.

## Contents
- `source/`: generated originals, renamed by intended layer.
- `preview_960x540/`: nearest-neighbor resized previews at 960×540.
- `docs/asset_inventory.json`: source dimensions, image modes and alpha ranges.

## Layer intent
- L1 — Distant Caverns: distant cavern silhouette background.
- L2 — Back Walls / Arches: cave arches and rock architecture.
- L3 — Mid Caverns / Waterfall / Pool: **composite environment** with foreground ledges, waterfall and pool; not a clean separable layer.
- L4 — Near Rocks: side/bottom framing with plants and crystals. Transparency is present, but inspect edges for color fringe before use.
- L5 — Foreground Frame: stalactites and side/bottom framing. Transparency is present, but inspect edges for color fringe before use.

## Important technical limitation
The generated L1, L2 and L3 are opaque images. L3 includes multiple depth elements and must not be treated as a transparent mid-layer without manual art separation. L4/L5 contain alpha, but generated edges may show color artifacts. These files are not yet tested in Godot and are not installed in the Moonbound project.

## Recommended next step
Review the files visually. Decide which backgrounds are acceptable as standalone or overlays. Only then instruct Kilo Code to copy/import specific files and configure scene layers. Do not ask Kilo Code to redraw or invent artwork.
