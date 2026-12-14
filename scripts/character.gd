extends Node3D
## Memuat karakter .glb dan memutar animasi pertamanya (kalau ada).

const MODEL_PATH := "res://assets/characters/Frocks.glb"


func _ready() -> void:
	var scene := load(MODEL_PATH) as PackedScene
	if scene == null:
		push_warning("Model tidak ditemukan: " + MODEL_PATH)
		return

	var model := scene.instantiate()
	add_child(model)

	var player := _find_animation_player(model)
	if player == null:
		print("Model tidak punya AnimationPlayer (tanpa animasi bawaan).")
		return

	var names := player.get_animation_list()
	print("Animasi tersedia: ", names)
	for anim_name in names:
		if anim_name == &"RESET":
			continue
		player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
		player.play(anim_name)
		break


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null
