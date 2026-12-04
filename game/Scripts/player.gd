extends CharacterBody3D

@export_group("Camera")
@export_range(0.0, 1.0) var mouse_sensitivity := 0.10

@export_group("Movement")
@export var move_speed := 4.0
@export var acceleration := 20.0
@export var rotation_speed := 12.0
@export var jump_impulse := 12.0

@export_group("Inventory")
@export var inventory_data: InventoryData
@export var tool_data: InventoryDataTool

enum Tool{NEITHER, FLASHLIGHT, GEIGER} 

var current_tool: Tool = Tool.NEITHER
var _camera_input_direction := Vector2.ZERO
var _last_movement_direction := Vector3.BACK
var _gravity := -30.0
var _inspect_target: Inspectable = null

@onready var _camera_pivot: Node3D = %CameraPivot
@onready var _camera: Camera3D = %Camera3D
@onready var _skin: Node3D = %Player
@onready var interact_ray: RayCast3D = %InteractRay
@onready var _anim: AnimationPlayer = _skin.find_child("AnimationPlayer", true, false)
@onready var _flashlight: SpotLight3D = %SpotLight3D
signal inspect_req(item_data: ItemData, view_basis: Basis, curse: CurseProf)

func _ready() -> void:
	PlayerManager.player = self
	_apply()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	interact_ray.add_exception(self)
	
	print(_anim.get_animation_list())  # use the exact names it prints
	_anim.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	_anim.get_animation("Walk").loop_mode = Animation.LOOP_LINEAR

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	var is_camera_motion := (
		event is InputEventMouseMotion and
		Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	)
	if is_camera_motion:
		_camera_input_direction = event.screen_relative * mouse_sensitivity
	

	if event.is_action_pressed("left_click") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var target = interact_ray.get_collider()
		print("ray hit: ", target) #DEBUG
		if target is Inspectable:
			_inspect_target = target
			_skin.visible = false
			target.visible = false
			var view_basis: Basis = (_camera.global_basis.inverse() * target.global_basis).orthonormalized()
			inspect_req.emit(target.item_data, view_basis, target.curse)
			
func toggle_flashlight() -> void:
	if(current_tool == Tool.FLASHLIGHT):
		current_tool = Tool.NEITHER
	else:
		current_tool = Tool.FLASHLIGHT
	_apply()
	
func toggle_geiger_counter() -> void:
	if(current_tool == Tool.GEIGER):
		current_tool = Tool.NEITHER
	else:
		current_tool = Tool.GEIGER
	_apply()
	
func _apply() -> void:
	match(current_tool):
		Tool.FLASHLIGHT:
			PlayerManager.current_tool_name = "flashlight"
		Tool.GEIGER:
			PlayerManager.current_tool_name = "geiger"
		_:
			PlayerManager.current_tool_name = ""
			
	PlayerManager.tool_changed.emit("flashlight", current_tool == Tool.FLASHLIGHT)
	PlayerManager.tool_changed.emit("geiger", current_tool == Tool.GEIGER)
	_flashlight.visible = current_tool == Tool.FLASHLIGHT
		
func _physics_process(delta: float) -> void:
	_camera_pivot.rotation.x -= _camera_input_direction.y * delta
	_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, -PI/6.0, PI/3.0)
	_camera_pivot.rotation.y -= _camera_input_direction.x * delta
	
	_camera_input_direction = Vector2.ZERO
	
	var raw_input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var forward := _camera.global_basis.z
	var right := _camera.global_basis.x
	
	var move_direction := forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	
	var y_velocity := velocity.y
	velocity.y = 0.0
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	velocity.y = y_velocity + _gravity * delta
	
	var is_starting_jump := Input.is_action_just_pressed("jump") and is_on_floor()
	if is_starting_jump:
		velocity.y += jump_impulse
	
	move_and_slide()
	
	if move_direction.length() > 0.2:
		_last_movement_direction = move_direction
		var target_angle := Vector3.BACK.signed_angle_to(_last_movement_direction, Vector3.UP)
		_skin.global_rotation.y = lerp_angle(_skin.rotation.y, target_angle, rotation_speed * delta)

	var ground_speed := Vector2(velocity.x, velocity.z).length()
	if ground_speed > 0.5:
		_play_anim("Walk")
	else:
		_play_anim("Idle")

func _play_anim(anim_name: StringName) -> void:
	if _anim.current_animation != anim_name:
		_anim.play(anim_name, 0.2)

func get_drop_position() -> Vector3:
	var direction = -_camera_pivot.global_transform.basis.z
	direction.y = 0.0
	return global_position + Vector3.UP + direction.normalized() * 3.0

func end_inspect(item_data: ItemData, item_collected: bool) -> void:
	_skin.visible = true

	if not _inspect_target:
		return
	#if collect: will probably need item data? can send it in, remove .unbind(2) in test_main script
	elif item_collected:
		var slot_to_be_placed: SlotData = SlotData.new()
		slot_to_be_placed.item_data = item_data
		slot_to_be_placed.curse = _inspect_target.curse
		if inventory_data.pick_up_slot_data(slot_to_be_placed):
			_inspect_target.queue_free()
		else:
			_inspect_target.visible = true
	else:
		_inspect_target.visible = true
	_inspect_target = null

func get_aim() -> Transform3D:
	return _flashlight.global_transform

func get_flashlight() -> SpotLight3D:
	return _flashlight
