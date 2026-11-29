extends Node3D
## Grender cinematic short — stylized 3D game-inspired look.
## 30 seconds, rendered at 30 fps (900 frames).

const DURATION := 30.0
var clock := 0.0
var hero: Node3D
var left_arm: Node3D
var right_arm: Node3D
var title_label: Label3D
var subtitle_label: Label3D
var balloon: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var clouds: Array[Node3D] = []

func _ready() -> void:
	_build_world()
	_build_landscape()
	_build_hero()
	_build_titles()
	_build_balloon()

func _process(delta: float) -> void:
	clock += delta
	_animate_hero()
	_animate_camera()
	_animate_balloon()
	_animate_clouds()
	_update_titles()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.055, 0.22, 0.48)
	sky_material.sky_horizon_color = Color(0.48, 0.72, 0.91)
	sky_material.ground_bottom_color = Color(0.10, 0.19, 0.20)
	sky_material.ground_horizon_color = Color(0.48, 0.66, 0.63)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.tonemap_white = 5.0
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 1.35
	env.ssao_power = 1.4
	env.glow_enabled = true
	env.glow_intensity = 0.38
	env.glow_strength = 0.8
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.78, 0.88)
	env.fog_density = 0.006
	world.environment = env
	add_child(world)

	sun = DirectionalLight3D.new()
	sun.name = "GoldenHourSun"
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_color = Color(1.0, 0.82, 0.62)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 35.0
	sun.directional_shadow_fade_start = 0.82
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_color = Color(0.46, 0.68, 1.0)
	fill.light_energy = 0.48
	fill.shadow_enabled = false
	add_child(fill)

	var bounce := OmniLight3D.new()
	bounce.position = Vector3(0, 3.0, 3.0)
	bounce.light_color = Color(0.42, 0.72, 1.0)
	bounce.light_energy = 0.65
	bounce.omni_range = 9.0
	add_child(bounce)

	camera = Camera3D.new()
	camera.name = "CinematicCamera"
	camera.position = Vector3(0, 3.0, 9.8)
	camera.fov = 36.0
	camera.near = 0.05
	camera.far = 120.0
	add_child(camera)
	camera.look_at(Vector3(0, 1.55, 0), Vector3.UP)
	camera.current = true

func _build_landscape() -> void:
	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(70, 70)
	ground.mesh = ground_mesh
	ground.position.y = -0.16
	ground.material_override = _mat(Color(0.16, 0.39, 0.24), 0.95)
	add_child(ground)

	# Layered hills create a distant game-world horizon.
	for i in range(7):
		var hill := _add_sphere(self, Vector3(-12.0 + float(i) * 4.0, 0.2, -9.0 - float(i % 3) * 1.2), Vector3(5.0, 2.2 + float(i % 3) * 0.45, 2.8), Color(0.13 + float(i % 2) * 0.035, 0.34 + float(i % 3) * 0.025, 0.28))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# Softly lit stepping-stone path leading toward the mascot.
	for i in range(6):
		var stone := _add_sphere(self, Vector3(0.0 + sin(float(i) * 0.7) * 0.28, -0.055, 1.4 + float(i) * 0.82), Vector3(0.48, 0.075, 0.32), Color(0.43, 0.48, 0.45))
		stone.rotation.y = float(i) * 0.28

	# Trees frame the shot while leaving the center readable.
	_add_tree(Vector3(-4.0, 0, -2.3), 1.35)
	_add_tree(Vector3(4.2, 0, -2.8), 1.55)
	_add_tree(Vector3(-5.4, 0, 0.2), 0.92)
	_add_tree(Vector3(5.4, 0, 0.4), 1.05)
	_add_tree(Vector3(-2.8, 0, -5.0), 0.78)
	_add_tree(Vector3(3.0, 0, -5.4), 0.82)

	# Small flowers and grass tufts add foreground detail.
	for i in range(28):
		var x := -5.8 + float((i * 17) % 29) * 0.41
		var z := -1.8 + float((i * 11) % 13) * 0.34
		if absf(x) < 1.35 and z > -0.8:
			continue
		_add_flower(Vector3(x, 0, z), i)

	# Puffy clouds at different depths create atmospheric scale.
	for data in [
		[Vector3(-5.0, 4.6, -7.0), 1.25],
		[Vector3(4.8, 4.9, -8.0), 1.1],
		[Vector3(-8.0, 3.7, -10.0), 0.8],
		[Vector3(8.0, 3.8, -11.0), 0.9]
	]:
		var cloud := Node3D.new()
		cloud.position = data[0]
		cloud.set_meta("base_x", cloud.position.x)
		add_child(cloud)
		for j in range(5):
			_add_sphere(cloud, Vector3((float(j) - 2.0) * 0.48, 0.12 if j % 2 == 0 else 0.0, 0), Vector3(0.72, 0.46 + float(j % 2) * 0.12, 0.48), Color(0.91, 0.96, 1.0))
		clouds.append(cloud)

func _add_tree(at: Vector3, size: float) -> void:
	var tree := Node3D.new()
	tree.position = at
	tree.scale = Vector3.ONE * size
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 1.65
	trunk.mesh = trunk_mesh
	trunk.position.y = 0.78
	trunk.material_override = _mat(Color(0.28, 0.13, 0.075), 0.95)
	tree.add_child(trunk)
	_add_sphere(tree, Vector3(0, 1.85, 0), Vector3(1.2, 1.15, 1.05), Color(0.10, 0.38, 0.22))
	_add_sphere(tree, Vector3(-0.42, 2.15, 0.06), Vector3(0.78, 0.78, 0.75), Color(0.15, 0.48, 0.25))
	_add_sphere(tree, Vector3(0.42, 2.12, -0.08), Vector3(0.82, 0.86, 0.78), Color(0.08, 0.32, 0.20))

func _add_flower(at: Vector3, index: int) -> void:
	var flower := Node3D.new()
	flower.position = at
	add_child(flower)
	var stem := MeshInstance3D.new()
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.018
	stem_mesh.bottom_radius = 0.025
	stem_mesh.height = 0.34
	stem.mesh = stem_mesh
	stem.position.y = 0.17
	stem.material_override = _mat(Color(0.10, 0.34, 0.16))
	flower.add_child(stem)
	var petal_colors: Array[Color] = [Color(1.0, 0.35, 0.39), Color(1.0, 0.72, 0.18), Color(0.65, 0.48, 1.0), Color(1.0, 0.83, 0.55)]
	var petal_color: Color = petal_colors[index % 4]
	for p in range(5):
		var angle := TAU * float(p) / 5.0
		_add_sphere(flower, Vector3(cos(angle) * 0.095, 0.36, sin(angle) * 0.095), Vector3(0.12, 0.09, 0.12), petal_color)
	_add_sphere(flower, Vector3(0, 0.36, 0), Vector3(0.09, 0.09, 0.09), Color(1.0, 0.86, 0.26))

func _build_hero() -> void:
	hero = Node3D.new()
	hero.name = "GoldenHero"
	hero.position = Vector3(-0.15, 0, 0.0)
	add_child(hero)

	var skin := Color(1.0, 0.70, 0.12)
	var dark := Color(0.025, 0.035, 0.055)
	var fabric := _mat(Color(0.035, 0.045, 0.075), 0.62)
	fabric.metallic = 0.12

	# Legs, sneakers, and a tailored dark outfit.
	_add_capsule(hero, Vector3(-0.22, 0.48, 0), 0.115, 0.72, dark)
	_add_capsule(hero, Vector3(0.22, 0.48, 0), 0.115, 0.72, dark)
	_add_sphere(hero, Vector3(-0.23, 0.12, 0.17), Vector3(0.30, 0.14, 0.43), dark)
	_add_sphere(hero, Vector3(0.23, 0.12, 0.17), Vector3(0.30, 0.14, 0.43), dark)
	_add_box(hero, Vector3(-0.23, 0.19, 0.37), Vector3(0.27, 0.035, 0.025), Color(0.95, 0.76, 0.28))
	_add_box(hero, Vector3(0.23, 0.19, 0.37), Vector3(0.27, 0.035, 0.025), Color(0.95, 0.76, 0.28))

	_add_capsule(hero, Vector3(0, 1.12, 0), 0.39, 1.02, Color(0.035, 0.045, 0.075))
	_add_box(hero, Vector3(0, 1.38, 0.355), Vector3(0.48, 0.075, 0.045), Color(0.13, 0.16, 0.22))
	_add_sphere(hero, Vector3(0, 1.46, 0.39), Vector3(0.10, 0.10, 0.045), Color(0.98, 0.70, 0.18))
	_add_sphere(hero, Vector3(-0.29, 1.66, 0.02), Vector3(0.16, 0.18, 0.17), Color(0.025, 0.035, 0.055))
	_add_sphere(hero, Vector3(0.29, 1.66, 0.02), Vector3(0.16, 0.18, 0.17), Color(0.025, 0.035, 0.055))

	# Oversized expressive head with a sculpted hair cap.
	_add_sphere(hero, Vector3(0, 2.25, 0), Vector3(0.62, 0.66, 0.56), skin)
	_add_sphere(hero, Vector3(0, 2.67, -0.08), Vector3(0.63, 0.29, 0.55), dark)
	_add_sphere(hero, Vector3(-0.38, 2.52, 0.02), Vector3(0.22, 0.22, 0.28), dark)
	_add_sphere(hero, Vector3(0.34, 2.58, 0.02), Vector3(0.23, 0.20, 0.27), dark)
	_add_sphere(hero, Vector3(-0.20, 2.28, 0.49), Vector3(0.105, 0.13, 0.055), Color(0.025, 0.03, 0.045))
	_add_sphere(hero, Vector3(0.20, 2.28, 0.49), Vector3(0.105, 0.13, 0.055), Color(0.025, 0.03, 0.045))
	_add_sphere(hero, Vector3(-0.20, 2.30, 0.535), Vector3(0.035, 0.045, 0.018), Color(1, 1, 1))
	_add_sphere(hero, Vector3(0.20, 2.30, 0.535), Vector3(0.035, 0.045, 0.018), Color(1, 1, 1))
	_add_box(hero, Vector3(-0.20, 2.47, 0.50), Vector3(0.22, 0.055, 0.055), dark)
	_add_box(hero, Vector3(0.20, 2.47, 0.50), Vector3(0.22, 0.055, 0.055), dark)
	_add_sphere(hero, Vector3(0, 2.04, 0.53), Vector3(0.13, 0.045, 0.035), Color(0.36, 0.055, 0.06))
	_add_sphere(hero, Vector3(-0.39, 2.12, 0.35), Vector3(0.10, 0.055, 0.035), Color(1.0, 0.36, 0.22))
	_add_sphere(hero, Vector3(0.39, 2.12, 0.35), Vector3(0.10, 0.055, 0.035), Color(1.0, 0.36, 0.22))

	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.43, 1.55, 0)
	hero.add_child(left_arm)
	_add_capsule(left_arm, Vector3(-0.12, -0.29, 0), 0.12, 0.68, skin)
	_add_sphere(left_arm, Vector3(-0.12, -0.63, 0.02), Vector3(0.16, 0.15, 0.15), skin)

	right_arm = Node3D.new()
	right_arm.position = Vector3(0.43, 1.55, 0)
	hero.add_child(right_arm)
	_add_capsule(right_arm, Vector3(0.12, -0.29, 0), 0.12, 0.68, skin)
	_add_sphere(right_arm, Vector3(0.12, -0.63, 0.02), Vector3(0.16, 0.15, 0.15), skin)

func _build_titles() -> void:
	title_label = Label3D.new()
	title_label.position = Vector3(0, 3.55, 0.8)
	title_label.font_size = 72
	title_label.outline_size = 14
	title_label.modulate = Color(1.0, 0.96, 0.82)
	title_label.text = "PETUALANGAN KECIL"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title_label.shaded = false
	add_child(title_label)

	subtitle_label = Label3D.new()
	subtitle_label.position = Vector3(0, 0.48, 0.95)
	subtitle_label.font_size = 36
	subtitle_label.outline_size = 10
	subtitle_label.modulate = Color(1, 1, 1)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	subtitle_label.shaded = false
	add_child(subtitle_label)

func _build_balloon() -> void:
	balloon = Node3D.new()
	balloon.position = Vector3(2.15, 1.35, -0.4)
	add_child(balloon)
	var balloon_material := _mat(Color(0.96, 0.12, 0.22), 0.22)
	balloon_material.metallic = 0.08
	balloon_material.clearcoat_enabled = true
	balloon_material.clearcoat = 0.65
	_add_sphere_material(balloon, Vector3.ZERO, Vector3(0.42, 0.55, 0.35), balloon_material)
	_add_sphere(balloon, Vector3(-0.12, 0.15, 0.30), Vector3(0.09, 0.19, 0.025), Color(1.0, 0.68, 0.68))
	var string_mesh := MeshInstance3D.new()
	var line := CylinderMesh.new()
	line.top_radius = 0.008
	line.bottom_radius = 0.008
	line.height = 0.92
	string_mesh.mesh = line
	string_mesh.position = Vector3(0, -0.68, 0)
	string_mesh.material_override = _mat(Color(0.20, 0.18, 0.20))
	balloon.add_child(string_mesh)

func _animate_hero() -> void:
	var t := clock
	hero.position.y = 0.035 + absf(sin(t * 2.4)) * 0.075
	hero.position.x = -0.15 + sin(t * 0.42) * 0.13
	hero.rotation.y = sin(t * 0.55) * 0.08
	left_arm.rotation.z = -0.10 + sin(t * 1.8) * 0.10
	right_arm.rotation.z = 0.10 - sin(t * 1.8) * 0.10
	if t >= 5.0 and t < 13.0:
		right_arm.rotation.z = -1.05 + sin(t * 7.0) * 0.38
	elif t >= 13.0 and t < 20.0:
		hero.position.y += absf(sin((t - 13.0) * 3.1)) * 0.38
		right_arm.rotation.z = -0.78
	elif t >= 20.0:
		right_arm.rotation.z = -0.48 + sin(t * 3.8) * 0.22

func _animate_camera() -> void:
	var target := Vector3(0, 1.58, 0)
	var desired := Vector3(sin(clock * 0.22) * 0.34, 3.0 + sin(clock * 0.38) * 0.12, 9.8)
	if clock >= 13.0 and clock < 20.0:
		desired.z = 9.1
		desired.y = 3.15
	elif clock >= 20.0:
		desired.x += sin(clock * 0.32) * 0.24
		desired.z = 10.1
	camera.position = desired
	camera.look_at(target, Vector3.UP)

func _animate_balloon() -> void:
	balloon.position.y = 1.35 + sin(clock * 1.35) * 0.32
	balloon.position.x = 2.15 + sin(clock * 0.58) * 0.42
	balloon.rotation.z = sin(clock * 1.6) * 0.13

func _animate_clouds() -> void:
	for i in range(clouds.size()):
		var cloud := clouds[i]
		var base_x: float = cloud.get_meta("base_x")
		cloud.position.x = base_x + sin(clock * 0.10 + float(i)) * 0.32

func _update_titles() -> void:
	if clock < 5.0:
		title_label.text = "PETUALANGAN KECIL"
		subtitle_label.text = "Sebuah dunia baru menanti..."
	elif clock < 13.0:
		title_label.text = "HALO, TEMAN!"
		subtitle_label.text = "Senang bertemu denganmu!"
	elif clock < 20.0:
		title_label.text = "YUK, MELANGKAH!"
		subtitle_label.text = "Setiap langkah adalah petualangan."
	elif clock < 26.0:
		title_label.text = "TERBANGKAN IMPIAN"
		subtitle_label.text = "Berani bermimpi lebih tinggi."
	else:
		title_label.text = "SAMPAI JUMPA!"
		subtitle_label.text = "Sampai petualangan berikutnya."

func _mat(color: Color, roughness: float = 0.78) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_sphere(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	return _add_sphere_material(parent, at, size, _mat(color))

func _add_sphere_material(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 32
	mesh.rings = 20
	node.mesh = mesh
	node.position = at
	node.scale = size
	node.material_override = material
	parent.add_child(node)
	return node

func _add_capsule(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 12
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, 0.62)
	parent.add_child(node)
	return node

func _add_box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, 0.58)
	parent.add_child(node)
	return node
