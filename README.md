# CODE//BREAK

CODE//BREAK é um jogo de plataforma 2D feito em **Godot 4.7.2**. Você controla PATCH, atravessa uma Malha digital corrompida, enfrenta e **reprograma** inimigos e resolve desafios de programação em terminais para alterar o cenário e derrotar o Guardião do Firewall. A versão atual traz o **Setor 01 completo** do [GDD v1.0](docs/GDD_v1.0.md).

O projeto foi criado para a disciplina de Projeto de Jogos Digitais (BCC/UFAPE).

## Documentação

| Documento | Conteúdo |
| --- | --- |
| [GDD v0.1](<GDD_CODE_BREAK_v0.1 (1).pdf>) | Concepção original |
| [GDD v0.2](docs/GDD_v0.2.md) | Vertical slice da Iteração 1 |
| [GDD v1.0](docs/GDD_v1.0.md) ([PDF](docs/GDD_v1.0.pdf)) | Design-alvo: 3 setores, combate híbrido, 7 inimigos e 3 chefes |
| [SGDD](docs/SGDD.md) | O jogo do início ao fim, com listas de arte, som e programação |
| [One-Page GDD](docs/ONE_PAGE_GDD.md) | Resumo em uma página |
| [**BACKLOG.md**](BACKLOG.md) | **Tudo o que falta, em cartões para a equipe pegar** |
| [Roadmap](docs/ROADMAP.md) | Backlog das iterações 3 a 5, com papéis e critérios de aceite |
| [Iteração 2](docs/iteracoes/ITERACAO_02.md), [Iteração 3](docs/iteracoes/ITERACAO_03.md) | Relatórios das iterações |
| [Plano de testes](PLANO_INICIAL.md), [roteiro manual](tests/MANUAL.md), [playtests](docs/playtests/) | Verificação e playtests |

## Jogar

1. Instale o editor **Godot 4.7.2** padrão, com suporte a GDScript.
2. Clone o repositório e importe `project.godot` no Godot.
3. Pressione **F5** para iniciar o projeto ou **F6** para executar `scenes/main.tscn`.

O jogo usa resolução de referência **1280 × 720** e o renderizador **GL Compatibility**. Não exige Python, Java, Node.js ou compilador C instalado para jogar.

| Controle | Ação |
| --- | --- |
| `A` / `D` ou setas | Mover PATCH |
| `Espaço` | Pular (segure para ir mais alto) |
| `J` | Pulso de Depuração: atordoa ou destrói inimigos; no momento certo, rebate projéteis de núcleo branco |
| `K` ou `Shift` | Dash, com invulnerabilidade breve (um dash no ar por salto) |
| `E` | Acessar um terminal ou reprogramar um inimigo atordoado |
| `Esc` | Pausar, retomar ou fechar o terminal |

### Setor 01 · Inicialização

| Sala | Novidade | Terminal | Efeito |
| --- | --- | --- | --- |
| 1-1 Despertar | Pulso no Bit-Rato | Variável: `carga = energia + 2` | O elevador sobe `carga` andares até a saída |
| 1-2 Ponte de Energia | Dash, células, Drone Sentinela | `vidas > 0` e `celulas >= 3` | A porta abre; a ponte só se materializa com 3 células |
| 1-3 Corredor Instável | Reprogramação e Torreta Firewall | `not sensor_ativo` (e reprogramações opcionais) | Lasers desligam; o drone vira plataforma |
| 1-4 Arena do Firewall | Guardião em 3 fases | `not`, `and` com 3 células, `or` | Cada acerto abre uma janela para atacar o núcleo com o Pulso |

PATCH tem um **Escudo de Cache** que absorve um golpe e se recarrega. **Células de energia** vêm de cápsulas, inimigos, reprogramações e projéteis rebatidos, e entram como valor real nos terminais. Cada sala é um checkpoint que restaura a vida; ao morrer na arena, só o Guardião reinicia. No menu de pausa é possível escolher a dificuldade (Normal ou Assistido), aumentar o texto do HUD, desligar o tremor de tela e reiniciar a sala (na arena, o Guardião reinicia junto). As opções ficam salvas em `user://settings.cfg`. Menus e terminal abrem com foco de teclado: Enter ou Espaço confirmam.

## Terminais de programação

Cada desafio oferece dois modos:

- **Fragmentos:** escolha partes do código em uma lista e execute os casos de teste. Conforme o desafio, o modo guiado vira **Depurar** (escolha a linha com defeito e a correção) ou **Blocos** (reordene instruções com ▲ e ▼; sem modo escrito).
- **Escrever código:** selecione **Python, JavaScript, C ou Java**, digite o trecho pedido e pressione **Executar**. O terminal mostra quais casos passaram e os valores esperados e obtidos.

O rascunho escrito é guardado separadamente por desafio e linguagem enquanto a partida está aberta. Uma tentativa errada não causa dano nem altera o cenário. As dicas aparecem após a primeira tentativa.

O modo escrito interpreta um **subconjunto didático** dessas linguagens: atribuição numérica, comparação, negação, conjunção (`and`/`&&`), disjunção (`or`/`||`) e cabeçalho de loop com incremento. Ele aceita formas equivalentes, como `2 + energia`, `0 < vidas`, `range(limite)`, `i += 1` ou parênteses extras. O trecho é validado dentro do jogo, sem compilar programas completos nem executar comandos externos. O enunciado de cada terminal indica a estrutura aceita.

## Estrutura do projeto

| Caminho | Responsabilidade |
| --- | --- |
| `scenes/main.tscn`, `scripts/main.gd` | Orquestração: monta o setor, roteia a entrada e resolve o combate |
| `scripts/game_state.gd` | Autoload `GameState`: células, dificuldade e opções |
| `scripts/level.gd`, `data/levels/*.json` | Setor montado a partir de dados: salas, terminais, elevador, porta, ponte, lasers, cápsulas e inimigos |
| `scripts/player_controller.gd` | Movimento e kit de PATCH: Pulso, parry, dash, Escudo de Cache |
| `scripts/enemies/*.gd` | Classe base `Enemy` e Bit-Rato, Drone Sentinela e Torreta Firewall |
| `scripts/bosses/*.gd` | `BossBase` (fases e janela de vulnerabilidade) e Guardião do Firewall |
| `scripts/projectiles.gd` | Projéteis compartilhados, rebatíveis ou não |
| `scripts/ui/hud.gd`, `scripts/ui/menus.gd`, `scripts/audio_manager.gd` | HUD, menus/opções e áudio |
| `scripts/puzzle_ui.gd` | Interface dos dois modos de resolução |
| `scripts/puzzle_manager.gd` | Carregamento dos desafios, rascunhos, tentativas e progresso |
| `scripts/puzzle_validator.gd` | Validação das escolhas guiadas |
| `scripts/code_runner.gd` | Interpretação restrita dos trechos escritos |
| `scripts/world_action_dispatcher.gd` | Ações permitidas no mundo, no chefe ou em inimigos após um acerto |
| `data/puzzles/*.json` | Enunciados, campos, casos de teste, dicas e consequências |
| `audio/*.wav`, `tools/generate_audio.py` | Música e efeitos sintetizados para o protótipo |
| `tools/build_gdd_pdf.sh` | Gera o PDF do GDD v1.0 (requer pandoc e Playwright) |
| `tests/test_game.gd`, `tests/MANUAL.md` | Regressão automatizada e roteiro de teste manual |
| `.github/workflows/tests.yml` | Regressão automática a cada push |
| `docs/` | GDD, SGDD, roadmap, relatórios de iteração e playtests |

O cenário e os personagens são desenhados por código. A arte ainda é de protótipo.

## Testar

Com o executável `godot` no `PATH`, rode na raiz do repositório:

```powershell
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/test_game.gd
```

Os mesmos comandos funcionam no Linux e no macOS (bash). A cada push, o GitHub Actions roda essa suíte automaticamente com o Godot 4.7.2 ([.github/workflows/tests.yml](.github/workflows/tests.yml)).

A suíte atual executa **299 verificações**: regras e sintaxe nas quatro linguagens (incluindo `while`, listas, Depuração e Blocos), interface do terminal nos três modos, opções salvas, foco de teclado, regras de level design calculadas a partir da física de PATCH, travessias reais com teclas simuladas, kit de combate, inimigos, reprogramação, células, as 3 fases do Guardião, opções, HUD, progressão, combate, colisões e reinício. Para verificar legibilidade, controles e ritmo, siga [tests/MANUAL.md](tests/MANUAL.md). Os playtests com participantes externos ainda estão pendentes.

Para gerar capturas locais de algumas telas, execute `godot --path . --script res://tests/capture_screens.gd`. As imagens ficam em `tmp/screenshots/` e não entram no Git.

## Exportar para Windows

Instale os templates de exportação correspondentes ao **Godot 4.7.2** e use o preset **Windows Desktop**:

```powershell
godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe
```

Distribua `CODE-BREAK.exe` e `CODE-BREAK.pck` juntos. A pasta `build/` é gerada localmente e não é versionada. O pacote portátil também deve incluir os avisos de licença do Godot.
