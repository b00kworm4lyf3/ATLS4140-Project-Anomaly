extends Node
class_name CurseMan

@export_range(0.0, 1.0) var cursed_ratio := 0.4
@export var min_cursed := 1
@export var debug_seed := 0 #set to  different number to get same rng seed every run

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	_roll_cursed.call_deferred()

func _roll_cursed() -> void:
	if debug_seed != 0:
		rng.seed = debug_seed
	else:
		rng.randomize()

	var pool: Array[Inspectable] = []
	for node in get_parent().find_children("*", "", true, false):
		if node is Inspectable:
			pool.append(node)

    if pool.is_empty():
        push_warning("CurseManager: no inspectables found")
        return

	var count := clampi(roundi(pool.size() * cursed_ratio), min_cursed,  pool.size())
	print("CurseManager: cursing %d of %d items (seed %d)" %  [count, pool.size(), rng.seed]) #DEBUG

	for i in count:
		var item: Inspectable = pool.pop_at(rng.randi_range(0, pool.size()-1))
		item.curse = CurseProf.roll(rng)
		print(" ", item.name, ", ", item.curse)
