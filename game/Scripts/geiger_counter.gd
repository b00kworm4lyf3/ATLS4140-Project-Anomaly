extends ItemDataEquip
class_name GeigerCounter

func use(target) -> void:
	target.toggle_geiger_counter()
