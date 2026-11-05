extends RefCounted

## Only these named effects may be triggered by a validated puzzle.
static func dispatch(action: String, level: Node, boss: Node) -> bool:
	match action:
		"etapa_variaveis":
			level.set_tutorial_complete("t01_variaveis", true)
			return true
		"etapa_condicionais":
			level.set_tutorial_complete("t02_condicionais", true)
			return true
		"etapa_loops":
			level.set_tutorial_complete("t03_loops", true)
			return true
		"ponte_ativada":
			level.set_bridge_active(true)
			return true
		"lasers_desligados":
			level.set_lasers_active(false)
			return true
		"escudo_removido":
			return boss.solve_round()
	return false
