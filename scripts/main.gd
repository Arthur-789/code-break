extends Node2D

## Orchestrator: builds the sector from data, routes input and resolves combat
## between PATCH, enemies, projectiles and the boss (GDD v1.0 §15).

const Level = preload("res://scripts/level.gd")
const Player = preload("res://scripts/player_controller.gd")
const Guardian = preload("res://scripts/bosses/guardian.gd")
const Projectiles = preload("res://scripts/projectiles.gd")
const PuzzleManager = preload("res://scripts/puzzle_manager.gd")
const PuzzleUI = preload("res://scripts/puzzle_ui.gd")
const Hud = preload("res://scripts/ui/hud.gd")
const Menus = preload("res://scripts/ui/menus.gd")
const AudioManager = preload("res://scripts/audio_manager.gd")
const Dispatcher = preload("res://scripts/world_action_dispatcher.gd")
const LEVEL_PATH := "res://data/levels/setor_01.json"
const ENEMY_SCRIPTS := {
	"bit_rato": preload("res://scripts/enemies/bit_rato.gd"),
	"drone": preload("res://scripts/enemies/drone.gd"),
	"turret": preload("res://scripts/enemies/turret.gd"),
}
const INTERACT_RANGE := 80.0
const HITSTOP_TIME := 0.06
const SHAKE_TIME := 0.15
const SHAKE_PIXELS := 4.0

var level: Node2D
var player: CharacterBody2D
var boss: Node2D
var projectiles: Node2D
var enemies: Array[Node2D] = []
var puzzle_manager: RefCounted
var puzzle_ui: Control
var hud: Control
var menus: Control
var audio: Node
var hud_layer: CanvasLayer
var camera: Camera2D

var game_started := false
var terminal_open := false
var paused_by_player := false
var room_index := 0
var checkpoint := Vector2.ZERO
var reprogram_target: Node2D
var shake_left := 0.0
var _last_pulse_id := 0
var _pulse_hits: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.reset_run()
	level = Level.new()
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	level.setup(Level.load_data(LEVEL_PATH))
	add_child(level)
	projectiles = Projectiles.new()
	projectiles.process_mode = Node.PROCESS_MODE_PAUSABLE
	boss = Guardian.new()
	boss.process_mode = Node.PROCESS_MODE_PAUSABLE
	boss.position = Level.vec_of(level.arena.boss)
	boss.projectiles = projectiles
	add_child(boss)
	player = Player.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.world_limits = Vector2(20.0, level.world_width - 20.0)
	checkpoint = Level.vec_of(level.rooms[0].spawn)
	player.position = checkpoint
	add_child(player)
	add_child(projectiles)
	level.player = player
	boss.player = player
	puzzle_manager = PuzzleManager.new()
	for terminal in level.terminals:
		terminal["action"] = String(puzzle_manager.get_puzzle(String(terminal.puzzle)).get("action", ""))
	_spawn_enemies()
	camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.enabled = true
	camera.limit_left = 0
	camera.limit_right = int(level.world_width)
	camera.limit_top = 0
	camera.limit_bottom = 720
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	player.add_child(camera)
	_build_ui()
	audio = AudioManager.new()
	add_child(audio)
	_connect_signals()
	_update_hud()


func _build_ui() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)
	hud = Hud.new()
	hud_layer.add_child(hud)
	puzzle_ui = PuzzleUI.new()
	hud_layer.add_child(puzzle_ui)
	menus = Menus.new()
	hud_layer.add_child(menus)


func _connect_signals() -> void:
	player.hurt.connect(_on_player_hurt)
	player.shield_broken.connect(_on_shield_broken)
	player.died.connect(_on_player_died)
	player.pulsed.connect(func(): audio.play("pulse"))
	player.dashed.connect(func(): audio.play("dash"))
	boss.segment_removed.connect(_on_boss_segment_removed)
	boss.window_expired.connect(_on_boss_window_expired)
	boss.defeated.connect(_on_boss_defeated)
	boss.spawn_minion.connect(_on_boss_spawn_minion)
	level.capsule_collected.connect(_on_capsule_collected)
	puzzle_ui.completed.connect(_on_puzzle_completed)
	puzzle_ui.failed.connect(func(): audio.play("error"))
	puzzle_ui.closed.connect(_on_terminal_closed)
	menus.start_requested.connect(_start_game)
	menus.resume_requested.connect(_resume_game)
	menus.restart_room_requested.connect(_restart_room)
	menus.restart_game_requested.connect(_restart_game)
	GameState.cells_changed.connect(func(_cells): _update_hud())
	GameState.settings_changed.connect(_on_settings_changed)


func _spawn_enemies() -> void:
	for enemy in enemies:
		enemy.queue_free()
	enemies.clear()
	for spec in level.data.get("enemies", []):
		_add_enemy(spec)


func _add_enemy(spec: Dictionary) -> Node2D:
	var enemy: Node2D = ENEMY_SCRIPTS[String(spec.type)].new()
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy.configure(spec)
	enemy.player = player
	enemy.projectiles = projectiles
	enemy.destroyed.connect(_on_enemy_destroyed)
	add_child(enemy)
	move_child(enemy, level.get_index() + 1)
	enemies.append(enemy)
	return enemy


# --- Flow -------------------------------------------------------------------

func _start_game() -> void:
	game_started = true
	menus.title_overlay.hide()
	player.enabled = true
	audio.switch_music("explore")
	_enter_room(0, false)


func _restart_game() -> void:
	get_tree().paused = false
	GameState.reset_run()
	puzzle_manager = PuzzleManager.new()
	level.reset_state()
	_spawn_enemies()
	boss.reset_encounter()
	projectiles.clear()
	menus.victory_overlay.hide()
	game_started = true
	room_index = 0
	checkpoint = Level.vec_of(level.rooms[0].spawn)
	player.restore_at(checkpoint)
	audio.switch_music("explore")
	hud.show_status("Setor reiniciado.", 3.0)
	_update_hud()


func _restart_room() -> void:
	_resume_game()
	# Restarting mid-fight must not be a free heal: the Guardian restarts as on death.
	if _reset_boss_if_active():
		hud.show_status("Sala reiniciada. O Guardião reiniciou; as salas anteriores continuam resolvidas.", 3.0)
	_respawn()


func _enter_room(index: int, announce := true) -> void:
	room_index = index
	var room: Dictionary = level.rooms[index]
	checkpoint = Level.vec_of(room.spawn)
	GameState.current_room = String(room.id)
	GameState.reprogrammed_in_room = 0
	if announce:
		player.heal(player.max_health)
		hud.show_status("SALA %s · %s  —  checkpoint e vida restaurados" % [room.id, String(room.name).to_upper()], 3.5)
	else:
		hud.show_status("SALA %s · %s" % [room.id, String(room.name).to_upper()], 3.5)


func _process(delta: float) -> void:
	hud.tick(delta)
	_update_shake(delta)
	if not game_started or get_tree().paused or menus.victory_overlay.visible:
		return
	_track_room()
	if player.enabled and player.global_position.y > level.fall_limit_y:
		player.enabled = false
		_on_player_died()
		return
	_resolve_combat()
	_update_arena()
	hud.set_prompt(_interaction_prompt())
	_update_hud()


func _track_room() -> void:
	var room: Dictionary = level.room_at(player.global_position.x)
	var index: int = level.rooms.find(room)
	if index > room_index:
		_enter_room(index)


func _update_arena() -> void:
	if player.enabled and boss.state == boss.State.IDLE and player.global_position.x >= float(level.arena.trigger_x):
		boss.enter_arena()
		projectiles.min_x = float(level.arena.left_x)
		audio.switch_music("boss")
		hud.show_status("O Guardião do Firewall despertou! Rebata os projéteis de núcleo branco com J.", 4.0)
	if boss.state == boss.State.DEFEATED and level.portal_rect().grow(10).intersects(player.body_rect()):
		_show_victory()


# --- Combat -----------------------------------------------------------------

func _resolve_combat() -> void:
	var body: Rect2 = player.body_rect()
	projectiles.blockers.assign([level.laser_rect()] if level.lasers_active() else [])
	if level.lasers_active() and level.laser_rect().intersects(body):
		_damage_player(level.laser_rect().get_center().x)
	for enemy in enemies:
		if enemy.is_active() and enemy.is_harmful() and enemy.contact_rect().intersects(body):
			_damage_player(enemy.global_position.x)
	if boss.contact_rect().intersects(body):
		_damage_player(boss.global_position.x)
	if boss.floor_laser_active() and boss.floor_laser_rect().intersects(body):
		_damage_player(boss.global_position.x)
	_resolve_pulse()
	_resolve_projectiles(body)


func _resolve_pulse() -> void:
	if not player.pulse_active():
		return
	if player.pulse_id != _last_pulse_id:
		_last_pulse_id = player.pulse_id
		_pulse_hits.clear()
	var area: Rect2 = player.pulse_rect()
	for enemy in enemies:
		if enemy.is_active() and not _pulse_hits.has(enemy) and enemy.hurtbox().intersects(area):
			_pulse_hits.append(enemy)
			enemy.on_pulse()
	if not _pulse_hits.has(boss) and boss.state != boss.State.IDLE and boss.state != boss.State.DEFEATED and boss.hurtbox().intersects(area):
		_pulse_hits.append(boss)
		var was_vulnerable: bool = boss.state == boss.State.VULNERABLE
		boss.on_pulse()
		if was_vulnerable:
			audio.play("boss_hit")
	if player.is_parrying():
		for index in range(projectiles.items.size()):
			var projectile: Dictionary = projectiles.items[index]
			if bool(projectile.reflectable) and not bool(projectile.friendly) and area.grow(8.0).has_point(projectile.position):
				projectiles.reflect(index)
				GameState.add_cells(1)
				audio.play("parry")
				hud.show_status("Projétil rebatido! +1 célula", 1.5)


func _resolve_projectiles(body: Rect2) -> void:
	for index in range(projectiles.items.size() - 1, -1, -1):
		var projectile: Dictionary = projectiles.items[index]
		var pos: Vector2 = projectile.position
		if bool(projectile.friendly):
			var target := _friendly_target(pos)
			if target == boss:
				boss.hit_flash = 0.12
			elif target != null:
				if target.frail:
					target.on_pulse()
				else:
					target.stun()
			if target != null:
				projectiles.items.remove_at(index)
		elif body.grow(6.0).has_point(pos):
			projectiles.items.remove_at(index)
			_damage_player(pos.x - signf(projectile.velocity.x) * 20.0)


## Enemy (or the boss) hit by a reflected projectile at `pos`, if any.
func _friendly_target(pos: Vector2) -> Node2D:
	for enemy in enemies:
		if enemy.is_active() and enemy.state != enemy.State.ALLY and enemy.hurtbox().has_point(pos):
			return enemy
	if boss.state != boss.State.IDLE and boss.state != boss.State.DEFEATED and boss.hurtbox().has_point(pos):
		return boss
	return null


func _damage_player(from_x: float) -> void:
	player.take_damage(from_x)


func _on_shield_broken() -> void:
	audio.play("shield")
	hud.show_status("Escudo de Cache absorveu o golpe! Ele recarrega se você não for atingido.", 2.5)
	_impact_feedback()


func _on_player_hurt(health_left: int) -> void:
	audio.play("damage")
	if health_left > 0:
		hud.show_status("PATCH sofreu dano. Vida restante: %d" % health_left, 2.0)
	_impact_feedback()
	_update_hud()


## Hitstop + screen shake (GDD v1.0 §3.3); shake can be disabled in the pause menu.
func _impact_feedback() -> void:
	if GameState.screen_shake:
		shake_left = SHAKE_TIME
	Engine.time_scale = 0.05
	get_tree().create_timer(HITSTOP_TIME, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)


func _update_shake(delta: float) -> void:
	if camera == null:
		return
	if shake_left > 0.0:
		shake_left = maxf(0.0, shake_left - delta)
		camera.offset = Vector2(randf_range(-SHAKE_PIXELS, SHAKE_PIXELS), randf_range(-SHAKE_PIXELS, SHAKE_PIXELS))
	else:
		camera.offset = Vector2.ZERO


func _on_enemy_destroyed(enemy: Node2D) -> void:
	if enemy.reward_cells > 0:
		GameState.add_cells(enemy.reward_cells)
		audio.play("cell")
	if enemy.get_meta("minion", false):
		boss.minions_alive = maxi(0, boss.minions_alive - 1)


func _on_capsule_collected(_position: Vector2) -> void:
	GameState.add_cells(1)
	audio.play("cell")
	hud.show_status("+1 célula de energia (%d)" % GameState.cells, 1.5)


func _on_player_died() -> void:
	player.enabled = false
	terminal_open = false
	projectiles.clear()
	if _reset_boss_if_active():
		hud.show_status("PATCH caiu. O Guardião reiniciou; as salas anteriores continuam resolvidas.", 3.0)
	else:
		hud.show_status("PATCH caiu. Voltando ao início da sala...", 2.0)
	get_tree().create_timer(0.7).timeout.connect(_respawn)


## Resets the Guardian fight (and its terminals) when it is under way. Returns true if it did.
func _reset_boss_if_active() -> bool:
	if boss.state == boss.State.IDLE or boss.state == boss.State.DEFEATED:
		return false
	boss.reset_encounter()
	puzzle_manager.clear_boss_progress(boss.PUZZLES)
	_remove_minions()
	projectiles.clear()
	audio.switch_music("explore")
	return true


func _respawn() -> void:
	player.restore_at(checkpoint)
	_update_hud()


func _remove_minions() -> void:
	for index in range(enemies.size() - 1, -1, -1):
		if enemies[index].get_meta("minion", false):
			enemies[index].queue_free()
			enemies.remove_at(index)
	boss.minions_alive = 0


func _on_boss_spawn_minion(spawn_position: Vector2) -> void:
	var minion := _add_enemy({"type": "bit_rato", "range": [float(level.arena.left_x) + 60.0, spawn_position.x], "y": 620})
	minion.set_meta("minion", true)
	minion.position.x = spawn_position.x


func _on_boss_segment_removed(remaining: int) -> void:
	audio.play("boss_hit")
	if remaining > 0:
		hud.show_status("Segmento destruído! Restam %d. O Guardião mudou de padrão." % remaining, 3.5)
	_update_hud()


func _on_boss_window_expired() -> void:
	hud.show_status("A janela fechou. O código continua aprovado: volte ao terminal e aperte E para reabrir.", 4.0)


func _on_boss_defeated() -> void:
	level.set_portal_active(true)
	_remove_minions()
	audio.play("victory")
	audio.switch_music("explore")
	hud.show_status("Guardião derrotado! O setor religou. Entre no portal à direita.", 6.0)
	_update_hud()


func _show_victory() -> void:
	player.enabled = false
	game_started = false
	hud.set_prompt("")
	menus.victory_overlay.show()


# --- Input --------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.pressed and event.keycode == KEY_ESCAPE:
		if terminal_open:
			puzzle_ui.close()
		elif paused_by_player:
			_resume_game()
		elif game_started and not menus.victory_overlay.visible:
			_pause_game()
		get_viewport().set_input_as_handled()
		return
	if not game_started or get_tree().paused or menus.victory_overlay.visible:
		return
	match event.physical_keycode:
		KEY_SPACE:
			if event.pressed:
				player.queue_jump()
			else:
				player.release_jump()
		KEY_J:
			if event.pressed:
				player.request_pulse()
		KEY_K, KEY_SHIFT:
			if event.pressed:
				player.request_dash()
		KEY_E:
			if event.pressed:
				_interact()
		_:
			return
	get_viewport().set_input_as_handled()


# --- Terminals and reprogramming ---------------------------------------------

## Returns {kind, puzzle, enemy?} for the closest interaction, or {}.
func _nearest_interaction() -> Dictionary:
	for enemy in enemies:
		if enemy.can_reprogram() and player.global_position.distance_to(enemy.global_position) < INTERACT_RANGE:
			return {"kind": "reprogram", "puzzle": enemy.reprogram_puzzle, "enemy": enemy}
	for terminal in level.terminals:
		var puzzle_id := String(terminal.puzzle)
		if not level.is_done(String(terminal.action)) and player.global_position.distance_to(Level.vec_of(terminal.pos)) < INTERACT_RANGE:
			return {"kind": "terminal", "puzzle": puzzle_id}
	if boss.state == boss.State.PROTECTED and player.global_position.distance_to(Level.vec_of(level.arena.terminal)) < INTERACT_RANGE + 15.0:
		return {"kind": "boss", "puzzle": boss.puzzle_for_phase()}
	return {}


func _interaction_prompt() -> String:
	var interaction := _nearest_interaction()
	if interaction.is_empty():
		if boss.state == boss.State.DEFEATED:
			return "Entre no portal para restaurar o setor  →"
		return ""
	var puzzle_id := String(interaction.puzzle)
	if interaction.kind == "reprogram":
		return "[E] REPROGRAMAR" if not puzzle_manager.is_solved(puzzle_id) else "[E] APLICAR CÓDIGO JÁ APROVADO"
	if puzzle_manager.is_solved(puzzle_id):
		return "[E] REEXECUTAR CÓDIGO APROVADO"
	return "[E] ACESSAR TERMINAL"


func _interact() -> void:
	var interaction := _nearest_interaction()
	if interaction.is_empty():
		return
	var puzzle_id := String(interaction.puzzle)
	reprogram_target = interaction.get("enemy", null)
	if puzzle_manager.is_solved(puzzle_id):
		_apply_solution(puzzle_id)
		return
	_open_terminal(puzzle_id)


func _open_terminal(puzzle_id: String) -> void:
	if puzzle_id.begins_with("p03") and not boss.begin_edit():
		return
	terminal_open = true
	get_tree().paused = true
	audio.play("terminal")
	hud.set_prompt("")
	puzzle_ui.open_puzzle(puzzle_manager, puzzle_id)


func _on_puzzle_completed(_action: String) -> void:
	var message := _apply_solution(puzzle_ui.puzzle_id)
	if not message.is_empty():
		puzzle_ui.result_label.text = message


## Applies a validated puzzle to the world, honouring its cell requirement.
## Returns a note for the terminal when the world is still missing something.
func _apply_solution(puzzle_id: String) -> String:
	var action := String(puzzle_manager.get_puzzle(puzzle_id).get("action", ""))
	var requirement: Dictionary = puzzle_manager.requirement(puzzle_id)
	var needed := int(requirement.get("cells", 0))
	if needed > 0 and bool(requirement.get("consume", false)):
		if GameState.cells < needed:
			var note := "✓ Código aprovado, mas faltam células: %d / %d. Rebata projéteis (J no momento certo) e volte ao terminal." % [GameState.cells, needed]
			hud.show_status(note, 4.5)
			audio.play("warning")
			return note
		GameState.spend_cells(needed)
	if not Dispatcher.dispatch(action, level, boss, reprogram_target):
		return ""
	audio.play("reprogram" if action == "reprogramar" else "success")
	_announce(action, puzzle_id)
	if needed > 0 and not bool(requirement.get("consume", false)) and GameState.cells < needed:
		var bridge_note := "✓ Código aprovado! A ponte aparece quando houver %d células (agora: %d)." % [needed, GameState.cells]
		hud.show_status(bridge_note, 4.5)
		return bridge_note
	_update_hud()
	return ""


func _announce(action: String, _puzzle_id: String) -> void:
	match action:
		"etapa_variaveis":
			hud.show_status("carga = 4. O elevador foi ligado: suba nele!", 4.0)
		"etapa_condicionais":
			hud.show_status("Condição aprovada. A porta de segurança abriu!", 4.0)
		"ponte_ativada":
			hud.show_status("A ponte se materializou!", 4.0)
		"lasers_desligados":
			hud.show_status("Os lasers pararam. A torreta adiante ainda está ativa!", 4.0)
		"escudo_removido":
			hud.show_status("Escudo aberto! Corra até o Guardião e acerte o núcleo com J (2 vezes).", 4.0)
		"reprogramar":
			GameState.add_cells(2)
			GameState.reprogrammed_in_room += 1
			var note := "Inimigo reprogramado! +2 células."
			if GameState.reprogrammed_in_room == 3:
				player.heal(1)
				note += " +1 vida por 3 reprogramações na sala."
			hud.show_status(note, 3.5)


func _on_terminal_closed() -> void:
	terminal_open = false
	get_tree().paused = paused_by_player
	boss.cancel_edit()
	reprogram_target = null
	_update_hud()


# --- Pause and settings --------------------------------------------------------

func _pause_game() -> void:
	paused_by_player = true
	get_tree().paused = true
	menus.pause_overlay.show()


func _resume_game() -> void:
	paused_by_player = false
	get_tree().paused = terminal_open
	menus.pause_overlay.hide()


func _on_settings_changed() -> void:
	var new_max := int(GameState.tuning("health"))
	if new_max != player.max_health:
		var gained: int = new_max - player.max_health
		player.max_health = new_max
		player.health = clampi(player.health + maxi(0, gained), 1, new_max)
	_update_hud()


func _update_hud() -> void:
	if hud == null:
		return
	hud.update_player(player.health, player.max_health, player.shield_ready)
	hud.update_cells(GameState.cells)
	var room: Dictionary = level.rooms[room_index]
	var objective: String = level.objective_for(room)
	if boss.state == boss.State.DEFEATED:
		objective = "1-4 ARENA · Entre no portal"
	hud.set_objective(objective)
	hud.update_boss(boss, boss.phase_count)
