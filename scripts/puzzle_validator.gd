extends RefCounted

const CodeRunner = preload("res://scripts/code_runner.gd")
const BLOCK_STEP_LIMIT := 60


## Evaluates a small, predefined grammar. Player text is never executed.
static func validate(puzzle: Dictionary, answer: Dictionary) -> Dictionary:
	match String(puzzle.get("guided_mode", "fields")):
		"debug":
			return _validate_debug(puzzle, answer)
		"blocks":
			return _compare_cases(puzzle, func(test_case): return run_blocks(puzzle, answer.get("order", []), test_case))
	if puzzle.has("code_template"):
		return CodeRunner.validate(puzzle, "Python", compose_template(String(puzzle.code_template), answer))
	var results: Array[Dictionary] = []
	var passed := true
	var first_failure := ""
	for test_case in puzzle.get("cases", []):
		var actual: Variant = _evaluate(String(puzzle.get("rule", "")), answer, test_case, puzzle)
		var expected: Variant = test_case.get("expected", false)
		var ok: bool = actual == expected
		results.append({"description": String(test_case.get("description", "")), "passed": ok, "actual": actual, "expected": expected})
		if not ok and first_failure.is_empty():
			first_failure = String(test_case.get("description", ""))
			passed = false
	return {"passed": passed, "results": results, "feedback": first_failure}


static func _evaluate(rule: String, answer: Dictionary, test_case: Dictionary, puzzle: Dictionary = {}) -> Variant:
	match rule:
		"intro_variables":
			return int(test_case.get("energia", 0)) + int(answer.get("bonus", 0))
		"intro_condition":
			return _compare(int(test_case.get("vidas", 0)), String(answer.get("operador", "")), 0)
		"intro_loop":
			var limit := int(test_case.get("limite", 0))
			match String(answer.get("fim", "")):
				"<": return limit
				"<=": return limit + 1
			return 0
		"threshold":
			return _compare(int(test_case.get("celulas", -1)), String(answer.get("operador", "")), int(answer.get("minimo", -1)))
		"inverted_sensor":
			return _condition(String(answer.get("condicao", "")), "sensor_ativo", bool(test_case.get("sensor_ativo", false)))
		"shield_open":
			return _condition(String(answer.get("condicao", "")), "escudo_ativo", bool(test_case.get("escudo_ativo", false)))
		"negation":
			var variable := String(puzzle.get("variable", ""))
			return _condition(String(answer.get("condicao", "")), variable, bool(test_case.get(variable, false)))
		"comparison":
			var variable := String(puzzle.get("variable", ""))
			return _compare(int(test_case.get(variable, 0)), String(answer.get("operador", "")), int(answer.get("minimo", 0)))
		"compound":
			var bool_var := String(puzzle.get("bool_var", ""))
			var num_var := String(puzzle.get("num_var", ""))
			var left := _condition(String(answer.get("condicao", "")), bool_var, bool(test_case.get(bool_var, false)))
			var right := _compare(int(test_case.get(num_var, 0)), String(answer.get("operador", "")), int(answer.get("minimo", 0)))
			return left or right if String(answer.get("conector", "")) == "or" else left and right
		"boss_combined":
			var shield_ok := _condition(String(answer.get("condicao", "")), "escudo_ativo", bool(test_case.get("escudo_ativo", false)))
			var energy_ok := _compare(int(test_case.get("energia", -1)), String(answer.get("operador", "")), int(answer.get("minimo", -1)))
			return shield_ok and energy_ok
	return false


static func _compare(value: int, operator: String, minimum: int) -> bool:
	match operator:
		">=":
			return value >= minimum
		">":
			return value > minimum
		"==":
			return value == minimum
		"<":
			return value < minimum
		"<=":
			return value <= minimum
	return false


static func _condition(expression: String, variable: String, value: bool) -> bool:
	if expression == variable:
		return value
	if expression == "not " + variable:
		return not value
	return false


static func compose_template(template: String, answer: Dictionary) -> String:
	var code := template
	for key in answer:
		code = code.replace("{" + String(key) + "}", String(answer[key]))
	return code


## Debug mode: the player replaces exactly one line. The program's evaluated line (the one the
## puzzle tests) is run through the same interpreter as typed code, in Python syntax.
static func debug_line(puzzle: Dictionary, answer: Dictionary) -> String:
	var program: Array = puzzle.get("program", [])
	var target := int(puzzle.get("evaluated_line", 0))
	if int(answer.get("line", -1)) == target and answer.has("text"):
		return String(answer.text)
	return String(program[target].get("text", "")) if target < program.size() else ""


static func _validate_debug(puzzle: Dictionary, answer: Dictionary) -> Dictionary:
	var result := CodeRunner.validate(puzzle, "Python", debug_line(puzzle, answer))
	var chosen := int(answer.get("line", -1))
	if not result.passed and chosen >= 0 and chosen != int(puzzle.get("evaluated_line", 0)):
		result["feedback"] = "A linha %d não causava o erro. %s" % [chosen + 1, String(result.get("feedback", ""))]
	return result


## Blocks mode: one turn runs the blocks in the chosen order. `action` records i,
## `count` adds one to i and `stop` leaves the loop when i == n.
static func run_blocks(puzzle: Dictionary, order: Array, test_case: Dictionary) -> Array:
	var blocks: Array = puzzle.get("blocks", [])
	var n := int(test_case.get("n", 0))
	var index := 0
	var actions: Array = []
	for _turn in range(BLOCK_STEP_LIMIT):
		for block_index in order:
			match String(blocks[int(block_index)].get("op", "")):
				"action":
					actions.append(index)
				"count":
					index += 1
				"stop":
					if index == n:
						return actions
	return actions


static func _compare_cases(puzzle: Dictionary, evaluate: Callable) -> Dictionary:
	var results: Array[Dictionary] = []
	var first_failure := ""
	for test_case in puzzle.get("cases", []):
		var actual: Variant = evaluate.call(test_case)
		var expected: Variant = test_case.get("expected", false)
		var ok: bool = CodeRunner.values_equal(actual, expected)
		results.append({"description": String(test_case.get("description", "")), "passed": ok, "actual": actual, "expected": expected})
		if not ok and first_failure.is_empty():
			first_failure = String(test_case.get("description", "")) + " (esperado: %s; obtido: %s)" % [CodeRunner.display(expected), CodeRunner.display(actual)]
	return {"passed": first_failure.is_empty(), "results": results, "feedback": first_failure}
