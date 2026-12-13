extends SceneTree
## godot --headless --path <this folder> --script res://run_tests.gd  (run `godot --headless --path . --import` once first)

var _passed := 0
var _failed := 0


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _count(img: Image) -> int:
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				n += 1
	return n


func _initialize() -> void:
	var f := MonsterForgeLite.new()
	_check(f.palette.size() == 5, "default palette has 5 colours")
	_check(f.set_body("biped"), "biped exists")
	_check(not f.set_body("winged"), "winged is Full only")
	_check(f.use_preset("slime") and not f.use_preset("ember"), "ember is Full only")
	for body in MonsterForgeLite.BODIES:
		f.set_body(body)
		for s in range(1, 30):
			f.seed_value = s
			for anim in MonsterForgeLite.ANIMS:
				for fr in MonsterForgeLite.ANIMS[anim]:
					var img := f.make_image(anim, fr)
					_check(img.get_width() == 24 and img.get_height() == 24, "24x24")
					var n := _count(img)
					_check(n > 60 and n < 450, "%s seed %d %s has a sane body (%d px)" % [body, s, anim, n])
	f.seed_value = 5
	var a := f.make_image("idle", 0)
	var b := f.make_image("idle", 0)
	_check(a.get_data() == b.get_data(), "same input, same pixels")
	f.seed_value = 6
	_check(a.get_data() != f.make_image("idle", 0).get_data(), "another seed, another monster")
	var sheet := f.make_sheet()
	_check(sheet.get_width() == 48 and sheet.get_height() == 48, "sheet 48x48")
	print("passed ", _passed, " failed ", _failed)
	quit(1 if _failed > 0 else 0)
