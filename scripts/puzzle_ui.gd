extends Control

const CodeRunner = preload("res://scripts/code_runner.gd")

signal completed(action: String)
signal failed
signal closed

var manager: RefCounted
var puzzle_id := ""
var puzzle: Dictionary = {}
var answer: Dictionary = {}
var hint_stage := 0
var guided_kind := "fields"

var title_label: Label
var objective_label: Label
var concept_label: Label
var code_label: Label
var guided_box: VBoxContainer
var fields_box: VBoxContainer
var mode_guided_button: Button
var mode_code_button: Button
var code_box: VBoxContainer
var language_choice: OptionButton
var code_context_label: Label
var code_edit: TextEdit
var code_mode := false
var language := "Python"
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
	panel.position = Vector2(150, 20)
	panel.size = Vector2(980, 680)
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
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	margin.add_child(stack)
	title_label = _make_label(30, Color("75eee4"))
	stack.add_child(title_label)
	objective_label = _make_label(20, Color("f0f6ff"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size.x = 850
	stack.add_child(objective_label)
	concept_label = _make_label(16, Color("a5b7d1"))
	stack.add_child(concept_label)
	var modes := HBoxContainer.new()
	stack.add_child(modes)
	mode_guided_button = _make_button("FRAGMENTOS", Color("287d86"))
	mode_guided_button.pressed.connect(_set_guided_mode)
	modes.add_child(mode_guided_button)
	mode_code_button = _make_button("ESCREVER CÓDIGO", Color("43536e"))
	mode_code_button.pressed.connect(_set_code_mode)
	modes.add_child(mode_code_button)
	guided_box = VBoxContainer.new()
	stack.add_child(guided_box)
	var code_panel := PanelContainer.new()
	var code_style := StyleBoxFlat.new()
	code_style.bg_color = Color("081225")
	code_style.set_corner_radius_all(6)
	code_panel.add_theme_stylebox_override("panel", code_style)
	code_panel.custom_minimum_size.y = 88
	guided_box.add_child(code_panel)
	var code_margin := MarginContainer.new()
	code_margin.add_theme_constant_override("margin_left", 18)
	code_margin.add_theme_constant_override("margin_top", 12)
	code_panel.add_child(code_margin)
	code_label = _make_label(23, Color("dcf8f3"))
	code_margin.add_child(code_label)
	fields_box = VBoxContainer.new()
	fields_box.add_theme_constant_override("separation", 7)
	guided_box.add_child(fields_box)
	code_box = VBoxContainer.new()
	code_box.add_theme_constant_override("separation", 5)
	stack.add_child(code_box)
	language_choice = OptionButton.new()
	language_choice.custom_minimum_size = Vector2(230, 34)
	for name in ["Python", "JavaScript", "C", "Java"]:
		language_choice.add_item(name)
	language_choice.item_selected.connect(_on_language_selected)
	code_box.add_child(language_choice)
	code_context_label = _make_label(16, Color("a7c4d5"))
	code_context_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	code_context_label.custom_minimum_size.x = 850
	code_box.add_child(code_context_label)
	code_edit = TextEdit.new()
	code_edit.custom_minimum_size.y = 105
	code_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	code_edit.add_theme_font_size_override("font_size", 19)
	code_edit.text_changed.connect(_on_code_changed)
	code_box.add_child(code_edit)
	cases_label = _make_label(15, Color("a7c4d5"))
	cases_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cases_label.custom_minimum_size.x = 850
	cases_label.custom_minimum_size.y = 48
	stack.add_child(cases_label)
	result_label = _make_label(17, Color("e6bd87"))
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.custom_minimum_size.x = 850
	result_label.custom_minimum_size.y = 40
	stack.add_child(result_label)
	hint_label = _make_label(16, Color("bde8da"))
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.custom_minimum_size.x = 850
	hint_label.custom_minimum_size.y = 28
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
	code_mode = false
	hint_stage = 0
	title_label.text = String(puzzle.get("title", "Terminal"))
	objective_label.text = String(puzzle.get("objective", ""))
	concept_label.text = "CONCEITO  /  " + String(puzzle.get("concept", ""))
	code_context_label.text = String(puzzle.get("code_context", "Escreva somente a expressão que falta na condição."))
	language_choice.select(["Python", "JavaScript", "C", "Java"].find(language))
	code_edit.text = manager.get_code_draft(puzzle_id, language)
	guided_kind = String(puzzle.get("guided_mode", "fields"))
	mode_guided_button.text = {"debug": "DEPURAR", "blocks": "BLOCOS"}.get(guided_kind, "FRAGMENTOS")
	mode_code_button.visible = String(puzzle.get("code_kind", "condition")) != "none"
	_clear_fields()
	match guided_kind:
		"debug":
			if not answer.has("line"):
				answer = {"line": -1}
			_build_debug_rows()
		"blocks":
			if not answer.has("order"):
				answer = {"order": range(puzzle.get("blocks", []).size())}
			_build_block_rows()
		_:
			_build_field_rows()
	var summaries: Array[String] = []
	for test_case in puzzle.get("cases", []):
		summaries.append(_case_summary(test_case))
	cases_label.text = "CASOS DE TESTE  /  " + "   •   ".join(summaries)
	result_label.text = "Execute os testes; erros não custam vida."
	hint_label.text = ""
	execute_button.disabled = false
	hint_button.visible = int(manager.attempts.get(puzzle_id, 0)) > 0
	continue_button.hide()
	_update_code_preview()
	_set_guided_mode()
	show()
	_focus_first()


func _clear_fields() -> void:
	for child in fields_box.get_children():
		fields_box.remove_child(child)
		child.queue_free()


func _build_field_rows() -> void:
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


## Debug mode: pick the faulty line, then the replacement offered for that line.
func _build_debug_rows() -> void:
	_clear_fields()
	var program: Array = puzzle.get("program", [])
	var selected := int(answer.get("line", -1))
	var lines := HBoxContainer.new()
	lines.add_theme_constant_override("separation", 8)
	fields_box.add_child(lines)
	var caption := _make_label(18, Color("d5e4f3"))
	caption.text = "Linha com defeito"
	caption.custom_minimum_size.x = 160
	lines.add_child(caption)
	for index in range(program.size()):
		var line_button := _make_button("LINHA %d" % (index + 1), Color("43536e"))
		line_button.custom_minimum_size = Vector2(100, 36)
		if index == selected:
			line_button.text = "▶ LINHA %d" % (index + 1)
			line_button.add_theme_color_override("font_color", Color("8cf4d4"))
		line_button.pressed.connect(_on_debug_line.bind(index))
		lines.add_child(line_button)
	if selected >= 0 and selected < program.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		fields_box.add_child(row)
		var label := _make_label(18, Color("d5e4f3"))
		label.text = "Trocar por"
		label.custom_minimum_size.x = 160
		row.add_child(label)
		var choice := OptionButton.new()
		choice.custom_minimum_size = Vector2(560, 34)
		choice.add_theme_font_size_override("font_size", 17)
		var options: Array = program[selected].get("options", [])
		var selected_index := 0
		for index in range(options.size()):
			choice.add_item(String(options[index]).strip_edges())
			if String(options[index]) == String(answer.get("text", "")):
				selected_index = index
		choice.select(selected_index)
		choice.item_selected.connect(_on_debug_text_selected.bind(options))
		row.add_child(choice)


func _on_debug_line(index: int) -> void:
	var program: Array = puzzle.get("program", [])
	answer = {"line": index, "text": String(program[index].get("text", ""))}
	manager.save_draft(puzzle_id, answer)
	_build_debug_rows()
	_update_code_preview()
	for child in fields_box.get_child(0).get_children():
		if child is Button and String(child.text).begins_with("▶"):
			child.grab_focus()


func _on_debug_text_selected(index: int, options: Array) -> void:
	answer["text"] = String(options[index])
	manager.save_draft(puzzle_id, answer)
	_update_code_preview()


## Blocks mode: reorder the blocks with up/down buttons (keyboard friendly).
func _build_block_rows(focus_position := -1, focus_direction := 0) -> void:
	_clear_fields()
	var blocks: Array = puzzle.get("blocks", [])
	var order: Array = answer.get("order", [])
	for position in range(order.size()):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		fields_box.add_child(row)
		var up := _make_button("▲", Color("43536e"))
		up.custom_minimum_size = Vector2(52, 34)
		up.disabled = position == 0
		up.pressed.connect(_move_block.bind(position, -1))
		row.add_child(up)
		var down := _make_button("▼", Color("43536e"))
		down.custom_minimum_size = Vector2(52, 34)
		down.disabled = position == order.size() - 1
		down.pressed.connect(_move_block.bind(position, 1))
		row.add_child(down)
		var label := _make_label(19, Color("d5e4f3"))
		label.text = "%d.  %s" % [position + 1, String(blocks[int(order[position])].get("text", ""))]
		row.add_child(label)
		if position == focus_position:
			(down if focus_direction > 0 else up).call_deferred("grab_focus")


func _move_block(position: int, direction: int) -> void:
	var order: Array = answer.get("order", []).duplicate()
	var target := position + direction
	if target < 0 or target >= order.size():
		return
	var moved: Variant = order[position]
	order[position] = order[target]
	order[target] = moved
	answer = {"order": order}
	manager.save_draft(puzzle_id, answer)
	_build_block_rows(target, direction)
	_update_code_preview()


func _guided_instruction() -> String:
	match guided_kind:
		"debug":
			return "Escolha a linha com defeito e a correção, depois execute os casos de teste."
		"blocks":
			return "Reordene os blocos com ▲ e ▼ e execute os casos de teste."
	return "Escolha os fragmentos e execute os casos de teste."


func _focus_first() -> void:
	for node in fields_box.find_children("*", "BaseButton", true, false):
		if not node.disabled:
			node.grab_focus()
			return
	execute_button.grab_focus()


func _case_summary(test_case: Dictionary) -> String:
	var state := ""
	if test_case.has("lasers"):
		state = "grade de %d lasers" % test_case.lasers.size()
	elif test_case.has("padrao"):
		state = "passo i = %d" % int(test_case.get("i", 0))
	elif test_case.has("n"):
		state = "n = %d" % int(test_case.n)
	elif test_case.has("ativo") and test_case.has("limite"):
		state = "%s, limite %d" % ["ativo" if bool(test_case.ativo) else "desativado", int(test_case.limite)]
	elif test_case.has("vidas"):
		state = "%d vidas" % int(test_case.vidas)
	elif test_case.has("limite"):
		state = "limite %d" % int(test_case.limite)
	elif test_case.has("energia") and not test_case.has("escudo_ativo"):
		state = "energia %d" % int(test_case.energia)
	elif test_case.has("celulas"):
		state = "%d células" % int(test_case.celulas)
	elif test_case.has("energia"):
		state = "escudo %s + %d energia" % ["ligado" if bool(test_case.escudo_ativo) else "desligado", int(test_case.energia)]
	elif test_case.has("sensor_ativo"):
		state = "sensor %s" % ("ativo" if bool(test_case.sensor_ativo) else "inativo")
	elif test_case.has("sensor_ve_patch"):
		state = "sensor %s PATCH" % ("vê" if bool(test_case.sensor_ve_patch) else "não vê")
	elif test_case.has("corrupcao"):
		state = "corrupção %d" % int(test_case.corrupcao)
	elif test_case.has("escudo_ativo"):
		state = "escudo %s" % ("ligado" if bool(test_case.escudo_ativo) else "desligado")
	var expected: Variant = test_case.get("expected", false)
	if typeof(expected) == TYPE_ARRAY or typeof(expected) == TYPE_STRING:
		return state + " → " + CodeRunner.display(expected)
	if typeof(expected) == TYPE_INT or typeof(expected) == TYPE_FLOAT:
		return state + " → %d" % int(expected)
	return state + (" → ativa" if bool(expected) else " → não ativa")


func _set_guided_mode() -> void:
	code_mode = false
	guided_box.show()
	code_box.hide()
	_paint_mode_button(mode_guided_button, true)
	_paint_mode_button(mode_code_button, false)
	result_label.text = _guided_instruction()


func _set_code_mode() -> void:
	code_mode = true
	guided_box.hide()
	code_box.show()
	_paint_mode_button(mode_guided_button, false)
	_paint_mode_button(mode_code_button, true)
	result_label.text = "Escreva o trecho na linguagem escolhida e execute os casos de teste."
	code_edit.grab_focus()


func _paint_mode_button(button: Button, active: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("287d86") if active else Color("293650")
	style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_color_override("font_color", Color("f4ffff") if active else Color("bdccdf"))


func _on_language_selected(index: int) -> void:
	manager.save_code_draft(puzzle_id, language, code_edit.text)
	language = language_choice.get_item_text(index)
	code_edit.text = manager.get_code_draft(puzzle_id, language)


func _on_code_changed() -> void:
	if manager != null and not puzzle_id.is_empty():
		manager.save_code_draft(puzzle_id, language, code_edit.text)


func _on_option_selected(index: int, key: String, choice: OptionButton) -> void:
	answer[key] = choice.get_item_text(index)
	manager.save_draft(puzzle_id, answer)
	_update_code_preview()


func _update_code_preview() -> void:
	match guided_kind:
		"debug":
			var lines: Array[String] = []
			var selected := int(answer.get("line", -1))
			var program: Array = puzzle.get("program", [])
			for index in range(program.size()):
				var text := String(answer.get("text", "")) if index == selected else String(program[index].get("text", ""))
				lines.append("%s %d  %s" % ["▶" if index == selected else " ", index + 1, text])
			code_label.text = "\n".join(lines)
		"blocks":
			var blocks: Array = puzzle.get("blocks", [])
			var steps: Array[String] = []
			for block_index in answer.get("order", []):
				steps.append("    " + String(blocks[int(block_index)].get("text", "")))
			code_label.text = "repetir:\n" + "\n".join(steps)
		_:
			var preview := String(puzzle.get("template", ""))
			for key in answer:
				preview = preview.replace("{" + String(key) + "}", String(answer[key]))
			code_label.text = preview


func _on_execute() -> void:
	var result: Dictionary = manager.submit_code(puzzle_id, language, code_edit.text) if code_mode else manager.submit(puzzle_id, answer)
	if not result.get("results", []).is_empty():
		var case_results: Array[String] = []
		for index in range(result.results.size()):
			var case_result: Dictionary = result.results[index]
			case_results.append(("✓ " if bool(case_result.passed) else "✕ ") + _case_summary(puzzle.cases[index]) + " (obtido: " + CodeRunner.display(case_result.actual) + ")")
		cases_label.text = "TESTES  /  " + "   •   ".join(case_results)
	if result.passed:
		result_label.add_theme_color_override("font_color", Color("8cf4d4"))
		result_label.text = "✓ Todos os casos passaram. A mudança no mundo foi aplicada!"
		execute_button.disabled = true
		hint_button.hide()
		continue_button.show()
		completed.emit(String(puzzle.get("action", "")))
	else:
		result_label.add_theme_color_override("font_color", Color("ffc59b"))
		result_label.text = "✕ " + String(result.get("feedback", "")) + "\nAjuste o trecho e tente outra vez."
		hint_button.show()
		failed.emit()


func _on_hint() -> void:
	var hints: Array = puzzle.get("hints", [])
	if hints.is_empty():
		return
	hint_label.text = "DICA %d  /  %s" % [hint_stage + 1, String(hints[mini(hint_stage, hints.size() - 1)])]
	if code_mode and hint_stage >= hints.size() - 1:
		hint_label.text += "  Exemplo: " + String(puzzle.get("code_examples", {}).get(language, ""))
	hint_stage = mini(hint_stage + 1, hints.size() - 1)


func close() -> void:
	if not visible:
		return
	manager.save_draft(puzzle_id, answer)
	manager.save_code_draft(puzzle_id, language, code_edit.text)
	hide()
	closed.emit()
