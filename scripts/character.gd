extends Node3D
## Karakter: memuat Frocks.glb (rig Mixamo, tanpa animasi bawaan), mencari tulangnya,
## lalu menggabungkan gerakan dari scripts/motions/ (walk, idle, wave).
## Untuk menambah gerakan baru, buat file di scripts/motions/ dan daftarkan di MOTIONS.
## Director mengatur walk_speed (m/s) dan wave.
##
## Di dunia, karakter menghadap +Z.

const MOTIONS := [
	preload("res://scripts/motions/walk.gd"),
	preload("res://scripts/motions/idle.gd"),
	preload("res://scripts/motions/wave.gd"),
]

const MODEL_PATH := "res://assets/characters/Frocks.glb"
const MODEL_SCALE := 1.7  # model asli setinggi 1 m; diperbesar ke tinggi manusia

var walk_speed := 0.0
var wave := false

var _skel: Skeleton3D
var _b := {}
var _phase := 0.0
var _time := 0.0
var _walk := 0.0
var _wave := 0.0
var _hips_rest := Vector3.ZERO
# Godot menyimpan "rest" tulang model ini sebagai nol, jadi pose awal direkam sendiri.
var _rest_local: Array[Transform3D] = []
var _rest_global: Array[Transform3D] = []


func _ready() -> void:
	scale = Vector3.ONE * MODEL_SCALE

	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_warning("Model tidak ditemukan: " + MODEL_PATH)
		return
	var model := packed.instantiate()
	add_child(model)

	_skel = _find_skeleton(model)
	if _skel == null:
		print("Skeleton tidak ditemukan di model.")
		return

	for i in _skel.get_bone_count():
		_rest_local.append(_skel.get_bone_pose(i))
		_rest_global.append(_skel.get_bone_global_pose(i))

	var names := {
		"hips": "Hips",
		"spine": "Spine",
		"head": "Head",
		"lupleg": "LeftUpLeg",
		"lleg": "LeftLeg",
		"rupleg": "RightUpLeg",
		"rleg": "RightLeg",
		"larm": "LeftArm",
		"lfore": "LeftForeArm",
		"rarm": "RightArm",
		"rfore": "RightForeArm",
	}
	for key in names:
		_b[key] = _find_bone(names[key])
	print("Jumlah tulang: ", _skel.get_bone_count(), " | ditemukan: ", _b)

	if _b["hips"] >= 0:
		_hips_rest = _rest_local[_b["hips"]].origin


func _process(delta: float) -> void:
	if _skel == null:
		return
	_time += delta
	_walk = move_toward(_walk, 1.0 if walk_speed > 0.05 else 0.0, delta * 3.0)
	_wave = move_toward(_wave, 1.0 if wave else 0.0, delta * 2.5)
	_phase += delta * walk_speed * 4.0
	_pose()


func _pose() -> void:
	var ctx := {"walk": _walk, "wave": _wave, "phase": _phase, "time": _time}
	var deltas := {}  # kunci tulang -> rotasi gabungan dari semua gerakan
	var hips := Vector3.ZERO

	for motion in MOTIONS:
		var result: Dictionary = motion.pose(ctx)
		var bones: Dictionary = result.get("bones", {})
		for key in bones:
			deltas[key] = bones[key] * deltas.get(key, Quaternion.IDENTITY)
		hips += result.get("hips", Vector3.ZERO)

	for key in deltas:
		_turn(_b.get(key, -1), deltas[key])
	if _b["hips"] >= 0:
		_skel.set_bone_pose_position(_b["hips"], _hips_rest + hips)


## Putar tulang sebesar delta_skel (rotasi dalam ruang skeleton) relatif terhadap pose awal.
func _turn(bone: int, delta_skel: Quaternion) -> void:
	if bone < 0:
		return
	var parent := _skel.get_bone_parent(bone)
	var p := Quaternion.IDENTITY
	if parent >= 0:
		p = _rest_global[parent].basis.get_rotation_quaternion()
	var delta_local := p.inverse() * delta_skel * p
	var rest_q := _rest_local[bone].basis.get_rotation_quaternion()
	_skel.set_bone_pose_rotation(bone, delta_local * rest_q)


func _find_bone(suffix: String) -> int:
	for i in _skel.get_bone_count():
		if _skel.get_bone_name(i).ends_with(suffix):
			return i
	return -1


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null
