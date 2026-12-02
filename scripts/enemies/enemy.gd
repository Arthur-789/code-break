extends Node2D

## Shared enemy state machine (GDD v1.0 §5.1, §7).
## PATROL → WINDUP (telegraph) → ATTACK → PATROL; any → STUNNED → ALLY (reprogrammed) or back.

signal destroyed(enemy: Node2D)
signal reprogrammed(enemy: Node2D)

enum State { PATROL, WINDUP, ATTACK, STUNNED, ALLY, DEAD }

var state: State = State.PATROL
var frail := false
var pulses_to_stun := 1
var pulse_hits := 0
var stun_left := 0.0
var reprogram_puzzle := ""
var reward_cells := 1
var player: CharacterBody2D
var projectiles: Node2D
var time := 0.0
var hit_flash := 0.0


func configure(spec: Dictionary) -> void:
	reprogram_puzzle = String(spec.get("reprogram", ""))


func is_active() -> bool:
	return state != State.DEAD


func is_harmful() -> bool:
	return state == State.PATROL or state == State.WINDUP or state == State.ATTACK


func can_reprogram() -> bool:
	return state == State.STUNNED and not reprogram_puzzle.is_empty()


## Area that receives the Pulse; matches the sprite (§5.1 rule 6).
func hurtbox() -> Rect2:
	return Rect2(global_position - Vector2(16, 16), Vector2(32, 32))


## Area that damages PATCH on contact; at most 80% of the sprite (§5.1 rule 6).
func contact_rect() -> Rect2:
	return Rect2(global_position - Vector2(12, 12), Vector2(24, 24))


func on_pulse() -> void:
	if state == State.DEAD or state == State.ALLY:
		return
	hit_flash = 0.15
	if frail:
		die()
		return
	if state == State.STUNNED:
		stun_left = GameState.tuning("stun_time")
		return
	pulse_hits += 1
	if pulse_hits >= pulses_to_stun:
		stun()


func stun() -> void:
	pulse_hits = 0
	state = State.STUNNED
	stun_left = GameState.tuning("stun_time")
	_on_stunned()


func reprogram() -> void:
	if state != State.STUNNED:
		return
	state = State.ALLY
	_on_reprogrammed()
	reprogrammed.emit(self)


func die() -> void:
	state = State.DEAD
	hide()
	destroyed.emit(self)


func _process(delta: float) -> void:
	time += delta
	hit_flash = maxf(0.0, hit_flash - delta)
	if state == State.STUNNED:
		stun_left -= delta
		if stun_left <= 0.0:
			state = State.PATROL
	if state != State.DEAD:
		_update(delta)
	queue_redraw()


func _update(_delta: float) -> void:
	pass


func _on_stunned() -> void:
	pass


func _on_reprogrammed() -> void:
	pass


func _draw_stun_icon(offset: Vector2) -> void:
	if state == State.STUNNED:
		draw_string(ThemeDB.fallback_font, offset + Vector2(-10, 0), "{ }", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("f2fbff"))
