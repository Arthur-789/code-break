extends SceneTree

## Captures reference screenshots of each room into tmp/screenshots/ (not versioned).

## Loaded at runtime: preloading would compile main.gd before the GameState autoload exists.
var MainScene: PackedScene


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	MainScene = load("res://scenes/main.tscn")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/screenshots"))
	var game := MainScene.instantiate()
	root.add_child(game)
	await _capture("res://tmp/screenshots/00_title.png")
	game._start_game()
	var camera: Camera2D = game.player.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	await _capture_at(game, Vector2(480, 575), "res://tmp/screenshots/01_despertar.png")
	game.level.apply_action("etapa_variaveis")
	await _capture_at(game, Vector2(920, 575), "res://tmp/screenshots/02_elevador.png", 50)
	game.level.apply_action("etapa_condicionais")
	game.level.apply_action("ponte_ativada")
	await _capture_at(game, Vector2(1980, 575), "res://tmp/screenshots/03_ponte_faltando.png")
	game.enemies[2].stun()
	await _capture_at(game, Vector2(2700, 575), "res://tmp/screenshots/04_reprogramar.png")
	game._open_terminal("r01_drone")
	await _capture("res://tmp/screenshots/05_terminal_drone.png")
	game.puzzle_ui.close()
	game.level.apply_action("lasers_desligados")
	await _capture_at(game, Vector2(3300, 575), "res://tmp/screenshots/06_torreta.png", 70)
	await _capture_at(game, Vector2(3800, 575), "res://tmp/screenshots/07_arena.png", 120)
	game.boss._process(2.0)
	game.player.global_position = Vector2(4150, 597)
	game.boss.open_window()
	await _capture_at(game, Vector2(4150, 597), "res://tmp/screenshots/09_guardiao_vulneravel.png", 20)
	game.boss.state = game.boss.State.PROTECTED
	game.boss.phase = 2
	game.boss.shot_count = 2
	game.boss.attack_timer = 0.0
	game.boss._attack_update(0.01)
	await _capture_at(game, Vector2(3900, 597), "res://tmp/screenshots/10_laser_aviso.png", 20)
	game.player.global_position = Vector2(3850, 597)
	game._open_terminal("p03_bloqueio")
	await _capture("res://tmp/screenshots/11_terminal_bloqueio.png")
	game.puzzle_ui.close()
	game._pause_game()
	await _capture("res://tmp/screenshots/08_pausa.png")
	game.audio.stop_all()
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit()


func _capture_at(game: Node, position: Vector2, path: String, frames := 2) -> void:
	game.player.global_position = position
	game.player.velocity = Vector2.ZERO
	for _frame in range(frames):
		await process_frame
	await _capture(path)


func _capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(path)
	if error != OK:
		push_error("Screenshot failed: " + path)
