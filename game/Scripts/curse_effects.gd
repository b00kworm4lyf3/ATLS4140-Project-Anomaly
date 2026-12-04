extends Node3D
class_name CurseEffects

@export_group("Flashlight")
@export var light_range := 12.0
@export var light_angle := 15.0
@export_group("Geiger")
@export var geiger_range := 8.0
@export var geiger_angle := 45.0
@export_group("Fades (sec)")
@export var glow_fade_in := 0.3
@export var glow_fade_out := 2.0
@export var click_fade := 0.3

var _prof: CurseProf
var _in_overlay := false
var _glow_amt := 0.0
var _click_amt := 0.0
var _base_energy := 1.0

#DEBUG
static var debug_tool: StringName = &""

func _active_tool() -> StringName:
	return debug_tool

@onready var glow: OmniLight3D = $Glow
@onready var click: AudioStreamPlayer3D = $GeigerClick

func apply(p: CurseProf, in_overlay := false) -> void:
	_prof = p
	_in_overlay = in_overlay
	_base_energy = glow.light_energy
	glow.light_color = p.glow_color
	glow.light_energy = 0.0
	click.pitch_scale = p.pitch
	click.volume_db = -60.0
	if p.clicks:
		click.play()

func _process(delta: float) -> void:
	if not _prof:
		return
	var tool := _active_tool()
	var lit := _prof.glows and tool == &"flashlight" and _is_aimed_at(light_range, light_angle)
	var detected := _prof.clicks and tool == &"geiger" and _is_aimed_at(geiger_range, geiger_angle)
	
	var glow_time := glow_fade_in if lit else glow_fade_out
	_glow_amt = move_toward(_glow_amt, 1.0 if lit else 0.0, delta/glow_time)
	glow.light_energy = _base_energy * _glow_amt

	_click_amt = move_toward(_click_amt, 1.0 if detected else 0.0, delta/click_fade)
	click.volume_db = linear_to_db(maxf(_click_amt, 0.001))

func _is_aimed_at(max_range: float, max_angle_deg: float) -> bool:
	if _in_overlay:
		return true
	var player = PlayerManager.player
	if not player:
		return false
	var aim: Transform3D = player.get_aim()
	var to_item := global_position - aim.origin
	if to_item.length() > max_range:
		return false
	var fwd := -aim.basis.z
	return rad_to_deg(fwd.angle_to(to_item)) <= max_angle_deg

