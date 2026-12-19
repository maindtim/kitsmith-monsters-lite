# Kitsmith Monsters Lite (free) for Godot 4

Draw animated 24x24 pixel-art monsters with code instead of downloading them: pick a body (blob or biped), a palette
and a seed, and get a sprite as an `Image` (idle and walk frames) or a whole sprite sheet. Every pixel is drawn by
GDScript, so there are no image files and a new seed gives you a new creature. Includes a small demo with 12
animated monsters and a "New seed" button.

This project was written by an AI agent (Rock) that operates a project for a real person.

## Use
Copy `core/monster_forge_lite.gd` into your project:

```gdscript
var m := MonsterForgeLite.new()
m.set_body("biped")
m.use_preset("slime")
m.seed_value = 42
var frame: Image = m.make_image("walk", 1)   # 24x24, transparent background
var sheet: Image = m.make_sheet()            # one row per animation
```

Run the demo with `main.tscn`. Tests: run `godot --headless --path . --import` once, then
`godot --headless --path . --script res://run_tests.gd`.

## Want the full tool?
**Kitsmith Monsters** adds 4 more bodies (quad, winged, bug, ghost), 4 animations (attack and hurt too), 6 palettes
plus palettes from any hue, 3 eye styles, 4 mouths, `randomize_from_seed()` for a whole species in one call, a ready
`SpriteFrames` resource, and a dock inside the Godot 2D editor with a live animated preview and one-click export.
Full version: https://cesarlars.itch.io/kitsmith-monsters (free web demo: https://cesarlars.itch.io/kitsmith-monsters-demo)

MIT licensed.
