extends Node3D
## Grender starter scene: a simple procedural 3D cartoon character and studio.
## The scene is intentionally self-contained so it opens without external assets.

@export var character_bounce_height: float = 0.12
@export var character_bounce_speed: float = 2.4
@export var arm_swing_amount: float = 0.22

var character_root: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var elapsed := 0.0

func _ready() -> void:
	_build_stage()
	_build_character()

func _process(delta: float) -> void:
	elapsed += delta
	if character_root == null:
		return

	character_root.position.y = 0.06 + absf(sin(elapsed * character_bounce_speed)) * character_bounce_height
	if left_arm_pivot:
		left_arm_pivot.rotation.z = -0.12 + sin(elapsed * 1.8) * arm_swing_amount
	if right_arm_pivot:
		right_arm_pivot.rotation.z = 0.12 - sin(elapsed * 1.8) * arm_swing_amount

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.43, 0.74, 0.91)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.82, 0.9, 1.0)
	environment.ambient_light_energy = 0.75
	world.environment = environment
	add_child(world)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(30.0, 30.0)
	floor.mesh = floor_mesh
	floor.position.y = -0.08
	floor.material_override = _material(Color(0.95, 0.78, 0.48), 0.9)
	add_child(floor)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	key_light.light_energy = 1.35
	key_light.shadow_enabled = true
	add_child(key_light)

	var fill_light := DirectionalLight3D.new()
	fill_light.rotation_degrees = Vector3(-18.0, 145.0, 0.0)
	fill_light.light_energy = 0.55
	fill_light.shadow_enabled = false
	add_child(fill_light)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 2.35, 7.2)
	camera.fov = 38.0
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.45, 0.0), Vector3.UP)
	camera.current = true

func _build_character() -> void:
	character_root = Node3D.new()
	character_root.name = "CartoonCharacter"
	add_child(character_root)

	# Legs and shoes
	_add_capsule(character_root, "LeftLeg", Vector3(-0.22, 0.48, 0.0), 0.105, 0.72, Color(0.12, 0.14, 0.2))
	_add_capsule(character_root, "RightLeg", Vector3(0.22, 0.48, 0.0), 0.105, 0.72, Color(0.12, 0.14, 0.2))
	_add_sphere(character_root, "LeftShoe", Vector3(-0.24, 0.12, 0.10), Vector3(0.28, 0.13, 0.38), Color(0.035, 0.04, 0.06))
	_add_sphere(character_root, "RightShoe", Vector3(0.24, 0.12, 0.10), Vector3(0.28, 0.13, 0.38), Color(0.035, 0.04, 0.06))

	# Torso and neck
	_add_capsule(character_root, "Torso", Vector3(0.0, 1.28, 0.0), 0.38, 0.92, Color(0.08, 0.09, 0.13))
	_add_sphere(character_root, "Neck", Vector3(0.0, 1.83, 0.0), Vector3(0.16, 0.18, 0.16), Color(0.98, 0.72, 0.12))

	# Head
	_add_sphere(character_root, "Head", Vector3(0.0, 2.18, 0.0), Vector3(0.58, 0.62, 0.52), Color(1.0, 0.76, 0.16))
	_add_sphere(character_root, "Hair", Vector3(0.0, 2.58, -0.06), Vector3(0.57, 0.27, 0.51), Color(0.035, 0.035, 0.045))
	_add_sphere(character_root, "LeftEye", Vector3(-0.20, 2.23, 0.455), Vector3(0.075, 0.105, 0.045), Color(0.06, 0.07, 0.09))
	_add_sphere(character_root, "RightEye", Vector3(0.20, 2.23, 0.455), Vector3(0.075, 0.105, 0.045), Color(0.06, 0.07, 0.09))
	_add_box(character_root, "LeftBrow", Vector3(-0.20, 2.39, 0.46), Vector3(0.20, 0.045, 0.055), Color(0.035, 0.035, 0.045))
	_add_box(character_root, "RightBrow", Vector3(0.20, 2.39, 0.46), Vector3(0.20, 0.045, 0.055), Color(0.035, 0.035, 0.045))
	_add_sphere(character_root, "Mouth", Vector3(0.0, 2.02, 0.49), Vector3(0.12, 0.035, 0.025), Color(0.28, 0.055, 0.055))

	# Arms with pivots for animation
	left_arm_pivot = Node3D.new()
	left_arm_pivot.name = "LeftArmPivot"
	left_arm_pivot.position = Vector3(-0.43, 1.58, 0.0)
	character_root.add_child(left_arm_pivot)
	_add_capsule(left_arm_pivot, "LeftArm", Vector3(-0.12, -0.27, 0.0), 0.105, 0.62, Color(1.0, 0.76, 0.16))
	_add_sphere(left_arm_pivot, "LeftHand", Vector3(-0.12, -0.59, 0.0), Vector3(0.14, 0.14, 0.14), Color(1.0, 0.76, 0.16))

	right_arm_pivot = Node3D.new()
	right_arm_pivot.name = "RightArmPivot"
	right_arm_pivot.position = Vector3(0.43, 1.58, 0.0)
	character_root.add_child(right_arm_pivot)
	_add_capsule(right_arm_pivot, "RightArm", Vector3(0.12, -0.27, 0.0), 0.105, 0.62, Color(1.0, 0.76, 0.16))
	_add_sphere(right_arm_pivot, "RightHand", Vector3(0.12, -0.59, 0.0), Vector3(0.14, 0.14, 0.14), Color(1.0, 0.76, 0.16))

func _material(color: Color, roughness: float = 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_sphere(parent: Node3D, node_name: String, at: Vector3, scale: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 16
	instance.mesh = mesh
	instance.position = at
	instance.scale = scale
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _add_capsule(parent: Node3D, node_name: String, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 8
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _add_box(parent: Node3D, node_name: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance
