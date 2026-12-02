extends Node2D

const WORLD_WIDTH := 3560.0
const FLOOR_TOP := 620.0
## Gameplay trigger points shared with main.gd. Keep them in sync with the drawn layout below.
const SPAWN_POINT := Vector2(115, 575)
const CHECKPOINT_X := 2320.0
const CHECKPOINT_SPAWN := Vector2(2370, 575)
const ARENA_X := 2510.0
const BOSS_POSITION := Vector2(3210, 620)
const PORTAL_HINT_X := 3200.0
const PORTAL_X := 3380.0
const FALL_LIMIT_Y := 760.0
const LASER_ZONE := Rect2(2035, 435, 110, 300)
const ENERGY_CELLS := 3
const TERMINAL_POSITIONS := {
	"t01_variaveis": Vector2(165, 560),
	"t02_condicionais": Vector2(315, 560),
	"t03_loops": Vector2(465, 560),
	"p01_ponte": Vector2(620, 560),
	"p02_lasers": Vector2(1870, 560),
	"boss": Vector2(2770, 560),
}

var bridge_active := false
var lasers_active := true
var portal_active := false
var tutorial_complete: Dictionary = {"t01_variaveis": false, "t02_condicionais": false, "t03_loops": false}
var tutorial_gate_shapes: Dictionary = {}
var animation_time := 0.0
var bridge_shape: CollisionShape2D
var laser_shape: CollisionShape2D
var floor_rects: Array[Rect2] = [
	Rect2(0, 620, 680, 100),
	Rect2(990, 620, 380, 100),
	Rect2(1510, 620, 940, 100),
	Rect2(2450, 620, 1110, 100),
	Rect2(1070, 515, 140, 18),
	Rect2(1640, 515, 160, 18),
	Rect2(2200, 520, 145, 18),
]


func _ready() -> void:
	for rect in floor_rects:
		_add_solid_rect(rect)
	bridge_shape = _add_solid_rect(Rect2(680, 620, 310, 28))
	bridge_shape.disabled = true
	laser_shape = _add_solid_rect(Rect2(2067, 455, 70, 165))
	for index in range(3):
		var gate := _add_solid_rect(Rect2(258 + index * 150, 395, 18, 225))
		tutorial_gate_shapes[["t01_variaveis", "t02_condicionais", "t03_loops"][index]] = gate
	queue_redraw()


func _process(delta: float) -> void:
	animation_time += delta
	queue_redraw()


func get_drone_positions() -> Array[Vector2]:
	return [
		Vector2(1170 + sin(animation_time * 1.8) * 48.0, 570 + sin(animation_time * 4.0) * 7.0),
		Vector2(1780 + sin(animation_time * 1.4 + 1.6) * 60.0, 565 + sin(animation_time * 3.6) * 8.0),
	]


func _add_solid_rect(rect: Rect2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return collision


func set_bridge_active(value: bool) -> void:
	bridge_active = value
	bridge_shape.set_deferred("disabled", not value)
	queue_redraw()


func set_tutorial_complete(puzzle_id: String, value: bool) -> void:
	if not tutorial_complete.has(puzzle_id):
		return
	tutorial_complete[puzzle_id] = value
	var shape: CollisionShape2D = tutorial_gate_shapes[puzzle_id]
	shape.set_deferred("disabled", value)
	queue_redraw()


func set_lasers_active(value: bool) -> void:
	lasers_active = value
	laser_shape.set_deferred("disabled", not value)
	queue_redraw()


func set_portal_active(value: bool) -> void:
	portal_active = value
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, WORLD_WIDTH, 720), Color("0a1024"))
	for x in range(0, int(WORLD_WIDTH), 80):
		draw_line(Vector2(x, 0), Vector2(x, 620), Color("152544"), 1.0)
	for y in range(0, 620, 80):
		draw_line(Vector2(0, y), Vector2(WORLD_WIDTH, y), Color("12213c"), 1.0)
	for i in range(0, 32):
		var tower_x := float(i * 116 + 30)
		var tower_h := float(90 + ((i * 71) % 170))
		draw_rect(Rect2(tower_x, 620 - tower_h, 50, tower_h), Color("101d36"))
		draw_rect(Rect2(tower_x + 11, 630 - tower_h, 5, 6), Color("1d516b"))
		draw_rect(Rect2(tower_x + 30, 653 - tower_h, 5, 6), Color("1d516b"))
	for rect in floor_rects:
		draw_rect(rect, Color("18273d"))
		draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 5), Color("3c7585"))
		for stripe_x in range(int(rect.position.x) + 18, int(rect.end.x) - 5, 34):
			draw_rect(Rect2(stripe_x, rect.position.y + 20, 13, 3), Color("245061"))
	for pit in [Rect2(680, 620, 310, 100), Rect2(1370, 620, 140, 100)]:
		draw_rect(pit, Color("210f2d"))
		draw_line(pit.position, Vector2(pit.end.x, pit.position.y), Color("e55c86"), 3.0)
	if bridge_active:
		draw_rect(Rect2(680, 620, 310, 28), Color("226976"))
		draw_rect(Rect2(680, 620, 310, 5), Color("6ce8e6"))
	else:
		for x in range(695, 985, 34):
			draw_rect(Rect2(x, 624, 20, 4), Color("7b416f"))
	for key in TERMINAL_POSITIONS:
		var pos: Vector2 = TERMINAL_POSITIONS[key]
		var active := true
		if tutorial_complete.has(key):
			active = not bool(tutorial_complete[key])
		elif key == "p01_ponte":
			active = not bridge_active
		elif key == "p02_lasers":
			active = lasers_active
		_draw_terminal(pos, active)
	for index in range(3):
		var tutorial_id: String = ["t01_variaveis", "t02_condicionais", "t03_loops"][index]
		var gate_x := 258 + index * 150
		if not bool(tutorial_complete[tutorial_id]):
			draw_rect(Rect2(gate_x, 395, 18, 225), Color("bc6b8e", 0.55))
			for stripe_y in range(402, 615, 26):
				draw_rect(Rect2(gate_x + 4, stripe_y, 10, 5), Color("ffb78c"))
		else:
			draw_rect(Rect2(gate_x + 5, 400, 5, 215), Color("3c8a91", 0.35))
	for index in range(3):
		var badge_x := 105 + index * 150
		draw_rect(Rect2(badge_x, 445, 115, 22), Color("1c4561"))
		draw_string(ThemeDB.fallback_font, Vector2(badge_x + 8, 462), ["01 VAR", "02 IF", "03 LOOP"][index], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("a7eee9"))
	for drone_pos in get_drone_positions():
		_draw_drone(drone_pos)
	if lasers_active:
		for offset in [0.0, 25.0, 50.0]:
			draw_rect(Rect2(2070 + offset, 455, 8, 165), Color("fa6477"))
			draw_rect(Rect2(2067 + offset, 455, 14, 8), Color("ffbd81"))
	else:
		draw_rect(Rect2(2065, 455, 70, 8), Color("285a65"))
	draw_rect(Rect2(2385, 535, 6, 85), Color("6ce8e6"))
	draw_rect(Rect2(2387, 535, 34, 22), Color("267984"))
	draw_rect(Rect2(2470, 570, 5, 50), Color("f8b46f"))
	draw_rect(Rect2(2490, 575, 5, 45), Color("f8b46f"))
	draw_rect(Rect2(3390, 520, 74, 100), Color("15364a"))
	draw_rect(Rect2(3400, 530, 54, 90), Color("52c9c5") if portal_active else Color("40546a"))
	draw_rect(Rect2(3410, 540, 34, 80), Color("1a6d78") if portal_active else Color("10233a"))


func _draw_terminal(pos: Vector2, active: bool) -> void:
	var color := Color("63ddd8") if active else Color("397077")
	draw_rect(Rect2(pos.x - 20, pos.y - 35, 40, 60), Color("0a172c"))
	draw_rect(Rect2(pos.x - 17, pos.y - 32, 34, 44), color)
	draw_rect(Rect2(pos.x - 12, pos.y - 27, 24, 22), Color("132e42"))
	draw_rect(Rect2(pos.x - 7, pos.y - 20, 14, 3), color)
	draw_rect(Rect2(pos.x - 10, pos.y + 18, 20, 5), Color("f8b46f"))


func _draw_drone(pos: Vector2) -> void:
	var wing := sin(animation_time * 19.0) * 4.0
	draw_circle(pos + Vector2(0, 16), 19.0, Color("eb7c8e", 0.12))
	draw_rect(Rect2(pos.x - 25, pos.y - 8 - wing, 13, 6), Color("b56885"))
	draw_rect(Rect2(pos.x + 12, pos.y - 8 + wing, 13, 6), Color("b56885"))
	draw_circle(pos, 16.0, Color("28354e"))
	draw_circle(pos, 10.0, Color("e76581"))
	draw_circle(pos + Vector2(-2, -2), 4.0, Color("fff1c8"))
	draw_line(pos + Vector2(0, -16), pos + Vector2(0, -23), Color("ffbd9e"), 2.0)
