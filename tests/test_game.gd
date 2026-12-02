extends SceneTree

const Manager = preload("res://scripts/puzzle_manager.gd")
const Validator = preload("res://scripts/puzzle_validator.gd")
const CodeRunner = preload("res://scripts/code_runner.gd")
const MainScene = preload("res://scenes/main.tscn")

var failures: Array[String] = []
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var manager := Manager.new()
	_expect(manager.puzzles.size() == 7, "all seven puzzle configurations load")
	var correct := {
		"t01_variaveis": {"bonus": "2"},
		"t02_condicionais": {"operador": ">"},
		"t03_loops": {"fim": "<"},
		"p01_ponte": {"operador": ">=", "minimo": "3"},
		"p02_lasers": {"condicao": "not sensor_ativo"},
		"p03_escudo": {"condicao": "not escudo_ativo"},
		"p03_nucleo": {"condicao": "not escudo_ativo", "operador": ">=", "minimo": "3"},
	}
	var incorrect := {
		"t01_variaveis": {"bonus": "1"},
		"t02_condicionais": {"operador": ">="},
		"t03_loops": {"fim": "<="},
		"p01_ponte": {"operador": "==", "minimo": "3"},
		"p02_lasers": {"condicao": "sensor_ativo"},
		"p03_escudo": {"condicao": "escudo_ativo"},
		"p03_nucleo": {"condicao": "not escudo_ativo", "operador": ">", "minimo": "3"},
	}
	for puzzle_id in correct:
		var puzzle: Dictionary = manager.get_puzzle(puzzle_id)
		_expect(not Validator.validate(puzzle, incorrect[puzzle_id]).passed, puzzle_id + " rejects an incorrect condition")
		_expect(Validator.validate(puzzle, correct[puzzle_id]).passed, puzzle_id + " accepts the intended condition")
		_expect(not Validator.validate(puzzle, {"condicao": "System.exit()", "operador": "eval", "minimo": "0"}).passed, puzzle_id + " rejects arbitrary text")
	var snippets := {
		"t01_variaveis": {"Python": "carga = energia + 2", "JavaScript": "let carga = energia + 2;", "C": "int carga = energia + 2;", "Java": "int carga = energia + 2;"},
		"t02_condicionais": {"Python": "vidas > 0", "JavaScript": "vidas > 0", "C": "vidas > 0", "Java": "vidas > 0"},
		"t03_loops": {"Python": "for i in range(0, limite):", "JavaScript": "for (let i = 0; i < limite; i++) {", "C": "for (int i = 0; i < limite; i++) {", "Java": "for (int i = 0; i < limite; i++) {"},
		"p01_ponte": {"Python": "celulas >= 3", "JavaScript": "celulas >= 3", "C": "celulas >= 3", "Java": "celulas >= 3"},
		"p02_lasers": {"Python": "not sensor_ativo", "JavaScript": "!sensor_ativo", "C": "!sensor_ativo", "Java": "!sensor_ativo"},
		"p03_escudo": {"Python": "not escudo_ativo", "JavaScript": "!escudo_ativo", "C": "!escudo_ativo", "Java": "!escudo_ativo"},
		"p03_nucleo": {"Python": "not escudo_ativo and energia >= 3", "JavaScript": "!escudo_ativo && energia >= 3", "C": "!escudo_ativo && energia >= 3", "Java": "!escudo_ativo && energia >= 3"},
	}
	for puzzle_id in snippets:
		for language in snippets[puzzle_id]:
			_expect(CodeRunner.validate(manager.get_puzzle(puzzle_id), language, snippets[puzzle_id][language]).passed, puzzle_id + " accepts " + language + " snippet")
	_expect(not CodeRunner.validate(manager.get_puzzle("t01_variaveis"), "Java", "carga = energia + 2").passed, "Java requires its declaration and semicolon")
	_expect(not CodeRunner.validate(manager.get_puzzle("p02_lasers"), "Python", "!sensor_ativo").passed, "Python rejects another language's negation")
	_expect(not CodeRunner.validate(manager.get_puzzle("t03_loops"), "JavaScript", "for (let i = 0; i <= limite; i++) {").passed, "loop rejects off-by-one error")
	_expect(not CodeRunner.validate(manager.get_puzzle("p01_ponte"), "Python", "__import__('os').system('dir')").passed, "interpreter rejects arbitrary calls")
	var equivalents := {
		"t01_variaveis": {"Python": ["carga = 2 + energia", "carga=energia+2", "carga = (energia + 2)"], "JavaScript": ["let carga = 2 + energia;", "const carga = energia + 2;", "let carga = energia + 2"], "C": ["int carga = 2 + energia;"], "Java": ["int carga = 2+energia;"]},
		"t02_condicionais": {"Python": ["0 < vidas", "(vidas > 0)", "vidas >= 1"], "JavaScript": ["0 < vidas", "((vidas > 0))"], "C": ["1 <= vidas"], "Java": ["vidas>0"]},
		"t03_loops": {"Python": ["for i in range(limite):", "for i in range( 0 , limite ):"], "JavaScript": ["for (let i = 0; i < limite; ++i) {", "for (var i = 0; i < limite; i += 1) {", "for (let i = 0; limite > i; i = i + 1)"], "C": ["for (int i = 0; i < limite; i += 1) {"], "Java": ["for(int i=0;i<limite;i++){"]},
		"p01_ponte": {"Python": ["3 <= celulas", "celulas > 2"], "JavaScript": ["(celulas >= 3)"], "C": ["2 < celulas"], "Java": ["celulas>=3"]},
		"p02_lasers": {"Python": ["not (sensor_ativo)", "not(sensor_ativo)", "(not sensor_ativo)"], "JavaScript": ["!(sensor_ativo)", "! sensor_ativo"], "C": ["(!sensor_ativo)"], "Java": ["!(sensor_ativo)"]},
		"p03_escudo": {"Python": ["not (escudo_ativo)"], "JavaScript": ["!(escudo_ativo)"], "C": ["!escudo_ativo"], "Java": ["(!escudo_ativo)"]},
		"p03_nucleo": {"Python": ["energia >= 3 and not escudo_ativo", "(not escudo_ativo) and (energia >= 3)", "not escudo_ativo and 3 <= energia"], "JavaScript": ["energia >= 3 && !escudo_ativo", "(!escudo_ativo) && (energia > 2)"], "C": ["!(escudo_ativo) && energia >= 3"], "Java": ["!escudo_ativo&&energia>=3"]},
	}
	for puzzle_id in equivalents:
		for language in equivalents[puzzle_id]:
			for snippet in equivalents[puzzle_id][language]:
				var outcome: Dictionary = CodeRunner.validate(manager.get_puzzle(puzzle_id), language, snippet)
				_expect(outcome.passed, puzzle_id + " accepts equivalent " + language + " form: " + snippet + " (" + String(outcome.feedback) + ")")
	var still_wrong := {
		"t01_variaveis": {"Python": ["carga = energia + energia", "carga = 2 - energia", "carga = energia"]},
		"t02_condicionais": {"JavaScript": ["0 <= vidas", "vidas >= 0"]},
		"t03_loops": {"Python": ["for i in range(1, limite):", "for i in range(0, limite + 1):"], "C": ["for (int i = 0; limite >= i; i++) {", "for (int i = 0; i < limite; i--) {"]},
		"p01_ponte": {"Python": ["3 == celulas", "3 < celulas"]},
		"p02_lasers": {"Python": ["not not sensor_ativo", "!(sensor_ativo)"], "JavaScript": ["not (sensor_ativo)"]},
		"p03_nucleo": {"Python": ["not escudo_ativo && energia >= 3", "not escudo_ativo or energia >= 3", "energia > 3 and not escudo_ativo"], "Java": ["escudo_ativo && energia >= 3", "!escudo_ativo and energia >= 3"]},
	}
	for puzzle_id in still_wrong:
		for language in still_wrong[puzzle_id]:
			for snippet in still_wrong[puzzle_id][language]:
				_expect(not CodeRunner.validate(manager.get_puzzle(puzzle_id), language, snippet).passed, puzzle_id + " still rejects " + language + ": " + snippet)
	_expect(not CodeRunner.validate(manager.get_puzzle("p03_nucleo"), "JavaScript", "!escudo_ativo && energia >= 3 && process.exit()").passed, "compound condition rejects extra clauses")
	manager.save_code_draft("t01_variaveis", "Python", "carga = energia + 2")
	_expect(manager.get_code_draft("t01_variaveis", "Python") == "carga = energia + 2", "code draft survives terminal reopen")
	manager.save_draft("p01_ponte", {"operador": ">=", "minimo": "3"})
	_expect(manager.get_draft("p01_ponte").minimo == "3", "draft survives terminal reopen")
	_expect(not manager.is_solved("p01_ponte"), "draft does not mark puzzle solved")
	_expect(manager.submit("p01_ponte", correct["p01_ponte"]).passed, "manager submits P01")
	_expect(manager.is_solved("p01_ponte"), "manager records P01 completion")
	manager.submit("p03_escudo", correct["p03_escudo"])
	manager.clear_boss_progress()
	_expect(manager.is_solved("p01_ponte") and not manager.is_solved("p03_escudo"), "boss reset preserves world progress")

	var game := MainScene.instantiate()
	root.add_child(game)
	await process_frame
	_expect(game.menu_overlay.visible and not game.game_started, "game starts at title screen")
	game._start_game()
	_expect(game.player.enabled and game.game_started, "start enables player")
	_expect(game._nearest_terminal() == "t01_variaveis", "first tutorial terminal is reachable")
	game.player.global_position = Vector2(244, 575)
	_expect(game._nearest_terminal().is_empty(), "later tutorial terminal stays locked before previous phase")
	game.player.global_position = Vector2(115, 575)
	for tutorial_id in ["t01_variaveis", "t02_condicionais", "t03_loops"]:
		game._open_terminal(tutorial_id)
		game.puzzle_ui._set_code_mode()
		if tutorial_id == "t01_variaveis":
			game.puzzle_ui.code_edit.text = "carga = energia + 1"
			game.puzzle_ui._on_execute()
			await process_frame
			_expect(not bool(game.level.tutorial_complete[tutorial_id]) and game.player.health == 3, "incorrect typed code leaves gate closed without damage")
			_expect(game.puzzle_ui.get_child(1).size.y <= 680.0, "failure feedback fits the viewport")
		game.puzzle_ui.code_edit.text = snippets[tutorial_id]["Python"]
		game.puzzle_ui._on_execute()
		_expect(bool(game.level.tutorial_complete[tutorial_id]), tutorial_id + " opens its gate using typed code")
		game.puzzle_ui.close()
		if tutorial_id == "t01_variaveis":
			game.player.global_position = Vector2(244, 575)
			_expect(game._nearest_terminal() == "t02_condicionais", "second phase unlocks after variables")
	await physics_frame
	for tutorial_id in ["t01_variaveis", "t02_condicionais", "t03_loops"]:
		_expect(game.level.tutorial_gate_shapes[tutorial_id].disabled, tutorial_id + " gate loses collision")
	game.player.global_position = game.level.get_drone_positions()[0]
	game._process(0.016)
	_expect(game.player.health == 2, "animated patrol drone damages PATCH on contact")
	game.player.restore_at(Vector2(115, 575))
	game.player.global_position = game.Level.LASER_ZONE.get_center()
	game.player.invulnerable_for = 0.0
	game._process(0.016)
	_expect(game.player.health == 2, "active laser zone damages PATCH")
	game.player.restore_at(Vector2(115, 575))
	_expect(game.puzzle_ui.size == Vector2(1280, 720), "terminal UI covers the reference viewport")
	var terminal_panel: PanelContainer = game.puzzle_ui.get_child(1)
	_expect(terminal_panel.size.y <= 680.0, "code editor fits the reference viewport")
	for _frame in range(20):
		await physics_frame
	game.player.queue_jump()
	await physics_frame
	await physics_frame
	_expect(game.player.velocity.y < 0.0, "jump launches PATCH upward")
	game.player.restore_at(Vector2(115, 575))
	game._open_terminal("p01_ponte")
	_expect(game.terminal_open and not game.player.enabled and game.puzzle_ui.visible, "terminal pauses movement")
	game.puzzle_ui._on_execute()
	_expect(not game.level.bridge_active and game.player.health == 3 and game.puzzle_ui.hint_button.visible, "wrong solution shows feedback without damage or world action")
	game.puzzle_ui.answer = correct["p01_ponte"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.level.bridge_active, "P01 materializes bridge")
	await physics_frame
	_expect(not game.level.bridge_shape.disabled, "bridge becomes solid after P01")
	game.puzzle_ui.close()
	_expect(game.player.enabled and not game.terminal_open, "closing terminal resumes movement")
	game._open_terminal("p02_lasers")
	game.puzzle_ui.answer = correct["p02_lasers"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(not game.level.lasers_active, "P02 disables lasers")
	await physics_frame
	_expect(game.level.laser_shape.disabled, "laser barrier loses collision after P02")
	game.puzzle_ui.close()
	game.boss.enter_arena()
	game._update_hud()
	_expect(game.boss_label.text.contains("■ ■") and game.boss_label.text.contains("ESCUDO ATIVO"), "boss HUD shows full segments and active shield in text")
	game._open_terminal("p03_escudo")
	game._update_hud()
	_expect(game.boss_label.text.contains("COMBATE PAUSADO"), "boss HUD shows the combat pause while editing")
	game.puzzle_ui.answer = correct["p03_escudo"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.boss.segments == 1 and game.boss.round_index == 1, "first boss round removes one segment")
	_expect(game.boss_label.text.contains("■ □") and game.boss_label.text.contains("VULNERÁVEL"), "boss HUD shows the lost segment and vulnerability")
	_expect(not game.boss.solve_round(), "boss hit cannot be applied twice in one round")
	game.puzzle_ui.close()
	game.boss._process(1.3)
	game._open_terminal("p03_nucleo")
	await process_frame
	_expect(terminal_panel.size.y <= 680.0, "three-field boss terminal fits the viewport")
	game.puzzle_ui.answer = correct["p03_nucleo"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.boss.segments == 0 and game.boss.round_index == 2, "second boss round removes final segment")
	game.puzzle_ui.close()
	game.boss._process(1.3)
	_expect(game.boss.state == game.boss.State.DEFEATED, "boss reaches defeated state")
	_expect(game.level.portal_active, "boss defeat opens the portal")
	game.player.global_position = Vector2(3410, 575)
	await process_frame
	await process_frame
	_expect(game.victory_overlay.visible, "portal reaches victory screen")
	game._restart_game()
	_expect(not game.level.bridge_active and game.level.lasers_active and not game.level.portal_active and game.boss.segments == 2, "restart resets the level")
	_expect(not bool(game.level.tutorial_complete["t01_variaveis"]) and not bool(game.level.tutorial_complete["t03_loops"]), "restart resets tutorial phases")
	game.level.set_bridge_active(true)
	game.level.set_lasers_active(false)
	game.puzzle_manager.submit("p01_ponte", correct["p01_ponte"])
	game.puzzle_manager.submit("p02_lasers", correct["p02_lasers"])
	game.puzzle_manager.submit("p03_escudo", correct["p03_escudo"])
	game.checkpoint = Vector2(2370, 575)
	game.checkpoint_reached = true
	game.boss.enter_arena()
	game._on_player_died()
	await create_timer(0.8).timeout
	_expect(game.player.global_position.distance_to(game.checkpoint) < 40.0 and game.player.health == 3 and game.player.enabled, "death restores PATCH at checkpoint with full health")
	_expect(game.level.bridge_active and not game.level.lasers_active, "death preserves solved world puzzles")
	_expect(game.boss.state == game.boss.State.IDLE and not game.puzzle_manager.is_solved("p03_escudo"), "death resets boss encounter")
	game.music_player.stop()
	for cue in game.sounds:
		game.sounds[cue].stop()
	game.queue_free()
	await process_frame
	await create_timer(0.1).timeout

	if failures.is_empty():
		print("PASS: %d game and puzzle checks" % checks)
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures.append(description)
