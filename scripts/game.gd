# San Verano — глобальное состояние игры, раскладка и смена пешком/вождение
extends Node

enum State { WALK, DRIVING }

var state: int = State.WALK
var hero_position := Vector3.ZERO
var driven_car: Node3D = null   # без класса CarController: цикл типов ломает разбор в 4.8
var money := 12_450
var wanted := 0            # 0..6 звёзд
var health := 100.0

const DAY_LENGTH := 1200.0  # секунд на полные сутки
var hours := 16.5           # стартуем на золотом часе

# Клавиши регистрируем кодом — не зависит от сериализации project.godot и версии движка
func _enter_tree() -> void:
	_register("move_forward", [KEY_W, KEY_UP])
	_register("move_back", [KEY_S, KEY_DOWN])
	_register("move_left", [KEY_A, KEY_LEFT])
	_register("move_right", [KEY_D, KEY_RIGHT])
	_register("sprint", [KEY_SHIFT])
	_register("enter_vehicle", [KEY_E])
	_register("accelerate", [KEY_W, KEY_UP])
	_register("brake", [KEY_S, KEY_DOWN])
	_register("handbrake", [KEY_SPACE])

func _register(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func _process(delta: float) -> void:
	hours = fmod(hours + delta * 24.0 / DAY_LENGTH, 24.0)

func enter_car(car: Node3D) -> void:
	driven_car = car
	state = State.DRIVING

func exit_car() -> void:
	if driven_car:
		# высаживаем героя слева от машины
		var left := -driven_car.global_transform.basis.x
		hero_position = driven_car.global_position + left * 2.2 + Vector3.UP
	driven_car = null
	state = State.WALK

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("enter_vehicle"):
		if state == State.DRIVING:
			exit_car()
		else:
			var car := _nearest_car()
			if car:
				enter_car(car)

func _nearest_car() -> Node3D:
	var best: Node3D = null
	var best_d := 4.5
	for car in get_tree().get_nodes_in_group("cars"):
		var c := car as Node3D
		if c and c.get("driver") == null:
			var d: float = hero_position.distance_to(c.global_position)
			if d < best_d:
				best_d = d
				best = c
	return best
