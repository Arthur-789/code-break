extends SceneTree

const MainScene = preload("res://scenes/main.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/screenshots"))
	var game := MainScene.instantiate()
	root.add_child(game)
	game._start_game()
	await _capture("res://tmp/screenshots/level.png")
	game._open_terminal("t01_variaveis")
	await _capture("res://tmp/screenshots/tutorial_guided.png")
	game.puzzle_ui._set_code_mode()
	await _capture("res://tmp/screenshots/tutorial_code.png")
	game.puzzle_ui.close()
	game.player.global_position = Vector2(620, 575)
	game._open_terminal("p01_ponte")
	await _capture("res://tmp/screenshots/puzzle.png")
	game.puzzle_ui.close()
	game.level.set_bridge_active(true)
	game.level.set_lasers_active(false)
	game.player.global_position = Vector2(2860, 575)
	game.player.get_node("Camera2D").position_smoothing_enabled = false
	game.boss.enter_arena()
	await _capture("res://tmp/screenshots/boss.png")
	game._open_terminal("p03_nucleo")
	await _capture("res://tmp/screenshots/p03_nucleo.png")
	game.music_player.stop()
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit()


func _capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(path)
	if error != OK:
		push_error("Screenshot failed: " + path)
