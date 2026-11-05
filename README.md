# CODE//BREAK

Protótipo jogável de plataforma 2D para a disciplina de Desenvolvimento de Jogos. PATCH repara a Malha ao resolver desafios em terminais. O percurso começa com três fases básicas (variáveis, condicionais e loops) e continua pelo Setor 01, com ponte, lasers e Guardião do Firewall.

## Rodar

1. Abra esta pasta com **Godot 4.7.2** (versão padrão, GDScript).
2. Execute a cena principal com **F6** ou o projeto com **F5**.
3. Use **A/D** ou setas para mover, **Espaço** para pular, **E** para acessar terminais e **Esc** para pausar, voltar ou fechar um terminal.

Resolução de referência: 1280 × 720. O projeto utiliza o renderizador GL Compatibility. Cenário e personagens são desenhados por código; as oito faixas e efeitos sonoros são sintetizados por `tools/generate_audio.py`.

Para uma demonstração sem instalar o editor, extraia `build/CODE-BREAK-Windows-x64.zip` e execute `CODE-BREAK.exe` mantendo o `.pck` na mesma pasta. O pacote é gerado localmente e fica fora do controle de versão.

Para refazer o executável, instale os templates de exportação da mesma versão do Godot e use o preset **Windows Desktop** do projeto. Pela linha de comando: `godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe`.

## Percurso

1. Resolva os três terminais iniciais para abrir passagens: atribuição de variável, condição de vidas e contagem de um loop.
2. Encontre o terminal da ponte e monte uma comparação que aceite 3 ou mais células.
3. Atravesse a ponte, evite os drones e o vão, e corrija a condição da armadilha para desligar os lasers.
4. Ative o checkpoint antes da arena.
5. Acesse o terminal do chefe duas vezes: primeiro resolva uma condição simples, depois combine escudo e energia.
6. Após a derrota do Guardião, caminhe até o portal.

Cada terminal oferece **Fragmentos** (seleção guiada) e **Escrever código**. No segundo modo, escolha Python, JavaScript, C ou Java, digite o trecho pedido e pressione **Executar**. Os casos mostram valores esperados e obtidos. A tentativa é preservada separadamente por desafio e linguagem. Erros não causam dano; dicas progressivas continuam disponíveis.

O modo escrito aceita um subconjunto didático de cada linguagem: atribuição numérica, comparações, negação, conjunção e cabeçalho de loop com incremento. A execução é uma interpretação restrita e determinística dentro do jogo. Ela não compila programas completos, não chama runtimes externos e não executa comandos arbitrários. O texto do terminal indica qual trecho deve ser escrito.

## Estrutura

- `scenes/main.tscn`: cena de entrada.
- `scripts/main.gd`: fluxo da partida, HUD, menus, interação e checkpoint.
- `scripts/player_controller.gd`: movimento, salto, vida e recuperação.
- `scripts/level_01.gd`: graybox, colisões, terminais, ponte e lasers.
- `scripts/boss_controller.gd`: estados, animação e projéteis do Guardião.
- `scripts/code_runner.gd`: validação e interpretação restrita dos trechos nas quatro linguagens.
- `scripts/puzzle_manager.gd`, `scripts/puzzle_validator.gd`, `scripts/puzzle_ui.gd`: dados, testes e interface dos desafios.
- `scripts/world_action_dispatcher.gd`: efeitos permitidos no mundo após validação.
- `data/puzzles/*.json`: objetivos, campos guiados, casos, dicas e ações.
- `tests/test_game.gd`: testes automatizados das regras e integrações principais.

## Testes

Com o executável Godot disponível no PATH:

```powershell
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/test_game.gd
```

O roteiro de teste manual está em [tests/MANUAL.md](tests/MANUAL.md), e o plano de playtest em [PLANO_INICIAL.md](PLANO_INICIAL.md). As duas rodadas com jogadores reais ainda precisam ser conduzidas para avaliar clareza, ritmo e diversão.
