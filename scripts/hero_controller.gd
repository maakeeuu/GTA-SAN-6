# San Verano — контроллер персонажа (пешком)
# Плавное ускорение, поворот к направлению движения, стамина на беге.
class_name HeroController
extends CharacterBody3D

const WALK_SPEED := 5.2
const RUN_SPEED := 9.5
const ACCEL := 14.0
const DECEL := 18.0
const TURN_SPEED := 11.0
const GRAVITY := 22.0
const STAMINA_DRAIN := 22.0   # в секунду бега
const STAMINA_REGEN := 14.0   # в секунду отдыха

var stamina := 100.0
var _cam_yaw := 0.0

@onready var _arm: AnimationPlayer = null

func _ready() -> void:
	# камера следует за героем; yaw камеры крутим мышью/стрелками не требуем — камера сзади
	pass

func camera_yaw() -> float:
	return _cam_yaw

func _physics_process(delta: float) -> void:
	if Game.state == Game.State.DRIVING:
		visible = false
		return
	visible = true

	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish := Vector3(input_vec.x, 0.0, input_vec.y)
	# направление относительно камеры
	var cam := get_viewport().get_camera_3d()
	if cam:
		_cam_yaw = cam.global_rotation.y
		wish = wish.rotated(Vector3.UP, _cam_yaw)

	var running := Input.is_action_pressed("sprint") and stamina > 0.0 and wish.length() > 0.1
	var target_speed := RUN_SPEED if running else WALK_SPEED
	var target_vel := wish * target_speed

	var horiz := Vector3(velocity.x, 0, velocity.z)
	if wish.length() > 0.1:
		horiz = horiz.move_toward(target_vel, ACCEL * delta)
	else:
		horiz = horiz.move_toward(Vector3.ZERO, DECEL * delta)

	velocity.x = horiz.x
	velocity.z = horiz.z
	velocity.y = -GRAVITY if is_on_floor() else velocity.y - GRAVITY * delta

	if running:
		stamina = maxf(stamina - STAMINA_DRAIN * delta, 0.0)
	else:
		stamina = minf(stamina + STAMINA_REGEN * delta, 100.0)

	move_and_slide()

	# поворот к направлению движения
	if horiz.length() > 0.5:
		var target_angle := atan2(horiz.x, horiz.z)
		rotation.y = lerp_angle(rotation.y, target_angle, TURN_SPEED * delta)

	Game.hero_position = global_position
