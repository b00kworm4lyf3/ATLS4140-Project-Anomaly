extends Node3D
class_name CurseEffects

@onready var glow: OmniLight3D = $Glow
@onready var click: AudioStreamPlayer3D = $GeigerClick

func apply(p: CurseProf) -> void:
	glow.visible = p.glows
	glow.light_color = p.glow_color
	click.pitch_scale = p.pitch
	if p.clicks:
		click.play()
	else:
		click.stop()

func _on_tool_change(_tool: StringName, _active: bool) -> void:
	pass
