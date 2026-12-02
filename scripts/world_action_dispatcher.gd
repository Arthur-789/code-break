extends RefCounted

## Only these named effects may be triggered by a validated puzzle.
## Level actions are additionally limited to the ones declared in the level data.
const BOSS_ACTIONS := ["escudo_removido"]
const LEVEL_ACTIONS := ["etapa_variaveis", "etapa_condicionais", "ponte_ativada", "lasers_desligados"]
const ENEMY_ACTIONS := ["reprogramar"]


static func dispatch(action: String, level: Node, boss: Node, enemy: Node = null) -> bool:
	if action in BOSS_ACTIONS:
		return boss != null and boss.open_window()
	if action in LEVEL_ACTIONS:
		return level.apply_action(action)
	if action in ENEMY_ACTIONS:
		if enemy == null or not enemy.can_reprogram():
			return false
		enemy.reprogram()
		return true
	return false
