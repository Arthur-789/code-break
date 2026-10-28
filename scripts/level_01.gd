extends Node2D

const WORLD_WIDTH := 3560.0
const FLOOR_TOP := 620.0
const TERMINAL_POSITIONS := {
	"p01_ponte": Vector2(620, 560),
	"p02_lasers": Vector2(1870, 560),
	"boss": Vector2(2770, 560),
}

var bridge_active := false
var lasers_active := true
var portal_active := false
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
	queue_redraw()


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
		if key == "p01_ponte":
			active = not bridge_active
		elif key == "p02_lasers":
			active = lasers_active
		_draw_terminal(pos, active)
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
