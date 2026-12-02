# Relatório — Iteração 3

**Atualizado em:** 02/12/2026 · **Base:** [GDD v1.0](../GDD_v1.0.md) · **Backlog:** [ROADMAP](../ROADMAP.md#iteração-3--fundação-e-setor-01-reorganizado)

## Objetivo
Construir o Setor 01 completo do GDD v1.0 sobre uma arquitetura nova: kit de combate híbrido, inimigos reprogramáveis, células de energia como entrada dos puzzles e o Guardião em 3 fases.

## Entregas

| # | Tarefa | Estado | Evidência |
| --- | --- | --- | --- |
| 3.1 | Correções da rodada 1 de playtest | ⬜ Pendente (equipe) | A rodada 1 ainda não foi registrada |
| 3.2 | Autoload `GameState` | ✅ (sem salvamento em disco) | `scripts/game_state.gd` |
| 3.3 | HUD, menus e áudio fora de `main.gd`; setor por dados | ✅ | `scripts/ui/`, `scripts/audio_manager.gd`, `scripts/level.gd`, `data/levels/setor_01.json` |
| 3.4 | Kit de PATCH: Pulso, parry, dash, Escudo de Cache, pulo variável | ✅ | `scripts/player_controller.gd` |
| 3.5 | Feedback de dano: hitstop, tremor desligável, knockback | ✅ | `main.gd` (`_impact_feedback`) |
| 3.6 | Classe `Enemy` com estados | ✅ | `scripts/enemies/enemy.gd` |
| 3.7 | Bit-Rato, Torreta, Drone reprogramável | ✅ | `scripts/enemies/`, `data/puzzles/r01_drone.json`, `r02_torreta.json` |
| 3.8 | Células como entrada real dos puzzles | ✅ | Campo `requires` nos JSON; ponte "faltando energia"; fase 2 do chefe gasta 3 células |
| 3.9 | Salas 1-1 a 1-4 reorganizadas | ✅ | Elevador, vão de dash (320 px), ponte (430 px), borda alta só via drone-plataforma |
| 3.10 | `BossBase` + Guardião em 3 fases | ✅ | `scripts/bosses/`, `data/puzzles/p03_bloqueio.json` |
| 3.11 | Acessibilidade: escala de texto, sem tremor, Assistido | ✅ (escala só no HUD) | Menu de pausa |
| 3.12 | Playtest rodada 2 + GDD v1.1 | ⬜ Pendente (equipe) | [Modelo da rodada 2](../playtests/rodada_02.md) |

**Testes automatizados:** de 165 para **240 verificações**, estáveis em execuções repetidas. Além das regras de puzzle, a suíte agora verifica:
- **Regras de level design** calculadas a partir da física de PATCH (alcance do pulo ≈ 245 px; pulo com dash ≈ 405 px).
- **Travessias reais** com teclas simuladas: o salto de 1-1, o elevador, o vão de dash, a ponte intransponível sem terminal e a borda alta via drone.
- Combate, reprogramação, células e as 3 fases do Guardião.

## Bugs encontrados pelos testes e corrigidos
- A ponte sumia quando as células eram gastas no chefe. Agora ela fica energizada depois de materializada.
- O Guardião reacordava durante a espera do respawn, porque o corpo de PATCH continuava dentro da arena. O gatilho agora exige PATCH ativo.
- A borda alta de 1-3 ficava exatamente acima do drone-plataforma, e o pulo batia a cabeça nela. A borda foi deslocada para o lado.

## Decisões
- **Pausa do mundo via `SceneTree.paused`.** Terminal e menu pausam todos os nós do mundo de uma vez. A UI usa `PROCESS_MODE_ALWAYS`. Isso substitui as flags espalhadas (`combat_paused`, `player.enabled`).
- **Janela do chefe reexecutável.** Se a janela de 3 s fechar, o código continua aprovado; o jogador aperta E no terminal para reabrir, sem refazer o puzzle.
- **Interpretador de condições compostas.** Avalia o conector que o jogador escreveu (`and`/`or`); os casos de teste decidem se está certo. Isso permitiu o puzzle de `or` da fase 3.
- **Testes carregam a cena com `load()`,** porque um `preload` compila `main.gd` antes de o autoload `GameState` existir no modo `--script`.
- **`t03_loops` não aparece no Setor 01:** ficou reservado para a sala 2-1 (GDD v1.0 §4.4).

## Limitações conhecidas
- A torreta reprogramada para de atirar em PATCH, mas ainda não mira outros inimigos (não há alvos depois dela no Setor 01).
- `GameState` não salva em disco; o progresso dura só a sessão.
- A escala de texto vale para o HUD; o terminal mantém o tamanho atual, já grande (17–30 px).
- Os novos sons (pulso, parry, dash, escudo, célula, aviso, reprogramação) são sintetizados por `tools/generate_audio.py`.

## Pendências (equipe)
- [ ] Playtest rodada 1 (build da Iteração 2) e rodada 2 (esta build), com foco nas métricas de combate.
- [ ] Teste manual completo pelo [roteiro atualizado](../../tests/MANUAL.md) na máquina da demonstração.
- [ ] Build Windows e tag `v0.3-iter3`.
