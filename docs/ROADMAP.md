# CODE//BREAK — Roadmap por iteração

**Atualizado em:** 02/12/2026 (backlog derivado do [GDD v1.0](GDD_v1.0.md))
**Contexto da disciplina:** a 1ª VA corresponde às iterações 1 e 2 (50% cada). A 2ª VA corresponde às iterações 3 (30%), 4 (30%) e 5 (40%). A 3ª VA e a Final cobrem correção de bugs e customizações da versão final.

Regra de escopo herdada do GDD v0.1 §37: **nenhum conteúdo novo antes de o vertical slice ser validado em playtest.**

## Papéis sugeridos (equipe de 4+)

| Papel | Responsabilidade principal |
| --- | --- |
| Game Designer / Docs | GDD/SGDD, conteúdo e texto dos puzzles, roteiro de playtest |
| Gameplay / Arquitetura | Refatoração, `GameState`, cenas, CI |
| Sistemas de puzzle | `code_runner`, validador, novos tipos de desafio |
| Arte / Áudio | Pixel art, VFX, trilha, legibilidade |
| QA / Produção | Playtests, backlog no GitHub Issues, testes manuais, builds |

Sugestão de processo: uma issue por item deste roadmap, um rótulo por iteração (`iter-2`, `iter-3`…), uma branch por tarefa e uma tag ao fim de cada iteração (`v0.2-iter2`, `v0.3-iter3`, … `v1.0`).

## Iteração 1 — Concepção e vertical slice ✅
GDD v0.1, protótipo jogável do menu ao portal, terminais em dois modos e quatro linguagens, GDD v0.2, roteiro de teste e 96 verificações automatizadas.

## Iteração 2 — Validar a base e formalizar o processo (atual)
| Item | Estado |
| --- | --- |
| Regressão no GitHub Actions (`.github/workflows/tests.yml`) | ✅ |
| Terminal aceita formas equivalentes (GDD v0.1 §13) | ✅ |
| Gatilhos do nível centralizados em `level_01.gd` | ✅ |
| HUD do chefe com segmentos ■/□ e estado do escudo em texto | ✅ |
| SGDD, One-Page GDD, roadmap e relatório da iteração | ✅ |
| Playtest rodada 1 (3–4 participantes) em [playtests/rodada_01.md](playtests/rodada_01.md) | ⬜ equipe |
| Build Windows testada e tag `v0.2-iter2` | ⬜ equipe |

## Iterações 3–5 — backlog do GDD v1.0

O design-alvo está no [GDD v1.0](GDD_v1.0.md) ([PDF](GDD_v1.0.pdf)). Cada linha abaixo vira uma issue com o rótulo da iteração. O papel indica quem lidera.

**Papéis:**

| Sigla | Papel |
| --- | --- |
| GD | Game Designer / Docs |
| ARQ | Gameplay / Arquitetura |
| PZ | Sistemas de puzzle |
| ART | Arte / Áudio |
| QA | QA / Produção |

### Iteração 3 — Fundação e Setor 01 reorganizado
**Meta:** o Setor 01 completo com o novo kit de combate, sobre a arquitetura nova.

**Estado (02/12/2026):** 3.2 a 3.11 implementados e cobertos por 240 verificações; 3.1 e 3.12 dependem dos playtests. Detalhes e limitações no [relatório da Iteração 3](iteracoes/ITERACAO_03.md).

| # | Tarefa | Papel | Critério de aceite | GDD |
| --- | --- | --- | --- | --- |
| 3.1 | Corrigir os problemas da rodada 1 de playtest (frequência × impacto) | GD/QA | Bloqueios de progressão resolvidos antes de qualquer conteúdo novo | §16.4 |
| 3.2 | Autoload `GameState` (sala, células, resolvidos, dificuldade, salvamento) | ARQ | Reinício, morte e checkpoint usam só o `GameState`; testes atuais passam | §15 |
| 3.3 | Extrair HUD, menus e áudio de `main.gd`; salas em `scenes/rooms/` + `data/rooms/*.json` | ARQ | `main.gd` < 150 linhas; sala carregada a partir de dados | §15 |
| 3.4 | Kit de PATCH: Pulso, parry, dash, Escudo de Cache, pulo variável | ARQ | Valores da tabela §3.2; testes de recarga, invulnerabilidade e parry | §3 |
| 3.5 | Feedback de dano: hitstop, tremor (desligável), knockback | ARQ/ART | Os 4 sinais do §3.3 presentes | §3.3 |
| 3.6 | Classe `Enemy` com estados (patrulha → … → aliado) | ARQ | Bit-Rato, Drone e Torreta usam a mesma base | §7 |
| 3.7 | Bit-Rato, Torreta Firewall e Drone com reprogramação (→ plataforma) | ARQ/PZ | Fichas do §5.2 respeitadas; mini-terminal pausa o mundo | §5 |
| 3.8 | Células de energia como entrada real dos puzzles (`world_inputs`) | PZ | Ponte "faltando energia" quando o código passa mas faltam células | §3.4 |
| 3.9 | Salas 1-1 a 1-3 reorganizadas (elevador, ponte de 420 px, corredor) | GD/ARQ | Tabela §8.2; vão do puzzle não é cruzável com pulo + dash | §8 |
| 3.10 | `BossBase` + Guardião em 3 fases com janela de Pulso | ARQ | Tabela §6.1; avisos ≥ 0,6 s | §6.1 |
| 3.11 | Acessibilidade: escala de texto, opção sem tremor | ARQ | Opções no menu de pausa | §14 |
| 3.12 | Playtest rodada 2 + GDD v1.1 com ajustes | QA/GD | Registro em `docs/playtests/rodada_02.md` | §16.4 |

### Iteração 4 — Setor 02 e narrativa
**Meta:** do Setor 01 ao fim do Setor 02, com SINAL e novos tipos de desafio.

**Estado (02/12/2026):** parcial. A lógica de 4.1 e 4.2 (interpretador `while`/`list_index`, validação de Depuração e Blocos e os 6 puzzles do Setor 02) está pronta e testada. O restante foi dividido em cartões no [BACKLOG.md](../BACKLOG.md) da raiz, que passa a ser a lista de trabalho da equipe.

| # | Tarefa | Papel | Critério de aceite | GDD |
| --- | --- | --- | --- | --- |
| 4.1 | Novos `code_kind`: `while` (condição de parada) e `list_index` | PZ | Testes de equivalência e de off-by-one nas 4 linguagens | §4, §15 |
| 4.2 | Tipos de desafio Depuração e Reordenar blocos | PZ | Usados em pelo menos 1 inimigo e 1 chefe | §4.2 |
| 4.3 | Verme de Laço e Gerador Fork-Bomb | ARQ | Fichas do §5.2; gerador com limite de inimigos vivos | §5, §7 |
| 4.4 | Salas 2-1 a 2-3 (esteira, fábrica, matriz) | GD/ARQ | Tabela §8.3; off-by-one visível no mundo | §8.3 |
| 4.5 | Chefe Kernel Loop (3 fases) | ARQ/PZ | Tabela §6.2 | §6.2 |
| 4.6 | SINAL + diálogos em `data/dialogue/*.json` + intro e interlúdio 1 | GD/ART | Mensagens de 1–2 linhas, sem bloquear o jogo | §13 |
| 4.7 | Fragmentos de log (salas dos setores 01–02) | GD/PZ | Opcionais, fora do caminho principal | §8.5 |
| 4.8 | Paleta e música do Setor 02 | ART | Turquesa reservado ao jogador | §11.2, §12 |
| 4.9 | Playtest rodada 3 | QA | Métricas de combate do §16.4 | §16.4 |

### Iteração 5 — Setor 03, polimento e entrega
**Meta:** jogo completo, com arte final e build de apresentação.

| # | Tarefa | Papel | Critério de aceite | GDD |
| --- | --- | --- | --- | --- |
| 5.1 | `code_kind` `elif` e `function` | PZ | Função com parâmetro e `return` validada por casos de teste | §4 |
| 5.2 | Null Pointer e Guarda de Exceção | ARQ | Fichas do §5.2 | §5 |
| 5.3 | Salas 3-1 a 3-3 e Compilador Corrompido | GD/ARQ/PZ | Tabelas §8.4 e §6.3; código do jogador exibido no final | §6.3, §8.4 |
| 5.4 | Modo Assistido completo e remapeamento de teclas | ARQ | Tabela §9.1; trocável a qualquer momento | §9.1, §14 |
| 5.5 | Ranking por setor e seleção de setor | ARQ | Notas S–C; não afeta a progressão | §9.2 |
| 5.6 | Pixel art, VFX e áudio finais | ART | Mesmas hitboxes; regras de VFX do §11.3 | §11, §12 |
| 5.7 | Balanceamento final, build Windows e tag `v1.0` | QA | Percurso completo na máquina da demonstração | §16 |

**Corte de escopo, se o prazo apertar** (GDD §16.3): o Setor 03 cai para 2 salas mais o chefe, e o ranking e os fragmentos saem antes de qualquer item "Deve ter".

## 3ª VA / Final
Correção de bugs e customizações pedidas sobre a versão final.
