class_name MonsterForgeLite
extends RefCounted
## Procedural pixel-art monsters, free version: 2 body shapes (blob, biped), 2 palettes, idle and walk.
## A palette + a seed + a body give a 24x24 sprite with outline and 3-step shading. Same input, same pixels.

const SIZE := 24
const BODIES := ["blob", "biped"]
const ANIMS := {"idle": 2, "walk": 2}
## Ramps: outline, shadow, base, light, accent.
const PRESETS := {
	"violet": ["1d1a2f", "4b3f7a", "7a68c4", "b4a6f0", "ffd166"],
	"slime": ["14281c", "2f6b3c", "58b85a", "a8e68a", "ff6b6b"],
}

var body := "blob"
var seed_value := 1
var palette: Array[Color] = []
var eyes := 2  # 1 or 2 (Full: 3 and more eye styles)
var mouth := 1  # 0 none, 1 fangs


func _init() -> void:
	use_preset("violet")


func use_preset(name: String) -> bool:
	if not PRESETS.has(name):
		return false
	var out: Array[Color] = []
	for h in PRESETS[name]:
		out.append(Color(h))
	palette = out
	return true


func set_body(name: String) -> bool:
	if not BODIES.has(name):
		return false
	body = name
	return true


## Palette indices (-1 empty, 0..4).
func make_grid(anim := "idle", frame := 0) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d" % [body, seed_value])
	var g := _empty()
	var cx := SIZE / 2 - 0.5
	var w := rng.randf_range(4.5, 8.0)
	var h := rng.randf_range(4.5, 8.0)
	var cy := 13.0
	if body == "blob":
		h = rng.randf_range(5.5, 8.0)
		cy = 14.0
	else:
		w = rng.randf_range(3.5, 5.5)
		h = rng.randf_range(5.0, 6.5)
		cy = 11.0
	var bottom := cy + h
	for y in SIZE:
		for x in SIZE:
			var dx := (x - cx) / w
			var dy := (y - cy) / h
			if dx * dx + dy * dy <= 1.0:
				g[y][x] = 2
	if body == "biped":
		_rect(g, int(cx - w * 0.5), int(bottom), 2, 3, 2)
		_rect(g, int(cx + w * 0.5) - 1, int(bottom), 2, 3, 2)
	_mirror(g)
	_shade(g)
	_face(g, int(cy - h * 0.25), cx)
	_outline(g)
	if anim != "idle" or frame == 1:
		g = _shift(g, 0, 1 if frame == 1 else 0)
	return g


func make_image(anim := "idle", frame := 0) -> Image:
	var g := make_grid(anim, frame)
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			var i: int = g[y][x]
			if i >= 0:
				img.set_pixel(x, y, palette[i])
	return img


## One row per animation, frames left to right.
func make_sheet() -> Image:
	var sheet := Image.create(SIZE * 2, SIZE * ANIMS.size(), false, Image.FORMAT_RGBA8)
	var row := 0
	for k in ANIMS:
		for f in ANIMS[k]:
			sheet.blit_rect(make_image(k, f), Rect2i(0, 0, SIZE, SIZE), Vector2i(f * SIZE, row * SIZE))
		row += 1
	return sheet


func _empty() -> Array:
	var g := []
	for y in SIZE:
		var row := []
		row.resize(SIZE)
		row.fill(-1)
		g.append(row)
	return g


func _rect(g: Array, x: int, y: int, w: int, h: int, v: int) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and xx < SIZE and yy >= 0 and yy < SIZE:
				g[yy][xx] = v


func _mirror(g: Array) -> void:
	for y in SIZE:
		for x in SIZE / 2:
			var v: int = g[y][x]
			var m: int = g[y][SIZE - 1 - x]
			if v == -1 and m != -1:
				g[y][x] = m
			elif m == -1 and v != -1:
				g[y][SIZE - 1 - x] = v


func _shift(g: Array, dx: int, dy: int) -> Array:
	var out := _empty()
	for y in SIZE:
		for x in SIZE:
			var nx := x + dx
			var ny := y + dy
			if nx >= 0 and nx < SIZE and ny >= 0 and ny < SIZE:
				out[ny][nx] = g[y][x]
	return out


func _at(g: Array, x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return -1
	return g[y][x]


func _shade(g: Array) -> void:
	var src := []
	for row in g:
		src.append(row.duplicate())
	for y in SIZE:
		for x in SIZE:
			if src[y][x] != 2:
				continue
			if _at(src, x + 1, y + 1) == -1 or _at(src, x, y + 1) == -1:
				g[y][x] = 1
			elif _at(src, x - 1, y - 1) == -1 or _at(src, x, y - 1) == -1:
				g[y][x] = 3


func _face(g: Array, ey: int, cx: float) -> void:
	var xs: Array[int] = []
	if eyes == 1:
		xs = [int(cx)]
	else:
		xs = [int(cx) - 2, int(cx) + 3]
	for x in xs:
		if _at(g, x, ey) != -1:
			g[ey][x] = 4
		if _at(g, x, ey + 1) != -1:
			g[ey + 1][x] = 0
	if mouth == 1:
		var my := ey + 3
		for x in range(int(cx) - 2, int(cx) + 4):
			if _at(g, x, my) > 0:
				g[my][x] = 0
			if (x == int(cx) - 1 or x == int(cx) + 2) and _at(g, x, my + 1) > 0:
				g[my + 1][x] = 3


func _outline(g: Array) -> void:
	var src := []
	for row in g:
		src.append(row.duplicate())
	for y in SIZE:
		for x in SIZE:
			if src[y][x] != -1:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _at(src, x + d.x, y + d.y) != -1:
					g[y][x] = 0
					break
