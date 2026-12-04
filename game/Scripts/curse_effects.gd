extends Node3D
class_name CurseEffects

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
var _glow_mat: StandardMaterial3D #wants to be a fun shader l8r

func _active_tool() -> StringName:
	return StringName(PlayerManager.current_tool_name)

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

	_glow_mat = StandardMaterial3D.new()
	_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glow_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_glow_mat.albedo_color = Color.BLACK
	if p.glows:
		for mi: MeshInstance3D in get_parent().find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = _glow_mat

func _process(delta: float) -> void:
	if not _prof:
		return
	var tool := _active_tool()
	var lit := _prof.glows and tool == &"flashlight" and _flashlight_hits()
	var detected := _prof.clicks and tool == &"geiger" and _geiger_hits()
	
	var glow_time := glow_fade_in if lit else glow_fade_out
	_glow_amt = move_toward(_glow_amt, 1.0 if lit else 0.0, delta/glow_time)
	glow.light_energy = _base_energy * _glow_amt
	_glow_mat.albedo_color = _prof.glow_color * _glow_amt

	_click_amt = move_toward(_click_amt, 1.0 if detected else 0.0, delta/click_fade)
	click.volume_db = linear_to_db(maxf(_click_amt, 0.001))

	# if _in_overlay:
	# 	print("overlay fx: tool=", tool, " glows=", _prof.glows, " lit=", lit, " amt=", _glow_amt)  # DEBUG

func _flashlight_hits() -> bool:
	if _in_overlay:
		return true
	var player = PlayerManager.player
	if not player:
		return false
	var beam: SpotLight3D = player.get_flashlight()
	return _in_cone(beam.global_transform, beam.spot_range, beam.spot_angle)

func _geiger_hits() -> bool:
	if _in_overlay:
		return true
	var player = PlayerManager.player
	if not player:
		return false
	return _in_cone(player.get_aim(), geiger_range, geiger_angle)

func _in_cone(from: Transform3D, max_range: float, max_angle_deg: float) -> bool:
	var to_item := global_position - from.origin
	if to_item.length() > max_range:
		return false
	return rad_to_deg((-from.basis.z).angle_to(to_item)) <= max_angle_deg 
