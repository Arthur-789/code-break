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
		var ok: bool = values_equal(actual, expected)
		results.append({"description": String(test_case.get("description", "")), "passed": ok, "actual": actual, "expected": expected})
		if not ok and first_failure.is_empty():
			first_failure = String(test_case.get("description", "")) + " (esperado: %s; obtido: %s)" % [display(expected), display(actual)]
	return {"passed": first_failure.is_empty(), "results": results, "feedback": first_failure}


## JSON numbers arrive as floats; compare them with the interpreter's ints, also inside lists.
static func values_equal(actual: Variant, expected: Variant) -> bool:
	if typeof(actual) == TYPE_ARRAY and typeof(expected) == TYPE_ARRAY:
		if actual.size() != expected.size():
			return false
		for index in range(actual.size()):
			if not values_equal(actual[index], expected[index]):
				return false
		return true
	if typeof(actual) == TYPE_ARRAY or typeof(expected) == TYPE_ARRAY:
		return false
	return actual == expected


## Shows whole-number floats from JSON as ints ("3", not "3.0").
static func display(value: Variant) -> String:
	if typeof(value) == TYPE_FLOAT and is_equal_approx(value, roundf(value)):
		return str(int(value))
	if typeof(value) == TYPE_ARRAY:
		var parts: Array[String] = []
		for item in value:
			parts.append(display(item))
		return "[" + ", ".join(parts) + "]"
	return str(value)


static func _error(message: String) -> Dictionary:
	return {"passed": false, "results": [], "feedback": message}


static func _run(puzzle: Dictionary, language: String, code: String, test_case: Dictionary) -> Dictionary:
	match String(puzzle.get("code_kind", "condition")):
		"assignment":
			return _assignment(language, code, test_case)
		"loop":
			return _loop(language, code, test_case, String(puzzle.get("loop_result", "count")))
		"while":
			return _while(puzzle, language, code, test_case)
		"list_index":
			return _list_index(puzzle, language, code, test_case)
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


static func _loop(language: String, code: String, test_case: Dictionary, result := "count") -> Dictionary:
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
	var visited: Array = []
	while _compare(index, operator, bound) and count < 100:
		visited.append(index)
		count += 1
		index += 1
	if count >= 100 and _compare(index, operator, bound):
		return {"valid": false, "error": "Loop excedeu o limite seguro de 100 iterações."}
	return {"valid": true, "value": visited if result == "indices" else count}


## while loop whose body adds one to `counter_var` (e.g. gerados) each turn (GDD v1.0 §8.3, 2-2).
## A condition that never becomes false is reported as an infinite loop instead of hanging.
static func _while(puzzle: Dictionary, language: String, code: String, test_case: Dictionary) -> Dictionary:
	var found := _match("^while\\s+(.+?)\\s*:$", code) if language == "Python" else _match("^while\\s*(\\(.+\\))\\s*\\{?$", code)
	var example := "while ativo and gerados < limite:" if language == "Python" else "while (ativo && gerados < limite) {"
	if found == null:
		return {"valid": false, "error": "Sintaxe de " + language + ": " + example}
	var condition := found.get_string(1)
	if language != "Python" and _closing_paren(condition) != condition.length() - 1:
		return {"valid": false, "error": "Sintaxe de " + language + ": " + example}
	var counter := String(puzzle.get("counter_var", "gerados"))
	var variables := test_case.duplicate()
	variables[counter] = 0
	var limit := 50
	for _turn in range(limit):
		var evaluated := _eval_condition(condition, language, variables)
		if not evaluated.valid:
			return evaluated
		if not bool(evaluated.value):
			return {"valid": true, "value": int(variables[counter])}
		variables[counter] = int(variables[counter]) + 1
	return {"valid": false, "error": "Loop infinito: depois de %d voltas a condição ainda é verdadeira. Ela precisa ficar falsa em algum momento." % limit}


## Boolean variables, comparisons between variables or numbers, negation and one kind of
## connector (and/or) per expression. Names must exist in `variables`.
static func _eval_condition(expression: String, language: String, variables: Dictionary) -> Dictionary:
	var text := _strip_parens(expression)
	var connectors := {"and": " and ", "or": " or "} if language == "Python" else {"and": "&&", "or": "||"}
	for name in connectors:
		var parts := _split_top_level(text, connectors[name])
		if parts.size() > 1:
			var other := "or" if name == "and" else "and"
			if _split_top_level(text, connectors[other]).size() > 1:
				return {"valid": false, "error": "Use só um tipo de conector (and ou or) nesta condição."}
			var result: bool = name == "and"
			for part in parts:
				var sub := _eval_condition(part, language, variables)
				if not sub.valid:
					return sub
				result = (result and bool(sub.value)) if name == "and" else (result or bool(sub.value))
			return {"valid": true, "value": result}
	var negation := "^not(?:\\s+|(?=\\())(.+)$" if language == "Python" else "^!\\s*(.+)$"
	var negated := _match(negation, text)
	if negated != null:
		var inner := _eval_condition(negated.get_string(1), language, variables)
		return inner if not inner.valid else {"valid": true, "value": not bool(inner.value)}
	var comparison := _match("^([A-Za-z_]\\w*|-?\\d+)\\s*(>=|<=|==|!=|>|<)\\s*([A-Za-z_]\\w*|-?\\d+)$", text)
	if comparison != null:
		var left := _value_of(comparison.get_string(1), variables)
		var right := _value_of(comparison.get_string(3), variables)
		if not left.valid:
			return left
		if not right.valid:
			return right
		var op := comparison.get_string(2)
		var outcome := int(left.value) != int(right.value) if op == "!=" else _compare(int(left.value), op, int(right.value))
		return {"valid": true, "value": outcome}
	if _match("^[A-Za-z_]\\w*$", text) != null:
		var flag := _value_of(text, variables)
		if flag.valid and typeof(flag.value) != TYPE_BOOL:
			return {"valid": false, "error": "%s é um número; compare-o com outro valor." % text}
		return flag
	var python_word := language == "Python" and (text.contains("&&") or text.contains("||") or text.begins_with("!"))
	var c_word := language != "Python" and (text.contains(" and ") or text.contains(" or ") or text.begins_with("not "))
	if python_word or c_word:
		return {"valid": false, "error": "Use a sintaxe lógica de " + language + "."}
	return {"valid": false, "error": "Não entendi a condição \"%s\"." % text}


static func _value_of(token: String, variables: Dictionary) -> Dictionary:
	if _match("^-?\\d+$", token) != null:
		return {"valid": true, "value": int(token)}
	if token == "true" or token == "True":
		return {"valid": true, "value": true}
	if token == "false" or token == "False":
		return {"valid": true, "value": false}
	if not variables.has(token):
		return {"valid": false, "error": "Variável desconhecida: " + token}
	return {"valid": true, "value": variables[token]}


## `lista[índice]` with +, -, %, parentheses, numbers, known integer variables and the
## language's length form: len(x) in Python, x.length in JavaScript/Java, `tamanho` in any.
## Out-of-range indexes are reported like a runtime error (the off-by-one of len(x)).
static func _list_index(puzzle: Dictionary, language: String, code: String, test_case: Dictionary) -> Dictionary:
	var list_name := String(puzzle.get("list_var", "lista"))
	var text := code.strip_edges().trim_suffix(";").strip_edges()
	var found := _match("^" + list_name + "\\s*\\[(.+)\\]$", text)
	if found == null:
		return {"valid": false, "error": "Escreva o acesso à lista, por exemplo: " + list_name + "[0]"}
	var values: Array = test_case.get(list_name, [])
	var variables := {}
	for key in test_case:
		if typeof(test_case[key]) == TYPE_INT or typeof(test_case[key]) == TYPE_FLOAT:
			variables[key] = int(test_case[key])
	variables["tamanho"] = values.size()
	var evaluated := _index_expression(found.get_string(1), language, list_name, values.size(), variables)
	if not evaluated.valid:
		return evaluated
	var index := int(evaluated.value)
	if index < 0 and language == "Python" and index >= -values.size():
		index += values.size()
	if index < 0 or index >= values.size():
		return {"valid": false, "error": "Índice %d fora da lista de tamanho %d: os índices vão de 0 a %d." % [int(evaluated.value), values.size(), values.size() - 1]}
	return {"valid": true, "value": values[index]}


static func _index_expression(expression: String, language: String, list_name: String, size: int, variables: Dictionary) -> Dictionary:
	var tokens: Array[String] = []
	var regex := RegEx.new()
	regex.compile("len\\(\\s*\\w+\\s*\\)|\\w+\\.length|\\d+|[A-Za-z_]\\w*|[+\\-%()]|\\S")
	for token in regex.search_all(expression):
		tokens.append(token.get_string().replace(" ", ""))
	var state := {"tokens": tokens, "position": 0, "language": language, "list": list_name, "size": size, "variables": variables, "error": ""}
	var value := _parse_sum(state)
	if not String(state.error).is_empty():
		return {"valid": false, "error": state.error}
	if int(state.position) < tokens.size():
		return {"valid": false, "error": "Não entendi o índice \"%s\"." % expression.strip_edges()}
	return {"valid": true, "value": value}


static func _parse_sum(state: Dictionary) -> int:
	var value := _parse_product(state)
	while int(state.position) < state.tokens.size() and (state.tokens[state.position] == "+" or state.tokens[state.position] == "-"):
		var op: String = state.tokens[state.position]
		state.position = int(state.position) + 1
		var right := _parse_product(state)
		value = value + right if op == "+" else value - right
	return value


static func _parse_product(state: Dictionary) -> int:
	var value := _parse_factor(state)
	while int(state.position) < state.tokens.size() and state.tokens[state.position] == "%":
		state.position = int(state.position) + 1
		var right := _parse_factor(state)
		if right == 0:
			state.error = "Resto da divisão por zero."
			return 0
		value = posmod(value, right) if value >= 0 else value % right
	return value


static func _parse_factor(state: Dictionary) -> int:
	if int(state.position) >= state.tokens.size():
		state.error = "O índice está incompleto."
		return 0
	var token: String = state.tokens[state.position]
	state.position = int(state.position) + 1
	if token == "(":
		var inner := _parse_sum(state)
		if int(state.position) >= state.tokens.size() or state.tokens[state.position] != ")":
			state.error = "Falta fechar o parêntese no índice."
			return 0
		state.position = int(state.position) + 1
		return inner
	if token == "-":
		return -_parse_factor(state)
	if token.is_valid_int():
		return int(token)
	var language: String = state.language
	if token.begins_with("len("):
		if language != "Python":
			state.error = "len() é de Python. Em %s use %s." % [language, "tamanho" if language == "C" else state.list + ".length"]
		elif token != "len(" + String(state.list) + ")":
			state.error = "Use o tamanho de " + String(state.list) + "."
		return int(state.size)
	if token.ends_with(".length"):
		if language != "JavaScript" and language != "Java":
			state.error = ".length não existe em %s. Use %s." % [language, "len(" + String(state.list) + ")" if language == "Python" else "tamanho"]
		elif token != String(state.list) + ".length":
			state.error = "Use o tamanho de " + String(state.list) + "."
		return int(state.size)
	if state.variables.has(token):
		return int(state.variables[token])
	state.error = "Nome desconhecido no índice: " + token
	return 0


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
