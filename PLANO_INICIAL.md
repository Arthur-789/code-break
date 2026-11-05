# CODE//BREAK — plano inicial de desenvolvimento e testes

Status: proposta de trabalho baseada no GDD v0.1 e na conversa de concepção. Revisar após confirmar prazo, tamanho da equipe e exigências da disciplina.

Estado em 27/10/2026: o graybox jogável foi implementado em Godot 4.7.2, com P01/P02/P03, chefe, checkpoint, HUD, menus, áudio sintetizado e pacote portátil para Windows. As regras e integrações principais têm testes automatizados. As duas rodadas de playtest com pessoas continuam pendentes; seus resultados devem orientar o GDD v0.2 e o polimento.

Atualização em 05/11/2026: o escopo foi ampliado a pedido da equipe. O jogo inclui três etapas introdutórias de variáveis, condicionais e loops, editor de trechos em Python, JavaScript, C e Java por interpretação restrita, além de animações procedurais de PATCH, drones e Guardião. A seção "Fora da primeira entrega" abaixo registra apenas a delimitação original do MVP; o estado atual está descrito no README.

## 1. Objetivo da primeira entrega

Produzir um *vertical slice* jogável de 12 a 18 minutos no PC, em Godot 4 e GDScript: uma fase (Setor 01), três desafios guiados, um chefe em duas rodadas, checkpoints, telas de início e fim e feedback contextual. A experiência precisa mostrar que resolver uma condição muda imediatamente o mundo ou o combate.

O protótipo deve permitir que uma pessoa vá da tela inicial ao encerramento sem ajuda de um desenvolvedor. O foco da avaliação é a qualidade do Game Design: clareza, ritmo, aprendizagem, agência e diversão.

### Dentro do MVP

- PATCH com movimento, salto, colisão, câmera, interação, vida e recuperação.
- Fase única em graybox, depois substituição seletiva por arte e áudio essenciais.
- P01: comparação que ativa a ponte; P02: correção da negação que desliga os lasers; P03: condição aplicada ao chefe.
- Editor guiado com objetivo, casos de teste, mensagens de erro, dicas progressivas e preservação da tentativa ao fechar o terminal.
- Arena pausada durante a edição; chefe com estados protegido, edição, vulnerável e derrotado.
- Checkpoint antes da arena e fluxo claro de morte, reinício, vitória e pausa.

### Fora da primeira entrega

Código livre, execução de Python/JavaScript, múltiplas linguagens selecionáveis, novas fases, outros chefes, multiplayer e inventário extenso. Uma eventual interface com aparência de Python representa condições guiadas; não promete um interpretador Python.

## 2. Sequência de trabalho e marcos

| Marco | Trabalho principal | Evidência para avançar |
| --- | --- | --- |
| 0 — Preparação | Confirmar restrições acadêmicas; atualizar GDD para v0.2; desenhar mapa em blocos, arena, fluxo do terminal e lista mínima de assets; testar P01 em papel. | Escopo, regras dos três puzzles, critérios de aceite e mapa da fase revisados pela equipe. |
| 1 — Base jogável | Criar projeto Godot, cenas básicas, controles, física de PATCH, câmera, perigos, vida e checkpoint. Construir percurso graybox do início à arena. | Personagem percorre o mapa e reinicia no checkpoint sem travar. |
| 2 — Primeiro ciclo completo | Implementar terminal, validação estruturada, casos de teste, dicas, persistência da tentativa e ação segura no mundo. Integrar P01 à ponte. | Jogador encontra P01, erra, recebe feedback, corrige e vê a ponte abrir. |
| 3 — Fase completa | Integrar P02 aos lasers; ajustar progressão, sinalização, HUD, pausa, entrada da arena e checkpoint pré-chefe. | É possível chegar à arena por um caminho contínuo, sem intervenção. |
| 4 — Chefe e conclusão | Implementar estados e ataques simples do Guardião, P03 em duas rodadas, dano visual, derrota, vitória e tela final. | Partida completa do início ao fim; erro no terminal não tira vida; morte no chefe reinicia o encontro. |
| 5 — Validação e acabamento | Fazer duas rodadas de playtest, corrigir bloqueios, ajustar dificuldade e clareza, aplicar assets essenciais e gerar build de demonstração. | Critérios da seção 5 satisfeitos e testes registrados. |

Os marcos correspondem aproximadamente às seis sprints semanais sugeridas no GDD, mas serão redimensionados ao prazo real. Graybox e fluxo completo têm prioridade sobre polimento visual.

## 3. Organização técnica inicial

- `GameState/Progression`: vida, checkpoint, puzzles resolvidos e transição de cenas.
- `PlayerController`: movimento, colisão, interação e sinalização de dano.
- `PuzzleManager`: carrega dados dos desafios e guarda a tentativa atual.
- `PuzzleUI`: objetivo, campos/blocos editáveis, botão Executar, casos de teste, dicas e Voltar.
- `PuzzleValidator`: avalia entradas estruturadas contra casos previstos, sem executar texto do jogador.
- `WorldActionDispatcher`: converte um sucesso validado em um evento permitido (`ponte_ativada`, `lasers_desligados`, `escudo_removido`).
- `BossController`: controla estados, projéteis, duas rodadas e término da luta.

Dados de cada desafio devem separar conceito, apresentação e consequência: `id`, tipo, objetivo, campos permitidos, casos de teste, feedback, dicas e ação de sucesso. Uma ação deve ocorrer somente após validação e apenas uma vez por conclusão. O evento de sucesso precisa ser visível e audível, mas compreensível sem áudio.

### Regras a fechar no marco 0

1. **P01:** especificar opções aceitas e casos que distinguem `>= 3` de `== 3`, `> 3` e limiares incorretos. O estado inicial tem exatamente três células; os testes também precisam cobrir outros valores.
2. **P02:** explicitar o significado de `sensor_ativo` e testar os dois estados do sensor, para que a negação não dependa de adivinhação.
3. **P03:** usar um terminal com duas configurações/rodadas: condição simples na primeira, condição composta (`not escudo_ativo` e `energia >= 3`) na segunda. Definir quando o terminal fica acessível e como a arena retoma após erro, acerto ou saída.
4. **Recuperação:** decidir se puzzles já resolvidos permanecem resolvidos após morte na arena. Proposta: sim; reiniciar somente o encontro do chefe, conforme a intenção de evitar repetição longa.

## 4. Estratégia de testes

| Camada | Quando | Casos essenciais | Registro |
| --- | --- | --- | --- |
| Regras de puzzle | Ao implementar cada desafio | Casos positivos, negativos e limites; respostas equivalentes permitidas; nenhuma ação antes do acerto. | Tabela de entradas, resultado esperado e observado. |
| Fluxos do jogo | A cada marco jogável | Abrir/fechar terminal, preservar tentativa, pausar arena, dicas, checkpoint, morte, reinício, vitória e retorno ao menu. | Checklist com build e responsável. |
| Integração visual | Depois de P01, P02 e P03 | Jogador percebe ponte, lasers e escudo mudarem; HUD, texto e símbolos explicam o resultado. | Captura ou nota de observação. |
| Regressão | Antes de cada build demonstrável | Percurso completo sem travamento ou bloqueio de progressão. | Checklist de início a fim. |
| Playtest | Protótipo em graybox e versão quase final | Descoberta de terminais, compreensão dos conceitos, mortes, ritmo, agência e diversão. | Planilha de observação e decisões de ajuste. |

Automatizar primeiro a validação dos três puzzles e as transições críticas de estado do chefe, onde um erro pode produzir aprovação indevida ou travar a progressão. Testes manuais cobrem movimento, leitura visual e experiência do jogador.

### Casos mínimos para a validação

- P01: energia 2, 3 e 4; verificar que a ponte só ativa quando a regra é satisfeita e que uma igualdade simples falha no caso 4.
- P02: sensor ativo e inativo; verificar que a armadilha é desligada no estado pretendido e que a mensagem de falha mostra o caso problemático.
- P03: combinações de escudo ativo/inativo e energia abaixo/no limiar/acima do limiar; verificar dano apenas na condição autorizada e apenas um segmento por rodada.
- Em todos: tentativa errada não reduz HP, não dispara evento de mundo e permite corrigir; sair e voltar preserva a edição; acerto repetido não duplica a ação.

## 5. Playtest e critérios de aceite

Planejar duas rodadas com cerca de 5 a 8 colegas no total e perfis mistos, como sugere o GDD. Na primeira, observar o graybox após P01/P02 e o fluxo básico do chefe. Na segunda, testar a partida completa após os ajustes. Não explicar a solução durante a tentativa; registrar onde a pessoa hesita, o que tenta e o que acredita que mudou.

Medir tempo até o primeiro terminal, conclusão e tentativas por puzzle, pedidos de ajuda, mortes no chefe, duração total e notas de clareza/diversão de 1 a 5. Após cada rodada, agrupar os problemas por frequência e impacto, corrigir bloqueios antes de adicionar conteúdo e repetir os trechos afetados.

Aceite da versão jogável:

1. Um participante chega ao final sem orientação do desenvolvedor.
2. P01, P02 e P03 apresentam objetivo legível, feedback de erro útil e dicas opcionais.
3. Cada acerto provoca uma mudança imediatamente perceptível no cenário ou no chefe.
4. Nenhum texto do jogador é executado como código arbitrário.
5. Pausa, tentativa preservada, checkpoint, morte e reinício não bloqueiam a progressão.
6. Os testes dos puzzles, do chefe e da partida completa estão registrados; não há bug impeditivo conhecido.
7. A build de PC inicia na máquina da apresentação e o percurso cabe aproximadamente em 12 a 18 minutos após ajuste de ritmo.

## 6. Primeiro bloco de tarefas

1. Confirmar prazo, equipe, plataforma de apresentação e regras do professor.
2. Revisar o GDD v0.1 para v0.2 com as quatro regras pendentes da seção 3.
3. Desenhar Setor 01 e arena em blocos, incluindo posição de câmera, terminais, perigos e checkpoint.
4. Prototipar P01 em papel ou mockup e testar com pelo menos uma pessoa que não participou da concepção.
5. Criar o projeto Godot e uma cena graybox para movimento, salto, interação e checkpoint.

Nenhum novo conteúdo de fase ou linguagem entra no backlog antes de o ciclo P01 → mudança no mundo → P02 → chefe → encerramento estar jogável.
