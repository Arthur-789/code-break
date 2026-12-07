# CODE//BREAK — plano de desenvolvimento e testes

**Estado em 02/12/2026 (Iteração 2):** protótipo jogável implementado em Godot 4.7.2. Este plano acompanha o trabalho realizado e o que falta validar. O cronograma por iteração está no [roadmap](docs/ROADMAP.md). O [GDD v0.1](<GDD_CODE_BREAK_v0.1 (1).pdf>) registra a concepção original; o [GDD v0.2](docs/GDD_v0.2.md) descreve a versão atual.

## Objetivo da entrega

Permitir que uma pessoa percorra o jogo do menu ao portal sem ajuda: aprenda variáveis, condicionais e loops em três etapas curtas; use lógica para criar uma ponte e desligar lasers; sobreviva à arena e vença duas rodadas do Guardião. Cada acerto precisa produzir uma mudança clara no cenário ou no combate.

O foco da avaliação continua sendo clareza das instruções, curva de aprendizagem, resposta visual aos acertos, ritmo e diversão. A duração ideal da partida deve ser definida após playtests, não presumida pela implementação.

## Estado da implementação

| Área | Estado | Evidência |
| --- | --- | --- |
| Movimento, salto, colisão, vida, câmera e checkpoint | Implementado | Partida e regressão automatizada |
| Três fases básicas: variáveis, condicionais e loops | Implementado | Terminais e barreiras sequenciais |
| P01 ponte, P02 lasers e P03 chefe em duas rodadas | Implementado | Ações visíveis no mundo e estados do chefe |
| Seleção guiada e escrita de trechos em quatro linguagens | Implementado | Casos de teste, feedback, dicas e rascunhos |
| Animação procedural de PATCH, drones e Guardião | Implementado | Capturas locais e inspeção visual |
| Menus, pausa, HUD, música e efeitos | Implementado | Build Windows e regressão |
| Testes automatizados e CI | Implementado | 299 verificações passando em 04/12/2026; GitHub Actions a cada push |
| Playtest com participantes externos | Pendente | Roteiro em [tests/MANUAL.md](tests/MANUAL.md); registro em [docs/playtests/rodada_01.md](docs/playtests/rodada_01.md) |
| Arte final, ajuste de dificuldade e ritmo | Pendente | Decidir a partir dos playtests |

## Decisões técnicas

Os dados de cada desafio ficam em `data/puzzles/*.json`. O terminal guarda a resposta guiada e, separadamente, um rascunho por linguagem. Um acerto é validado contra casos de teste antes de disparar uma ação permitida no mundo. Falhas de sintaxe ou lógica mostram feedback e não causam dano.

O editor escrito interpreta apenas as estruturas ensinadas no jogo. **Não é um ambiente para programas completos** em Python, JavaScript, C ou Java. Essa delimitação mantém a build portátil e impede que texto do jogador execute comandos arbitrários. Caso o objetivo futuro seja executar programas completos, será necessário projetar um serviço ou ambiente isolado próprio e revisar os critérios de teste.

As três primeiras etapas funcionam como salas curtas no mesmo cenário. A progressão é sequencial: cada terminal abre sua barreira e libera o próximo. O checkpoint preserva o progresso do cenário após morte na arena; o encontro do chefe reinicia.

## Próximos marcos

O detalhamento por iteração da disciplina está em [docs/ROADMAP.md](docs/ROADMAP.md).

| Marco | Trabalho | Critério de conclusão |
| --- | --- | --- |
| 1. Playtest inicial | Observar jogadores iniciantes e familiarizados com programação, sem explicar soluções durante a tentativa. | Registrar bloqueios, tentativas, mortes, tempo e percepção das mudanças no mundo. |
| 2. Correções de experiência | Priorizar falhas de progressão, mensagens confusas, dificuldade dos drones e legibilidade do terminal. | Participantes percorrem o jogo sem ajuda e entendem por que cada caso passou ou falhou. |
| 3. Polimento | Ajustar ritmo, animações, áudio e arte conforme os problemas observados. | Roteiro manual completo sem bug impeditivo e resultado visual consistente. |
| 4. Build de apresentação | Exportar e testar o pacote Windows na máquina de demonstração. | Executável e `.pck` iniciam juntos; percurso completo demonstrável. |

## Estratégia de verificação

1. **Regras dos puzzles:** casos positivos, negativos e de limite para os sete desafios; verificar as quatro sintaxes e as formas equivalentes no modo escrito e respostas incorretas no modo guiado.
2. **Integração:** nenhuma barreira, armadilha ou segmento do chefe muda antes de um acerto; acertos repetidos não duplicam a ação.
3. **Fluxo:** abrir e fechar terminais, preservar rascunhos, pausar, morrer, voltar ao checkpoint, reiniciar e concluir no portal.
4. **Visual:** inspecionar legibilidade em 1280 × 720, animações de PATCH e inimigos, identificação das passagens e feedback de acerto/erro.
5. **Playtest:** duas rodadas com cerca de 5 a 8 participantes no total, registrando o que compreenderam e onde hesitaram. Corrigir os problemas mais frequentes antes da segunda rodada.

Execução da regressão automatizada:

```powershell
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/test_game.gd
```

## Critérios de aceite do protótipo

- Uma pessoa chega do menu ao portal sem orientação do desenvolvedor.
- Os sete desafios têm objetivo legível, feedback útil e dicas opcionais.
- Cada solução altera imediatamente o cenário ou o chefe, com efeito perceptível mesmo sem áudio.
- Tentativas erradas não tiram vida nem disparam ações no mundo.
- O progresso, a pausa, o checkpoint e o reinício não bloqueiam a partida.
- A build de apresentação inicia na máquina usada na demonstração.
- Resultados dos playtests e correções ficam registrados antes da entrega final.
