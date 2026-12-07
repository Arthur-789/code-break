extends SceneTree

const Manager = preload("res://scripts/puzzle_manager.gd")
const Validator = preload("res://scripts/puzzle_validator.gd")
const CodeRunner = preload("res://scripts/code_runner.gd")
## Loaded at runtime: preloading would compile main.gd before the GameState autoload exists.
var MainScene: PackedScene
## The autoload is resolved at runtime for the same reason.
var GameState: Node
var Player: GDScript

var failures: Array[String] = []
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	MainScene = load("res://scenes/main.tscn")
	GameState = root.get_node("GameState")
	# Never read or write the player's real options during tests.
	GameState.persist = false
	GameState.difficulty = "normal"
	GameState.text_scale = 1.0
	GameState.screen_shake = true
	Player = load("res://scripts/player_controller.gd")
	var manager := Manager.new()
	_expect(manager.puzzles.size() == 16, "all sixteen puzzle configurations load")
	var correct := {
		"t01_variaveis": {"bonus": "2"},
		"t02_condicionais": {"operador": ">"},
		"t03_loops": {"fim": "<"},
		"p01_ponte": {"operador": ">=", "minimo": "3"},
		"p02_lasers": {"condicao": "not sensor_ativo"},
		"p03_escudo": {"condicao": "not escudo_ativo"},
		"p03_nucleo": {"condicao": "not escudo_ativo", "operador": ">=", "minimo": "3"},
		"p03_bloqueio": {"condicao": "escudo_ativo", "conector": "or", "operador": "<", "minimo": "3"},
		"r01_drone": {"condicao": "not sensor_ve_patch"},
		"r02_torreta": {"operador": ">", "minimo": "50"},
	}
	var incorrect := {
		"t01_variaveis": {"bonus": "1"},
		"t02_condicionais": {"operador": ">="},
		"t03_loops": {"fim": "<="},
		"p01_ponte": {"operador": "==", "minimo": "3"},
		"p02_lasers": {"condicao": "sensor_ativo"},
		"p03_escudo": {"condicao": "escudo_ativo"},
		"p03_nucleo": {"condicao": "not escudo_ativo", "operador": ">", "minimo": "3"},
		"p03_bloqueio": {"condicao": "escudo_ativo", "conector": "and", "operador": "<", "minimo": "3"},
		"r01_drone": {"condicao": "sensor_ve_patch"},
		"r02_torreta": {"operador": ">=", "minimo": "50"},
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
		"p03_bloqueio": {"Python": "escudo_ativo or energia < 3", "JavaScript": "escudo_ativo || energia < 3", "C": "escudo_ativo || energia < 3", "Java": "escudo_ativo || energia < 3"},
		"r01_drone": {"Python": "not sensor_ve_patch", "JavaScript": "!sensor_ve_patch", "C": "!sensor_ve_patch", "Java": "!sensor_ve_patch"},
		"r02_torreta": {"Python": "corrupcao > 50", "JavaScript": "corrupcao > 50", "C": "corrupcao > 50", "Java": "corrupcao > 50"},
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
	manager.clear_boss_progress(["p03_escudo", "p03_nucleo", "p03_bloqueio"])
	_expect(manager.is_solved("p01_ponte") and not manager.is_solved("p03_escudo"), "boss reset preserves world progress")

	var or_forms := {"Python": ["energia < 3 or escudo_ativo", "(escudo_ativo) or (energia <= 2)"], "JavaScript": ["energia < 3 || escudo_ativo"], "C": ["3 > energia || escudo_ativo"]}
	for language in or_forms:
		for snippet in or_forms[language]:
			_expect(CodeRunner.validate(manager.get_puzzle("p03_bloqueio"), language, snippet).passed, "p03_bloqueio accepts " + language + ": " + snippet)
	_expect(not CodeRunner.validate(manager.get_puzzle("p03_bloqueio"), "Python", "escudo_ativo and energia < 3").passed, "p03_bloqueio rejects and where or is needed")
	_expect(not CodeRunner.validate(manager.get_puzzle("p03_bloqueio"), "Python", "escudo_ativo || energia < 3").passed, "Python rejects the || connector")
	_expect(not CodeRunner.validate(manager.get_puzzle("p03_nucleo"), "Java", "!escudo_ativo || energia >= 3").passed, "p03_nucleo rejects or where and is needed")
	_expect(not CodeRunner.validate(manager.get_puzzle("p03_bloqueio"), "C", "escudo_ativo || energia < 3 && escudo_ativo").passed, "compound rejects mixed connectors")
	_expect(not CodeRunner.validate(manager.get_puzzle("r02_torreta"), "Java", "corrupcao >= 50").passed, "turret reprogram rejects the inclusive limit")

	# --- Iteration 4 interpreter: while, list_index, loop indices, debug and blocks (GDD v1.0 §4.2) ---
	var typed_cases := [
		["p04_gerador", "Python", "while ativo and gerados < limite:", true, "while with stop condition"],
		["p04_gerador", "JavaScript", "while (ativo && gerados < limite) {", true, "JavaScript while"],
		["p04_gerador", "Java", "while (gerados < limite && ativo)", true, "while condition in either order"],
		["p04_gerador", "Python", "while ativo:", false, "while without stop is reported as infinite"],
		["p04_gerador", "Python", "while gerados < limite:", false, "while ignoring ativo fails the disabled case"],
		["p04_gerador", "C", "while (ativo and gerados < limite) {", false, "C rejects Python connectors in while"],
		["p04_gerador", "Python", "while ativo and gerados <= limite:", false, "while off-by-one fails"],
		["p05_matriz", "Python", "lasers[len(lasers) - 1]", true, "last element with len - 1"],
		["p05_matriz", "Python", "lasers[-1]", true, "Python negative index is equivalent"],
		["p05_matriz", "Python", "lasers[len(lasers)]", false, "len(lasers) is out of range"],
		["p05_matriz", "JavaScript", "lasers[lasers.length - 1];", true, "JavaScript length form"],
		["p05_matriz", "C", "lasers[tamanho - 1]", true, "C uses the tamanho variable"],
		["p05_matriz", "C", "lasers[len(lasers) - 1]", false, "C rejects len()"],
		["p05_matriz", "Java", "lasers[lasers.length-1]", true, "Java length form"],
		["p05_matriz", "JavaScript", "lasers[-1]", false, "JavaScript negative index is out of range"],
		["k1_padrao", "Python", "padrao[i % 4]", true, "modulo index"],
		["k1_padrao", "Python", "padrao[i % len(padrao)]", true, "modulo by the list length"],
		["k1_padrao", "JavaScript", "padrao[i % padrao.length]", true, "JavaScript modulo by length"],
		["k1_padrao", "Python", "padrao[i]", false, "index without modulo leaves the list"],
		["k2_offbyone", "Python", "for i in range(limite):", true, "loop returns visited indices"],
		["k2_offbyone", "Python", "for i in range(1, limite):", false, "range starting at 1 skips step 0"],
		["k2_offbyone", "C", "for (int i = 0; i < limite; i++) {", true, "C loop visits 0..limite-1"],
		["k2_offbyone", "Java", "for (int i = 1; i <= limite; i++) {", false, "shifted loop fails"],
	]
	for item in typed_cases:
		_expect(CodeRunner.validate(manager.get_puzzle(item[0]), item[1], item[2]).passed == item[3], item[4] + ": " + item[2])
	_expect(CodeRunner.validate(manager.get_puzzle("p04_gerador"), "Python", "while ativo:").feedback.begins_with("Loop infinito"), "infinite loop feedback is explicit")
	_expect(CodeRunner.validate(manager.get_puzzle("p05_matriz"), "Python", "lasers[len(lasers)]").feedback.contains("fora da lista"), "out-of-range feedback is explicit")
	_expect(CodeRunner.validate(manager.get_puzzle("p05_matriz"), "Python", "lasers[__import__('os')]").passed == false, "index parser rejects arbitrary names")
	_expect(Validator.validate(manager.get_puzzle("p04_gerador"), {"line": 1, "text": "while ativo and gerados < limite:"}).passed, "debug mode accepts the fixed line")
	_expect(Validator.validate(manager.get_puzzle("p04_gerador"), {"line": 0, "text": "gerados = 1"}).feedback.begins_with("A linha 1 não causava"), "debug mode explains a wrong line choice")
	_expect(Validator.validate(manager.get_puzzle("k2_offbyone"), {"line": 0, "text": "for i in range(0, limite):"}).passed, "boss debug puzzle accepts the fixed range")
	_expect(Validator.validate(manager.get_puzzle("r03_verme"), {"order": [2, 0, 1]}).passed, "blocks accept move, count, stop")
	_expect(Validator.validate(manager.get_puzzle("r03_verme"), {"order": [1, 2, 0]}).passed, "blocks accept an equivalent order")
	_expect(not Validator.validate(manager.get_puzzle("r03_verme"), {"order": [0, 1, 2]}).passed, "blocks reject the off-by-one order")
	_expect(Validator.validate(manager.get_puzzle("k3_ciclo"), {"order": [1, 0, 2]}).passed, "boss blocks puzzle accepts protect, count, stop")
	_expect(Validator.validate(manager.get_puzzle("p05_matriz"), {"indice": "len(lasers) - 1"}).passed and not Validator.validate(manager.get_puzzle("p05_matriz"), {"indice": "4"}).passed, "guided templates run through the interpreter")
	_expect(CodeRunner.display(3.0) == "3" and CodeRunner.display([0.0, 1.0]) == "[0, 1]", "feedback shows whole numbers without decimals")

	GameState.reset_run()
	GameState.add_cells(20)
	_expect(GameState.cells == GameState.MAX_CELLS, "cells are capped at the HUD maximum")
	_expect(not GameState.spend_cells(10) and GameState.spend_cells(3) and GameState.cells == GameState.MAX_CELLS - 3, "spending cells checks the balance")
	GameState.set_difficulty("assistido")
	_expect(GameState.tuning("health") == 4.0 and GameState.tuning("projectile_scale") == 0.7, "assisted mode uses the GDD table")
	GameState.set_difficulty("normal")
	GameState.reset_run()

	# --- Level design rules derived from PATCH physics (GDD v1.0 §8.1) ---
	var jump_time: float = 2.0 * absf(Player.JUMP_SPEED) / Player.GRAVITY
	var jump_reach: float = Player.RUN_SPEED * jump_time
	var jump_height: float = Player.JUMP_SPEED * Player.JUMP_SPEED / (2.0 * Player.GRAVITY)
	var dash_reach: float = jump_reach + Player.DASH_DISTANCE
	var level_data: Dictionary = load("res://scripts/level.gd").load_data("res://data/levels/setor_01.json")
	var pits: Array = level_data.pits
	_expect(float(pits[0][2]) < jump_reach, "1-1 jump tutorial gap can be jumped")
	_expect(float(pits[1][2]) > jump_reach and float(pits[1][2]) < dash_reach, "1-2 dash gap needs the dash and is reachable with it")
	_expect(float(level_data.bridge.rect[2]) >= 420.0 and float(level_data.bridge.rect[2]) > dash_reach, "bridge gap cannot be crossed without the terminal")
	_expect(620.0 - float(level_data.floors[2][1]) > jump_height, "elevator ledge is higher than a jump")
	_expect(620.0 - float(level_data.platforms[0][1]) < jump_height - 15.0, "1-2 capsule platform has jump margin")
	_expect(620.0 - float(level_data.platforms[1][1]) > jump_height and float(level_data.platforms[1][1]) > 550.0 - jump_height, "1-3 high ledge needs the reprogrammed drone platform")

	var game := MainScene.instantiate()
	root.add_child(game)
	await process_frame
	_expect(game.menus.title_overlay.visible and not game.game_started, "game starts at title screen")
	game._start_game()
	_expect(game.player.enabled and game.game_started and game.room_index == 0, "start enables player in room 1-1")
	_expect(game.level.rooms.size() == 4 and game.enemies.size() == 4, "sector 01 loads four rooms and four enemies")
	var player: CharacterBody2D = game.player

	# --- Terminal t01 drives the elevator ---
	player.global_position = Vector2(800, 597)
	_expect(game._nearest_interaction().get("puzzle", "") == "t01_variaveis", "variables terminal is reachable in 1-1")
	game._interact()
	_expect(game.terminal_open and paused, "terminal pauses the world")
	game.puzzle_ui._set_code_mode()
	game.puzzle_ui.code_edit.text = "carga = energia + 1"
	game.puzzle_ui._on_execute()
	_expect(not game.level.elevator_armed() and player.health == player.max_health, "wrong typed code leaves the elevator off without damage")
	game.puzzle_ui.code_edit.text = "carga = energia + 2"
	game.puzzle_ui._on_execute()
	_expect(game.level.elevator_armed(), "typed variable code arms the elevator")
	game.puzzle_ui.close()
	_expect(not paused and not game.terminal_open, "closing the terminal resumes the world")
	player.global_position = Vector2(920, 597)
	player.velocity = Vector2.ZERO
	for _frame in range(40):
		await physics_frame
	_expect(game.level.elevator.position.y < game.level.elevator_base_y - 20.0, "elevator rises while PATCH rides it")

	# --- Combat kit ---
	Engine.time_scale = 1.0
	var rat: Node2D = game.enemies[0]
	rat.position.x = 600.0
	player.global_position = Vector2(560, 597)
	player.facing = 1.0
	player.pulse_cooldown = 0.0
	_expect(player.request_pulse() and player.is_parrying(), "pulse starts with a parry window")
	game._resolve_pulse()
	_expect(not rat.is_active() and GameState.cells == 1, "pulse destroys the Bit-Rato and grants a cell")
	_expect(not player.request_pulse(), "pulse respects its cooldown")
	player.global_position = Vector2(480, 597)
	for _frame in range(4):
		await physics_frame
	var dash_start: float = player.global_position.x
	player.facing = 1.0
	_expect(player.request_dash() and player.is_dash_invulnerable(), "dash starts with invulnerability")
	_expect(not player.take_damage(9999.0), "dash invulnerability ignores hits")
	for _frame in range(16):
		await physics_frame
	_expect(absf(player.global_position.x - dash_start - Player.DASH_DISTANCE) < 25.0, "dash covers about 160 px")
	player.velocity.y = -400.0
	player.release_jump()
	_expect(is_equal_approx(player.velocity.y, -200.0), "releasing jump cuts the rise")

	# --- Shield and health ---
	player.restore_at(Vector2(1240, 597))
	player.invulnerable_for = 0.0
	var drone: Node2D = game.enemies[1]
	player.global_position = drone.global_position
	game._resolve_combat()
	_expect(player.health == player.max_health and not player.shield_ready, "cache shield absorbs the first hit")
	player.invulnerable_for = 0.0
	player.global_position = drone.global_position
	game._resolve_combat()
	_expect(player.health == player.max_health - 1, "second hit costs one health")
	player.shield_timer = GameState.tuning("shield_recharge") + 0.1
	await physics_frame
	await physics_frame
	_expect(player.shield_ready, "cache shield recharges without damage")
	Engine.time_scale = 1.0

	# --- Room tracking and capsules ---
	game._process(0.016)
	_expect(game.room_index == 1 and game.checkpoint == Vector2(1240, 575), "entering 1-2 moves the checkpoint")
	var cells_before: int = GameState.cells
	var capsules_before: int = game.level.capsules_left.size()
	player.global_position = Vector2(1930, 590)
	await process_frame
	await process_frame
	_expect(GameState.cells == cells_before + 1 and game.level.capsules_left.size() == capsules_before - 1, "capsule grants a cell once")

	# --- Gate and bridge with cell requirement (GDD v1.0 §3.4) ---
	player.global_position = Vector2(1960, 597)
	game._interact()
	game.puzzle_ui.answer = correct["t02_condicionais"].duplicate()
	game.puzzle_ui._on_execute()
	game.puzzle_ui.close()
	await physics_frame
	_expect(game.level.is_done("etapa_condicionais") and game.level.gate_shapes[0].disabled, "security gate opens")
	GameState.cells = 1
	player.global_position = Vector2(2100, 597)
	game._interact()
	game.puzzle_ui.answer = correct["p01_ponte"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.puzzle_ui.result_label.text.contains("3 células"), "terminal explains the missing cells")
	game.puzzle_ui.close()
	await process_frame
	await physics_frame
	_expect(game.level.bridge_armed() and game.level.bridge_shape.disabled, "approved bridge waits for energy")
	GameState.add_cells(2)
	await process_frame
	await physics_frame
	_expect(game.level.bridge_solid() and not game.level.bridge_shape.disabled, "bridge materializes with 3 cells")
	GameState.cells = 0
	await process_frame
	await physics_frame
	_expect(game.level.bridge_solid() and not game.level.bridge_shape.disabled, "energised bridge stays solid after cells are spent")

	# --- Drone reprogramming (1-3) ---
	player.global_position = Vector2(2620, 597)
	game._process(0.016)
	_expect(game.room_index == 2, "PATCH reaches room 1-3")
	var platform_drone: Node2D = game.enemies[2]
	platform_drone.on_pulse()
	_expect(platform_drone.can_reprogram(), "stunned drone exposes its debug port")
	player.global_position = platform_drone.global_position + Vector2(-40, 0)
	_expect(game._interaction_prompt() == "[E] REPROGRAMAR", "prompt offers reprogramming")
	var cells_before_reprogram: int = GameState.cells
	game._interact()
	game.puzzle_ui.answer = correct["r01_drone"].duplicate()
	game.puzzle_ui._on_execute()
	game.puzzle_ui.close()
	_expect(platform_drone.state == platform_drone.State.ALLY and platform_drone.platform != null, "reprogrammed drone becomes a platform")
	_expect(GameState.cells == mini(GameState.MAX_CELLS, cells_before_reprogram + 2) and not platform_drone.is_harmful(), "reprogramming grants 2 cells and makes the drone harmless")

	# --- Lasers ---
	player.restore_at(Vector2(3150, 597))
	player.invulnerable_for = 0.0
	player.shield_ready = false
	player.global_position = game.level.laser_rect().get_center()
	game._resolve_combat()
	_expect(player.health == player.max_health - 1, "active lasers damage PATCH")
	Engine.time_scale = 1.0
	game.projectiles.spawn(Vector2(3290, 575), Vector2(-245, 0))
	game.projectiles.blockers.assign([game.level.laser_rect()])
	game.projectiles._physics_process(0.2)
	_expect(game.projectiles.items.is_empty(), "active lasers block projectiles")
	player.restore_at(Vector2(3120, 597))
	game._interact()
	game.puzzle_ui.answer = correct["p02_lasers"].duplicate()
	game.puzzle_ui._on_execute()
	game.puzzle_ui.close()
	await physics_frame
	_expect(not game.level.lasers_active() and game.level.laser_shape.disabled, "P02 disables the lasers")

	# --- Turret telegraph, parry and reflected stun ---
	var turret: Node2D = game.enemies[3]
	player.global_position = Vector2(3360, 597)
	player.facing = 1.0
	turret.cooldown = 0.0
	turret._update(0.01)
	_expect(turret.state == turret.State.WINDUP and game.projectiles.items.is_empty(), "turret telegraphs before firing")
	turret._update(1.0)
	_expect(game.projectiles.items.size() == 1 and bool(game.projectiles.items[0].reflectable), "turret fires a reflectable shot")
	game.projectiles.items[0].position = Vector2(3410, 575)
	var cells_before_parry: int = GameState.cells
	player.pulse_cooldown = 0.0
	player.request_pulse()
	game._resolve_pulse()
	_expect(bool(game.projectiles.items[0].friendly) and game.projectiles.items[0].velocity.x > 0.0, "parry reflects the shot back")
	_expect(GameState.cells == mini(GameState.MAX_CELLS, cells_before_parry + 1), "parry grants a cell")
	game.projectiles.items[0].position = turret.hurtbox().get_center()
	game._resolve_projectiles(player.body_rect())
	_expect(turret.state == turret.State.STUNNED and game.projectiles.items.is_empty(), "reflected shot stuns the turret")
	game.projectiles.clear()

	# --- Boss: three phases (GDD v1.0 §6.1) ---
	var boss: Node2D = game.boss
	player.restore_at(Vector2(3720, 597))
	game._process(0.016)
	_expect(game.room_index == 3 and boss.state == boss.State.ENTRY, "arena trigger wakes the Guardian")
	boss._process(2.0)
	_expect(boss.state == boss.State.PROTECTED and boss.segments == 3, "Guardian starts protected with three segments")
	player.global_position = Vector2(3850, 597)
	game._interact()
	_expect(boss.state == boss.State.EDITING and paused, "boss terminal pauses the fight")
	game._on_puzzle_completed("")
	game.puzzle_ui.answer = correct["p03_escudo"].duplicate()
	game.puzzle_ui._on_execute()
	game.puzzle_ui.close()
	_expect(boss.state == boss.State.VULNERABLE, "phase 1 code opens the vulnerability window")
	boss._process(3.1)
	_expect(boss.state == boss.State.PROTECTED and boss.segments == 3, "window closes if the core is not hit")
	_expect(game._interaction_prompt() == "[E] REEXECUTAR CÓDIGO APROVADO", "approved boss code can be re-run")
	game._interact()
	_expect(boss.state == boss.State.VULNERABLE and not game.terminal_open, "re-running approved code reopens the window without the editor")
	boss.on_pulse()
	boss.on_pulse()
	_expect(boss.segments == 2 and boss.state == boss.State.PROTECTED, "two core pulses clear phase 1")
	boss.shot_count = 2
	boss.attack_timer = 0.0
	boss._attack_update(0.01)
	_expect(boss.attack_kind == "minion", "phase 2 adds Bit-Rato minions")
	boss._attack_update(2.0)
	_expect(game.enemies.size() == 5 and game.enemies[4].get_meta("minion", false), "Guardian spawns a minion")
	GameState.cells = 1
	game._interact()
	game.puzzle_ui.answer = correct["p03_nucleo"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.puzzle_ui.result_label.text.contains("faltam células"), "phase 2 explains missing energy")
	game.puzzle_ui.close()
	_expect(boss.state == boss.State.PROTECTED and GameState.cells == 1, "phase 2 waits for energy without spending it")
	GameState.cells = 4
	game._interact()
	_expect(boss.state == boss.State.VULNERABLE and GameState.cells == 1, "phase 2 spends 3 cells to open the window")
	boss.on_pulse()
	boss.on_pulse()
	_expect(boss.segments == 1 and boss.puzzle_for_phase() == "p03_bloqueio", "phase 3 uses the or rule")
	boss.shot_count = 2
	boss.attack_timer = 0.0
	boss._attack_update(0.01)
	_expect(boss.attack_kind == "laser", "phase 3 telegraphs the floor laser")
	boss._attack_update(2.0)
	player.restore_at(Vector2(3800, 597))
	player.invulnerable_for = 0.0
	player.shield_ready = false
	for _frame in range(3):
		await physics_frame
	game._resolve_combat()
	_expect(boss.floor_laser_active() and player.health == player.max_health - 1, "floor laser hits PATCH on the ground")
	Engine.time_scale = 1.0
	boss._attack_update(1.0)
	player.global_position = Vector2(3850, 597)
	game._interact()
	game.puzzle_ui.answer = correct["p03_bloqueio"].duplicate()
	game.puzzle_ui._on_execute()
	game.puzzle_ui.close()
	player.global_position = Vector2(4220, 597)
	player.facing = 1.0
	player.pulse_cooldown = 0.0
	player.request_pulse()
	game._resolve_pulse()
	player.pulse_cooldown = 0.0
	player.request_pulse()
	game._resolve_pulse()
	_expect(boss.state == boss.State.DEFEATED and game.level.portal_active, "player pulses defeat the Guardian and open the portal")
	_expect(game.enemies.size() == 4, "minions are cleared on defeat")
	player.global_position = game.level.portal_rect().get_center()
	game._process(0.016)
	_expect(game.menus.victory_overlay.visible, "portal reaches the victory screen")

	# --- Death in the arena keeps room progress, resets the boss ---
	game.menus.victory_overlay.hide()
	game.game_started = true
	boss.reset_encounter()
	game.puzzle_manager.submit("p03_escudo", correct["p03_escudo"])
	boss.enter_arena()
	game._on_player_died()
	await create_timer(0.8).timeout
	_expect(player.global_position.distance_to(Vector2(3640, 575)) < 40.0 and player.health == player.max_health and player.enabled, "death respawns at the room checkpoint with full health")
	_expect(boss.state == boss.State.IDLE and not game.puzzle_manager.is_solved("p03_escudo"), "death resets the Guardian encounter")
	_expect(game.level.bridge_solid() and not game.level.lasers_active(), "death preserves solved rooms")
	player.global_position = Vector2(3640, 900)
	game._process(0.016)
	await create_timer(0.8).timeout
	_expect(player.enabled and player.global_position.y < 700.0, "falling respawns PATCH")

	# --- Terminal UI: debug and blocks modes, Sector 02 puzzles (GDD v1.0 §4.2) ---
	var ui: Control = game.puzzle_ui
	ui.open_puzzle(game.puzzle_manager, "p04_gerador")
	_expect(ui.guided_kind == "debug" and ui.mode_code_button.visible and ui.mode_guided_button.text == "DEPURAR", "debug terminal shows its mode and keeps typed code")
	_expect(ui.cases_label.text.contains("ativo, limite 3") and ui.cases_label.text.contains("desativado, limite 3"), "generator cases mention ativo and limite")
	ui._on_execute()
	_expect(not game.puzzle_manager.is_solved("p04_gerador") and ui.result_label.text.contains("Loop infinito"), "debug terminal rejects the untouched program")
	ui._on_debug_line(0)
	ui._on_debug_text_selected(1, ui.puzzle.program[0].options)
	ui._on_execute()
	_expect(not game.puzzle_manager.is_solved("p04_gerador") and ui.result_label.text.contains("A linha 1 não causava"), "debug terminal explains a wrong line")
	ui._on_debug_line(1)
	_expect(ui.code_label.text.contains("▶ 2"), "debug preview marks the chosen line")
	ui._on_debug_text_selected(1, ui.puzzle.program[1].options)
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "p04_gerador")
	_expect(int(ui.answer.line) == 1 and String(ui.answer.text) == "while ativo and gerados < limite:", "debug choice is kept as a draft")
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("p04_gerador"), "debug terminal solves the generator puzzle")
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "k2_offbyone")
	ui._on_debug_line(0)
	ui._on_debug_text_selected(1, ui.puzzle.program[0].options)
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("k2_offbyone") and ui.cases_label.text.contains("[0, 1, 2, 3]"), "debug terminal solves the off-by-one boss puzzle and shows lists")
	ui.close()
	game.puzzle_manager.clear_boss_progress(["k2_offbyone"])
	ui.open_puzzle(game.puzzle_manager, "r03_verme")
	_expect(ui.guided_kind == "blocks" and not ui.mode_code_button.visible and ui.cases_label.text.contains("n = 3"), "blocks terminal hides typed code and lists n")
	ui._on_execute()
	_expect(not game.puzzle_manager.is_solved("r03_verme"), "blocks terminal rejects the initial order")
	ui._move_block(2, -1)
	ui._move_block(0, 1)
	_expect(ui.answer.order == [2, 0, 1] and ui.code_label.text.begins_with("repetir:"), "blocks can be reordered with up and down")
	ui._move_block(0, -1)
	_expect(ui.answer.order == [2, 0, 1], "blocks stay inside the list")
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("r03_verme"), "blocks terminal solves the worm puzzle")
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "k3_ciclo")
	ui._move_block(1, -1)
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("k3_ciclo"), "blocks terminal solves the boss ring puzzle")
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "p05_matriz")
	_expect(ui.guided_kind == "fields" and ui.cases_label.text.contains("grade de 5 lasers → B4"), "matrix cases describe lists and results")
	ui.answer = {"indice": "len(lasers) - 1"}
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("p05_matriz"), "matrix terminal solves with the last index")
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "k1_padrao")
	_expect(ui.cases_label.text.contains("passo i = 9 → martelo_dir"), "pattern cases show the step and the expected blow")
	ui.answer = {"indice": "i % 4"}
	ui._on_execute()
	_expect(game.puzzle_manager.is_solved("k1_padrao"), "pattern terminal solves with the remainder")
	ui.close()
	ui.open_puzzle(game.puzzle_manager, "t01_variaveis")
	_expect(ui.guided_kind == "fields" and ui.mode_code_button.visible and ui.mode_guided_button.text == "FRAGMENTOS", "field terminals keep the original layout")
	_expect(get_root_focus_is_inside(ui), "terminal gives keyboard focus to a control")
	ui.close()

	# --- Keyboard focus and options ---
	game.menus.pause_overlay.show()
	_expect(root.gui_get_focus_owner() != null and game.menus.pause_overlay.is_ancestor_of(root.gui_get_focus_owner()), "pause menu focuses a button for keyboard players")
	game.menus.pause_overlay.hide()
	GameState.persist = true
	GameState.settings_path = "user://test_settings.cfg"
	GameState.set_difficulty("assistido")
	GameState.toggle_screen_shake()
	GameState.cycle_text_scale()
	GameState.difficulty = "normal"
	GameState.screen_shake = true
	GameState.text_scale = 1.0
	GameState.load_settings()
	_expect(GameState.difficulty == "assistido" and not GameState.screen_shake and GameState.text_scale == 1.25, "options are saved and loaded")
	var bad_config := ConfigFile.new()
	bad_config.set_value("options", "difficulty", "impossivel")
	bad_config.set_value("options", "text_scale", 9.0)
	bad_config.save("user://test_settings.cfg")
	GameState.load_settings()
	_expect(GameState.difficulty == "normal" and GameState.text_scale == 1.0, "invalid saved options fall back to defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_settings.cfg"))
	GameState.persist = false
	GameState.difficulty = "normal"
	GameState.screen_shake = true
	GameState.text_scale = 1.0

	# --- Restarting the room during the boss fight is not a free heal ---
	game._start_game()
	boss.reset_encounter()
	game.puzzle_manager.submit("p03_escudo", correct["p03_escudo"])
	boss.enter_arena()
	game.player.health = 1
	game._restart_room()
	await create_timer(0.1).timeout
	_expect(boss.state == boss.State.IDLE and not game.puzzle_manager.is_solved("p03_escudo"), "restarting the room resets the Guardian encounter")
	boss.enter_arena()
	boss.reset_encounter()

	# --- Pause menu options (GDD v1.0 §9.1, §14) ---
	game._pause_game()
	_expect(paused and game.menus.pause_overlay.visible, "pause stops the world")
	GameState.set_difficulty("assistido")
	_expect(player.max_health == 4 and game.menus.difficulty_button.text.contains("ASSISTIDO"), "assisted mode raises max health")
	GameState.cycle_text_scale()
	_expect(game.hud.health_label.get_theme_font_size("font_size") > 22 and game.hud.objective_label.position.x < 100.0, "larger HUD text moves the objective to avoid overlap")
	GameState.toggle_screen_shake()
	_expect(not GameState.screen_shake and game.menus.shake_button.text.contains("DESLIGADO"), "screen shake can be disabled")
	GameState.set_difficulty("normal")
	GameState.text_scale = 1.0
	GameState.screen_shake = true
	game._resume_game()
	_expect(not paused and not game.menus.pause_overlay.visible, "resume restarts the world")

	# --- Physical traversal checks with held keys (GDD v1.0 §8.1) ---
	game._restart_game()
	Engine.time_scale = 1.0
	_expect(await _run_jump(game, Vector2(180, 597), false) > 420.0, "running jump clears the 1-1 tutorial gap")
	game.level.apply_action("etapa_variaveis")
	game.player.restore_at(Vector2(920, 597))
	for _frame in range(90):
		await physics_frame
	_hold(KEY_D, true)
	for _frame in range(30):
		await physics_frame
	_hold(KEY_D, false)
	_expect(game.player.global_position.x > 980.0 and game.player.global_position.y < 440.0, "elevator carries PATCH up to the 1-1 ledge")
	_expect(await _run_jump(game, Vector2(1300, 597), true) > 1700.0, "running jump plus dash clears the 1-2 dash gap")
	game.player.restore_at(Vector2(1240, 575))
	_expect(await _run_jump(game, Vector2(2080, 597), true) < 0.0, "jump plus dash over the bridge gap falls into the pit")
	game.player.restore_at(Vector2(1240, 575))
	var ledge_drone: Node2D = game.enemies[2]
	ledge_drone.stun()
	ledge_drone.reprogram()
	ledge_drone.position = ledge_drone.anchor
	game.player.restore_at(Vector2(2620, 575))
	await physics_frame
	game.player.global_position = Vector2(2748, 520)
	for _frame in range(20):
		await physics_frame
	_expect(game.player.is_on_floor() and game.player.global_position.y < 560.0, "PATCH can stand on the drone platform")
	game.player.queue_jump()
	for _frame in range(12):
		await physics_frame
	_hold(KEY_D, true)
	for _frame in range(18):
		await physics_frame
	_hold(KEY_D, false)
	for _frame in range(30):
		await physics_frame
	_expect(game.player.is_on_floor() and game.player.global_position.y < 450.0, "drone platform lets PATCH reach the 1-3 high ledge")

	# --- Restart resets the whole sector ---
	game._restart_game()
	_expect(not game.level.elevator_armed() and not game.level.bridge_armed() and game.level.lasers_active() and not game.level.portal_active, "restart resets the level")
	_expect(GameState.cells == 0 and game.enemies.size() == 4 and game.enemies[0].is_active() and game.room_index == 0, "restart resets cells, enemies and room")
	_expect(boss.state == boss.State.IDLE and boss.segments == 3, "restart resets the Guardian")
	Engine.time_scale = 1.0
	game.audio.stop_all()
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


## Runs right from `start`, jumps and optionally dashes at the apex.
## Returns the x where PATCH landed, or -1 if he fell into a pit.
func _run_jump(game: Node, start: Vector2, dash: bool) -> float:
	game.player.restore_at(start)
	game.player.invulnerable_for = 0.0
	for _frame in range(6):
		await physics_frame
	_hold(KEY_D, true)
	for _frame in range(10):
		await physics_frame
	game.player.queue_jump()
	for _frame in range(24):
		await physics_frame
	if dash:
		game.player.request_dash()
	for _frame in range(60):
		await physics_frame
		if game.player.is_on_floor() or game.player.global_position.y > 700.0:
			break
	_hold(KEY_D, false)
	var landed: Vector2 = game.player.global_position
	return -1.0 if landed.y > 700.0 else landed.x


func get_root_focus_is_inside(container: Control) -> bool:
	var owner_control: Control = root.gui_get_focus_owner()
	return owner_control != null and container.is_ancestor_of(owner_control)


func _hold(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _expect(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures.append(description)
