extends Node2D

## Data-driven sector built from data/levels/*.json (GDD v1.0 §8, §15).
## Geometry, terminals, interactive objects and enemy spawns come from the file;
## this script only builds collisions, applies whitelisted actions and draws.

signal capsule_collected(position: Vector2)

const ELEVATOR_SPEED := 140.0

var data: Dictionary = {}
var world_width := 1280.0
var fall_limit_y := 760.0
var rooms: Array = []
var terminals: Array = []
var arena: Dictionary = {}
var player: CharacterBody2D

var done_actions: Dictionary = {}
var gate_shapes: Array[CollisionShape2D] = []
var bridge_shape: CollisionShape2D
var laser_shape: CollisionShape2D
var elevator: AnimatableBody2D
var elevator_base_y := 0.0
var capsules_left: Array[Vector2] = []
var portal_active := false
var bridge_powered := false
var animation_time := 0.0
var _floor_rects: Array[Rect2] = []
var _platform_rects: Array[Rect2] = []
var _pit_rects: Array[Rect2] = []


static func load_data(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Level missing: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


static func rect_of(values: Array) -> Rect2:
	return Rect2(float(values[0]), float(values[1]), float(values[2]), float(values[3]))


static func vec_of(values: Array) -> Vector2:
	return Vector2(float(values[0]), float(values[1]))


func setup(level_data: Dictionary) -> void:
	data = level_data
	world_width = float(data.get("world_width", 1280))
	fall_limit_y = float(data.get("fall_limit_y", 760))
	rooms = data.get("rooms", [])
	terminals = data.get("terminals", [])
	arena = data.get("arena", {})
	for values in data.get("floors", []):
		_floor_rects.append(rect_of(values))
		_add_solid_rect(rect_of(values))
	for values in data.get("platforms", []):
		_platform_rects.append(rect_of(values))
		_add_solid_rect(rect_of(values))
	for values in data.get("pits", []):
		_pit_rects.append(rect_of(values))
	for gate in data.get("gates", []):
		gate_shapes.append(_add_solid_rect(rect_of(gate.rect)))
	if data.has("bridge"):
		bridge_shape = _add_solid_rect(rect_of(data.bridge.rect))
		bridge_shape.disabled = true
	if data.has("lasers"):
		laser_shape = _add_solid_rect(rect_of(data.lasers.rect))
	if data.has("elevator"):
		var rect := rect_of(data.elevator.rect)
		elevator = AnimatableBody2D.new()
		elevator.position = rect.position + rect.size / 2.0
		elevator.collision_layer = 1
		elevator.collision_mask = 0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		elevator.add_child(collision)
		add_child(elevator)
		elevator_base_y = elevator.position.y
	reset_state()


func reset_state() -> void:
	done_actions.clear()
	for shape in gate_shapes:
		shape.set_deferred("disabled", false)
	if bridge_shape != null:
		bridge_shape.set_deferred("disabled", true)
	if laser_shape != null:
		laser_shape.set_deferred("disabled", false)
	if elevator != null:
		elevator.position.y = elevator_base_y
	capsules_left.clear()
	for values in data.get("capsules", []):
		capsules_left.append(vec_of(values))
	portal_active = false
	bridge_powered = false
	queue_redraw()


## Only actions named in the level data can change the world.
func handles(action: String) -> bool:
	if data.get("elevator", {}).get("armed_by", "") == action:
		return true
	if data.get("bridge", {}).get("armed_by", "") == action:
		return true
	if data.get("lasers", {}).get("disabled_by", "") == action:
		return true
	for gate in data.get("gates", []):
		if gate.get("opened_by", "") == action:
			return true
	return false


func apply_action(action: String) -> bool:
	if not handles(action):
		return false
	done_actions[action] = true
	for index in range(gate_shapes.size()):
		if data.gates[index].get("opened_by", "") == action:
			gate_shapes[index].set_deferred("disabled", true)
	if data.has("lasers") and data.lasers.get("disabled_by", "") == action:
		laser_shape.set_deferred("disabled", true)
	_refresh_bridge()
	queue_redraw()
	return true


func is_done(action: String) -> bool:
	return bool(done_actions.get(action, false))


func lasers_active() -> bool:
	return data.has("lasers") and not is_done(String(data.lasers.get("disabled_by", "")))


func laser_rect() -> Rect2:
	return rect_of(data.lasers.rect) if data.has("lasers") else Rect2()


func bridge_armed() -> bool:
	return data.has("bridge") and is_done(String(data.bridge.get("armed_by", "")))


## Once energised the bridge stays solid, even if cells are spent later.
func bridge_solid() -> bool:
	if not bridge_powered and bridge_armed() and GameState.cells >= int(data.bridge.get("requires_cells", 0)):
		bridge_powered = true
	return bridge_powered


func elevator_armed() -> bool:
	return data.has("elevator") and is_done(String(data.elevator.get("armed_by", "")))


func set_portal_active(value: bool) -> void:
	portal_active = value
	queue_redraw()


func portal_rect() -> Rect2:
	return rect_of(arena.portal) if arena.has("portal") else Rect2()


func room_at(x: float) -> Dictionary:
	var current: Dictionary = rooms[0] if not rooms.is_empty() else {}
	for room in rooms:
		if x >= float(room.x):
			current = room
	return current


func objective_for(room: Dictionary) -> String:
	for objective in room.get("objectives", []):
		var until := String(objective.get("until", ""))
		if until.is_empty() or not is_done(until):
			return String(objective.get("text", ""))
	return ""


func _refresh_bridge() -> void:
	if bridge_shape != null:
		bridge_shape.set_deferred("disabled", not bridge_solid())


func _add_solid_rect(rect: Rect2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2.0
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return collision


func _physics_process(delta: float) -> void:
	if elevator != null and player != null:
		var rect := rect_of(data.elevator.rect)
		var top := elevator.position.y - rect.size.y / 2.0
		var riding: bool = player.is_on_floor() and absf(player.global_position.x - elevator.position.x) < rect.size.x / 2.0 + 6.0 and absf(player.global_position.y + 23.0 - top) < 8.0
		var target := elevator_base_y - float(data.elevator.rise) if elevator_armed() and riding else elevator_base_y
		elevator.position.y = move_toward(elevator.position.y, target, ELEVATOR_SPEED * delta)


func _process(delta: float) -> void:
	animation_time += delta
	_refresh_bridge()
	if player != null:
		for index in range(capsules_left.size() - 1, -1, -1):
			if player.global_position.distance_to(capsules_left[index]) < 30.0:
				var collected := capsules_left[index]
				capsules_left.remove_at(index)
				capsule_collected.emit(collected)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, world_width, 720), Color("0a1024"))
	for x in range(0, int(world_width), 80):
		draw_line(Vector2(x, 0), Vector2(x, 620), Color("152544"), 1.0)
	for y in range(0, 620, 80):
		draw_line(Vector2(0, y), Vector2(world_width, y), Color("12213c"), 1.0)
	for i in range(0, int(world_width / 116.0) + 1):
		var tower_x := float(i * 116 + 30)
		var tower_h := float(90 + ((i * 71) % 170))
		draw_rect(Rect2(tower_x, 620 - tower_h, 50, tower_h), Color("101d36"))
		draw_rect(Rect2(tower_x + 11, 630 - tower_h, 5, 6), Color("1d516b"))
		draw_rect(Rect2(tower_x + 30, 653 - tower_h, 5, 6), Color("1d516b"))
	for rect in _floor_rects + _platform_rects:
		draw_rect(rect, Color("18273d"))
		draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 5), Color("3c7585"))
		for stripe_x in range(int(rect.position.x) + 18, int(rect.end.x) - 5, 34):
			if rect.size.y > 30.0:
				draw_rect(Rect2(stripe_x, rect.position.y + 20, 13, 3), Color("245061"))
	for pit in _pit_rects:
		draw_rect(pit, Color("210f2d"))
		draw_line(pit.position, Vector2(pit.end.x, pit.position.y), Color("e55c86"), 3.0)
	_draw_signs()
	_draw_bridge()
	_draw_elevator()
	_draw_gates()
	_draw_lasers()
	for terminal in terminals:
		_draw_terminal(vec_of(terminal.pos), not is_done(_terminal_action(terminal)))
	if arena.has("terminal"):
		_draw_terminal(vec_of(arena.terminal), true)
	for capsule in capsules_left:
		var bob := sin(animation_time * 3.0 + capsule.x) * 3.0
		draw_rect(Rect2(capsule.x - 7, capsule.y - 11 + bob, 14, 22), Color("0d2a3a"))
		draw_rect(Rect2(capsule.x - 5, capsule.y - 8 + bob, 10, 16), Color("6ce8e6"))
		draw_rect(Rect2(capsule.x - 3, capsule.y - 14 + bob, 6, 3), Color("f8b46f"))
	for room in rooms:
		if float(room.x) > 0.0:
			var flag_x := float(room.x) + 20.0
			draw_rect(Rect2(flag_x, 545, 5, 75), Color("6ce8e6"))
			draw_rect(Rect2(flag_x + 2, 545, 30, 18), Color("267984"))
	if arena.has("portal"):
		var portal := portal_rect()
		draw_rect(portal, Color("15364a"))
		draw_rect(portal.grow(-10), Color("52c9c5") if portal_active else Color("40546a"))
		draw_rect(portal.grow(-20), Color("1a6d78") if portal_active else Color("10233a"))


func _terminal_action(terminal: Dictionary) -> String:
	return String(terminal.get("action", ""))


func _draw_signs() -> void:
	var font := ThemeDB.fallback_font
	for sign in data.get("signs", []):
		var pos := vec_of(sign.pos)
		var text := String(sign.text)
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		draw_rect(Rect2(pos.x - 6, pos.y - 17, width + 12, 24), Color("0f2036", 0.85))
		draw_rect(Rect2(pos.x - 6, pos.y + 7, width + 12, 2), Color("3c7585"))
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("a7eee9"))


func _draw_bridge() -> void:
	if not data.has("bridge"):
		return
	var rect := rect_of(data.bridge.rect)
	if bridge_solid():
		draw_rect(rect, Color("226976"))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 5)), Color("6ce8e6"))
	elif bridge_armed():
		var filled := float(GameState.cells) / maxf(1.0, float(data.bridge.requires_cells))
		for x in range(int(rect.position.x) + 10, int(rect.end.x) - 10, 30):
			var lit := (float(x) - rect.position.x) / rect.size.x < filled
			draw_rect(Rect2(x, rect.position.y + 2, 22, 8), Color("6ce8e6", 0.7) if lit else Color("3b5566", 0.6))
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(rect.size.x / 2.0 - 130, -16), "FALTANDO ENERGIA  %d / %d CÉLULAS" % [GameState.cells, int(data.bridge.requires_cells)], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f6ca8e"))
	else:
		for x in range(int(rect.position.x) + 15, int(rect.end.x) - 5, 34):
			draw_rect(Rect2(x, rect.position.y + 4, 20, 4), Color("7b416f"))


func _draw_elevator() -> void:
	if elevator == null:
		return
	var rect := rect_of(data.elevator.rect)
	var top := elevator.position.y - rect.size.y / 2.0
	var body := Rect2(rect.position.x, top, rect.size.x, rect.size.y + (elevator_base_y - elevator.position.y))
	draw_rect(body, Color("1c3149"))
	draw_rect(Rect2(rect.position.x, top, rect.size.x, 6), Color("6ce8e6") if elevator_armed() else Color("7b416f"))
	var floors := int(data.elevator.get("floors", 4))
	var risen := (elevator_base_y - elevator.position.y) / float(data.elevator.rise)
	for index in range(floors):
		var lit := elevator_armed() and risen >= float(index) / float(floors) - 0.01
		draw_rect(Rect2(rect.position.x - 20, rect.position.y - 12 - index * 40, 10, 24), Color("6ce8e6") if lit else Color("2a3d52"))
	var label := "carga = %d" % floors if elevator_armed() else "carga = ?"
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x - 6, rect.position.y + 50), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f6ca8e"))


func _draw_gates() -> void:
	for index in range(gate_shapes.size()):
		var rect := rect_of(data.gates[index].rect)
		if not is_done(String(data.gates[index].opened_by)):
			draw_rect(rect, Color("bc6b8e", 0.55))
			for stripe_y in range(int(rect.position.y) + 7, int(rect.end.y) - 5, 26):
				draw_rect(Rect2(rect.position.x + 4, stripe_y, rect.size.x - 8, 5), Color("ffb78c"))
		else:
			draw_rect(Rect2(rect.position.x + 5, rect.position.y + 5, 5, rect.size.y - 10), Color("3c8a91", 0.35))


func _draw_lasers() -> void:
	if not data.has("lasers"):
		return
	var rect := laser_rect()
	if lasers_active():
		for offset in [0.0, 25.0, 50.0]:
			draw_rect(Rect2(rect.position.x + 3 + offset, rect.position.y, 8, rect.size.y), Color("fa6477"))
			draw_rect(Rect2(rect.position.x + offset, rect.position.y, 14, 8), Color("ffbd81"))
	else:
		draw_rect(Rect2(rect.position.x - 2, rect.position.y, rect.size.x, 8), Color("285a65"))


func _draw_terminal(pos: Vector2, active: bool) -> void:
	var color := Color("63ddd8") if active else Color("397077")
	draw_rect(Rect2(pos.x - 20, pos.y - 35, 40, 60), Color("0a172c"))
	draw_rect(Rect2(pos.x - 17, pos.y - 32, 34, 44), color)
	draw_rect(Rect2(pos.x - 12, pos.y - 27, 24, 22), Color("132e42"))
	draw_rect(Rect2(pos.x - 7, pos.y - 20, 14, 3), color)
	draw_rect(Rect2(pos.x - 10, pos.y + 18, 20, 5), Color("f8b46f"))
