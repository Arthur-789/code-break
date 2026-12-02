extends "res://scripts/enemies/enemy.gd"

## Drone Sentinela (GDD v1.0 §5.2): sine patrol; once reprogrammed it parks at its
## anchor and becomes a turquoise floating platform.

var center := Vector2.ZERO
var amplitude := 50.0
var anchor := Vector2.ZERO
var phase := 0.0
var platform: StaticBody2D


func configure(spec: Dictionary) -> void:
	super.configure(spec)
	center = Vector2(float(spec.center[0]), float(spec.center[1]))
	amplitude = float(spec.get("amplitude", 50))
	anchor = Vector2(float(spec.anchor[0]), float(spec.anchor[1])) if spec.has("anchor") else center
	phase = center.x * 0.01
	position = center


func _update(_delta: float) -> void:
	if state == State.PATROL:
		position = center + Vector2(sin(time * 1.6 + phase) * amplitude, sin(time * 4.0) * 7.0)
	elif state == State.ALLY:
		position = position.move_toward(anchor, 3.0)


func _on_reprogrammed() -> void:
	platform = StaticBody2D.new()
	platform.collision_layer = 1
	platform.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(68, 12)
	collision.shape = shape
	collision.one_way_collision = true
	platform.add_child(collision)
	platform.top_level = true
	add_child(platform)
	platform.global_position = anchor


func _draw() -> void:
	var wing := sin(time * 19.0) * 4.0 if state != State.STUNNED else 0.0
	if state == State.ALLY:
		draw_rect(Rect2(-34, -6, 68, 12), Color("226976"))
		draw_rect(Rect2(-34, -6, 68, 4), Color("6ce8e6"))
		draw_circle(Vector2(0, 8), 9.0, Color("6ce8e6"))
		return
	var core := Color("8fa3b8") if state == State.STUNNED else Color("e76581")
	if hit_flash > 0.0:
		core = Color("ffffff")
	if state == State.PATROL:
		draw_rect(Rect2(-4, 16, 8, 26), Color("eb7c8e", 0.18))
	draw_rect(Rect2(-25, -8 - wing, 13, 6), Color("b56885"))
	draw_rect(Rect2(12, -8 + wing, 13, 6), Color("b56885"))
	draw_circle(Vector2.ZERO, 16.0, Color("28354e"))
	draw_circle(Vector2.ZERO, 10.0, core)
	draw_circle(Vector2(-2, -2), 4.0, Color("fff1c8"))
	draw_line(Vector2(0, -16), Vector2(0, -23), Color("ffbd9e"), 2.0)
	_draw_stun_icon(Vector2(0, -30))
