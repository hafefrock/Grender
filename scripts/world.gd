extends Node3D
## Dunia sementara yang dibangun lewat kode (tanpa aset luar).
## Nanti bisa diganti dengan dunia .glb milikmu.

const POND_POS := Vector3(10.0, 0.02, -8.0)
const TREE_COUNT := 45
const ROCK_COUNT := 16
const FLOWER_COUNT := 80
const AREA := 45.0

var _rng := RandomNumberGenerator.new()
var _cam: Camera3D
var _time := 0.0


func _ready() -> void:
	_rng.seed = 1234
	_build_environment()
	_build_ground()
	_build_path()
	_build_pond()
	_scatter_trees()
	_scatter_rocks()
	_scatter_flowers()
	_build_camera()


func _process(delta: float) -> void:
	# Kamera mengitari titik tengah dunia pelan-pelan.
	_time += delta
	var angle := _time * 0.15
	_cam.position = Vector3(cos(angle) * 14.0, 5.0, sin(angle) * 14.0)
	_cam.look_at(Vector3(0.0, 1.5, 0.0))


func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.5, 0.85)
	sky_mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
	sky_mat.ground_horizon_color = Color(0.75, 0.85, 0.95)
	sky_mat.ground_bottom_color = Color(0.4, 0.5, 0.4)
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.75, 0.85, 0.95)
	env.fog_density = 0.01

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)


func _build_ground() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(160.0, 160.0)
	_add_mesh(plane, _mat(Color(0.3, 0.6, 0.25)), Vector3.ZERO)


func _build_path() -> void:
	var box := BoxMesh.new()
	box.size = Vector3(3.0, 0.05, 90.0)
	_add_mesh(box, _mat(Color(0.72, 0.6, 0.42)), Vector3(0.0, 0.025, 0.0))


func _build_pond() -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 4.0
	cyl.bottom_radius = 4.0
	cyl.height = 0.05
	cyl.radial_segments = 48
	_add_mesh(cyl, _mat(Color(0.2, 0.5, 0.75), 0.1), POND_POS)


func _scatter_trees() -> void:
	var trunk_mat := _mat(Color(0.4, 0.27, 0.15))
	var leaf_mats: Array[StandardMaterial3D] = [
		_mat(Color(0.18, 0.5, 0.2)),
		_mat(Color(0.22, 0.58, 0.25)),
		_mat(Color(0.15, 0.42, 0.22)),
	]

	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18
	trunk.bottom_radius = 0.25
	trunk.height = 1.4

	var cone_low := CylinderMesh.new()
	cone_low.top_radius = 0.0
	cone_low.bottom_radius = 1.1
	cone_low.height = 2.0

	var cone_high := CylinderMesh.new()
	cone_high.top_radius = 0.0
	cone_high.bottom_radius = 0.8
	cone_high.height = 1.6

	var placed := 0
	var tries := 0
	while placed < TREE_COUNT and tries < 1000:
		tries += 1
		var x := _rng.randf_range(-AREA, AREA)
		var z := _rng.randf_range(-AREA, AREA)
		if not _is_free(x, z):
			continue
		var leaf_mat := leaf_mats[_rng.randi() % leaf_mats.size()]
		var tree := Node3D.new()
		tree.position = Vector3(x, 0.0, z)
		tree.rotation.y = _rng.randf() * TAU
		tree.scale = Vector3.ONE * _rng.randf_range(0.8, 1.6)
		add_child(tree)
		_add_mesh(trunk, trunk_mat, Vector3(0.0, 0.7, 0.0), tree)
		_add_mesh(cone_low, leaf_mat, Vector3(0.0, 2.4, 0.0), tree)
		_add_mesh(cone_high, leaf_mat, Vector3(0.0, 3.4, 0.0), tree)
		placed += 1


func _scatter_rocks() -> void:
	var rock_mat := _mat(Color(0.5, 0.5, 0.52))
	var sphere := SphereMesh.new()
	var placed := 0
	var tries := 0
	while placed < ROCK_COUNT and tries < 1000:
		tries += 1
		var x := _rng.randf_range(-AREA, AREA)
		var z := _rng.randf_range(-AREA, AREA)
		if not _is_free(x, z):
			continue
		var s := _rng.randf_range(0.4, 1.2)
		var rock := _add_mesh(sphere, rock_mat, Vector3(x, 0.15 * s, z))
		rock.scale = Vector3(s, s * 0.6, s * 0.8)
		rock.rotation.y = _rng.randf() * TAU
		placed += 1


func _scatter_flowers() -> void:
	var colors: Array[Color] = [
		Color(1.0, 0.85, 0.2),
		Color(1.0, 0.45, 0.6),
		Color(0.95, 0.95, 1.0),
	]
	var mesh := SphereMesh.new()
	mesh.radius = 0.08
	mesh.height = 0.16
	var placed := 0
	var tries := 0
	while placed < FLOWER_COUNT and tries < 1000:
		tries += 1
		var x := _rng.randf_range(-AREA, AREA)
		var z := _rng.randf_range(-AREA, AREA)
		if not _is_free(x, z):
			continue
		var color := colors[_rng.randi() % colors.size()]
		_add_mesh(mesh, _mat(color), Vector3(x, 0.1, z))
		placed += 1


func _build_camera() -> void:
	_cam = Camera3D.new()
	_cam.fov = 60.0
	add_child(_cam)
	_cam.current = true


## Area yang boleh diisi benda: bukan tengah dunia, jalan setapak, atau kolam.
func _is_free(x: float, z: float) -> bool:
	if Vector2(x, z).length() < 6.0:
		return false
	if absf(x) < 2.5:
		return false
	if Vector2(x - POND_POS.x, z - POND_POS.z).length() < 6.0:
		return false
	return true


func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m


func _add_mesh(mesh: Mesh, mat: Material, pos: Vector3, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi
