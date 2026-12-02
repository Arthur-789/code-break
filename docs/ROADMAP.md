# CODE//BREAK — Roadmap por iteração

**Atualizado em:** 02/12/2026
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

## Iteração 3 — Corrigir pelo playtest e organizar a arquitetura
- Corrigir os problemas da rodada 1 por **frequência × impacto**: clareza dos enunciados, feedback do terminal, dificuldade dos drones e janela de vulnerabilidade do chefe.
- Refatoração conforme o GDD v0.1 §29/§32, protegida pela suíte de regressão:
  - autoload `GameState` (progresso, checkpoint, puzzles resolvidos);
  - `HUD`, `Menus` e `AudioManager` extraídos de `main.gd`;
  - cenas `level_01.tscn`, `boss_firewall.tscn`, `ui/puzzle_terminal.tscn`;
  - comunicação por sinais.
- Acessibilidade de base: escala de texto, opção de projéteis lentos (dificuldade assistida), revisão de contraste.
- Playtest rodada 2 (3–4 participantes) repetindo os trechos corrigidos; GDD v0.3.

## Iteração 4 — Expandir conteúdo
- **SINAL:** assistente com falas curtas e contextuais sobre o sistema de dicas.
- Beats narrativos do GDD v0.1 §6: incidente na abertura e "nova região no horizonte" no final.
- **Setor 02** (escopo a fechar na Iteração 3): de 3 a 4 desafios novos no mesmo pipeline JSON. Conceitos candidatos: `else`, listas/índices e "função curta" (GDD v0.1 §12). Novas ações no despachante, um novo perigo ou padrão do chefe e transição entre setores.

## Iteração 5 — Polimento e entrega
- Pixel art na paleta do GDD v0.1 §27, VFX de acerto, trilha e efeitos revisados.
- Balanceamento final com as métricas dos playtests.
- Build de apresentação testada na máquina da demonstração, tag `v1.0` e relatório final.

## 3ª VA / Final
Correção de bugs e customizações pedidas sobre a versão final.
