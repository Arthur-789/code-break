extends RefCounted

## Small, deterministic interpreter for the fragments taught by the game.
## It never evaluates player text as GDScript or starts an external process.
const LANGUAGES := ["Python", "JavaScript", "C", "Java"]


static func validate(puzzle: Dictionary, language: String, source: String) -> Dictionary:
	if language not in LANGUAGES:
		return _error("Escolha uma linguagem disponível.")
	var code := source.strip_edges()
	if code.is_empty() or code.length() > 160 or code.contains("\n") or code.contains("\r"):
		return _error("Escreva um único trecho de até 160 caracteres.")
	var results: Array[Dictionary] = []
	var first_failure := ""
	for test_case in puzzle.get("cases", []):
		var execution: Dictionary = _run(String(puzzle.get("code_kind", "condition")), String(puzzle.get("rule", "")), language, code, test_case)
		if not execution.valid:
			return _error(String(execution.error))
		var expected: Variant = test_case.get("expected", false)
		var actual: Variant = execution.value
		var ok: bool = actual == expected
		results.append({"description": String(test_case.get("description", "")), "passed": ok, "actual": actual, "expected": expected})
		if not ok and first_failure.is_empty():
			first_failure = String(test_case.get("description", "")) + " (esperado: %s; obtido: %s)" % [str(expected), str(actual)]
	return {"passed": first_failure.is_empty(), "results": results, "feedback": first_failure}


static func _error(message: String) -> Dictionary:
	return {"passed": false, "results": [], "feedback": message}


static func _run(kind: String, rule: String, language: String, code: String, test_case: Dictionary) -> Dictionary:
	match kind:
		"assignment":
			return _assignment(language, code, test_case)
		"loop":
			return _loop(language, code, test_case)
		"condition":
			return _condition(rule, language, code, test_case)
	return {"valid": false, "error": "Estrutura de desafio desconhecida."}


static func _assignment(language: String, code: String, test_case: Dictionary) -> Dictionary:
	var pattern := "^carga\\s*=\\s*energia\\s*([+\\-])\\s*(\\d+)$" if language == "Python" else "^(?:let|int)\\s+carga\\s*=\\s*energia\\s*([+\\-])\\s*(\\d+);$"
	if language == "JavaScript":
		pattern = "^let\\s+carga\\s*=\\s*energia\\s*([+\\-])\\s*(\\d+);$"
	elif language == "C" or language == "Java":
		pattern = "^int\\s+carga\\s*=\\s*energia\\s*([+\\-])\\s*(\\d+);$"
	var found := _match(pattern, code)
	if found == null:
		return {"valid": false, "error": "Sintaxe: atribua energia + um número à variável carga na linguagem escolhida."}
	var amount := int(found.get_string(2))
	var value := int(test_case.get("energia", 0)) + (amount if found.get_string(1) == "+" else -amount)
	return {"valid": true, "value": value}


static func _loop(language: String, code: String, test_case: Dictionary) -> Dictionary:
	var found: RegExMatch
	var start := 0
	var bound := 0
	var operator := "<"
	if language == "Python":
		found = _match("^for\\s+i\\s+in\\s+range\\((\\d+),\\s*(limite|\\d+)\\):$", code)
		if found == null:
			return {"valid": false, "error": "Sintaxe Python: for i in range(0, limite):"}
		start = int(found.get_string(1))
		bound = _operand(found.get_string(2), test_case)
	else:
		var declaration := "let" if language == "JavaScript" else "int"
		found = _match("^for\\s*\\(" + declaration + "\\s+i\\s*=\\s*(\\d+);\\s*i\\s*(<|<=|>|>=)\\s*(limite|\\d+);\\s*i\\+\\+\\)\\s*\\{?$", code)
		if found == null:
			return {"valid": false, "error": "Sintaxe: for (" + declaration + " i = 0; i < limite; i++) {"}
		start = int(found.get_string(1))
		operator = found.get_string(2)
		bound = _operand(found.get_string(3), test_case)
	var count := 0
	var index := start
	while _compare(index, operator, bound) and count < 100:
		count += 1
		index += 1
	if count >= 100 and _compare(index, operator, bound):
		return {"valid": false, "error": "Loop excedeu o limite seguro de 100 iterações."}
	return {"valid": true, "value": count}


static func _condition(rule: String, language: String, code: String, test_case: Dictionary) -> Dictionary:
	var python := language == "Python"
	var negation := "not " if python else "!"
	var conjunction := "and" if python else "&&"
	var expression := code
	if expression.begins_with("(") and expression.ends_with(")"):
		expression = expression.substr(1, expression.length() - 2).strip_edges()
	if rule == "threshold" or rule == "intro_condition":
		var variable := "celulas" if rule == "threshold" else "vidas"
		var found := _match("^" + variable + "\\s*(>=|>|==|<=|<)\\s*(-?\\d+)$", expression)
		if found == null:
			return {"valid": false, "error": "Escreva uma comparação com " + variable + ", por exemplo: " + variable + " >= 3"}
		return {"valid": true, "value": _compare(int(test_case.get(variable, 0)), found.get_string(1), int(found.get_string(2)))}
	if rule == "inverted_sensor" or rule == "shield_open":
		var variable := "sensor_ativo" if rule == "inverted_sensor" else "escudo_ativo"
		if expression == variable:
			return {"valid": true, "value": bool(test_case.get(variable, false))}
		if expression == negation + variable:
			return {"valid": true, "value": not bool(test_case.get(variable, false))}
		return {"valid": false, "error": "Use " + variable + " ou sua negação na sintaxe de " + language + "."}
	if rule == "boss_combined":
		var found := _match("^\\(?\\s*(!|not\\s+)?escudo_ativo\\s*\\)?\\s*(and|&&)\\s*energia\\s*(>=|>|==|<=|<)\\s*(-?\\d+)$", expression)
		if found == null or found.get_string(2) != conjunction or (found.get_string(1) != "" and found.get_string(1).strip_edges() != negation.strip_edges()):
			return {"valid": false, "error": "Combine escudo e energia usando a sintaxe lógica de " + language + "."}
		var shield := bool(test_case.get("escudo_ativo", false))
		if found.get_string(1) != "":
			shield = not shield
		return {"valid": true, "value": shield and _compare(int(test_case.get("energia", 0)), found.get_string(3), int(found.get_string(4)))}
	return {"valid": false, "error": "Condição de desafio desconhecida."}


static func _operand(token: String, test_case: Dictionary) -> int:
	return int(test_case.get("limite", 0)) if token == "limite" else int(token)


static func _compare(left: int, operator: String, right: int) -> bool:
	match operator:
		"<": return left < right
		"<=": return left <= right
		">": return left > right
		">=": return left >= right
		"==": return left == right
	return false


static func _match(pattern: String, code: String) -> RegExMatch:
	var regex := RegEx.new()
	if regex.compile(pattern) != OK:
		return null
	return regex.search(code)
