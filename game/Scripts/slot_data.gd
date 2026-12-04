extends Resource
class_name SlotData

const MAX_STACK_SIZE: int = 1

@export var item_data: ItemData
@export var curse: CurseProf
@export_range(1, MAX_STACK_SIZE) var quantity: int = 1: set = set_quantity
	
func create_single_slot_data() -> SlotData:
	var new_slot_data = duplicate()
	new_slot_data.quantity = 1
	quantity -= 1
	return new_slot_data

func set_quantity(value: int) -> void:
	quantity = value
	if quantity > 1 and not item_data.stackable:
		quantity = 1
		push_error("%s is not stackable, setting quantity to 1" % item_data.name)
