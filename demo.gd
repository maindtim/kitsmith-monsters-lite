extends Control
## Kitsmith Monsters Lite demo: 12 monsters (2 bodies, 2 palettes), animated by code. "New seed" redraws them.

var seed_value := 1
var _sprites: Array[Sprite2D] = []
var _forges: Array[MonsterForgeLite] = []
var _t := 0.0


func _ready() -> void:
	var b := Button.new()
	b.text = "New seed"
	b.position = Vector2(12, 8)
	b.pressed.connect(func(): seed_value += 1; _build())
	add_child(b)
	_build()


func _build() -> void:
	for s in _sprites:
		s.queue_free()
	_sprites.clear()
	_forges.clear()
	for i in 12:
		var f := MonsterForgeLite.new()
		f.seed_value = seed_value * 100 + i
		f.set_body(MonsterForgeLite.BODIES[i % 2])
		f.use_preset(MonsterForgeLite.PRESETS.keys()[(i / 2) % 2])
		f.eyes = 1 + (i / 4) % 2
		var s := Sprite2D.new()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.scale = Vector2(6, 6)
		s.position = Vector2(180 + (i % 4) * 260, 200 + (i / 4) * 190)
		add_child(s)
		_sprites.append(s)
		_forges.append(f)
	_frame()


func _frame() -> void:
	var step := int(_t * 4.0) % 2
	for i in _sprites.size():
		var anim := "idle" if (i % 3) != 2 else "walk"
		_sprites[i].texture = ImageTexture.create_from_image(_forges[i].make_image(anim, step))


func _process(delta: float) -> void:
	var before := int(_t * 4.0)
	_t += delta
	if int(_t * 4.0) != before:
		_frame()
