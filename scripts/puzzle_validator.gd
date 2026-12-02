extends RefCounted

## Evaluates a small, predefined grammar. Player text is never executed.
static func validate(puzzle: Dictionary, answer: Dictionary) -> Dictionary:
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
