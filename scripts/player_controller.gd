extends CharacterBody2D

## PATCH: movement plus the hybrid combat kit (GDD v1.0 §3).

signal hurt(health_left: int)
signal shield_broken
signal died
signal pulsed
signal dashed

const RUN_SPEED := 300.0
const ACCELERATION := 1800.0
const FRICTION := 2200.0
const GRAVITY := 1250.0
const JUMP_SPEED := -510.0
const JUMP_CUT := 0.5
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.12
const PULSE_TIME := 0.18
const PARRY_WINDOW := 0.15
const PULSE_COOLDOWN := 0.35
const PULSE_SIZE := Vector2(60, 48)
const DASH_DISTANCE := 160.0
const DASH_TIME := 0.18
const DASH_INVULNERABLE := 0.12
const DASH_COOLDOWN := 0.8
const KNOCKBACK := Vector2(180, -220)
const HALF_HEIGHT := 23.0

var enabled := false
var max_health := 3
var health := 3
var invulnerable_for := 0.0
var coyote_left := 0.0
var jump_buffer_left := 0.0
var facing := 1.0
var animation_time := 0.0
var landing_squash := 0.0
var was_airborne := false
var pulse_left := 0.0
var pulse_cooldown := 0.0
var pulse_id := 0
var dash_left := 0.0
var dash_cooldown := 0.0
var air_dash_used := false
var shield_ready := true
var shield_timer := 0.0
var world_limits := Vector2(20.0, 1260.0)


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(28, 46)
	shape.shape = rectangle
	add_child(shape)
	collision_layer = 2
	collision_mask = 1
	max_health = int(GameState.tuning("health"))
	health = max_health


func _process(delta: float) -> void:
	animation_time += delta
	landing_squash = maxf(0.0, landing_squash - delta * 3.0)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	invulnerable_for = maxf(0.0, invulnerable_for - delta)
	jump_buffer_left = maxf(0.0, jump_buffer_left - delta)
	pulse_left = maxf(0.0, pulse_left - delta)
	pulse_cooldown = maxf(0.0, pulse_cooldown - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if not shield_ready:
		shield_timer += delta
		if shield_timer >= GameState.tuning("shield_recharge"):
			shield_ready = true
	if is_on_floor():
		coyote_left = COYOTE_TIME
		air_dash_used = false
	else:
		coyote_left = maxf(0.0, coyote_left - delta)
	if dash_left > 0.0:
		dash_left = maxf(0.0, dash_left - delta)
		velocity = Vector2(facing * DASH_DISTANCE / DASH_TIME, 0.0)
		move_and_slide()
		position.x = clampf(position.x, world_limits.x, world_limits.y)
		if dash_left <= 0.0:
			velocity.x = facing * RUN_SPEED
		return
	var direction := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction += 1.0
	if direction != 0.0:
		velocity.x = move_toward(velocity.x, direction * RUN_SPEED, ACCELERATION * delta)
		facing = direction
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	if jump_buffer_left > 0.0 and coyote_left > 0.0:
		velocity.y = JUMP_SPEED
		jump_buffer_left = 0.0
		coyote_left = 0.0
	velocity.y += GRAVITY * delta
	move_and_slide()
	if is_on_floor() and was_airborne:
		landing_squash = 0.22
	was_airborne = not is_on_floor()
	position.x = clampf(position.x, world_limits.x, world_limits.y)


func queue_jump() -> void:
	jump_buffer_left = JUMP_BUFFER_TIME


## Releasing the jump key early cuts the rise (variable jump height).
func release_jump() -> void:
	if velocity.y < 0.0 and dash_left <= 0.0:
		velocity.y *= JUMP_CUT


func request_pulse() -> bool:
	if not enabled or pulse_cooldown > 0.0:
		return false
	pulse_left = PULSE_TIME
	pulse_cooldown = PULSE_COOLDOWN
	pulse_id += 1
	pulsed.emit()
	return true


func pulse_active() -> bool:
	return pulse_left > 0.0


func is_parrying() -> bool:
	return pulse_left > PULSE_TIME - PARRY_WINDOW


func pulse_rect() -> Rect2:
	var start_x := global_position.x + (10.0 if facing > 0.0 else -10.0 - PULSE_SIZE.x)
	return Rect2(start_x, global_position.y - PULSE_SIZE.y / 2.0 - 4.0, PULSE_SIZE.x, PULSE_SIZE.y)


func request_dash() -> bool:
	if not enabled or dash_cooldown > 0.0 or dash_left > 0.0:
		return false
	if not is_on_floor() and coyote_left <= 0.0:
		if air_dash_used:
			return false
		air_dash_used = true
	dash_left = DASH_TIME
	dash_cooldown = DASH_COOLDOWN
	dashed.emit()
	return true


func is_dash_invulnerable() -> bool:
	return dash_left > DASH_TIME - DASH_INVULNERABLE


func body_rect() -> Rect2:
	return Rect2(global_position - Vector2(14, HALF_HEIGHT), Vector2(28, HALF_HEIGHT * 2.0))


## Returns true when the hit landed (shield or health), so callers can play feedback.
func take_damage(from_x: float = NAN) -> bool:
	if not enabled or invulnerable_for > 0.0 or is_dash_invulnerable():
		return false
	var push := -facing if is_nan(from_x) else signf(global_position.x - from_x)
	if push == 0.0:
		push = -facing
	velocity = Vector2(push * KNOCKBACK.x, KNOCKBACK.y)
	landing_squash = 0.4
	if shield_ready:
		shield_ready = false
		shield_timer = 0.0
		invulnerable_for = 0.6
		shield_broken.emit()
		return true
	health -= 1
	shield_timer = 0.0
	invulnerable_for = GameState.tuning("invulnerability")
	hurt.emit(health)
	if health <= 0:
		enabled = false
		died.emit()
	return true


func heal(amount: int) -> void:
	health = mini(max_health, health + amount)


func restore_at(spawn: Vector2) -> void:
	global_position = spawn
	velocity = Vector2.ZERO
	max_health = int(GameState.tuning("health"))
	health = max_health
	invulnerable_for = 1.2
	coyote_left = 0.0
	jump_buffer_left = 0.0
	landing_squash = 0.0
	was_airborne = false
	pulse_left = 0.0
	pulse_cooldown = 0.0
	dash_left = 0.0
	dash_cooldown = 0.0
	shield_ready = true
	shield_timer = 0.0
	enabled = true
	queue_redraw()


func _draw() -> void:
	if pulse_active():
		var reach := facing * (24.0 + (1.0 - pulse_left / PULSE_TIME) * 40.0)
		var arc_color := Color("f2fbff") if is_parrying() else Color("6ce8e6", 0.8)
		draw_arc(Vector2(reach * 0.5, -4), 34.0, -PI / 2.0 if facing > 0 else PI / 2.0, PI / 2.0 if facing > 0 else PI * 1.5, 16, arc_color, 4.0)
	if dash_left > 0.0:
		for index in range(3):
			draw_rect(Rect2(-facing * (18 + index * 14) - 8, -18, 16, 32), Color("6ce8e6", 0.25 - index * 0.07))
	if invulnerable_for > 0.0 and int(invulnerable_for * 12.0) % 2 == 0:
		return
	var running := is_on_floor() and absf(velocity.x) > 35.0 and enabled
	var airborne := not is_on_floor() and enabled
	var stride := sin(animation_time * 18.0) * 5.0 if running else 0.0
	var hover := sin(animation_time * 3.4) * 1.2 if not running and not airborne else 0.0
	var squeeze := landing_squash * 10.0
	var shell := Color("8af9ef") if invulnerable_for > 0.0 else Color("6ce8e6")
	if shield_ready:
		draw_arc(Vector2(0, -2), 30.0, 0.0, TAU, 32, Color("6ce8e6", 0.45 + sin(animation_time * 4.0) * 0.15), 2.0)
	draw_ellipse_shadow()
	draw_set_transform(Vector2(0, hover + squeeze), 0.0, Vector2(1.0 + landing_squash * 0.12, 1.0 - landing_squash * 0.18))
	var leg_y := 11.0 if airborne else 14.0
	draw_rect(Rect2(-11, leg_y + stride, 8, 10), Color("2ba8b0"))
	draw_rect(Rect2(3, leg_y - stride, 8, 10), Color("2ba8b0"))
	draw_rect(Rect2(-16, -10 - stride * 0.35, 5, 21), Color("38b9bf"))
	draw_rect(Rect2(11, -10 + stride * 0.35, 5, 21), Color("38b9bf"))
	draw_rect(Rect2(-14, -22, 28, 43), Color("0c1a33"))
	draw_rect(Rect2(-12, -20, 24, 32), shell)
	draw_rect(Rect2(-9, -17, 18, 19), Color("162d48"))
	var eye_height := 1.0 if fmod(animation_time, 3.7) < 0.12 else 5.0
	draw_rect(Rect2(-5, -11, 11, eye_height), Color("f2fbff"))
	if eye_height > 1.0:
		draw_rect(Rect2(2 if facing > 0 else -6, -10, 3, 3), Color("17243c"))
	draw_rect(Rect2(-2, -27, 4, 7), Color("f9a65f"))
	draw_circle(Vector2(0, -29), 2.0 + sin(animation_time * 5.0) * 0.4, Color("ffe0a0"))
	draw_set_transform(Vector2.ZERO)
	_draw_cooldowns()


func _draw_cooldowns() -> void:
	if pulse_cooldown > 0.0:
		draw_arc(Vector2(-20, -36), 5.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - pulse_cooldown / PULSE_COOLDOWN), 12, Color("a7eee9"), 2.0)
	if dash_cooldown > 0.0:
		draw_arc(Vector2(20, -36), 5.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - dash_cooldown / DASH_COOLDOWN), 12, Color("f6ca8e"), 2.0)


func draw_ellipse_shadow() -> void:
	if is_on_floor():
		draw_rect(Rect2(-15, 24, 30, 3), Color("07172a", 0.5))
