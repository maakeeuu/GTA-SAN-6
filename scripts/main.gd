# San Verano — главный мир: город, освещение, миникарта-стрим, полиция
class_name MainWorld
extends Node3D

const CITY_HALF := 6          # кварталов в каждую сторону
const BLOCK := 36.0           # размер квартала
const ROAD_W := 10.0

var hero: CharacterBody3D
var car: RigidBody3D
var follow_cam  # FollowCamera — динамическая ссылка, т.к. скрипт навешивается в рантайме
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var cars: Array[RigidBody3D] = []

var _rng := RandomNumberGenerator.new()
var _map_marker: Node2D
var _roads: Array = []        # для отрисовки миникарты: [x1,z1,x2,z2]
var _blocks: Array = []       # [x,z,w,d,color] для миникарты

func _ready() -> void:
	_rng.seed = 20261215
	_build_environment()
	_build_city()
	_build_hero()
	_build_cars()
	_build_camera()

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	# ProceduralSkyMaterial с тёплым закатным градиентом
	var pmat := ProceduralSkyMaterial.new()
	pmat.sky_top_color = Color(0.18, 0.2, 0.45)
	pmat.sky_horizon_color = Color(1.0, 0.55, 0.42)
	pmat.ground_bottom_color = Color(0.1, 0.08, 0.1)
	pmat.ground_horizon_color = Color(0.9, 0.5, 0.35)
	pmat.sun_angle_max = 30.0
	sky.sky_material = pmat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.1
	env.fog_enabled = true
	env.fog_light_color = Color(0.95, 0.6, 0.45)
	env.fog_density = 0.004
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-12, 25, 0)   # низкое закатное солнце
	sun.light_color = Color(1.0, 0.62, 0.4)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)

func _build_city() -> void:
	# земля
	var ground := MeshInstance3D.new()
	var gmesh := PlaneMesh.new()
	gmesh.size = Vector2(CITY_HALF * 2 * BLOCK + 400, CITY_HALF * 2 * BLOCK + 400)
	ground.mesh = gmesh
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.55, 0.48, 0.4)   # песчаный тон San Andreas
	ground.material_override = gmat
	add_child(ground)

	# сетка улиц и кварталов
	for i in range(-CITY_HALF, CITY_HALF + 1):
		for j in range(-CITY_HALF, CITY_HALF + 1):
			var cx := i * BLOCK
			var cz := j * BLOCK
			var dist_center := Vector2(i, j).length()
			if dist_center < 0.9:
				continue   # центральная площадь
			if i == 2 and j == 2:
				_spawn_park(cx, cz)
				continue
			# здание (в среднем 1-2 на квартал) — случайно из трёх башен
			var tower_names := ["res://assets/tower_a.glb", "res://assets/tower_b.glb", "res://assets/tower_c.glb"]
			var path: String = tower_names[_rng.randi_range(0, 2)]
			var t := _instance_glb(path)
			var base_h := 1.0
			t.position = Vector3(cx + _rng.randf_range(-4, 4), 0, cz + _rng.randf_range(-4, 4))
			t.rotation_degrees.y = [0, 90, 180, 270][_rng.randi_range(0, 3)]
			var s := _rng.randf_range(0.8, 1.5)
			t.scale = Vector3(s, s, s)
			add_child(t)
			_blocks.append([cx, cz, 14.0 * s, 14.0 * s, Color(0.16, 0.15, 0.2)])
			# пальмы по углам квартала
			if _rng.randf() < 0.5:
				_spawn_palm(cx + BLOCK * 0.42, cz + BLOCK * 0.42)

	# дороги для миникарты
	for k in range(-CITY_HALF, CITY_HALF + 1):
		var c := k * BLOCK
		_roads.append([-CITY_HALF * BLOCK, c, CITY_HALF * BLOCK, c])
		_roads.append([c, -CITY_HALF * BLOCK, c, CITY_HALF * BLOCK])

	# коллизия земли — плоскость
	var static_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(CITY_HALF * 2 * BLOCK + 400, 0.5, CITY_HALF * 2 * BLOCK + 400)
	shape.shape = box
	shape.position.y = -0.25
	static_body.add_child(shape)
	add_child(static_body)

func _spawn_park(cx: float, cz: float) -> void:
	var park := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(BLOCK * 0.9, BLOCK * 0.9)
	park.mesh = pm
	park.position = Vector3(cx, 0.02, cz)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.2, 0.5, 0.25)
	park.material_override = pmat
	add_child(park)
	for k in 5:
		_spawn_palm(cx + _rng.randf_range(-12, 12), cz + _rng.randf_range(-12, 12))

func _spawn_palm(x: float, z: float) -> void:
	var p := _instance_glb("res://assets/palm.glb")
	p.position = Vector3(x, 0, z)
	p.rotation_degrees.y = _rng.randf_range(0, 360)
	var s := _rng.randf_range(0.8, 1.3)
	p.scale = Vector3(s, s, s)
	add_child(p)

func _build_hero() -> void:
	hero = CharacterBody3D.new()
	hero.name = "Hero"
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35; cap.height = 1.8
	shape.shape = cap
	shape.position.y = 0.9
	hero.add_child(shape)
	var mesh := _instance_glb("res://assets/hero.glb")
	mesh.position.y = 0
	hero.add_child(mesh)
	hero.set_script(load("res://scripts/hero_controller.gd"))
	hero.add_to_group("hero")
	add_child(hero)
	Game.hero_position = hero.global_position

func _build_cars() -> void:
	var spots := [
		Vector3(18, 0.8, 8), Vector3(-30, 0.8, 20), Vector3(45, 0.8, -35),
		Vector3(-50, 0.8, -60), Vector3(70, 0.8, 30), Vector3(-20, 0.8, 90),
	]
	for i in spots.size():
		var path := "res://assets/car_pink.glb" if i == 0 else "res://assets/car_white.glb"
		var body := RigidBody3D.new()
		body.name = "Car%d" % i
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.0, 1.2, 4.5)
		shape.shape = box
		shape.position.y = 0.6
		body.add_child(shape)
		var mesh := _instance_glb(path)
		body.add_child(mesh)
		body.set_script(load("res://scripts/car_controller.gd"))
		body.mass = 1200.0
		body.add_to_group("cars")
		body.position = spots[i]
		add_child(body)
		cars.append(body)

func _build_camera() -> void:
	follow_cam = Camera3D.new()
	follow_cam.set_script(load("res://scripts/follow_camera.gd"))
	follow_cam.fov = 66
	add_child(follow_cam)
	follow_cam.target = hero
	follow_cam.current = true

func _instance_glb(path: String) -> Node3D:
	var ps: PackedScene = load(path)
	return ps.instantiate() as Node3D

# ---------- Миникарта: рисуем план города поверх HUD ----------
func _process(_delta: float) -> void:
	pass
