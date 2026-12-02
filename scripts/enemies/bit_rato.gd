extends "res://scripts/enemies/enemy.gd"

## Bit-Rato (GDD v1.0 §5.2): frail crawler that turns at the ends of its range.

var min_x := 0.0
var max_x := 0.0
var direction := 1.0


func configure(spec: Dictionary) -> void:
	super.configure(spec)
	frail = true
	var range_values: Array = spec.get("range", [position.x - 100, position.x + 100])
	min_x = float(range_values[0])
	max_x = float(range_values[1])
	position = Vector2((min_x + max_x) / 2.0, float(spec.get("y", 620)) - 9.0)


func _update(delta: float) -> void:
	var speed := 90.0 if GameState.difficulty == "normal" else 70.0
	position.x += direction * speed * delta
	if position.x > max_x:
		position.x = max_x
		direction = -1.0
	elif position.x < min_x:
		position.x = min_x
		direction = 1.0


func hurtbox() -> Rect2:
	return Rect2(global_position - Vector2(20, 12), Vector2(40, 21))


func contact_rect() -> Rect2:
	return Rect2(global_position - Vector2(15, 8), Vector2(30, 16))


func _draw() -> void:
	var step := sin(time * 16.0) * 2.0
	var body := Color("ffffff") if hit_flash > 0.0 else Color("e76581")
	draw_rect(Rect2(-18, -6, 36, 14), Color("28354e"))
	draw_rect(Rect2(-16, -8, 32, 12), body)
	draw_rect(Rect2(6 * direction - 2, -5, 4, 4), Color("fff1c8"))
	draw_rect(Rect2(-12, 6 + step, 5, 3), Color("b56885"))
	draw_rect(Rect2(7, 6 - step, 5, 3), Color("b56885"))
	for index in range(3):
		draw_rect(Rect2(-direction * (20 + index * 6) - 2, -2 + sin(time * 9.0 + index) * 2.0, 4, 4), Color("e55c86", 0.8 - index * 0.25))
