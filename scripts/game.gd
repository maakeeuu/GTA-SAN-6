# San Verano — глобальное состояние игры и смена пешком/вождение
extends Node

enum State { WALK, DRIVING }

var state: int = State.WALK
var hero_position := Vector3.ZERO
var driven_car: CarController = null
var money := 12_450
var wanted := 0            # 0..6 звёзд
var health := 100.0

const DAY_LENGTH := 1200.0  # секунд на полные сутки
var hours := 16.5           # стартуем на золотом часе

func _process(delta: float) -> void:
	hours = fmod(hours + delta * 24.0 / DAY_LENGTH, 24.0)

func enter_car(car: CarController) -> void:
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

func _nearest_car() -> CarController:
	var best: CarController = null
	var best_d := 4.5
	for car in get_tree().get_nodes_in_group("cars"):
		var c := car as CarController
		if c and c.is_drivable():
			var d: float = hero_position.distance_to(c.global_position)
			if d < best_d:
				best_d = d
				best = c
	return best
