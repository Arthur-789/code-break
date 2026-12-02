extends Node

## Sound effects and looping music (GDD v1.0 §12).

const CUES := ["terminal", "success", "error", "damage", "boss_hit", "victory", "pulse", "parry", "dash", "shield", "cell", "warning", "reprogram"]

var sounds: Dictionary = {}
var music_player: AudioStreamPlayer
var music_mode := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for cue in CUES:
		var player_node := AudioStreamPlayer.new()
		player_node.stream = load("res://audio/" + cue + ".wav")
		player_node.volume_db = -7.0
		add_child(player_node)
		sounds[cue] = player_node
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -13.0
	music_player.finished.connect(_on_music_finished)
	add_child(music_player)


func play(cue: String) -> void:
	if sounds.has(cue):
		sounds[cue].play()


func switch_music(mode: String) -> void:
	if music_mode == mode and music_player.playing:
		return
	music_mode = mode
	music_player.stop()
	music_player.stream = load("res://audio/" + mode + ".wav")
	music_player.play()


func stop_all() -> void:
	music_mode = ""
	music_player.stop()
	for cue in sounds:
		sounds[cue].stop()


func _on_music_finished() -> void:
	if not music_mode.is_empty():
		music_player.play()
