# San Verano — камера: мягкое следование, у машины отъезжает дальше
class_name FollowCamera
extends Camera3D

var target: Node3D = null
var is_car_mode := false

const WALK_OFFSET := Vector3(0, 3.4, -6.5)   # Z отрицательный — сзади
const CAR_OFFSET := Vector3(0, 4.6, -10.0)
const LOOK_HEIGHT := 1.7

var _pos := Vector3.ZERO
var _initialized := false

func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var offset := CAR_OFFSET if is_car_mode else WALK_OFFSET
	var desired := target.global_position + offset
	if not _initialized:
		_pos = desired
		_initialized = true
	# быстрый подъём при смене режима, плавное следование
	var speed := 4.0 if is_car_mode else 7.0
	_pos = _pos.lerp(desired, 1.0 - exp(-speed * delta))
	global_position = _pos
	look_at(target.global_position + Vector3.UP * LOOK_HEIGHT)

func snap_to_target() -> void:
	if target:
		_pos = target.global_position + (CAR_OFFSET if is_car_mode else WALK_OFFSET)
		_initialized = true
