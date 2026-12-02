extends Node2D

signal segment_removed(remaining: int)
signal defeated

enum State { IDLE, PROTECTED, EDITING, VULNERABLE, DEFEATED }

const MAX_SEGMENTS := 2

var state: State = State.IDLE
var segments := MAX_SEGMENTS
var round_index := 0
var combat_paused := false
var player: CharacterBody2D
var projectiles: Array[Dictionary] = []
var attack_timer := 1.4
var vulnerable_timer := 0.0
var pulse := 0.0
var hit_flash := 0.0


func _process(delta: float) -> void:
	pulse += delta
	hit_flash = maxf(0.0, hit_flash - delta)
	if state == State.IDLE or combat_paused:
		queue_redraw()
		return
	if state == State.PROTECTED:
		attack_timer -= delta
		if attack_timer <= 0.0:
			_fire_projectile()
			attack_timer = 1.55 if round_index == 0 else 1.15
	if state == State.VULNERABLE:
		vulnerable_timer -= delta
		if vulnerable_timer <= 0.0:
			if segments <= 0:
				state = State.DEFEATED
				defeated.emit()
			else:
				state = State.PROTECTED
				attack_timer = 1.2
	for index in range(projectiles.size() - 1, -1, -1):
		if index >= projectiles.size():
			continue
		var projectile := projectiles[index]
		projectile["position"] = projectile.position + projectile.velocity * delta
		projectiles[index] = projectile
		if player != null and player.enabled and projectile.position.distance_to(player.global_position) < 27.0:
			projectiles.remove_at(index)
			player.take_damage()
			if state == State.IDLE:
				return
		elif projectile.position.x < 2480.0:
			projectiles.remove_at(index)
	queue_redraw()


func enter_arena() -> void:
	if state == State.IDLE:
		state = State.PROTECTED
		attack_timer = 1.2
		queue_redraw()


func begin_edit() -> bool:
	if state != State.PROTECTED:
		return false
	state = State.EDITING
	projectiles.clear()
	queue_redraw()
	return true


func cancel_edit() -> void:
	if state == State.EDITING:
		state = State.PROTECTED
		attack_timer = 1.1
		queue_redraw()


func solve_round() -> bool:
	if state != State.EDITING or segments <= 0:
		return false
	segments -= 1
	hit_flash = 0.65
	round_index += 1
	state = State.VULNERABLE
	vulnerable_timer = 1.25
	projectiles.clear()
	segment_removed.emit(segments)
	queue_redraw()
	return true


func reset_encounter() -> void:
	segments = MAX_SEGMENTS
	round_index = 0
	state = State.IDLE
	projectiles.clear()
	attack_timer = 1.4
	vulnerable_timer = 0.0
	hit_flash = 0.0
	combat_paused = false
	queue_redraw()


func _fire_projectile() -> void:
	var height := 540.0 if projectiles.size() % 2 == 0 else 578.0
	projectiles.append({"position": Vector2(global_position.x - 48.0, height), "velocity": Vector2(-245.0, 0.0)})


func _draw() -> void:
	if state == State.DEFEATED:
		draw_circle(Vector2(0, -58), 48.0 + sin(pulse * 7.0) * 6.0, Color("64e6de", 0.32))
		for index in range(6):
			var angle := pulse * 1.7 + index * TAU / 6.0
			draw_circle(Vector2(cos(angle) * 58.0, -58 + sin(angle) * 38.0), 3.0, Color("80f4e8", 0.7))
		return
	var shield_color := Color("ef617f") if state == State.PROTECTED or state == State.EDITING else Color("5ce9dc")
	var bob := sin(pulse * 2.6) * 3.5
	var arm_swing := sin(pulse * 4.0) * 7.0
	draw_set_transform(Vector2(0, bob))
	draw_rect(Rect2(-60, -145, 120, 145), Color("17233b"))
	draw_rect(Rect2(-48, -130, 96, 100), Color("d9f9f1") if hit_flash > 0.0 else Color("35445c"))
	draw_rect(Rect2(-34, -110, 68, 56), Color("0d203a"))
	draw_circle(Vector2(0, -82), 21 + sin(pulse * 7.0) * 1.5, shield_color)
	draw_circle(Vector2(0, -82), 10, Color("fff2c2"))
	draw_rect(Rect2(-72, -106 + arm_swing, 22, 65), Color("33415a"))
	draw_rect(Rect2(50, -106 - arm_swing, 22, 65), Color("33415a"))
	draw_rect(Rect2(-75, -55 + arm_swing, 27, 12), Color("e97791"))
	draw_rect(Rect2(48, -55 - arm_swing, 27, 12), Color("e97791"))
	draw_rect(Rect2(-37, -28, 28, 28), Color("28354e"))
	draw_rect(Rect2(9, -28, 28, 28), Color("28354e"))
	if state == State.PROTECTED or state == State.EDITING:
		draw_arc(Vector2(0, -80), 82.0 + sin(pulse * 3.0) * 2.0, 0.0, TAU, 64, Color("e8547f", 0.8), 4.0)
		draw_arc(Vector2(0, -80), 90.0, pulse * 1.4, pulse * 1.4 + PI * 0.65, 22, Color("ffc299", 0.8), 3.0)
	for i in range(segments):
		draw_rect(Rect2(-31 + i * 36, -165, 26, 10), Color("f8b46f"))
	draw_set_transform(Vector2.ZERO)
	for projectile in projectiles:
		draw_circle(to_local(projectile.position), 10, Color("f26b78"))
		draw_circle(to_local(projectile.position), 4, Color("ffddaf"))
