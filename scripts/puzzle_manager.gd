extends RefCounted

const Validator = preload("res://scripts/puzzle_validator.gd")
const CodeRunner = preload("res://scripts/code_runner.gd")
const PATHS := {
	"t01_variaveis": "res://data/puzzles/t01_variaveis.json",
	"t02_condicionais": "res://data/puzzles/t02_condicionais.json",
	"t03_loops": "res://data/puzzles/t03_loops.json",
	"p01_ponte": "res://data/puzzles/p01_ponte.json",
	"p02_lasers": "res://data/puzzles/p02_lasers.json",
	"p03_escudo": "res://data/puzzles/p03_escudo.json",
	"p03_nucleo": "res://data/puzzles/p03_nucleo.json",
	"p03_bloqueio": "res://data/puzzles/p03_bloqueio.json",
	"r01_drone": "res://data/puzzles/r01_drone.json",
	"r02_torreta": "res://data/puzzles/r02_torreta.json",
}
const BOSS_PUZZLES := ["p03_escudo", "p03_nucleo", "p03_bloqueio"]

var puzzles: Dictionary = {}
var drafts: Dictionary = {}
var code_drafts: Dictionary = {}
var attempts: Dictionary = {}
var solved: Dictionary = {}


func _init() -> void:
	for puzzle_id in PATHS:
		var file := FileAccess.open(PATHS[puzzle_id], FileAccess.READ)
		if file == null:
			push_error("Puzzle missing: " + String(puzzle_id))
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if typeof(parsed) != TYPE_DICTIONARY:
			push_error("Invalid puzzle data: " + String(puzzle_id))
			continue
		puzzles[puzzle_id] = parsed


func get_puzzle(puzzle_id: String) -> Dictionary:
	return puzzles.get(puzzle_id, {})


func get_draft(puzzle_id: String) -> Dictionary:
	if drafts.has(puzzle_id):
		return drafts[puzzle_id].duplicate()
	var answer := {}
	for field in get_puzzle(puzzle_id).get("fields", []):
		answer[String(field.get("key", ""))] = String(field.get("default", ""))
	return answer


func save_draft(puzzle_id: String, answer: Dictionary) -> void:
	drafts[puzzle_id] = answer.duplicate()


func get_code_draft(puzzle_id: String, language: String) -> String:
	return String(code_drafts.get(puzzle_id + ":" + language, ""))


func save_code_draft(puzzle_id: String, language: String, source: String) -> void:
	code_drafts[puzzle_id + ":" + language] = source


func submit_code(puzzle_id: String, language: String, source: String) -> Dictionary:
	if not puzzles.has(puzzle_id):
		return {"passed": false, "results": [], "feedback": "Desafio indisponível."}
	save_code_draft(puzzle_id, language, source)
	attempts[puzzle_id] = int(attempts.get(puzzle_id, 0)) + 1
	var result: Dictionary = CodeRunner.validate(puzzles[puzzle_id], language, source)
	if result.passed:
		solved[puzzle_id] = true
	return result


func submit(puzzle_id: String, answer: Dictionary) -> Dictionary:
	if not puzzles.has(puzzle_id):
		return {"passed": false, "results": [], "feedback": "Desafio indisponível."}
	save_draft(puzzle_id, answer)
	attempts[puzzle_id] = int(attempts.get(puzzle_id, 0)) + 1
	var result: Dictionary = Validator.validate(puzzles[puzzle_id], answer)
	if result.passed:
		solved[puzzle_id] = true
	return result


func is_solved(puzzle_id: String) -> bool:
	return bool(solved.get(puzzle_id, false))


func clear_boss_progress() -> void:
	for puzzle_id in BOSS_PUZZLES:
		solved.erase(puzzle_id)
		drafts.erase(puzzle_id)
		attempts.erase(puzzle_id)


## World input declared by the puzzle, e.g. {"cells": 3, "consume": true} (GDD v1.0 §3.4).
func requirement(puzzle_id: String) -> Dictionary:
	return get_puzzle(puzzle_id).get("requires", {})
