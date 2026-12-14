extends Node3D
## Sutradara: menjalankan naskah (story.gd), menggerakkan karakter di jalan setapak,
## mengatur kamera tiap adegan, lalu menutup Godot otomatis saat cerita selesai.

const Story := preload("res://scripts/story.gd")
const ACCEL := 3.0  # percepatan karakter saat mulai/berhenti jalan (m/s^2)

var _cam: Camera3D
var _character: Node3D
var _scenes: Array[Dictionary] = []
var _index := 0
var _elapsed := 0.0
var _speed := 0.0
var _target_speed := 0.0
var _base := Vector3.ZERO  # posisi karakter di dunia


func _ready() -> void:
	_scenes = Story.scenes()
	_character = get_node_or_null("../Character") as Node3D
	_base = Vector3(0.0, 0.0, Story.START_Z)

	_cam = Camera3D.new()
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true

	_enter_scene()
	_update_character()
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
		_enter_scene()
		duration = _scenes[_index]["duration"]

	_speed = move_toward(_speed, _target_speed, ACCEL * delta)
	_base.z += _speed * delta
	_update_character()
	_apply(clampf(_elapsed / duration, 0.0, 1.0))


func _enter_scene() -> void:
	var scene: Dictionary = _scenes[_index]
	print("Adegan: ", scene["title"])
	_target_speed = scene.get("walk", 0.0)
	if _character != null:
		_character.set("wave", scene.get("wave", false))


func _update_character() -> void:
	if _character == null:
		return
	_character.position = _base
	_character.set("walk_speed", _speed)


func _apply(t: float) -> void:
	var scene: Dictionary = _scenes[_index]
	var e := t * t * (3.0 - 2.0 * t)  # gerak halus (smoothstep)
	var pos := Vector3.ZERO
	var look := Vector3.ZERO

	if scene["type"] == "orbit":
		var angle := deg_to_rad(lerpf(scene["angle_from"], scene["angle_to"], e))
		var radius: float = scene["radius"]
		var height: float = scene["height"]
		var look_offset: Vector3 = scene["look"]
		pos = _base + Vector3(cos(angle) * radius, height, sin(angle) * radius)
		look = _base + look_offset
	else:
		var from_pos: Vector3 = scene["from"]
		var to_pos: Vector3 = scene["to"]
		var look_from: Vector3 = scene["look_from"]
		var look_to: Vector3 = scene["look_to"]
		pos = _base + from_pos.lerp(to_pos, e)
		look = _base + look_from.lerp(look_to, e)

	_cam.position = pos
	_cam.look_at(look)
