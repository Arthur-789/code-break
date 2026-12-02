extends Node2D

const Level = preload("res://scripts/level_01.gd")
const Player = preload("res://scripts/player_controller.gd")
const Boss = preload("res://scripts/boss_controller.gd")
const PuzzleManager = preload("res://scripts/puzzle_manager.gd")
const PuzzleUI = preload("res://scripts/puzzle_ui.gd")
const Dispatcher = preload("res://scripts/world_action_dispatcher.gd")

var level: Node2D
var player: CharacterBody2D
var boss: Node2D
var puzzle_manager: RefCounted
var puzzle_ui: Control
var hud_layer: CanvasLayer
var health_label: Label
var energy_label: Label
var objective_label: Label
var prompt_label: Label
var status_label: Label
var boss_label: Label
var menu_overlay: Control
var pause_overlay: Control
var victory_overlay: Control
var sounds: Dictionary = {}
var music_player: AudioStreamPlayer
var music_mode := ""

var game_started := false
var terminal_open := false
var paused_by_player := false
var checkpoint := Level.SPAWN_POINT
var checkpoint_reached := false
var status_time := 0.0


func _ready() -> void:
	level = Level.new()
	add_child(level)
	boss = Boss.new()
	boss.position = Level.BOSS_POSITION
	add_child(boss)
	player = Player.new()
	player.position = checkpoint
	add_child(player)
	boss.player = player
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)
	boss.segment_removed.connect(_on_boss_segment_removed)
	boss.defeated.connect(_on_boss_defeated)
	var camera := Camera2D.new()
	camera.name = "Camera2D"
	camera.enabled = true
	camera.limit_left = 0
	camera.limit_right = int(Level.WORLD_WIDTH)
	camera.limit_top = 0
	camera.limit_bottom = 720
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	player.add_child(camera)
	puzzle_manager = PuzzleManager.new()
	_build_ui()
	_build_audio()
	_update_hud()


func _build_ui() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	health_label = _hud_label(Vector2(28, 22), Vector2(270, 38), 24, Color("9aece3"))
	root.add_child(health_label)
	energy_label = _hud_label(Vector2(28, 61), Vector2(290, 27), 17, Color("f6ca8e"))
	root.add_child(energy_label)
	objective_label = _hud_label(Vector2(355, 25), Vector2(760, 32), 19, Color("f4e9c4"))
	root.add_child(objective_label)
	boss_label = _hud_label(Vector2(980, 65), Vector2(280, 60), 20, Color("ff9eae"))
	root.add_child(boss_label)
	prompt_label = _hud_label(Vector2(310, 648), Vector2(660, 40), 22, Color("f7f1d8"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt_label)
	status_label = _hud_label(Vector2(205, 92), Vector2(870, 45), 20, Color("a7f1dd"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(status_label)
	puzzle_ui = PuzzleUI.new()
	puzzle_ui.completed.connect(_on_puzzle_completed)
	puzzle_ui.failed.connect(_on_puzzle_failed)
	puzzle_ui.closed.connect(_on_terminal_closed)
	hud_layer.add_child(puzzle_ui)
	menu_overlay = _make_overlay("CODE//BREAK", "Um mundo corrompido. Um código para reescrevê-lo.\n\nA / D ou setas: mover     ESPAÇO: pular     E: interagir     ESC: pausar\n\nResolva três fases básicas e depois enfrente o Guardião do Firewall.", "INICIAR", _start_game)
	hud_layer.add_child(menu_overlay)
	pause_overlay = _make_overlay("PAUSADO", "Sua tentativa no terminal fica preservada.\nVolte ao setor quando estiver pronto.", "CONTINUAR", _resume_game)
	hud_layer.add_child(pause_overlay)
	pause_overlay.hide()
	victory_overlay = _make_overlay("SETOR RESTAURADO", "PATCH religou o núcleo da Malha.\n\nVocê praticou variáveis, condicionais e loops; restaurou a ponte, desligou a armadilha e venceu o Guardião.", "JOGAR NOVAMENTE", _restart_game)
	hud_layer.add_child(victory_overlay)
	victory_overlay.hide()


func _build_audio() -> void:
	for cue in ["terminal", "success", "error", "damage", "boss_hit", "victory"]:
		var player_node := AudioStreamPlayer.new()
		player_node.stream = load("res://audio/" + cue + ".wav")
		player_node.volume_db = -7.0
		add_child(player_node)
		sounds[cue] = player_node
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -13.0
	music_player.finished.connect(_on_music_finished)
	add_child(music_player)


func _play_sound(cue: String) -> void:
	if sounds.has(cue):
		var sound: AudioStreamPlayer = sounds[cue]
		sound.play()


func _switch_music(mode: String) -> void:
	if music_mode == mode and music_player.playing:
		return
	music_mode = mode
	music_player.stop()
	music_player.stream = load("res://audio/" + mode + ".wav")
	music_player.play()


func _on_music_finished() -> void:
	if game_started and not music_mode.is_empty():
		music_player.play()


func _hud_label(pos: Vector2, dimensions: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = dimensions
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("020918"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _make_overlay(heading: String, description: String, button_text: String, callback: Callable) -> Control:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var background := ColorRect.new()
	background.color = Color("081326")
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(background)
	var stripe := ColorRect.new()
	stripe.color = Color("52d5cf")
	stripe.position = Vector2(270, 158)
	stripe.size = Vector2(740, 5)
	overlay.add_child(stripe)
	var title := _hud_label(Vector2(270, 185), Vector2(740, 80), 58, Color("76eee4"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.text = heading
	overlay.add_child(title)
	var copy := _hud_label(Vector2(260, 290), Vector2(760, 210), 21, Color("d6e8ed"))
	copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	copy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.text = description
	overlay.add_child(copy)
	var button := Button.new()
	button.position = Vector2(480, 548)
	button.size = Vector2(320, 55)
	button.text = button_text
	button.add_theme_font_size_override("font_size", 24)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("247b83")
	style.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(callback)
	overlay.add_child(button)
	return overlay


func _start_game() -> void:
	game_started = true
	menu_overlay.hide()
	player.enabled = true
	_switch_music("explore")
	_show_status("Fase 01: encontre o terminal de variáveis.", 4.0)
	_update_hud()


func _restart_game() -> void:
	puzzle_manager = PuzzleManager.new()
	for tutorial_id in ["t01_variaveis", "t02_condicionais", "t03_loops"]:
		level.set_tutorial_complete(tutorial_id, false)
	level.set_bridge_active(false)
	level.set_lasers_active(true)
	level.set_portal_active(false)
	boss.reset_encounter()
	checkpoint = Level.SPAWN_POINT
	checkpoint_reached = false
	player.restore_at(checkpoint)
	victory_overlay.hide()
	game_started = true
	_switch_music("explore")
	_show_status("Setor reiniciado. Comece pelas variáveis.", 3.0)
	_update_hud()


func _process(delta: float) -> void:
	if status_time > 0.0:
		status_time -= delta
		if status_time <= 0.0:
			status_label.text = ""
	if not game_started or terminal_open or paused_by_player or victory_overlay.visible:
		return
	if player.global_position.y > Level.FALL_LIMIT_Y and player.enabled:
		player.enabled = false
		_on_player_died()
		return
	if level.lasers_active and Level.LASER_ZONE.has_point(player.global_position):
		player.take_damage()
	for drone_pos in level.get_drone_positions():
		if player.global_position.distance_to(drone_pos) < 29.0:
			player.take_damage()
	if not checkpoint_reached and player.global_position.x >= Level.CHECKPOINT_X:
		checkpoint_reached = true
		checkpoint = Level.CHECKPOINT_SPAWN
		_show_status("Checkpoint ativado antes da arena.", 3.0)
	if player.global_position.x >= Level.ARENA_X and boss.state == Boss.State.IDLE:
		boss.enter_arena()
		_switch_music("boss")
		_show_status("O Guardião do Firewall despertou. Ache o terminal!", 3.5)
	if boss.state == Boss.State.DEFEATED and player.global_position.x >= Level.PORTAL_X:
		_show_victory()
	var terminal := _nearest_terminal()
	prompt_label.text = "[E] ACESSAR TERMINAL" if not terminal.is_empty() else ""
	if boss.state == Boss.State.DEFEATED and player.global_position.x >= Level.PORTAL_HINT_X:
		prompt_label.text = "Avance até o portal para restaurar o setor  →"
	_update_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if terminal_open:
			puzzle_ui.close()
		elif paused_by_player:
			_resume_game()
		elif game_started and not victory_overlay.visible:
			_pause_game()
		get_viewport().set_input_as_handled()
		return
	if not game_started or terminal_open or paused_by_player or victory_overlay.visible:
		return
	if event.physical_keycode == KEY_SPACE:
		player.queue_jump()
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_E:
		var terminal := _nearest_terminal()
		if not terminal.is_empty():
			_open_terminal(terminal)
			get_viewport().set_input_as_handled()


func _nearest_terminal() -> String:
	var tutorial_order := ["t01_variaveis", "t02_condicionais", "t03_loops"]
	for index in range(tutorial_order.size()):
		var tutorial_id: String = tutorial_order[index]
		if index > 0 and not bool(level.tutorial_complete[tutorial_order[index - 1]]):
			break
		if not bool(level.tutorial_complete[tutorial_id]) and player.global_position.distance_to(Level.TERMINAL_POSITIONS[tutorial_id]) < 78.0:
			return tutorial_id
	if bool(level.tutorial_complete["t03_loops"]) and not level.bridge_active and player.global_position.distance_to(Level.TERMINAL_POSITIONS["p01_ponte"]) < 88.0:
		return "p01_ponte"
	if level.lasers_active and player.global_position.distance_to(Level.TERMINAL_POSITIONS["p02_lasers"]) < 88.0:
		return "p02_lasers"
	if boss.state == Boss.State.PROTECTED and player.global_position.distance_to(Level.TERMINAL_POSITIONS["boss"]) < 95.0:
		return "p03_escudo" if boss.round_index == 0 else "p03_nucleo"
	return ""


func _open_terminal(puzzle_id: String) -> void:
	if puzzle_id.begins_with("p03") and not boss.begin_edit():
		return
	terminal_open = true
	player.enabled = false
	boss.combat_paused = true
	_play_sound("terminal")
	prompt_label.text = ""
	puzzle_ui.open_puzzle(puzzle_manager, puzzle_id)


func _on_puzzle_completed(action: String) -> void:
	if not Dispatcher.dispatch(action, level, boss):
		push_error("Could not dispatch puzzle action: " + action)
		return
	_play_sound("success")
	match action:
		"etapa_variaveis":
			_show_status("Variável corrigida. A primeira passagem abriu!", 4.0)
		"etapa_condicionais":
			_show_status("Condição aprovada. A segunda passagem abriu!", 4.0)
		"etapa_loops":
			_show_status("Loop aprovado. Continue até a ponte!", 4.0)
		"ponte_ativada":
			_show_status("A ponte se materializou!", 4.0)
		"lasers_desligados":
			_show_status("Os lasers pararam. Caminho liberado!", 4.0)
		"escudo_removido":
			_show_status("Escudo rompido! Um segmento do Guardião caiu.", 4.0)
	_update_hud()


func _on_puzzle_failed() -> void:
	_play_sound("error")


func _on_terminal_closed() -> void:
	terminal_open = false
	player.enabled = true
	boss.combat_paused = false
	boss.cancel_edit()
	_update_hud()


func _pause_game() -> void:
	paused_by_player = true
	player.enabled = false
	boss.combat_paused = true
	pause_overlay.show()


func _resume_game() -> void:
	paused_by_player = false
	player.enabled = true
	boss.combat_paused = false
	pause_overlay.hide()


func _on_player_hurt(health_left: int) -> void:
	_play_sound("damage")
	if health_left > 0:
		_show_status("PATCH sofreu dano. Vida restante: %d" % health_left, 2.0)
	_update_hud()


func _on_player_died() -> void:
	player.enabled = false
	terminal_open = false
	boss.reset_encounter()
	puzzle_manager.clear_boss_progress()
	_switch_music("explore")
	_show_status("PATCH caiu. Reiniciando no checkpoint...", 2.0)
	get_tree().create_timer(0.7).timeout.connect(_respawn)


func _respawn() -> void:
	player.restore_at(checkpoint)
	_update_hud()


func _on_boss_segment_removed(_remaining: int) -> void:
	_play_sound("boss_hit")
	_update_hud()


func _on_boss_defeated() -> void:
	level.set_portal_active(true)
	_play_sound("victory")
	_switch_music("explore")
	_show_status("Guardião derrotado! Avance até o portal à direita.", 6.0)
	_update_hud()


func _show_victory() -> void:
	player.enabled = false
	game_started = false
	prompt_label.text = ""
	victory_overlay.show()


func _show_status(message: String, seconds: float) -> void:
	status_label.text = message
	status_time = seconds


func _update_hud() -> void:
	health_label.text = "PATCH  /  VIDA %d / 3" % player.health
	energy_label.text = "ENERGIA  /  %d CÉLULAS" % Level.ENERGY_CELLS
	energy_label.visible = bool(level.tutorial_complete["t03_loops"]) and (not level.bridge_active or (boss.state != Boss.State.IDLE and boss.state != Boss.State.DEFEATED))
	if not bool(level.tutorial_complete["t01_variaveis"]):
		objective_label.text = "FASE 01 / VARIÁVEIS · atribua carga"
	elif not bool(level.tutorial_complete["t02_condicionais"]):
		objective_label.text = "FASE 02 / CONDICIONAIS · abra a passagem"
	elif not bool(level.tutorial_complete["t03_loops"]):
		objective_label.text = "FASE 03 / LOOPS · repita a carga"
	elif not level.bridge_active:
		objective_label.text = "OBJETIVO  /  Restaure a ponte"
	elif level.lasers_active:
		objective_label.text = "OBJETIVO  /  Desligue os lasers"
	elif boss.state == Boss.State.DEFEATED:
		objective_label.text = "OBJETIVO  /  Alcance o portal"
	else:
		objective_label.text = "OBJETIVO  /  Enfrente o Guardião"
	boss_label.text = _boss_status_text()
	match boss.state:
		Boss.State.VULNERABLE:
			boss_label.add_theme_color_override("font_color", Color("8af9ef"))
		Boss.State.EDITING:
			boss_label.add_theme_color_override("font_color", Color("f6ca8e"))
		_:
			boss_label.add_theme_color_override("font_color", Color("ff9eae"))


## Text and symbols, not only colour, tell the player the boss state (GDD v0.1 §26).
func _boss_status_text() -> String:
	if boss.state == Boss.State.IDLE or boss.state == Boss.State.DEFEATED:
		return ""
	var bar := ""
	for index in range(Boss.MAX_SEGMENTS):
		bar += "■ " if index < boss.segments else "□ "
	var shield := "ESCUDO ATIVO"
	match boss.state:
		Boss.State.EDITING:
			shield = "COMBATE PAUSADO"
		Boss.State.VULNERABLE:
			shield = "VULNERÁVEL!"
	return "GUARDIÃO  %s\n%s" % [bar.strip_edges(), shield]
