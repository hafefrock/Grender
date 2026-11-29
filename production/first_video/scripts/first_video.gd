extends Node3D
## 30-second cheerful 3D cartoon short for Grender.
## Render: 30 fps x 900 frames = exactly 30 seconds.

const DURATION := 30.0
var clock := 0.0
var hero: Node3D
var left_arm: Node3D
var right_arm: Node3D
var title_label: Label3D
var subtitle_label: Label3D
var balloon: Node3D
var camera: Camera3D
var stars: Array[Node3D] = []

func _ready() -> void:
	_build_world()
	_build_hero()
	_build_titles()
	_build_balloon()

func _process(delta: float) -> void:
	clock += delta
	_animate_hero()
	_animate_camera()
	_animate_balloon()
	_update_titles()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.48, 0.78, 0.96)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.88, 0.94, 1.0)
	env.ambient_light_energy = 0.9
	world.environment = env
	add_child(world)

	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	floor.mesh = plane
	floor.position.y = -0.12
	floor.material_override = _mat(Color(0.34, 0.78, 0.48))
	add_child(floor)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_energy = 0.55
	add_child(fill)

	# Puffy clouds create a simple, bright storybook background.
	for cloud_data in [
		[Vector3(-3.6, 3.5, -2.8), 1.0],
		[Vector3(3.4, 4.0, -3.2), 0.85],
		[Vector3(-5.2, 2.7, -4.0), 0.65],
		[Vector3(5.0, 2.8, -4.0), 0.7]
	]:
		var cloud := Node3D.new()
		cloud.position = cloud_data[0]
		add_child(cloud)
		for i in range(3):
			_add_sphere(cloud, Vector3((i - 1) * 0.48, 0.12 if i == 1 else 0.0, 0), Vector3(0.72, 0.48, 0.38), Color(1, 1, 1))

	camera = Camera3D.new()
	camera.position = Vector3(0, 2.7, 8.8)
	camera.fov = 38
	add_child(camera)
	camera.look_at(Vector3(0, 1.65, 0), Vector3.UP)
	camera.current = true

func _build_hero() -> void:
	hero = Node3D.new()
	hero.position = Vector3(-0.1, 0, 0)
	add_child(hero)

	# Friendly golden cartoon mascot with dark outfit.
	_add_capsule(hero, Vector3(0, 1.08, 0), 0.38, 0.92, Color(0.08, 0.09, 0.14))
	_add_sphere(hero, Vector3(0, 1.82, 0), Vector3(0.16, 0.18, 0.16), Color(1.0, 0.76, 0.18))
	_add_sphere(hero, Vector3(0, 2.20, 0), Vector3(0.57, 0.62, 0.52), Color(1.0, 0.78, 0.2))
	_add_sphere(hero, Vector3(0, 2.59, -0.05), Vector3(0.57, 0.26, 0.51), Color(0.035, 0.035, 0.05))
	_add_sphere(hero, Vector3(-0.19, 2.24, 0.46), Vector3(0.07, 0.10, 0.045), Color(0.04, 0.05, 0.07))
	_add_sphere(hero, Vector3(0.19, 2.24, 0.46), Vector3(0.07, 0.10, 0.045), Color(0.04, 0.05, 0.07))
	_add_box(hero, Vector3(-0.19, 2.39, 0.46), Vector3(0.20, 0.045, 0.05), Color(0.035, 0.035, 0.05))
	_add_box(hero, Vector3(0.19, 2.39, 0.46), Vector3(0.20, 0.045, 0.05), Color(0.035, 0.035, 0.05))
	_add_sphere(hero, Vector3(0, 2.03, 0.49), Vector3(0.12, 0.035, 0.025), Color(0.32, 0.06, 0.06))

	_add_capsule(hero, Vector3(-0.22, 0.42, 0), 0.105, 0.68, Color(0.10, 0.11, 0.16))
	_add_capsule(hero, Vector3(0.22, 0.42, 0), 0.105, 0.68, Color(0.10, 0.11, 0.16))
	_add_sphere(hero, Vector3(-0.23, 0.10, 0.12), Vector3(0.28, 0.13, 0.38), Color(0.025, 0.03, 0.045))
	_add_sphere(hero, Vector3(0.23, 0.10, 0.12), Vector3(0.28, 0.13, 0.38), Color(0.025, 0.03, 0.045))

	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.42, 1.48, 0)
	hero.add_child(left_arm)
	_add_capsule(left_arm, Vector3(-0.12, -0.28, 0), 0.105, 0.62, Color(1.0, 0.78, 0.2))
	_add_sphere(left_arm, Vector3(-0.12, -0.59, 0), Vector3(0.14, 0.14, 0.14), Color(1.0, 0.78, 0.2))

	right_arm = Node3D.new()
	right_arm.position = Vector3(0.42, 1.48, 0)
	hero.add_child(right_arm)
	_add_capsule(right_arm, Vector3(0.12, -0.28, 0), 0.105, 0.62, Color(1.0, 0.78, 0.2))
	_add_sphere(right_arm, Vector3(0.12, -0.59, 0), Vector3(0.14, 0.14, 0.14), Color(1.0, 0.78, 0.2))

func _build_titles() -> void:
	title_label = Label3D.new()
	title_label.position = Vector3(0, 3.15, 1.0)
	title_label.font_size = 72
	title_label.outline_size = 12
	title_label.modulate = Color(1, 1, 1, 1)
	title_label.text = "PETUALANGAN KECIL"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(title_label)

	subtitle_label = Label3D.new()
	subtitle_label.position = Vector3(0, 0.2, 1.0)
	subtitle_label.font_size = 42
	subtitle_label.outline_size = 10
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(subtitle_label)

func _build_balloon() -> void:
	balloon = Node3D.new()
	balloon.position = Vector3(2.1, 1.0, -0.3)
	add_child(balloon)
	_add_sphere(balloon, Vector3.ZERO, Vector3(0.42, 0.54, 0.34), Color(1.0, 0.28, 0.32))
	var string_mesh := MeshInstance3D.new()
	var line := CylinderMesh.new()
	line.top_radius = 0.008
	line.bottom_radius = 0.008
	line.height = 0.85
	string_mesh.mesh = line
	string_mesh.position = Vector3(0, -0.65, 0)
	string_mesh.material_override = _mat(Color(0.22, 0.22, 0.25))
	balloon.add_child(string_mesh)

func _animate_hero() -> void:
	var t := clock
	hero.position.y = 0.04 + absf(sin(t * 2.5)) * 0.10
	hero.position.x = -0.1 + sin(t * 0.45) * 0.18
	hero.rotation.y = sin(t * 0.65) * 0.10
	left_arm.rotation.z = -0.12 + sin(t * 2.0) * 0.18
	right_arm.rotation.z = 0.12 - sin(t * 2.0) * 0.18
	if t >= 5.0 and t < 13.0:
		right_arm.rotation.z = -1.0 + sin(t * 7.0) * 0.42
	elif t >= 13.0 and t < 20.0:
		hero.position.y += absf(sin((t - 13.0) * 3.1)) * 0.42
		right_arm.rotation.z = -0.72
	elif t >= 20.0:
		right_arm.rotation.z = -0.45 + sin(t * 4.0) * 0.24

func _animate_camera() -> void:
	var sway := sin(clock * 0.28) * 0.18
	camera.position.x = sway
	camera.position.y = 2.7 + sin(clock * 0.4) * 0.08
	camera.look_at(Vector3(0, 1.65, 0), Vector3.UP)

func _animate_balloon() -> void:
	balloon.position.y = 1.0 + sin(clock * 1.5) * 0.28
	balloon.position.x = 2.1 + sin(clock * 0.65) * 0.4
	balloon.rotation.z = sin(clock * 1.8) * 0.12

func _update_titles() -> void:
	if clock < 5.0:
		title_label.text = "PETUALANGAN KECIL"
		subtitle_label.text = "Sebuah cerita dimulai..."
	elif clock < 13.0:
		title_label.text = "HALO, TEMAN!"
		subtitle_label.text = "Senang bertemu denganmu!"
	elif clock < 20.0:
		title_label.text = "YUK, MELANGKAH!"
		subtitle_label.text = "Selalu ada hal baru untuk dijelajahi."
	elif clock < 26.0:
		title_label.text = "TERBANGKAN IMPIAN"
		subtitle_label.text = "Berani mencoba, berani bermimpi."
	else:
		title_label.text = "SAMPAI JUMPA!"
		subtitle_label.text = "Sampai petualangan berikutnya."

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.82
	return m

func _add_sphere(parent: Node3D, at: Vector3, scale: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 16
	node.mesh = mesh
	node.position = at
	node.scale = scale
	node.material_override = _mat(color)
	parent.add_child(node)
	return node

func _add_capsule(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 18
	mesh.rings = 8
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	parent.add_child(node)
	return node

func _add_box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	parent.add_child(node)
	return node
