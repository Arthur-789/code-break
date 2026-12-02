extends Control

## In-game HUD (GDD v1.0 §10.1). Every state is shown with text or symbols,
## never by colour alone.

const BASE_SIZES := {"health": 22, "cells": 17, "objective": 19, "boss": 20, "prompt": 22, "status": 20}

var health_label: Label
var cells_label: Label
var objective_label: Label
var boss_label: Label
var prompt_label: Label
var status_label: Label
var status_time := 0.0


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_label = _label(Vector2(28, 20), Vector2(380, 34), Color("9aece3"))
	cells_label = _label(Vector2(28, 56), Vector2(330, 28), Color("f6ca8e"))
	objective_label = _label(Vector2(420, 22), Vector2(560, 32), Color("f4e9c4"))
	boss_label = _label(Vector2(1000, 60), Vector2(260, 90), Color("ff9eae"))
	boss_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label = _label(Vector2(310, 648), Vector2(660, 40), Color("f7f1d8"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label = _label(Vector2(205, 92), Vector2(780, 70), Color("a7f1dd"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_text_scale()
	GameState.settings_changed.connect(apply_text_scale)


func _label(pos: Vector2, dimensions: Vector2, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = dimensions
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("020918"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)
	return label


func apply_text_scale() -> void:
	var labels := {"health": health_label, "cells": cells_label, "objective": objective_label, "boss": boss_label, "prompt": prompt_label, "status": status_label}
	for key in labels:
		labels[key].add_theme_font_size_override("font_size", int(round(BASE_SIZES[key] * GameState.text_scale)))
	cells_label.position.y = 20 + 36 * GameState.text_scale
	if GameState.text_scale > 1.0:
		# Larger text: the objective moves below the player block so nothing overlaps.
		objective_label.position = Vector2(28, 24 + 72 * GameState.text_scale)
		objective_label.size.x = 900
	else:
		objective_label.position = Vector2(420, 22)
		objective_label.size.x = 560


func show_status(message: String, seconds: float) -> void:
	status_label.text = message
	status_time = seconds


func tick(delta: float) -> void:
	if status_time > 0.0:
		status_time -= delta
		if status_time <= 0.0:
			status_label.text = ""


func update_player(health: int, max_health: int, shield_ready: bool) -> void:
	var hearts := ""
	for index in range(max_health):
		hearts += "■" if index < health else "□"
	health_label.text = "VIDA %s   ESCUDO %s" % [hearts, "◆" if shield_ready else "◇ recarga"]


func update_cells(cells: int) -> void:
	var dots := ""
	for index in range(GameState.MAX_CELLS):
		dots += "●" if index < cells else "○"
	cells_label.text = "CÉLULAS %s %d" % [dots, cells]


func set_objective(text: String) -> void:
	objective_label.text = text


func set_prompt(text: String) -> void:
	prompt_label.text = text


## Text and symbols, not only colour, tell the player the boss state (GDD v0.1 §26).
func update_boss(boss: Node, phases: int) -> void:
	var state: int = boss.state
	if state == boss.State.IDLE or state == boss.State.DEFEATED:
		boss_label.text = ""
		return
	var bar := ""
	for index in range(phases):
		bar += "■ " if index < boss.segments else "□ "
	var shield := "ESCUDO ATIVO"
	var color := Color("ff9eae")
	match state:
		boss.State.ENTRY:
			shield = "DESPERTANDO..."
		boss.State.EDITING:
			shield = "COMBATE PAUSADO"
			color = Color("f6ca8e")
		boss.State.VULNERABLE:
			shield = "VULNERÁVEL! J NO NÚCLEO"
			color = Color("8af9ef")
	boss_label.text = "GUARDIÃO  %s\n%s" % [bar.strip_edges(), shield]
	boss_label.add_theme_color_override("font_color", color)
