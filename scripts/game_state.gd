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
const SETTINGS_SECTION := "options"

var cells := 0
var difficulty := "normal"
var text_scale := 1.0
var screen_shake := true
var current_room := ""
var reprogrammed_in_room := 0
## Options (difficulty, text size, shake) survive restarts. Tests turn this off.
var persist := true
var settings_path := "user://settings.cfg"


func _ready() -> void:
	load_settings()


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
		save_settings()
		settings_changed.emit()


func cycle_text_scale() -> void:
	var index := TEXT_SCALES.find(text_scale)
	text_scale = TEXT_SCALES[(index + 1) % TEXT_SCALES.size()]
	save_settings()
	settings_changed.emit()


func toggle_screen_shake() -> void:
	screen_shake = not screen_shake
	save_settings()
	settings_changed.emit()


func save_settings() -> void:
	if not persist:
		return
	var config := ConfigFile.new()
	config.set_value(SETTINGS_SECTION, "difficulty", difficulty)
	config.set_value(SETTINGS_SECTION, "text_scale", text_scale)
	config.set_value(SETTINGS_SECTION, "screen_shake", screen_shake)
	config.save(settings_path)


## Invalid or missing values fall back to the defaults.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) != OK:
		return
	var saved_difficulty := String(config.get_value(SETTINGS_SECTION, "difficulty", "normal"))
	difficulty = saved_difficulty if DIFFICULTY.has(saved_difficulty) else "normal"
	var saved_scale := float(config.get_value(SETTINGS_SECTION, "text_scale", 1.0))
	text_scale = saved_scale if TEXT_SCALES.has(saved_scale) else 1.0
	screen_shake = bool(config.get_value(SETTINGS_SECTION, "screen_shake", true))
