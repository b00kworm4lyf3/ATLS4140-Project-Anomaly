extends Light3D

@export var flickers_per_second := 1.5
@export var min_off_time := 0.05
@export var max_off_time := 0.25

var _base_energy: float
var _off_timer := 0.0


func _ready() -> void:
	_base_energy = light_energy

func _process(delta: float) -> void:
	if _off_timer > 0.0:
		_off_timer -= delta
		light_energy = _base_energy * 0.1
	elif randf() < flickers_per_second * delta:
		_off_timer = randf_range(min_off_time, max_off_time)
	else:
		light_energy = _base_energy
