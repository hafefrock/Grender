extends Node3D
## Sutradara: menjalankan naskah (story.gd), mengatur kamera tiap adegan,
## lalu menutup Godot otomatis saat adegan terakhir selesai.

const Story := preload("res://scripts/story.gd")

var _cam: Camera3D
var _character: Node3D
var _scenes: Array[Dictionary] = []
var _index := 0
var _elapsed := 0.0


func _ready() -> void:
	_scenes = Story.scenes()
	_character = get_node_or_null("../Character") as Node3D

	_cam = Camera3D.new()
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true

	print("Adegan: ", _scenes[0]["title"])
	_apply(0.0)


func _process(delta: float) -> void:
	if _index >= _scenes.size():
		return

	_elapsed += delta
	var duration: float = _scenes[_index]["duration"]
	if _elapsed >= duration:
		_elapsed -= duration
		_index += 1
		if _index >= _scenes.size():
			print("Cerita selesai.")
			get_tree().quit()
			return
		print("Adegan: ", _scenes[_index]["title"])
		duration = _scenes[_index]["duration"]

	_apply(clampf(_elapsed / duration, 0.0, 1.0))


func _apply(t: float) -> void:
	var scene: Dictionary = _scenes[_index]
	var e := t * t * (3.0 - 2.0 * t)  # gerak halus (smoothstep)
	var pos := Vector3.ZERO
	var look := Vector3.ZERO

	if scene["type"] == "orbit":
		var angle := deg_to_rad(lerpf(scene["angle_from"], scene["angle_to"], e))
		var radius: float = scene["radius"]
		pos = Vector3(cos(angle) * radius, scene["height"], sin(angle) * radius)
		look = scene["look"]
	else:
		var from_pos: Vector3 = scene["from"]
		var to_pos: Vector3 = scene["to"]
		var look_from: Vector3 = scene["look_from"]
		var look_to: Vector3 = scene["look_to"]
		pos = from_pos.lerp(to_pos, e)
		look = look_from.lerp(look_to, e)

	_cam.position = pos
	_cam.look_at(look)

	if _character != null and scene.has("char_rot"):
		var rot: Array = scene["char_rot"]
		_character.rotation.y = deg_to_rad(lerpf(rot[0], rot[1], e))
