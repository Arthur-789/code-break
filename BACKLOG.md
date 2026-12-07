# CODE//BREAK — Backlog da equipe

**Atualizado em:** 02/12/2026 · **Design de referência:** [GDD v1.0](docs/GDD_v1.0.md) ([PDF](docs/GDD_v1.0.pdf)) · **Histórico:** [Roadmap](docs/ROADMAP.md) e [relatórios de iteração](docs/iteracoes/)

Este arquivo lista **tudo o que falta**, em cartões que uma pessoa pode pegar sozinha. Para pegar um cartão, coloque seu nome em **Responsável** num commit (ou abra uma issue com o ID) e siga o critério de aceite.

---

## 1. Onde estamos

| Iteração | Estado |
| --- | --- |
| 1 · Vertical slice | ✅ Concluída |
| 2 · Validação e processo | ✅ Código e docs prontos · ⬜ playtest e build pendentes |
| 3 · Setor 01 do GDD v1.0 | ✅ Código pronto (kit de combate, 3 inimigos, reprogramação, células, Guardião em 3 fases, opções) · ⬜ playtests pendentes |
| 4 · Setor 02 e narrativa | 🟡 **Parcial:** a lógica dos desafios novos está pronta e testada. Interface, inimigos, chefe, fases e narrativa estão neste backlog. |
| 5 · Setor 03 e entrega | ⬜ Não iniciada |

**Já pronto da Iteração 4** (não refazer):
- Interpretador com `while` e condição de parada, incluindo o aviso de loop infinito (`scripts/code_runner.gd`).
- `list_index` com `len(x)`, `x.length` e `tamanho`, `%` e índice fora da lista (`scripts/code_runner.gd`).
- Loop que devolve os índices visitados (`scripts/code_runner.gd`).
- Modos de validação **Depuração** e **Blocos**, e templates guiados avaliados pelo interpretador (`scripts/puzzle_validator.gd`).
- 6 puzzles do Setor 02 em `data/puzzles/`: `p04_gerador`, `p05_matriz`, `r03_verme`, `k1_padrao`, `k2_offbyone`, `k3_ciclo`. O `t03_loops` foi atualizado para a sala 2-1.
- **299 verificações** automatizadas passando.
- **PZ-1:** interface dos modos Depuração e Blocos no terminal (`scripts/puzzle_ui.gd`), com resumos de casos para listas, `n` e `ativo/limite`, teclado e testes. Os 6 puzzles do Setor 02 já são solucionáveis pela interface.
- Opções (dificuldade, texto, tremor) salvas em disco; foco de teclado em menus e terminal; reiniciar sala durante o Guardião reinicia o chefe (antes curava de graça).

---

## 2. Como começar

```bash
git clone <repo> && cd CODE-BREAKE
```

```bash
godot --headless --editor --path . --quit
```

```bash
godot --headless --path . --script res://tests/test_game.gd
```

- Jogar: abra `project.godot` no **Godot 4.7.2** e aperte **F5**.
- O CI do GitHub roda a mesma suíte a cada push. **Não faça merge com teste vermelho.**
- Capturas de tela para revisão visual (precisa de tela ou Xvfb): `godot --path . --script res://tests/capture_screens.gd`, que salva em `tmp/screenshots/`.

### Combinados
- Uma branch por cartão (`feat/4.3-verme`, `fix/...`), commits pequenos, mensagem em inglês ou português, como preferirem.
- Todo comportamento novo ganha ao menos um teste em `tests/test_game.gd`.
- Nunca execute o texto digitado pelo jogador: cada desafio novo é uma gramática fechada no `code_runner.gd`, com casos de teste no JSON.
- O turquesa (`#6ce8e6`) é exclusivo do jogador e do que é seguro ou reprogramado. Todo ataque precisa de aviso visual de pelo menos 0,4 s (GDD §5.1).
- O terminal sempre pausa o mundo, e errar código nunca custa vida.

### Mapa rápido do código

| Quero mexer em… | Arquivo |
| --- | --- |
| Geometria, terminais, inimigos e objetos de uma fase | `data/levels/setor_01.json` (montado por `scripts/level.gd`) |
| Um desafio (texto, casos de teste, dicas) | `data/puzzles/<id>.json` e o id em `PUZZLE_IDS` (`scripts/puzzle_manager.gd`) |
| Como o código digitado é interpretado | `scripts/code_runner.gd` |
| Como o modo guiado é validado | `scripts/puzzle_validator.gd` |
| Janela do terminal | `scripts/puzzle_ui.gd` |
| O que um acerto pode alterar no mundo | `scripts/world_action_dispatcher.gd` (lista fechada de ações) |
| PATCH (movimento, Pulso, dash, escudo) | `scripts/player_controller.gd` |
| Inimigos | `scripts/enemies/enemy.gd` (base) e um arquivo por inimigo |
| Chefes | `scripts/bosses/boss_base.gd` (base) e `guardian.gd` |
| Fluxo, combate, salas, interação | `scripts/main.gd` |
| HUD, menus, áudio, progresso e opções | `scripts/ui/`, `scripts/audio_manager.gd`, `scripts/game_state.gd` |

> **Atenção nos testes:** scripts de teste carregam a cena com `load()`, nunca com `preload()`. Um `preload` compila o `main.gd` antes de o autoload `GameState` existir e quebra a suíte.

---

## 3. Cartões

**Papéis:**

| Sigla | Papel |
| --- | --- |
| GD | Game Design / Docs |
| ARQ | Gameplay / Arquitetura |
| PZ | Sistemas de puzzle |
| ART | Arte / Áudio |
| QA | QA / Produção |

**Tamanho:** P (até 1 dia) · M (2–3 dias) · G (uma semana).

### 🔴 Prioridade 1 — validar o que já existe (fecha as iterações 2 e 3)

#### QA-1 · Playtest rodada 1 e rodada 2
- **Papel:** QA · **Tamanho:** M · **Depende de:** — · **Responsável:** ______
- **O que fazer:** sessões com 3–5 pessoas cada, sem explicar soluções. A rodada 1 pode usar a build atual, porque o objetivo é validar o terminal. Registre nos modelos [rodada_01.md](docs/playtests/rodada_01.md) e [rodada_02.md](docs/playtests/rodada_02.md). Anote o texto exato que o terminal rejeitou; isso vira novas formas equivalentes.
- **Aceite:** registros preenchidos e a tabela "Problemas consolidados" com frequência × impacto.

#### QA-2 · Corrigir os problemas dos playtests (backlog 3.1)
- **Papel:** GD/ARQ · **Tamanho:** M · **Depende de:** QA-1 · **Responsável:** ______
- **Aceite:** todo problema "bloqueia" corrigido e com teste, quando der; os "atrapalha" priorizados.

#### QA-3 · Passada manual completa e build Windows
- **Papel:** QA · **Tamanho:** P · **Depende de:** — · **Responsável:** ______
- **O que fazer:** seguir [tests/MANUAL.md](tests/MANUAL.md) na máquina da demonstração; instalar os export templates do Godot 4.7.2; gerar a build com `godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe`; criar as tags `v0.2-iter2` e `v0.3-iter3`.
- **Aceite:** o roteiro foi preenchido e o `.exe` com o `.pck` abre na máquina da apresentação.

#### GD-1 · GDD v1.1
- **Papel:** GD · **Tamanho:** P · **Depende de:** QA-2 · **Responsável:** ______
- **O que fazer:** atualizar o [GDD v1.0](docs/GDD_v1.0.md) com o que mudou na implementação e nos playtests, e regenerar o PDF com `bash tools/build_gdd_pdf.sh`. Mudanças já conhecidas:
  - a borda alta de 1-3 fica ao lado do drone-plataforma;
  - a ponte continua sólida depois de energizada;
  - a fase 3 do Guardião usa `or`.

### 🟠 Prioridade 2 — Setor 02 jogável (resto da Iteração 4)

#### ✅ PZ-1 · Interface dos modos Depuração e Blocos no terminal (4.2) · CONCLUÍDO
- **Papel:** PZ · **Tamanho:** M · **Depende de:** — · **Responsável:** ______
- **Arquivos:** `scripts/puzzle_ui.gd`.
- **O que fazer:** renderizar conforme `puzzle.guided_mode`:

  | Modo | Comportamento |
  | --- | --- |
  | `fields` | Atual |
  | `debug` | Mostra as linhas de `program`; o jogador clica numa linha e escolhe a substituição entre as `options` daquela linha. Resposta: `{"line": i, "text": "..."}`. |
  | `blocks` | Lista `blocks` com botões ▲/▼ por bloco, acessíveis por teclado. Resposta: `{"order": [índices]}`. |

  Puzzles com `code_kind: "none"` escondem o botão ESCREVER CÓDIGO. Os resumos de casos precisam cobrir listas (`lasers`, `padrao`), `n` e `ativo/limite`.
- **Aceite:** `p04_gerador`, `k2_offbyone`, `r03_verme` e `k3_ciclo` são solucionáveis pela interface, com teste de UI como os de `t01` na suíte; o terminal cabe em 1280 × 720.

#### ARQ-1 · Vários setores e seleção de setor
- **Papel:** ARQ · **Tamanho:** M · **Depende de:** — · **Responsável:** ______
- **Arquivos:** `scripts/main.gd`, `scripts/ui/menus.gd`, `scripts/ui/hud.gd`, `scripts/game_state.gd`, `scripts/bosses/guardian.gd`.
- **O que fazer:**
  - `SECTORS := [setor_01.json, setor_02.json]` e `load_sector(i)`, que recria nível, inimigos, chefe e projéteis;
  - tipo do chefe por `arena.boss_type`; música por `level.data.music`;
  - vitória de setor com texto vindo de `level.data.victory` e botão **CONTINUAR** quando houver próximo setor;
  - botão **SETOR: 01/02** na tela de título;
  - nome do chefe no HUD por `boss.display_name`, hoje fixo em "GUARDIÃO" em `hud.gd`.
- **Aceite:** vencer o Setor 01 leva ao Setor 02; escolher o setor no título começa nele; o reinício volta ao setor atual; testes cobrindo os três casos.

#### ARQ-2 · Nível generalizado: lista de lasers, esteira, paleta
- **Papel:** ARQ · **Tamanho:** M · **Depende de:** — · **Responsável:** ______
- **Arquivos:** `scripts/level.gd`, `scripts/world_action_dispatcher.gd`, `scripts/main.gd`.
- **O que fazer:**
  - `lasers` aceita lista, mantendo o formato de objeto único do Setor 01, com rótulos de índice desenhados para a matriz 2-3;
  - objeto `conveyor`: ao armar, N plataformas contíguas entram uma a uma sobre o vão;
  - `set_preview(n)`: depois de uma tentativa errada, desenha plataformas-fantasma sem colisão usando o `world_case` do puzzle. Se n > N, a última cai: é o "off-by-one visível" sem alterar o mundo;
  - `palette` no JSON (fundo, grade, torres, piso, vão, corrupção).
  - **Importante:** acrescentar `etapa_loops`, `gerador_desligado` e `matriz_aberta` em `LEVEL_ACTIONS` no despachante.
- **Aceite:** o Setor 01 não muda visualmente; testes da esteira (armar, prévia, colisão).

#### ARQ-3 · Verme de Laço e Gerador Fork-Bomb (4.3)
- **Papel:** ARQ · **Tamanho:** M · **Depende de:** PZ-1 (para reprogramar o Verme) · **Responsável:** ______
- **Arquivos:** novos `scripts/enemies/worm.gd` e `scripts/enemies/generator.gd`; `ENEMY_SCRIPTS` em `main.gd`.
- **O que fazer:** seguir as fichas do GDD §5.2.

  | Inimigo | Comportamento |
  | --- | --- |
  | **Verme** | Segmentos num circuito; só a cabeça recebe o Pulso (1 Pulso atordoa tudo); contato em todo segmento. Reprogramado (`r03_verme`) vira **escada** de plataformas one-way. |
  | **Gerador** | Não sofre dano; a porta pisca 0,5 s antes de gerar Bit-Ratos; máximo de 4 vivos (2 no Assistido); intervalo de 2,5 s (4 s no Assistido); desliga com a ação `gerador_desligado`. Reaproveitar `_add_enemy` e a meta `minion` do `main.gd`, como o Guardião faz. |
- **Aceite:** testes de atordoar só pela cabeça, da escada e do limite de vivos.

#### ARQ-4 · Chefe Kernel Loop (4.5)
- **Papel:** ARQ/PZ · **Tamanho:** G · **Depende de:** PZ-1, ARQ-1 · **Responsável:** ______
- **Arquivos:** novo `scripts/bosses/kernel_loop.gd` (subclasse de `boss_base.gd`).
- **O que fazer:** `PUZZLES = ["k1_padrao", "k2_offbyone", "k3_ciclo"]`, já prontos.
  - Ciclo de golpes com aviso visual de 0,6 s:

    | Golpe | Efeito |
    | --- | --- |
    | Martelo esquerdo | Dano na metade esquerda da arena |
    | Martelo direito | Dano na metade direita |
    | Onda baixa | Projétil vermelho não rebatível: pular |
    | Pausa | — |
  - Fase 2: acelera e ganha um tiro rebatível.
  - Fase 3: dois anéis desencontrados.
  - Acertar o terminal "trava" os anéis e abre a janela de 3 s (2 Pulsos por fase, como no Guardião). Ver GDD §6.2.
- **Aceite:** as 3 fases testadas como as do Guardião em `tests/test_game.gd`.

#### GD-2 · Setor 02 em dados (4.4)
- **Papel:** GD/ARQ · **Tamanho:** M · **Depende de:** ARQ-2, ARQ-3 · **Responsável:** ______
- **Arquivos:** novo `data/levels/setor_02.json` (copie a estrutura de `setor_01.json`).
- **O que fazer:** salas do GDD §8.3:

  | Sala | Conteúdo |
  | --- | --- |
  | **2-1 Esteira** | `t03_loops`, vão de 430 px, Verme |
  | **2-2 Fábrica** | `p04_gerador`, Gerador; terminal num lugar onde os Bit-Ratos não chegam |
  | **2-3 Matriz** | `p05_matriz`, grade de 5 lasers, Torreta e Verme |
  | **2-4 Arena** | Kernel Loop |

  Respeite a física: pulo ≈ 245 px de alcance e ≈ 104 px de altura; pulo com dash ≈ 405 px. Vão de puzzle ≥ 420 px.
- **Aceite:** testes de regras de design calculados pela física e testes de **travessia real** com teclas simuladas, como os do Setor 01 (função `_run_jump` em `tests/test_game.gd`).

#### GD-3 · SINAL, intro e interlúdio (4.6)
- **Papel:** GD/ART · **Tamanho:** M · **Depende de:** ARQ-1 · **Responsável:** ______
- **Arquivos:** novos `data/dialogue/setor_01.json`, `data/dialogue/setor_02.json` e `scripts/ui/sinal.gd`.
- **O que fazer:**
  - falas de 1–2 linhas por evento (`room:<id>`, `first_stun`, `first_fail`, `boss_phase:<n>`, `fragment:<id>`);
  - caixa "SINAL ▸" no canto inferior esquerdo, 4 s por fala, **sem pausar**; cada evento fala uma vez por partida;
  - cartões de texto para a intro "Incidente" e o interlúdio 1 (GDD §13.3).
- **Aceite:** testes de fila, de fala única por evento e de que o jogo não pausa.

#### GD-4 · Fragmentos de log (4.7)
- **Papel:** GD/PZ · **Tamanho:** P · **Depende de:** GD-3 · **Responsável:** ______
- **O que fazer:** 8 fragmentos (4 por setor), fora do caminho principal: a borda alta de 1-3 e a escada do Verme em 2-1 já servem. Coletar dispara a fala `fragment:<id>` e soma no contador "Fragmentos X/8" da pausa. O desafio bônus fica para a Iteração 5.
- **Aceite:** coleta única, contador e teste de alcance físico de cada fragmento.

#### ART-1 · Paleta e música do Setor 02 (4.8)
- **Papel:** ART · **Tamanho:** P · **Depende de:** ARQ-2 · **Responsável:** ______
- **O que fazer:** paleta âmbar/laranja do GDD §11.2 no `setor_02.json`; `explore_s2.wav` e `boss_s2.wav` acrescentados a `tools/generate_audio.py`, ou trilhas autorais. Depois rode o import do Godot e versione os `.import`.

#### QA-4 · Playtest rodada 3 (4.9)
- **Papel:** QA · **Tamanho:** M · **Depende de:** GD-2, ARQ-4 · **Responsável:** ______
- **O que fazer:** copiar o modelo da rodada 2 para `docs/playtests/rodada_03.md`, com colunas das salas 2-x e perguntas sobre Depuração e Blocos.

### 🟡 Prioridade 3 — Setor 03 e entrega (Iteração 5)

| ID | Tarefa | Papel | Tam. | Depende de | Aceite |
| --- | --- | --- | --- | --- | --- |
| PZ-2 | `code_kind` `elif` e `function` (função com parâmetro e `return`) | PZ | G | — | Equivalentes e casos de erro testados nas 4 linguagens (GDD §4) |
| ARQ-5 | Null Pointer e Guarda de Exceção | ARQ | M | — | Fichas do GDD §5.2 |
| GD-5 | Setor 03: salas 3-1 a 3-3 | GD/ARQ | M | PZ-2, ARQ-5 | Tabela do GDD §8.4; travessias testadas |
| ARQ-6 | Chefe Compilador Corrompido; código do jogador mostrado na vitória | ARQ/PZ | G | PZ-2 | GDD §6.3; token ≥ 1 s antes do ataque |
| ARQ-7 | Remapeamento de teclas e escala de texto também no terminal | ARQ | M | — | GDD §14 |
| ARQ-8 | Ranking por setor (tempo, tentativas, mortes, notas S–C) | ARQ | M | ARQ-1 | Não afeta a progressão (GDD §9.2) |
| ART-2 | Pixel art de PATCH, inimigos, chefes e cenário; VFX; áudio final | ART | G | — | **Mesmas hitboxes**; regras de VFX do GDD §11.3 |
| QA-5 | Balanceamento final, build Windows e tag `v1.0` | QA | M | todos | Percurso completo na máquina da demonstração |

**Se o prazo apertar** (GDD §16.3): o Setor 03 cai para 2 salas mais o chefe, e o ranking e os fragmentos saem antes de qualquer item obrigatório.

### 🔵 Melhorias menores e dívidas conhecidas

| ID | Item | Papel | Tam. |
| --- | --- | --- | --- |
| D-1 | A torreta reprogramada deveria mirar outros inimigos (hoje só para de atirar em PATCH) | ARQ | P |
| D-2 | Opções já salvas em `user://settings.cfg`. Falta salvar setor, sala e fragmentos | ARQ | P |
| D-6 | A escala de texto não vale para o terminal; só para o HUD | ARQ | P |
| D-7 | Falta tela de título com "Sair" e opções fora da pausa (hoje só dificuldade) | ARQ | P |
| D-8 | Texto da vitória e do título é fixo no Setor 01 (`menus.gd`); sai de `level.data` no ARQ-1 | ARQ | P |
| D-9 | `PLANO_INICIAL.md` e `docs/ROADMAP.md` citam contagens antigas de testes (165/240) | GD | P |
| D-3 | Desafio bônus dos fragmentos (+1 célula), adiado da Iteração 4 | PZ | M |
| D-4 | Sons novos (pulso, parry, dash, escudo...) são sintetizados: substituir por sons autorais | ART | P |
| D-5 | O drone de 1-2 patrulha perto da cápsula de x = 1720: avaliar no playtest se é injusto | GD | P |

---

## 4. Receitas rápidas

**Novo desafio**
1. Crie `data/puzzles/<id>.json`, copiando um parecido: `p01_ponte` para comparação, `p04_gerador` para Depuração, `r03_verme` para Blocos.
2. Acrescente o id em `PUZZLE_IDS` (`scripts/puzzle_manager.gd`).
3. Se o acerto altera o mundo, use uma ação existente ou crie uma em `world_action_dispatcher.gd` **e** no JSON do nível.
4. Escreva testes com a resposta certa, uma errada e um texto arbitrário.

**Nova sala ou setor:** edite o JSON em `data/levels/`. Pisos, plataformas, vãos, terminais, portas, ponte, lasers, cápsulas, placas e inimigos são todos dados. Teste a travessia física com `_run_jump`.

**Novo inimigo:** estenda `scripts/enemies/enemy.gd` e sobrescreva `configure`, `_update`, `hurtbox`, `contact_rect`, `_on_reprogrammed` e `_draw`; registre-o em `ENEMY_SCRIPTS` (`main.gd`). A ficha com números vai no GDD §5.2.
