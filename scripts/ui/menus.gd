extends Control

## Title, pause (with options) and victory screens (GDD v1.0 §10.2, §14).

signal start_requested
signal resume_requested
signal restart_room_requested
signal restart_game_requested

var title_overlay: Control
var pause_overlay: Control
var victory_overlay: Control
var difficulty_button: Button
var text_button: Button
var shake_button: Button
var title_difficulty_button: Button


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_overlay = _overlay("CODE//BREAK", "Um mundo corrompido. Um código para reescrevê-lo.\n\nA / D: mover   ESPAÇO: pular   J: pulso   K / SHIFT: dash   E: terminal   ESC: pausar\n\nSetor 01 · Inicialização")
	var title_buttons := _button_column(title_overlay, 520)
	var start_button := _add_button(title_buttons, "INICIAR", func(): start_requested.emit())
	title_difficulty_button = _add_button(title_buttons, "", _cycle_difficulty)
	pause_overlay = _overlay("PAUSADO", "Sua tentativa no terminal fica preservada.")
	var pause_buttons := _button_column(pause_overlay, 380)
	var resume_button := _add_button(pause_buttons, "CONTINUAR", func(): resume_requested.emit())
	difficulty_button = _add_button(pause_buttons, "", _cycle_difficulty)
	text_button = _add_button(pause_buttons, "", func(): GameState.cycle_text_scale())
	shake_button = _add_button(pause_buttons, "", func(): GameState.toggle_screen_shake())
	_add_button(pause_buttons, "REINICIAR SALA", func(): restart_room_requested.emit())
	victory_overlay = _overlay("SETOR 01 RESTAURADO", "PATCH religou o núcleo do Setor 01.\n\nVocê usou variáveis, comparações, negação, E e OU, reprogramou inimigos e venceu o Guardião do Firewall.")
	var victory_buttons := _button_column(victory_overlay, 540)
	var again_button := _add_button(victory_buttons, "JOGAR NOVAMENTE", func(): restart_game_requested.emit())
	pause_overlay.hide()
	victory_overlay.hide()
	_focus_when_shown(title_overlay, start_button)
	_focus_when_shown(pause_overlay, resume_button)
	_focus_when_shown(victory_overlay, again_button)
	start_button.call_deferred("grab_focus")
	GameState.settings_changed.connect(_refresh_labels)
	_refresh_labels()


## Keyboard players can confirm with Enter/Space as soon as an overlay appears.
func _focus_when_shown(overlay: Control, button: Button) -> void:
	overlay.visibility_changed.connect(func():
		if overlay.is_visible_in_tree():
			button.grab_focus())


func _cycle_difficulty() -> void:
	GameState.set_difficulty("assistido" if GameState.difficulty == "normal" else "normal")


func _refresh_labels() -> void:
	var difficulty := "DIFICULDADE: %s" % ("ASSISTIDO" if GameState.difficulty == "assistido" else "NORMAL")
	difficulty_button.text = difficulty
	title_difficulty_button.text = difficulty
	text_button.text = "TEXTO DO HUD: %d%%" % int(round(GameState.text_scale * 100.0))
	shake_button.text = "TREMOR DE TELA: %s" % ("LIGADO" if GameState.screen_shake else "DESLIGADO")


func _overlay(heading: String, description: String) -> Control:
	var overlay := Control.new()
	overlay.size = Vector2(1280, 720)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var background := ColorRect.new()
	background.color = Color("081326")
	background.size = Vector2(1280, 720)
	overlay.add_child(background)
	var stripe := ColorRect.new()
	stripe.color = Color("52d5cf")
	stripe.position = Vector2(270, 110)
	stripe.size = Vector2(740, 5)
	overlay.add_child(stripe)
	var title := _text(Vector2(270, 130), Vector2(740, 80), 54, Color("76eee4"))
	title.text = heading
	overlay.add_child(title)
	var copy := _text(Vector2(240, 225), Vector2(800, 140), 20, Color("d6e8ed"))
	copy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.text = description
	overlay.add_child(copy)
	return overlay


func _text(pos: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = dimensions
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button_column(overlay: Control, top: float) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.position = Vector2(460, top)
	column.size = Vector2(360, 0)
	column.add_theme_constant_override("separation", 10)
	overlay.add_child(column)
	return column


func _add_button(column: VBoxContainer, label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(360, 46)
	button.add_theme_font_size_override("font_size", 20)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("247b83") if column.get_child_count() == 0 else Color("2c3d58")
	style.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(callback)
	column.add_child(button)
	return button
