extends Node

## Global progress and settings (GDD v1.0 §15). Registered as the GameState autoload.

signal cells_changed(cells: int)
signal settings_changed

const MAX_CELLS := 9
const DIFFICULTY := {
	"normal": {"health": 3, "shield_recharge": 6.0, "projectile_scale": 1.0, "windup_scale": 1.0, "invulnerability": 1.1, "stun_time": 1.5},
	"assistido": {"health": 4, "shield_recharge": 4.0, "projectile_scale": 0.7, "windup_scale": 1.5, "invulnerability": 1.5, "stun_time": 2.5},
}
const TEXT_SCALES := [1.0, 1.25, 1.5]

var cells := 0
var difficulty := "normal"
var text_scale := 1.0
var screen_shake := true
var current_room := ""
var reprogrammed_in_room := 0


func reset_run() -> void:
	cells = 0
	current_room = ""
	reprogrammed_in_room = 0
	cells_changed.emit(cells)


func add_cells(amount: int) -> void:
	cells = clampi(cells + amount, 0, MAX_CELLS)
	cells_changed.emit(cells)


func spend_cells(amount: int) -> bool:
	if cells < amount:
		return false
	cells -= amount
	cells_changed.emit(cells)
	return true


func tuning(key: String) -> float:
	return float(DIFFICULTY[difficulty][key])


func set_difficulty(value: String) -> void:
	if DIFFICULTY.has(value):
		difficulty = value
		settings_changed.emit()


func cycle_text_scale() -> void:
	var index := TEXT_SCALES.find(text_scale)
	text_scale = TEXT_SCALES[(index + 1) % TEXT_SCALES.size()]
	settings_changed.emit()


func toggle_screen_shake() -> void:
	screen_shake = not screen_shake
	settings_changed.emit()
