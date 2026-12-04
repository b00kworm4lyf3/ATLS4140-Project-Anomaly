extends Node

var player
var current_tool_name: StringName = ""

signal tool_changed(tool: StringName, active: bool)

func use_slot_data(slot_data: SlotData) -> void:
	slot_data.item_data.use(player)
