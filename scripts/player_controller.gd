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


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(28, 46)
	shape.shape = rectangle
	add_child(shape)
	collision_layer = 2
	collision_mask = 1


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
	position.x = clampf(position.x, 20.0, 3530.0)
	queue_redraw()


func queue_jump() -> void:
	jump_buffer_left = JUMP_BUFFER_TIME


func take_damage() -> void:
	if not enabled or invulnerable_for > 0.0:
		return
	health -= 1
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
	enabled = true
	queue_redraw()


func _draw() -> void:
	if invulnerable_for > 0.0 and int(invulnerable_for * 12.0) % 2 == 0:
		return
	var shell := Color("6ce8e6")
	draw_rect(Rect2(-14, -22, 28, 43), Color("0c1a33"))
	draw_rect(Rect2(-12, -20, 24, 32), shell)
	draw_rect(Rect2(-9, -17, 18, 19), Color("162d48"))
	draw_rect(Rect2(-5, -11, 11, 5), Color("f2fbff"))
	draw_rect(Rect2(2 if facing > 0 else -6, -10, 3, 3), Color("17243c"))
	draw_rect(Rect2(-11, 13, 8, 9), Color("36bcb9"))
	draw_rect(Rect2(3, 13, 8, 9), Color("36bcb9"))
	draw_rect(Rect2(-2, -27, 4, 7), Color("f9a65f"))
