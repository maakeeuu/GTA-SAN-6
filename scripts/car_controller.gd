# San Verano — автомобиль (аркадная физика с ускорением и заносом)
class_name CarController
extends RigidBody3D

@export var max_speed := 34.0        # м/с (~120 км/ч)
@export var engine_force := 60.0
@export var brake_force := 80.0
@export var steer_speed := 2.6       # рад/с руления
@export var drift_grip := 2.2        # <1 — сильный занос
@export var grip := 6.0              # боковое сцепление

var driver: Node3D = null

func is_drivable() -> bool:
	return driver == null

func _physics_process(delta: float) -> void:
	if Game.driven_car != self:
		return
	var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	var steer := Input.get_action_strength("move_left") - Input.get_action_strength("move_right")

	var fwd := -global_transform.basis.z
	var right := global_transform.basis.x
	var v := linear_velocity
	var fwd_speed := v.dot(fwd)

	# двигатель/тормоз
	if throttle != 0.0:
		apply_central_force(fwd * throttle * engine_force * mass * 0.1)
	elif fwd_speed != 0.0:
		apply_central_force(fwd * -signf(fwd_speed) * brake_force * mass * 0.02)

	# ограничение скорости
	if fwd_speed > max_speed:
		apply_central_force(fwd * -(fwd_speed - max_speed) * mass)

	# руление: поворот кузова пропорционален скорости
	var speed_factor := clampf(absf(fwd_speed) / 12.0, 0.0, 1.0)
	angular_velocity.y = lerp_angle(angular_velocity.y, -steer * steer_speed * speed_factor * signf(fwd_speed if fwd_speed != 0 else 1), 10.0 * delta)

	# боковое сцепление (гасим скольжение вбок; зажатый пробел — занос)
	var lat_speed := v.dot(right)
	var grip_now := drift_grip if Input.is_action_pressed("handbrake") else grip
	apply_central_force(-right * lat_speed * grip_now * mass * 0.5)
