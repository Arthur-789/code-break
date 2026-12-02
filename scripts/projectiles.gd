extends Node2D

## Shared projectile pool for turrets and bosses (GDD v1.0 §3.2, §5.1).
## White-core projectiles are reflectable by a timed Pulse (parry); reflected
## ones become friendly and travel back twice as fast.

const RADIUS := 10.0
const MAX_SPEED := 620.0

var items: Array[Dictionary] = []
var min_x := -INF
var max_x := INF
var blockers: Array[Rect2] = []


func spawn(position_value: Vector2, velocity_value: Vector2, reflectable := true) -> void:
	items.append({"position": position_value, "velocity": velocity_value, "reflectable": reflectable, "friendly": false})


func clear() -> void:
	items.clear()
	queue_redraw()


func reflect(index: int) -> void:
	var projectile := items[index]
	var velocity: Vector2 = projectile.velocity * -2.0
	projectile["velocity"] = velocity.limit_length(MAX_SPEED)
	projectile["friendly"] = true
	items[index] = projectile


func _physics_process(delta: float) -> void:
	for index in range(items.size() - 1, -1, -1):
		var projectile := items[index]
		projectile["position"] = projectile.position + projectile.velocity * delta
		items[index] = projectile
		var pos: Vector2 = projectile.position
		var blocked := false
		for rect in blockers:
			if rect.has_point(pos):
				blocked = true
		if blocked or pos.x < min_x or pos.x > max_x:
			items.remove_at(index)
	queue_redraw()


func _draw() -> void:
	for projectile in items:
		var pos: Vector2 = projectile.position
		if bool(projectile.friendly):
			draw_circle(pos, RADIUS, Color("6ce8e6"))
			draw_circle(pos, 4, Color("f2fbff"))
		elif bool(projectile.reflectable):
			draw_circle(pos, RADIUS + 2, Color("f26b78", 0.35))
			draw_circle(pos, RADIUS, Color("f26b78"))
			draw_circle(pos, 5, Color("ffffff"))
		else:
			draw_circle(pos, RADIUS, Color("c0182f"))
			draw_arc(pos, RADIUS, 0.0, TAU, 20, Color("3a0710"), 2.0)
