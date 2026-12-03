extends Resource
class_name CurseProf

const GLOW_COLORS: Array[Color] = [Color.WHITE, Color.PURPLE, Color.GREEN_YELLOW, Color.CYAN, Color.ORANGE_RED]
const PITCHES: Array[float] = [0.75, 0.84, 1.0, 1.12, 1.33]

var glows := false
var clicks := false
var glow_color := Color.WHITE
var pitch := 1.0

static func roll(rng: RandomNumberGenerator) -> CurseProf:
	var p := CurseProf.new()
	match rng.randi_range(0, 2): #picks what curse indicator the item has
		0: p.glows = true
		1: p.clicks = true
		2:
			p.glows = true
			p.clicks = true

	p.glow_color = GLOW_COLORS[rng.randi() % GLOW_COLORS.size()]
	p.pitch = PITCHES[rng.randi() % PITCHES.size()]
	return  p

func _to_string() -> String: #DEBUG
	return "glows=%s (#%s) clicks=%s (pitch %.2f)" % [glows, glow_color.to_html(false), clicks, pitch]

