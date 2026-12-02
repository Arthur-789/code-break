# CODE//BREAK

CODE//BREAK é um protótipo jogável de plataforma 2D feito em **Godot 4.7.2**. Você controla PATCH, atravessa uma Malha digital corrompida e resolve desafios de programação em terminais para alterar o cenário e derrotar o Guardião do Firewall.

O projeto foi criado para a disciplina de Projeto de Jogos Digitais (BCC/UFAPE).

## Documentação

| Documento | Conteúdo |
| --- | --- |
| [GDD v0.1](<GDD_CODE_BREAK_v0.1 (1).pdf>) | Concepção original |
| [GDD v0.2](docs/GDD_v0.2.md) | Versão jogável atual |
| [GDD v1.0](docs/GDD_v1.0.md) ([PDF](docs/GDD_v1.0.pdf)) | Design-alvo: 3 setores, combate híbrido, 7 inimigos e 3 chefes |
| [SGDD](docs/SGDD.md) | O jogo do início ao fim, com listas de arte, som e programação |
| [One-Page GDD](docs/ONE_PAGE_GDD.md) | Resumo em uma página |
| [Roadmap](docs/ROADMAP.md) | Backlog das iterações 3 a 5, com papéis e critérios de aceite |
| [Iteração 2](docs/iteracoes/ITERACAO_02.md) | Relatório da iteração atual |
| [Plano de testes](PLANO_INICIAL.md), [roteiro manual](tests/MANUAL.md), [playtest rodada 1](docs/playtests/rodada_01.md) | Verificação e playtests |

## Jogar

1. Instale o editor **Godot 4.7.2** padrão, com suporte a GDScript.
2. Clone o repositório e importe `project.godot` no Godot.
3. Pressione **F5** para iniciar o projeto ou **F6** para executar `scenes/main.tscn`.

O jogo usa resolução de referência **1280 × 720** e o renderizador **GL Compatibility**. Não exige Python, Java, Node.js ou compilador C instalado para jogar.

| Controle | Ação |
| --- | --- |
| `A` / `D` ou setas | Mover PATCH |
| `Espaço` | Pular |
| `E` | Acessar um terminal próximo |
| `Esc` | Pausar, retomar ou fechar o terminal |

### Percurso atual

1. **Fase 01 — Variáveis:** atribua um valor a `carga` e abra a primeira barreira.
2. **Fase 02 — Condicionais:** compare o número de vidas para abrir a segunda barreira.
3. **Fase 03 — Loops:** controle a contagem de repetições e abra a terceira barreira.
4. **P01 — Ponte:** faça a ponte aparecer com a quantidade certa de células.
5. **P02 — Lasers:** corrija a lógica do sensor para desligar a armadilha. Evite os drones e os vãos no caminho.
6. **P03 — Guardião:** resolva duas condições para remover os segmentos do chefe e alcançar o portal.

O checkpoint antes da arena preserva as passagens já abertas quando PATCH morre. Reiniciar pelo menu devolve o setor ao estado inicial.

## Terminais de programação

Cada desafio oferece dois modos:

- **Fragmentos:** escolha partes do código em uma lista e execute os casos de teste.
- **Escrever código:** selecione **Python, JavaScript, C ou Java**, digite o trecho pedido e pressione **Executar**. O terminal mostra quais casos passaram e os valores esperados e obtidos.

O rascunho escrito é guardado separadamente por desafio e linguagem enquanto a partida está aberta. Uma tentativa errada não causa dano nem altera o cenário. As dicas aparecem após a primeira tentativa.

O modo escrito interpreta um **subconjunto didático** dessas linguagens: atribuição numérica, comparação, negação, conjunção e cabeçalho de loop com incremento. Ele aceita formas equivalentes, como `2 + energia`, `0 < vidas`, `range(limite)`, `i += 1` ou parênteses extras. O trecho é validado dentro do jogo, sem compilar programas completos nem executar comandos externos. O enunciado de cada terminal indica a estrutura aceita.

## Estrutura do projeto

| Caminho | Responsabilidade |
| --- | --- |
| `scenes/main.tscn`, `scripts/main.gd` | Entrada, fluxo da partida, HUD, menus, checkpoint e interação |
| `scripts/player_controller.gd` | Movimento, vida e animação procedural de PATCH |
| `scripts/level_01.gd` | Cenário, barreiras, drones, ponte, lasers, portal e coordenadas dos gatilhos |
| `scripts/boss_controller.gd` | Estados, projéteis e animação do Guardião |
| `scripts/puzzle_ui.gd` | Interface dos dois modos de resolução |
| `scripts/puzzle_manager.gd` | Carregamento dos desafios, rascunhos, tentativas e progresso |
| `scripts/puzzle_validator.gd` | Validação das escolhas guiadas |
| `scripts/code_runner.gd` | Interpretação restrita dos trechos escritos |
| `scripts/world_action_dispatcher.gd` | Ações permitidas no mundo após um acerto |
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

A suíte atual executa **165 verificações** de regras, sintaxe e formas equivalentes nas quatro linguagens, HUD, progressão, combate, colisões e reinício. Para verificar legibilidade, controles e ritmo, siga [tests/MANUAL.md](tests/MANUAL.md). Os playtests com participantes externos ainda estão pendentes.

Para gerar capturas locais de algumas telas, execute `godot --path . --script res://tests/capture_screens.gd`. As imagens ficam em `tmp/screenshots/` e não entram no Git.

## Exportar para Windows

Instale os templates de exportação correspondentes ao **Godot 4.7.2** e use o preset **Windows Desktop**:

```powershell
godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe
```

Distribua `CODE-BREAK.exe` e `CODE-BREAK.pck` juntos. A pasta `build/` é gerada localmente e não é versionada. O pacote portátil também deve incluir os avisos de licença do Godot.
