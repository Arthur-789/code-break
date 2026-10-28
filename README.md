# CODE//BREAK

Protótipo jogável de plataforma 2D para a disciplina de Desenvolvimento de Jogos. PATCH repara uma fase da Malha ao resolver condições lógicas em terminais. A primeira entrega implementa o Setor 01, P01, P02 e o desafio P03 em duas rodadas contra o Guardião do Firewall.

## Rodar

1. Abra esta pasta com **Godot 4.7.2** (versão padrão, GDScript).
2. Execute a cena principal com **F6** ou o projeto com **F5**.
3. Use **A/D** ou setas para mover, **Espaço** para pular, **E** para acessar terminais e **Esc** para pausar, voltar ou fechar um terminal.

Resolução de referência: 1280 × 720. O projeto utiliza o renderizador GL Compatibility. Cenário e personagens são desenhados por código; as oito faixas e efeitos sonoros são sintetizados por `tools/generate_audio.py`.

Para uma demonstração sem instalar o editor, extraia `build/CODE-BREAK-Windows-x64.zip` e execute `CODE-BREAK.exe` mantendo o `.pck` na mesma pasta. O pacote é gerado localmente e fica fora do controle de versão.

Para refazer o executável, instale os templates de exportação da mesma versão do Godot e use o preset **Windows Desktop** do projeto. Pela linha de comando: `godot --headless --path . --export-release "Windows Desktop" build/CODE-BREAK.exe`.

## Percurso

1. Encontre o terminal da ponte e monte uma comparação que aceite 3 ou mais células.
2. Atravesse a ponte, pule o vão e corrija a condição da armadilha para desligar os lasers.
3. Ative o checkpoint antes da arena.
4. Acesse o terminal do chefe duas vezes: primeiro resolva uma condição simples, depois combine escudo e energia.
5. Após a derrota do Guardião, caminhe até o portal.

Os terminais param o combate. Tentativas erradas não causam dano, mostram um caso que falhou e liberam dicas progressivas. Fechar e reabrir preserva a edição. Os fragmentos escolhidos são validados contra casos predefinidos; não há execução de código do jogador.

## Estrutura

- `scenes/main.tscn`: cena de entrada.
- `scripts/main.gd`: fluxo da partida, HUD, menus, interação e checkpoint.
- `scripts/player_controller.gd`: movimento, salto, vida e recuperação.
- `scripts/level_01.gd`: graybox, colisões, terminais, ponte e lasers.
- `scripts/boss_controller.gd`: estados e projéteis do Guardião.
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
