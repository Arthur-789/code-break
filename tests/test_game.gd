extends SceneTree

const Manager = preload("res://scripts/puzzle_manager.gd")
const Validator = preload("res://scripts/puzzle_validator.gd")
const MainScene = preload("res://scenes/main.tscn")

var failures: Array[String] = []
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var manager := Manager.new()
	_expect(manager.puzzles.size() == 4, "all four puzzle configurations load")
	var correct := {
		"p01_ponte": {"operador": ">=", "minimo": "3"},
		"p02_lasers": {"condicao": "not sensor_ativo"},
		"p03_escudo": {"condicao": "not escudo_ativo"},
		"p03_nucleo": {"condicao": "not escudo_ativo", "operador": ">=", "minimo": "3"},
	}
	var incorrect := {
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
	_expect(game.puzzle_ui.size == Vector2(1280, 720), "terminal UI covers the reference viewport")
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
	game._open_terminal("p03_escudo")
	game.puzzle_ui.answer = correct["p03_escudo"].duplicate()
	game.puzzle_ui._on_execute()
	_expect(game.boss.segments == 1 and game.boss.round_index == 1, "first boss round removes one segment")
	_expect(not game.boss.solve_round(), "boss hit cannot be applied twice in one round")
	game.puzzle_ui.close()
	game.boss._process(1.3)
	game._open_terminal("p03_nucleo")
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
