extends Control

signal completed(action: String)
signal failed
signal closed

var manager: RefCounted
var puzzle_id := ""
var puzzle: Dictionary = {}
var answer: Dictionary = {}
var hint_stage := 0

var title_label: Label
var objective_label: Label
var concept_label: Label
var code_label: Label
var fields_box: VBoxContainer
var cases_label: Label
var result_label: Label
var hint_label: Label
var execute_button: Button
var hint_button: Button
var continue_button: Button


func _ready() -> void:
	anchor_left = 0.0
	anchor_right = 0.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.065, 0.84)
	shade.size = size
	add_child(shade)
	var panel := PanelContainer.new()
	panel.position = Vector2(170, 35)
	panel.size = Vector2(940, 650)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("101b34")
	panel_style.border_color = Color("55d8d3")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 11)
	margin.add_child(stack)
	title_label = _make_label(30, Color("75eee4"))
	stack.add_child(title_label)
	objective_label = _make_label(20, Color("f0f6ff"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(objective_label)
	concept_label = _make_label(16, Color("a5b7d1"))
	stack.add_child(concept_label)
	var code_panel := PanelContainer.new()
	var code_style := StyleBoxFlat.new()
	code_style.bg_color = Color("081225")
	code_style.set_corner_radius_all(6)
	code_panel.add_theme_stylebox_override("panel", code_style)
	code_panel.custom_minimum_size.y = 104
	stack.add_child(code_panel)
	var code_margin := MarginContainer.new()
	code_margin.add_theme_constant_override("margin_left", 18)
	code_margin.add_theme_constant_override("margin_top", 12)
	code_panel.add_child(code_margin)
	code_label = _make_label(23, Color("dcf8f3"))
	code_margin.add_child(code_label)
	fields_box = VBoxContainer.new()
	fields_box.add_theme_constant_override("separation", 7)
	stack.add_child(fields_box)
	cases_label = _make_label(15, Color("a7c4d5"))
	cases_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cases_label.custom_minimum_size.y = 56
	stack.add_child(cases_label)
	result_label = _make_label(17, Color("e6bd87"))
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.custom_minimum_size.y = 70
	stack.add_child(result_label)
	hint_label = _make_label(16, Color("bde8da"))
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.custom_minimum_size.y = 44
	stack.add_child(hint_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(spacer)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	stack.add_child(buttons)
	execute_button = _make_button("EXECUTAR", Color("287d86"))
	execute_button.pressed.connect(_on_execute)
	buttons.add_child(execute_button)
	hint_button = _make_button("DICA", Color("43536e"))
	hint_button.pressed.connect(_on_hint)
	buttons.add_child(hint_button)
	continue_button = _make_button("CONTINUAR", Color("287d86"))
	continue_button.pressed.connect(close)
	buttons.add_child(continue_button)
	var back_button := _make_button("VOLTAR", Color("43536e"))
	back_button.pressed.connect(close)
	buttons.add_child(back_button)
	hide()


func _make_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text_value: String, color: Color) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(155, 43)
	button.add_theme_font_size_override("font_size", 17)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", style)
	return button


func open_puzzle(puzzle_manager: RefCounted, new_id: String) -> void:
	manager = puzzle_manager
	puzzle_id = new_id
	puzzle = manager.get_puzzle(new_id)
	if puzzle.is_empty():
		return
	answer = manager.get_draft(new_id)
	hint_stage = 0
	title_label.text = String(puzzle.get("title", "Terminal"))
	objective_label.text = String(puzzle.get("objective", ""))
	concept_label.text = "CONCEITO  /  " + String(puzzle.get("concept", ""))
	for child in fields_box.get_children():
		fields_box.remove_child(child)
		child.queue_free()
	for field in puzzle.get("fields", []):
		var key := String(field.get("key", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		fields_box.add_child(row)
		var label := _make_label(18, Color("d5e4f3"))
		label.text = String(field.get("label", key))
		label.custom_minimum_size.x = 145
		row.add_child(label)
		var choice := OptionButton.new()
		choice.custom_minimum_size = Vector2(270, 34)
		choice.add_theme_font_size_override("font_size", 17)
		var selected_index := 0
		var options: Array = field.get("options", [])
		for index in range(options.size()):
			choice.add_item(String(options[index]))
			if String(options[index]) == String(answer.get(key, "")):
				selected_index = index
		choice.select(selected_index)
		choice.item_selected.connect(_on_option_selected.bind(key, choice))
		row.add_child(choice)
	var summaries: Array[String] = []
	for test_case in puzzle.get("cases", []):
		summaries.append(_case_summary(test_case))
	cases_label.text = "CASOS DE TESTE  /  " + "   •   ".join(summaries)
	result_label.text = "Altere os fragmentos e execute os testes. Erros não custam vida."
	hint_label.text = ""
	execute_button.disabled = false
	hint_button.visible = int(manager.attempts.get(puzzle_id, 0)) > 0
	continue_button.hide()
	_update_code_preview()
	show()


func _case_summary(test_case: Dictionary) -> String:
	var state := ""
	if test_case.has("celulas"):
		state = "%d células" % int(test_case.celulas)
	elif test_case.has("energia"):
		state = "escudo %s + %d energia" % ["ligado" if bool(test_case.escudo_ativo) else "desligado", int(test_case.energia)]
	elif test_case.has("sensor_ativo"):
		state = "sensor %s" % ("ativo" if bool(test_case.sensor_ativo) else "inativo")
	else:
		state = "escudo %s" % ("ligado" if bool(test_case.escudo_ativo) else "desligado")
	return state + (" → ativa" if bool(test_case.get("expected", false)) else " → não ativa")


func _on_option_selected(index: int, key: String, choice: OptionButton) -> void:
	answer[key] = choice.get_item_text(index)
	manager.save_draft(puzzle_id, answer)
	_update_code_preview()


func _update_code_preview() -> void:
	var preview := String(puzzle.get("template", ""))
	for key in answer:
		preview = preview.replace("{" + String(key) + "}", String(answer[key]))
	code_label.text = preview


func _on_execute() -> void:
	var result: Dictionary = manager.submit(puzzle_id, answer)
	if result.passed:
		result_label.add_theme_color_override("font_color", Color("8cf4d4"))
		result_label.text = "✓ Todos os casos passaram. A mudança no mundo foi aplicada!"
		execute_button.disabled = true
		hint_button.hide()
		continue_button.show()
		completed.emit(String(puzzle.get("action", "")))
	else:
		result_label.add_theme_color_override("font_color", Color("ffc59b"))
		result_label.text = "✕ Um caso falhou: " + String(result.get("feedback", "")) + "\nAjuste a condição e tente outra vez."
		hint_button.show()
		failed.emit()


func _on_hint() -> void:
	var hints: Array = puzzle.get("hints", [])
	if hints.is_empty():
		return
	hint_label.text = "DICA %d  /  %s" % [hint_stage + 1, String(hints[mini(hint_stage, hints.size() - 1)])]
	hint_stage = mini(hint_stage + 1, hints.size() - 1)


func close() -> void:
	if not visible:
		return
	manager.save_draft(puzzle_id, answer)
	hide()
	closed.emit()
