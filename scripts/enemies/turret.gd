extends "res://scripts/enemies/enemy.gd"

## Torreta Firewall (GDD v1.0 §5.2): fixed cannon with a visible wind-up before a
## reflectable shot. Reprogrammed, it turns turquoise and stops targeting PATCH.

const RANGE := 650.0
const MUZZLE_Y := -45.0

var facing := -1.0
var cooldown := 1.0
var windup_left := 0.0


func configure(spec: Dictionary) -> void:
	super.configure(spec)
	pulses_to_stun = 2
	reward_cells = 0
	facing = float(spec.get("facing", -1))
	position = Vector2(float(spec.pos[0]), float(spec.pos[1]))


func hurtbox() -> Rect2:
	return Rect2(global_position + Vector2(-22, -62), Vector2(44, 62))


func contact_rect() -> Rect2:
	return Rect2(global_position + Vector2(-16, -50), Vector2(32, 50))


func muzzle() -> Vector2:
	return global_position + Vector2(facing * 30.0, MUZZLE_Y)


func _target_in_range() -> bool:
	if player == null or not player.enabled:
		return false
	var dx := (player.global_position.x - global_position.x) * facing
	return dx > 0.0 and dx < RANGE and absf(player.global_position.y - (global_position.y + MUZZLE_Y)) < 120.0


func _update(delta: float) -> void:
	if state == State.ALLY or state == State.STUNNED:
		windup_left = 0.0
		return
	if state == State.WINDUP:
		windup_left -= delta
		if windup_left <= 0.0:
			_fire()
		return
	cooldown -= delta
	if cooldown <= 0.0 and _target_in_range():
		state = State.WINDUP
		windup_left = 0.6 * GameState.tuning("windup_scale")


func _fire() -> void:
	state = State.PATROL
	cooldown = 2.0 if GameState.difficulty == "normal" else 3.0
	if projectiles != null:
		projectiles.spawn(muzzle(), Vector2(facing * 245.0 * GameState.tuning("projectile_scale"), 0.0), true)


func _on_stunned() -> void:
	cooldown = 1.2


func _draw() -> void:
	var shell := Color("6ce8e6") if state == State.ALLY else Color("8fa3b8") if state == State.STUNNED else Color("3a4660")
	if hit_flash > 0.0:
		shell = Color("ffffff")
	draw_rect(Rect2(-18, -40, 36, 40), Color("1b2538"))
	draw_rect(Rect2(-22, -64, 44, 30), shell)
	var barrel := Color("6ce8e6") if state == State.ALLY else Color("e76581")
	if state == State.WINDUP:
		barrel = Color("fff1c8") if int(windup_left * 20.0) % 2 == 0 else Color("ff9a5c")
	draw_rect(Rect2(facing * 20.0 - (0.0 if facing > 0 else 18.0), -52, 18, 12), barrel)
	draw_circle(Vector2(0, -49), 7.0, Color("fff1c8") if state != State.STUNNED else Color("516178"))
	_draw_stun_icon(Vector2(0, -72))
