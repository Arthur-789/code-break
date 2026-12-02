extends Node2D

## Shared boss state machine (GDD v1.0 §6):
## IDLE → ENTRY → PROTECTED ⇄ EDITING; a validated terminal opens VULNERABLE,
## where Pulse hits on the core clear a phase. Last phase → DEFEATED.

signal segment_removed(remaining: int)
signal window_expired
signal defeated

enum State { IDLE, ENTRY, PROTECTED, EDITING, VULNERABLE, DEFEATED }

const ENTRY_TIME := 1.6
const WINDOW_TIME := 3.0
const HITS_PER_PHASE := 2

var state: State = State.IDLE
var phase_count := 3
var phase := 0
var core_hits := 0
var entry_left := 0.0
var window_left := 0.0
var hit_flash := 0.0
var pulse := 0.0
var player: CharacterBody2D
var projectiles: Node2D
var arena_left := 0.0


## Segments still protecting the boss (one per remaining phase).
var segments: int:
	get:
		return phase_count - phase


func enter_arena() -> void:
	if state == State.IDLE:
		state = State.ENTRY
		entry_left = ENTRY_TIME
		_on_entry()


func begin_edit() -> bool:
	if state != State.PROTECTED:
		return false
	state = State.EDITING
	if projectiles != null:
		projectiles.clear()
	return true


func cancel_edit() -> void:
	if state == State.EDITING:
		state = State.PROTECTED
		_on_resume()


## Called when the phase's terminal code is approved.
func open_window() -> bool:
	if state != State.EDITING and state != State.PROTECTED:
		return false
	state = State.VULNERABLE
	window_left = WINDOW_TIME
	core_hits = 0
	hit_flash = 0.4
	if projectiles != null:
		projectiles.clear()
	_on_window_opened()
	return true


func hurtbox() -> Rect2:
	return Rect2(global_position + Vector2(-60, -150), Vector2(120, 150))


func contact_rect() -> Rect2:
	if state == State.IDLE or state == State.DEFEATED or state == State.VULNERABLE:
		return Rect2()
	return Rect2(global_position + Vector2(-48, -130), Vector2(96, 130))


func on_pulse() -> void:
	if state != State.VULNERABLE:
		hit_flash = 0.08
		return
	core_hits += 1
	hit_flash = 0.3
	if core_hits >= HITS_PER_PHASE:
		phase += 1
		segment_removed.emit(segments)
		if phase >= phase_count:
			state = State.DEFEATED
			if projectiles != null:
				projectiles.clear()
			defeated.emit()
		else:
			state = State.PROTECTED
			_on_resume()


func reset_encounter() -> void:
	state = State.IDLE
	phase = 0
	core_hits = 0
	window_left = 0.0
	hit_flash = 0.0
	if projectiles != null:
		projectiles.clear()
	_on_reset()


func _process(delta: float) -> void:
	pulse += delta
	hit_flash = maxf(0.0, hit_flash - delta)
	match state:
		State.ENTRY:
			entry_left -= delta
			if entry_left <= 0.0:
				state = State.PROTECTED
				_on_resume()
		State.PROTECTED:
			_attack_update(delta)
		State.VULNERABLE:
			window_left -= delta
			if window_left <= 0.0:
				state = State.PROTECTED
				_on_resume()
				window_expired.emit()
	queue_redraw()


func _on_entry() -> void:
	pass


func _on_resume() -> void:
	pass


func _on_window_opened() -> void:
	pass


func _on_reset() -> void:
	pass


func _attack_update(_delta: float) -> void:
	pass
