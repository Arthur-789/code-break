# Relatório — Iteração 2

**Período:** até a entrega da 1ª VA · **Atualizado em:** 02/12/2026

## Objetivo
Tornar o vertical slice robusto e verificável, alinhar a documentação aos formatos da disciplina (SGDD e One-Page GDD) e preparar a primeira rodada de playtest.

## Entregas

| Entrega | Evidência |
| --- | --- |
| Integração contínua: a suíte roda a cada push | `.github/workflows/tests.yml` |
| Terminal escrito aceita formas equivalentes: `2 + energia`, `0 < vidas`, `range(limite)`, `i += 1`, `++i`, `!(x)`, `not (x)`, parênteses extras e qualquer ordem na condição composta. Continua rejeitando off-by-one, sintaxe de outra linguagem e cláusulas extras | `scripts/code_runner.gd`, novos casos em `tests/test_game.gd` |
| Coordenadas de gatilho (início, checkpoint, arena, portal, queda e lasers) centralizadas | `scripts/level_01.gd` |
| HUD do chefe mostra segmentos ■/□ e ESCUDO ATIVO / COMBATE PAUSADO / VULNERÁVEL! em texto, sem depender só da cor | `scripts/main.gd` |
| Documentação: SGDD, One-Page GDD, roadmap e modelo de registro de playtest | `docs/` |

**Testes automatizados:** de 96 para **165 verificações**, todas passando (Godot 4.7.2 headless).

## Decisões
- A tolerância do terminal continua sendo **uma gramática fechada** por tipo de desafio. Nenhum texto do jogador é executado; o ganho veio de normalizar formas equivalentes antes de comparar (GDD v0.1 §13 e §31).
- Conteúdo novo fica para a Iteração 4, depois dos playtests (GDD v0.1 §37).

## Pendências da iteração (equipe)
- [ ] Playtest rodada 1 com 3–4 participantes ([modelo](../playtests/rodada_01.md)).
- [ ] Teste manual completo pelo [roteiro](../../tests/MANUAL.md) na máquina da demonstração.
- [ ] Build Windows (`godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe`) e tag `v0.2-iter2`.

## Entrada para a Iteração 3
Lista priorizada de problemas da rodada 1 e início da refatoração arquitetural (ver [ROADMAP](../ROADMAP.md)).
