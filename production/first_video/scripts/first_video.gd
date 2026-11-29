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
var traffic: Array[Node3D] = []
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_foot: MeshInstance3D
var right_foot: MeshInstance3D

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
	_animate_traffic(delta)
	title_label.position.z = hero.position.z + 0.8
	subtitle_label.position.z = hero.position.z + 0.95
	_update_titles()

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.075, 0.16)
	sky_material.sky_horizon_color = Color(0.92, 0.48, 0.27)
	sky_material.ground_bottom_color = Color(0.055, 0.065, 0.075)
	sky_material.ground_horizon_color = Color(0.48, 0.29, 0.24)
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
	env.fog_light_color = Color(0.72, 0.42, 0.31)
	env.fog_density = 0.009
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
	camera.position = Vector3(0, 4.0, 12.0)
	camera.fov = 44.0
	camera.near = 0.05
	camera.far = 120.0
	add_child(camera)
	camera.look_at(Vector3(0, 1.65, -4.0), Vector3.UP)
	camera.current = true

func _build_landscape() -> void:
	# Open-world city street: asphalt, sidewalks, skyline and traffic.
	var road := MeshInstance3D.new()
	var road_mesh := PlaneMesh.new()
	road_mesh.size = Vector2(12.0, 70.0)
	road.mesh = road_mesh
	road.position = Vector3(0, -0.12, -10)
	road.material_override = _mat(Color(0.075, 0.085, 0.095), 0.92)
	add_child(road)

	var sidewalk_mat := _mat(Color(0.36, 0.36, 0.34), 0.9)
	for side in [-1.0, 1.0]:
		var sidewalk := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(2.2, 0.28, 70.0)
		sidewalk.mesh = sm
		sidewalk.position = Vector3(side * 7.0, -0.02, -10)
		sidewalk.material_override = sidewalk_mat
		add_child(sidewalk)
		for z in range(-36, 25, 3):
			_add_box(self, Vector3(side * 5.92, 0.14, float(z)), Vector3(0.12, 0.025, 2.75), Color(0.58, 0.57, 0.52))

	# Lane dividers and crosswalk markings.
	for z in range(-38, 24, 5):
		_add_box(self, Vector3(0, -0.025, float(z)), Vector3(0.13, 0.025, 2.2), Color(0.92, 0.78, 0.38))
	for i in range(7):
		_add_box(self, Vector3(-1.9 + float(i) * 0.62, -0.02, 3.2), Vector3(0.42, 0.025, 1.5), Color(0.82, 0.83, 0.81))

	# Dense mid-rise buildings form a recognizable open-world city canyon.
	for side in [-1.0, 1.0]:
		for i in range(7):
			var z := -8.0 - float(i) * 8.5
			var h := 7.0 + float((i * 7 + int(side * 3.0)) % 5) * 1.45
			var w := 3.6 + float(i % 2) * 0.7
			_add_city_building(Vector3(side * (7.7 + w * 0.5), h * 0.5 - 0.02, z), Vector3(w, h, 5.2), i, side)
		# Palm trees and streetlights along the sidewalks.
		for i in range(5):
			var z := 1.0 - float(i) * 11.0
			_add_palm(Vector3(side * 5.7, 0, z), 0.82 + float(i % 2) * 0.18)
			_add_streetlight(Vector3(side * 5.1, 0, z - 4.0))

	# Traffic at different depths adds scale and life to the street.
	traffic.append(_add_car(Vector3(-2.8, 0.02, -8.0), Color(0.72, 0.12, 0.08), 0.0))
	traffic.append(_add_car(Vector3(2.9, 0.02, -20.0), Color(0.08, 0.24, 0.62), PI))
	traffic.append(_add_car(Vector3(-2.7, 0.02, -32.0), Color(0.78, 0.67, 0.28), 0.0))

	# Foreground road details and distant atmospheric skyline.
	for i in range(12):
		var x := -5.2 + float(i % 6) * 2.05
		var z := -42.0 - float(i / 6) * 5.0
		_add_box(self, Vector3(x, 0.02, z), Vector3(0.12, 0.04, 1.0), Color(0.72, 0.72, 0.68))

func _add_city_building(at: Vector3, size: Vector3, index: int, side: float) -> void:
	var building := Node3D.new()
	building.position = at
	add_child(building)
	var palettes: Array[Color] = [Color(0.28,0.32,0.37), Color(0.48,0.42,0.34), Color(0.34,0.39,0.42), Color(0.52,0.49,0.43), Color(0.25,0.30,0.34)]
	var base: Color = palettes[index % palettes.size()]
	_add_box(building, Vector3.ZERO, size, base)
	_add_box(building, Vector3(0, size.y * 0.5 + 0.08, 0), Vector3(size.x + 0.18, 0.16, size.z + 0.18), Color(0.16,0.18,0.20))
	var cols := 3
	var rows := int(size.y / 1.35)
	for row in range(rows):
		for col in range(cols):
			var wx := -size.x * 0.32 + float(col) * size.x * 0.32
			var wy := -size.y * 0.5 + 0.9 + float(row) * 1.25
			var glass := Color(0.12,0.23,0.31) if (row + col + index) % 4 != 0 else Color(0.88,0.61,0.30)
			_add_box(building, Vector3(wx, wy, size.z * 0.5 + 0.018), Vector3(0.62,0.78,0.045), glass)
			_add_box(building, Vector3(wx, wy - 0.46, size.z * 0.5 + 0.045), Vector3(0.68,0.06,0.08), Color(0.19,0.20,0.21))
	# Roof equipment and a few illuminated signs.
	_add_box(building, Vector3(0.2, size.y * 0.5 + 0.42, -0.3), Vector3(0.8,0.55,0.9), Color(0.20,0.22,0.24))
	if index % 2 == 0:
		_add_box(building, Vector3(0, 1.9, size.z * 0.5 + 0.10), Vector3(1.8,0.42,0.12), Color(0.72,0.20,0.10))

func _add_car(at: Vector3, paint: Color, heading: float) -> Node3D:
	var car := Node3D.new()
	car.position = at
	car.rotation.y = heading
	add_child(car)
	var body_mat := _mat(paint, 0.28)
	var body := _add_box(car, Vector3(0,0.62,0), Vector3(1.9,0.58,3.35), paint)
	body.material_override = body_mat
	_add_box(car, Vector3(0,1.02,-0.18), Vector3(1.48,0.62,1.75), Color(0.10,0.16,0.21))
	_add_box(car, Vector3(0,1.34,0.48), Vector3(1.5,0.08,0.08), Color(0.68,0.78,0.82))
	for x in [-0.99,0.99]:
		for z in [-1.05,1.05]:
			var wheel := MeshInstance3D.new()
			var wm := CylinderMesh.new()
			wm.top_radius = 0.34
			wm.bottom_radius = 0.34
			wm.height = 0.22
			wheel.name = "Wheel"
			wheel.mesh = wm
			wheel.position = Vector3(x,0.36,z)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _mat(Color(0.025,0.03,0.035),0.85)
			car.add_child(wheel)
	for x in [-0.62,0.62]:
		_add_box(car, Vector3(x,0.69,1.70), Vector3(0.32,0.16,0.05), Color(1.0,0.82,0.48))
		_add_box(car, Vector3(x,0.69,-1.70), Vector3(0.32,0.16,0.05), Color(0.78,0.06,0.035))
	car.set_meta("speed", 2.8 if heading == 0.0 else -2.2)
	return car

func _add_palm(at: Vector3, scale_value: float) -> void:
	var palm := Node3D.new()
	palm.position = at
	palm.scale = Vector3.ONE * scale_value
	add_child(palm)
	var trunk := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.10
	tm.bottom_radius = 0.19
	tm.height = 3.4
	trunk.mesh = tm
	trunk.position.y = 1.7
	trunk.material_override = _mat(Color(0.34,0.22,0.13))
	palm.add_child(trunk)
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var frond := _add_box(palm, Vector3(cos(angle)*0.82,3.25,sin(angle)*0.82), Vector3(1.8,0.07,0.32), Color(0.12,0.32,0.19))
		frond.rotation.y = -angle
		frond.rotation.z = -0.22

func _add_streetlight(at: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.045
	pm.bottom_radius = 0.075
	pm.height = 5.2
	pole.mesh = pm
	pole.position = at + Vector3(0,2.6,0)
	pole.material_override = _mat(Color(0.16,0.17,0.18),0.55)
	add_child(pole)
	_add_box(self, at + Vector3(0.1,5.1,-0.55), Vector3(0.14,0.12,1.1), Color(0.18,0.19,0.20))
	var lamp := OmniLight3D.new()
	lamp.position = at + Vector3(0.1,4.95,-1.0)
	lamp.light_color = Color(1.0,0.72,0.42)
	lamp.light_energy = 0.7
	lamp.omni_range = 5.0
	add_child(lamp)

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
	left_leg = _add_capsule(hero, Vector3(-0.22, 0.48, 0), 0.115, 0.72, dark)
	right_leg = _add_capsule(hero, Vector3(0.22, 0.48, 0), 0.115, 0.72, dark)
	left_foot = _add_sphere(hero, Vector3(-0.23, 0.12, 0.17), Vector3(0.30, 0.14, 0.43), dark)
	right_foot = _add_sphere(hero, Vector3(0.23, 0.12, 0.17), Vector3(0.30, 0.14, 0.43), dark)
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
	hero.position.z = -t * 0.9
	hero.position.y = 0.035 + absf(sin(t * 7.2)) * 0.075
	hero.position.x = -0.15 + sin(t * 0.42) * 0.13
	var stride := sin(t * 7.2)
	left_leg.position.y = 0.48 + maxf(0.0, stride) * 0.10
	right_leg.position.y = 0.48 + maxf(0.0, -stride) * 0.10
	left_foot.position = Vector3(-0.23, 0.12 + maxf(0.0, stride) * 0.10, 0.17 + stride * 0.18)
	right_foot.position = Vector3(0.23, 0.12 + maxf(0.0, -stride) * 0.10, 0.17 - stride * 0.18)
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
	# Smooth forward tracking shot: the hero stays framed while the city streams past.
	var target := Vector3(0, 1.65, hero.position.z - 4.0)
	var desired := Vector3(sin(clock * 0.22) * 0.42, 4.0 + sin(clock * 0.38) * 0.14, 12.0 + hero.position.z)
	if clock >= 13.0 and clock < 20.0:
		desired.z = 11.2 + hero.position.z
		desired.y = 4.25
	elif clock >= 20.0:
		desired.x += sin(clock * 0.32) * 0.24
		desired.z = 12.4 + hero.position.z
	camera.position = desired
	camera.look_at(target, Vector3.UP)

func _animate_traffic(delta: float) -> void:
	for car in traffic:
		var speed: float = car.get_meta("speed")
		car.position.z += speed * delta
		if car.position.z > 24.0:
			car.position.z = -46.0
		elif car.position.z < -48.0:
			car.position.z = 22.0
		for part in car.get_children():
			if part is MeshInstance3D and part.name == "Wheel":
				part.rotation.x += delta * 8.0

func _animate_balloon() -> void:
	balloon.position.y = 1.35 + sin(clock * 1.35) * 0.32
	balloon.position.x = 2.15 + sin(clock * 0.58) * 0.42
	balloon.position.z = hero.position.z - 0.4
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
