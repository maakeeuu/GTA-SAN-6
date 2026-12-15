# San Verano — миникарта: план города, вращается по курсу игрока.
# Прикрепляется к MapRoot внутри HUD-панели (клип-зона).
extends Node2D

const CITY_HALF := 6
const BLOCK := 36.0
const VIEW_SCALE := 0.55      # пикселей на метр
const MAP_RANGE := 220.0      # метров вокруг игрока

var _roads: Array = []
var _blocks: Array = []
var _parks: Array = []

func _ready() -> void:
	for i in range(-CITY_HALF, CITY_HALF + 1):
		for j in range(-CITY_HALF, CITY_HALF + 1):
			if Vector2(i, j).length() < 0.9:
				continue
			if i == 2 and j == 2:
				_parks.append(Vector2(i * BLOCK, j * BLOCK))
				continue
			_blocks.append(Vector2(i * BLOCK, j * BLOCK))
	for k in range(-CITY_HALF, CITY_HALF + 1):
		var c := k * BLOCK
		_roads.append([Vector2(-CITY_HALF * BLOCK, c), Vector2(CITY_HALF * BLOCK, c)])
		_roads.append([Vector2(c, -CITY_HALF * BLOCK), Vector2(c, CITY_HALF * BLOCK)])

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var hero_pos: Vector3 = Game.hero_position
	var heading := 0.0
	var hero := get_tree().get_first_node_in_group("hero") as Node3D
	if hero:
		heading = hero.rotation.y

	# локальный центр — герой; карта вращается обратным курсом
	var rot := -heading - PI   # игрок всегда смотрит вверх
	draw_rect(Rect2(-400, -400, 800, 800), Color(0.13, 0.15, 0.2))

	# дороги
	for r in _roads:
		var a: Vector2 = _world_to_map(r[0], hero_pos, rot)
		var b: Vector2 = _world_to_map(r[1], hero_pos, rot)
		draw_line(a, b, Color(0.75, 0.75, 0.8, 0.9), 10.0 * VIEW_SCALE)

	# парк
	for p in _parks:
		var c: Vector2 = _world_to_map(p, hero_pos, rot)
		var s := BLOCK * 0.9 * VIEW_SCALE
		var rect := Rect2(c - Vector2(s, s) / 2.0, Vector2(s, s))
		_draw_rotated_rect(rect, rot, Color(0.2, 0.55, 0.3))

	# кварталы
	for bpos in _blocks:
		var c: Vector2 = _world_to_map(bpos, hero_pos, rot)
		var s := Vector2(20, 20) * VIEW_SCALE
		var rect := Rect2(c - s / 2.0, s)
		_draw_rotated_rect(rect, rot, Color(0.35, 0.33, 0.4))

	# машины — белые точки
	for car in get_tree().get_nodes_in_group("cars"):
		var cp: Vector3 = (car as Node3D).global_position
		var c := _world_to_map(Vector2(cp.x, cp.z), hero_pos, rot)
		draw_circle(c, 3.0, Color(1, 1, 1, 0.9))

	# игрок — стрелка вверх по центру
	var pts := PackedVector2Array([Vector2(0, -8), Vector2(-6, 7), Vector2(6, 7)])
	draw_colored_polygon(pts, Color(1.0, 0.42, 0.75))
	draw_circle(Vector2.ZERO, 2.5, Color(1, 1, 1))

func _world_to_map(world: Vector2, hero_pos: Vector3, rot: float) -> Vector2:
	var rel := Vector2(world.x - hero_pos.x, world.y - hero_pos.z)
	rel = rel.rotated(rot)
	return rel * VIEW_SCALE

func _draw_rotated_rect(rect: Rect2, rot: float, color: Color) -> void:
	var c := rect.get_center()
	var half := rect.size / 2.0
	var pts := PackedVector2Array()
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		pts.append(c + (half * corner).rotated(rot))
	draw_colored_polygon(pts, color)
