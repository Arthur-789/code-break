extends "res://scripts/bosses/boss_base.gd"

## Guardião do Firewall (GDD v1.0 §6.1).
## Phase 1: reflectable shots at two heights. Phase 2: adds Bit-Ratos from the
## shoulders. Phase 3: alternates shots with a floor laser sweep.

signal spawn_minion(position: Vector2)

const PUZZLES := ["p03_escudo", "p03_nucleo", "p03_bloqueio"]
const FLOOR_LASER := Rect2(-700, -22, 680, 22)

var attack_timer := 1.0
var windup_left := 0.0
var attack_kind := ""
var shot_count := 0
var laser_left := 0.0
var minions_alive := 0


func puzzle_for_phase() -> String:
	return PUZZLES[mini(phase, PUZZLES.size() - 1)]


func floor_laser_active() -> bool:
	return laser_left > 0.0 and state == State.PROTECTED


func floor_laser_rect() -> Rect2:
	return Rect2(global_position + FLOOR_LASER.position, FLOOR_LASER.size)


func _on_resume() -> void:
	attack_timer = 1.1
	windup_left = 0.0
	attack_kind = ""
	laser_left = 0.0


func _on_window_opened() -> void:
	windup_left = 0.0
	attack_kind = ""
	laser_left = 0.0


func _on_reset() -> void:
	_on_resume()
	shot_count = 0
	minions_alive = 0


func _attack_update(delta: float) -> void:
	if laser_left > 0.0:
		laser_left -= delta
		return
	if not attack_kind.is_empty():
		windup_left -= delta
		if windup_left <= 0.0:
			_release_attack()
		return
	attack_timer -= delta
	if attack_timer <= 0.0:
		attack_kind = _choose_attack()
		var windup := 0.8 if attack_kind == "laser" else 0.6
		windup_left = windup * GameState.tuning("windup_scale")


func _choose_attack() -> String:
	shot_count += 1
	if phase == 1 and shot_count % 3 == 0 and minions_alive < 2:
		return "minion"
	if phase == 2 and shot_count % 3 == 0:
		return "laser"
	return "shot"


func _release_attack() -> void:
	match attack_kind:
		"shot":
			var height := -80.0 if shot_count % 2 == 0 else -42.0
			if projectiles != null:
				projectiles.spawn(global_position + Vector2(-60, height), Vector2(-245.0 * GameState.tuning("projectile_scale"), 0.0), true)
		"minion":
			minions_alive += 1
			spawn_minion.emit(global_position + Vector2(-90, 0))
		"laser":
			laser_left = 0.5
	attack_kind = ""
	attack_timer = [1.55, 1.35, 1.15][mini(phase, 2)]


func _draw() -> void:
	if state == State.DEFEATED:
		draw_circle(Vector2(0, -58), 48.0 + sin(pulse * 7.0) * 6.0, Color("64e6de", 0.32))
		for index in range(6):
			var angle := pulse * 1.7 + index * TAU / 6.0
			draw_circle(Vector2(cos(angle) * 58.0, -58 + sin(angle) * 38.0), 3.0, Color("80f4e8", 0.7))
		return
	if attack_kind == "laser":
		var rect := FLOOR_LASER
		for x in range(int(rect.position.x), int(rect.end.x), 28):
			draw_rect(Rect2(x, -6, 16, 4), Color("ff9a5c"))
	if laser_left > 0.0:
		draw_rect(FLOOR_LASER, Color("fa6477", 0.85))
		draw_rect(Rect2(FLOOR_LASER.position.x, FLOOR_LASER.position.y, FLOOR_LASER.size.x, 4), Color("fff1c8"))
	var protected := state == State.PROTECTED or state == State.EDITING or state == State.ENTRY
	var shield_color := Color("ef617f") if protected else Color("5ce9dc")
	var bob := sin(pulse * 2.6) * 3.5
	var raised := 0.0
	if attack_kind == "shot" or attack_kind == "minion":
		raised = -18.0
	var arm_swing := sin(pulse * 4.0) * 7.0
	var entry_drop := -260.0 * clampf(entry_left / ENTRY_TIME, 0.0, 1.0) if state == State.ENTRY else 0.0
	var kneel := 26.0 if state == State.VULNERABLE else 0.0
	draw_set_transform(Vector2(0, bob + entry_drop + kneel))
	draw_rect(Rect2(-60, -145, 120, 145), Color("17233b"))
	draw_rect(Rect2(-48, -130, 96, 100), Color("d9f9f1") if hit_flash > 0.0 else Color("35445c"))
	draw_rect(Rect2(-34, -110, 68, 56), Color("0d203a"))
	draw_circle(Vector2(0, -82), 21 + sin(pulse * 7.0) * 1.5, shield_color)
	draw_circle(Vector2(0, -82), 10, Color("fff2c2"))
	draw_rect(Rect2(-72, -106 + arm_swing + raised, 22, 65), Color("33415a"))
	draw_rect(Rect2(50, -106 - arm_swing, 22, 65), Color("33415a"))
	var cannon := Color("fff1c8") if not attack_kind.is_empty() and int(windup_left * 20.0) % 2 == 0 else Color("e97791")
	draw_rect(Rect2(-75, -55 + arm_swing + raised, 27, 12), cannon)
	draw_rect(Rect2(48, -55 - arm_swing, 27, 12), Color("e97791"))
	draw_rect(Rect2(-37, -28, 28, 28), Color("28354e"))
	draw_rect(Rect2(9, -28, 28, 28), Color("28354e"))
	if protected:
		draw_arc(Vector2(0, -80), 82.0 + sin(pulse * 3.0) * 2.0, 0.0, TAU, 64, Color("e8547f", 0.8), 4.0)
		draw_arc(Vector2(0, -80), 90.0, pulse * 1.4, pulse * 1.4 + PI * 0.65, 22, Color("ffc299", 0.8), 3.0)
	else:
		draw_string(ThemeDB.fallback_font, Vector2(-62, -175), "NÚCLEO EXPOSTO", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8af9ef"))
	for i in range(segments):
		draw_rect(Rect2(-49 + i * 36, -165, 26, 10), Color("f8b46f"))
	draw_set_transform(Vector2.ZERO)
