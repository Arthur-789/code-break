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
		var execution: Dictionary = _run(puzzle, language, code, test_case)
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


static func _run(puzzle: Dictionary, language: String, code: String, test_case: Dictionary) -> Dictionary:
	match String(puzzle.get("code_kind", "condition")):
		"assignment":
			return _assignment(language, code, test_case)
		"loop":
			return _loop(language, code, test_case)
		"condition":
			return _condition(puzzle, language, code, test_case)
	return {"valid": false, "error": "Estrutura de desafio desconhecida."}


static func _assignment(language: String, code: String, test_case: Dictionary) -> Dictionary:
	# Accepts "energia + 2", "2 + energia" and "energia - 2"; declarations follow each language.
	var pattern := "^carga\\s*=\\s*(.+?)$"
	var example := "carga = energia + 2"
	if language == "JavaScript":
		pattern = "^(?:let|const|var)\\s+carga\\s*=\\s*(.+?)\\s*;?$"
		example = "let carga = energia + 2;"
	elif language == "C" or language == "Java":
		pattern = "^int\\s+carga\\s*=\\s*(.+?)\\s*;$"
		example = "int carga = energia + 2;"
	var found := _match(pattern, code)
	if found == null:
		return {"valid": false, "error": "Sintaxe de " + language + ": " + example}
	var expression := _strip_parens(found.get_string(1).strip_edges())
	var parts := _match("^(energia|\\d+)\\s*([+\\-])\\s*(energia|\\d+)$", expression)
	if parts == null or (parts.get_string(1) != "energia" and parts.get_string(3) != "energia"):
		return {"valid": false, "error": "Atribua a carga uma soma ou subtração com energia, por exemplo: " + example}
	var energy := int(test_case.get("energia", 0))
	var left := energy if parts.get_string(1) == "energia" else int(parts.get_string(1))
	var right := energy if parts.get_string(3) == "energia" else int(parts.get_string(3))
	return {"valid": true, "value": left + right if parts.get_string(2) == "+" else left - right}


static func _loop(language: String, code: String, test_case: Dictionary) -> Dictionary:
	var found: RegExMatch
	var start := 0
	var bound := 0
	var operator := "<"
	if language == "Python":
		found = _match("^for\\s+i\\s+in\\s+range\\(\\s*(?:(\\d+)\\s*,\\s*)?(limite|\\d+)\\s*\\)\\s*:$", code)
		if found == null:
			return {"valid": false, "error": "Sintaxe Python: for i in range(limite):"}
		start = int(found.get_string(1)) if found.get_string(1) != "" else 0
		bound = _operand(found.get_string(2), test_case)
	else:
		var declaration := "(?:let|var)" if language == "JavaScript" else "int"
		var increment := "(?:i\\s*\\+\\+|\\+\\+\\s*i|i\\s*\\+=\\s*1|i\\s*=\\s*i\\s*\\+\\s*1)"
		found = _match("^for\\s*\\(\\s*" + declaration + "\\s+i\\s*=\\s*(\\d+)\\s*;\\s*(i|limite|\\d+)\\s*(<|<=|>|>=)\\s*(i|limite|\\d+)\\s*;\\s*" + increment + "\\s*\\)\\s*\\{?$", code)
		var example := "for (" + ("let" if language == "JavaScript" else "int") + " i = 0; i < limite; i++) {"
		if found == null:
			return {"valid": false, "error": "Sintaxe: " + example}
		start = int(found.get_string(1))
		operator = found.get_string(3)
		if found.get_string(2) == "i" and found.get_string(4) != "i":
			bound = _operand(found.get_string(4), test_case)
		elif found.get_string(4) == "i" and found.get_string(2) != "i":
			bound = _operand(found.get_string(2), test_case)
			operator = _flip(operator)
		else:
			return {"valid": false, "error": "Compare i com limite na condição do loop: " + example}
	var count := 0
	var index := start
	while _compare(index, operator, bound) and count < 100:
		count += 1
		index += 1
	if count >= 100 and _compare(index, operator, bound):
		return {"valid": false, "error": "Loop excedeu o limite seguro de 100 iterações."}
	return {"valid": true, "value": count}


static func _condition(puzzle: Dictionary, language: String, code: String, test_case: Dictionary) -> Dictionary:
	var rule := String(puzzle.get("rule", ""))
	var expression := _strip_parens(code)
	var comparison_variables := {"threshold": "celulas", "intro_condition": "vidas"}
	var negation_variables := {"inverted_sensor": "sensor_ativo", "shield_open": "escudo_ativo"}
	if rule == "comparison" or comparison_variables.has(rule):
		var variable := String(puzzle.get("variable", comparison_variables.get(rule, "")))
		var comparison := _comparison(variable, expression)
		if comparison.is_empty():
			return {"valid": false, "error": "Escreva uma comparação com " + variable + ", por exemplo: " + variable + " >= 3"}
		return {"valid": true, "value": _compare(int(test_case.get(variable, 0)), comparison.operator, comparison.number)}
	if rule == "negation" or negation_variables.has(rule):
		var variable := String(puzzle.get("variable", negation_variables.get(rule, "")))
		var term := _boolean_term(variable, language, expression)
		if term.is_empty():
			return {"valid": false, "error": "Use " + variable + " ou sua negação na sintaxe de " + language + "."}
		var value := bool(test_case.get(variable, false))
		return {"valid": true, "value": not value if term.negated else value}
	if rule == "compound" or rule == "boss_combined":
		return _compound(String(puzzle.get("bool_var", "escudo_ativo")), String(puzzle.get("num_var", "energia")), language, expression, test_case)
	return {"valid": false, "error": "Condição de desafio desconhecida."}


## A boolean term and a numeric comparison joined by the language's and/or, in any order.
## The connector the player wrote is the one evaluated; the test cases decide if it is right.
static func _compound(bool_var: String, num_var: String, language: String, expression: String, test_case: Dictionary) -> Dictionary:
	var error := {"valid": false, "error": "Combine " + bool_var + " e " + num_var + " usando a sintaxe lógica de " + language + "."}
	var connectors := {"and": " and ", "or": " or "} if language == "Python" else {"and": "&&", "or": "||"}
	var parts: Array[String] = []
	var connector := ""
	for name in connectors:
		var candidate := _split_top_level(expression, connectors[name])
		if candidate.size() == 2:
			if not connector.is_empty():
				return error
			parts = candidate
			connector = name
		elif candidate.size() > 2:
			return error
	if parts.size() != 2:
		return error
	var bool_term := {}
	var comparison := {}
	for part in parts:
		var piece := _strip_parens(part)
		if bool_term.is_empty():
			bool_term = _boolean_term(bool_var, language, piece)
			if not bool_term.is_empty():
				continue
		if comparison.is_empty():
			comparison = _comparison(num_var, piece)
	if bool_term.is_empty() or comparison.is_empty():
		return error
	var flag := bool(test_case.get(bool_var, false))
	if bool_term.negated:
		flag = not flag
	var compared := _compare(int(test_case.get(num_var, 0)), comparison.operator, comparison.number)
	return {"valid": true, "value": flag or compared if connector == "or" else flag and compared}


## Returns {operator, number} for "variable op N" or "N op variable" (normalized to variable on the left).
static func _comparison(variable: String, expression: String) -> Dictionary:
	var found := _match("^" + variable + "\\s*(>=|>|==|<=|<)\\s*(-?\\d+)$", expression)
	if found != null:
		return {"operator": found.get_string(1), "number": int(found.get_string(2))}
	found = _match("^(-?\\d+)\\s*(>=|>|==|<=|<)\\s*" + variable + "$", expression)
	if found != null:
		return {"operator": _flip(found.get_string(2)), "number": int(found.get_string(1))}
	return {}


## Returns {negated} for the variable or its negation in the chosen language's syntax.
static func _boolean_term(variable: String, language: String, expression: String) -> Dictionary:
	var term := _strip_parens(expression)
	if term == variable:
		return {"negated": false}
	var negation := "^not(?:\\s+|(?=\\())(.+)$" if language == "Python" else "^!\\s*(.+)$"
	var found := _match(negation, term)
	if found != null and _strip_parens(found.get_string(1).strip_edges()) == variable:
		return {"negated": true}
	return {}


static func _strip_parens(expression: String) -> String:
	var text := expression.strip_edges()
	while text.begins_with("(") and text.ends_with(")") and _closing_paren(text) == text.length() - 1:
		text = text.substr(1, text.length() - 2).strip_edges()
	return text


static func _closing_paren(text: String) -> int:
	var depth := 0
	for index in range(text.length()):
		if text[index] == "(":
			depth += 1
		elif text[index] == ")":
			depth -= 1
			if depth == 0:
				return index
	return -1


static func _split_top_level(expression: String, separator: String) -> Array[String]:
	var parts: Array[String] = []
	var depth := 0
	var last := 0
	var index := 0
	while index < expression.length():
		var character := expression[index]
		if character == "(":
			depth += 1
		elif character == ")":
			depth -= 1
		elif depth == 0 and expression.substr(index, separator.length()) == separator:
			parts.append(expression.substr(last, index - last).strip_edges())
			index += separator.length()
			last = index
			continue
		index += 1
	parts.append(expression.substr(last).strip_edges())
	return parts


static func _flip(operator: String) -> String:
	match operator:
		"<": return ">"
		"<=": return ">="
		">": return "<"
		">=": return "<="
	return operator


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
