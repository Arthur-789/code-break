extends CharacterBody2D

signal hurt(health_left: int)
signal died

const RUN_SPEED := 300.0
const ACCELERATION := 1800.0
const FRICTION := 2200.0
const GRAVITY := 1250.0
const JUMP_SPEED := -510.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.12

var enabled := false
var health := 3
var invulnerable_for := 0.0
var coyote_left := 0.0
var jump_buffer_left := 0.0
var facing := 1.0
var animation_time := 0.0
var landing_squash := 0.0
var was_airborne := false


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(28, 46)
	shape.shape = rectangle
	add_child(shape)
	collision_layer = 2
	collision_mask = 1


func _process(delta: float) -> void:
	animation_time += delta
	landing_squash = maxf(0.0, landing_squash - delta * 3.0)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not enabled:
		return
	invulnerable_for = maxf(0.0, invulnerable_for - delta)
	jump_buffer_left = maxf(0.0, jump_buffer_left - delta)
	if is_on_floor():
		coyote_left = COYOTE_TIME
	else:
		coyote_left = maxf(0.0, coyote_left - delta)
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
	position.x = clampf(position.x, 20.0, 3530.0)


func queue_jump() -> void:
	jump_buffer_left = JUMP_BUFFER_TIME


func take_damage() -> void:
	if not enabled or invulnerable_for > 0.0:
		return
	health -= 1
	landing_squash = 0.4
	invulnerable_for = 1.1
	velocity.y = -220.0
	hurt.emit(health)
	if health <= 0:
		enabled = false
		died.emit()


func restore_at(spawn: Vector2) -> void:
	global_position = spawn
	velocity = Vector2.ZERO
	health = 3
	invulnerable_for = 1.2
	coyote_left = 0.0
	jump_buffer_left = 0.0
	landing_squash = 0.0
	was_airborne = false
	enabled = true
	queue_redraw()


func _draw() -> void:
	if invulnerable_for > 0.0 and int(invulnerable_for * 12.0) % 2 == 0:
		return
	var running := is_on_floor() and absf(velocity.x) > 35.0 and enabled
	var airborne := not is_on_floor() and enabled
	var stride := sin(animation_time * 18.0) * 5.0 if running else 0.0
	var hover := sin(animation_time * 3.4) * 1.2 if not running and not airborne else 0.0
	var squeeze := landing_squash * 10.0
	var shell := Color("8af9ef") if invulnerable_for > 0.0 else Color("6ce8e6")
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


func draw_ellipse_shadow() -> void:
	if is_on_floor():
		draw_rect(Rect2(-15, 24, 30, 3), Color("07172a", 0.5))
