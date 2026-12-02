# CODE//BREAK — GDD v0.2

**Data:** 05/11/2026  
**Estado:** documentação da versão jogável atual  
**Origem:** revisão do [GDD v0.1](<../GDD_CODE_BREAK_v0.1 (1).pdf>) após a implementação do protótipo

## Visão do jogo

CODE//BREAK é um jogo de plataforma 2D no qual lógica de programação altera um mundo digital corrompido. PATCH percorre a Malha, acessa terminais, testa trechos de código e vê o resultado diretamente no cenário. O percurso termina em um confronto com o Guardião do Firewall.

O objetivo pedagógico da versão atual é praticar **variáveis, comparações, condicionais, negação, conjunção e loops** com feedback imediato. O objetivo de jogo é atravessar todas as passagens, sobreviver aos perigos e alcançar o portal.

## Ciclo principal

1. Explorar uma seção curta e identificar o terminal ativo.
2. Ler o objetivo e os casos de teste.
3. Escolher fragmentos ou escrever o trecho pedido em uma das quatro linguagens.
4. Executar, comparar resultado esperado e obtido e consultar dicas se necessário.
5. Corrigir a tentativa até que todos os casos passem.
6. Observar a barreira, a armadilha ou o chefe mudar e avançar.

Durante a edição, PATCH não se move e o combate do Guardião fica pausado. Erros de código não reduzem a vida. O rascunho permanece ao fechar e reabrir o terminal durante a partida.

## Percurso e conteúdos

| Etapa | Conceito | Objetivo do desafio | Efeito do acerto |
| --- | --- | --- | --- |
| Fase 01 | Variável e atribuição | Calcular `carga` a partir de `energia` | Abrir a primeira barreira |
| Fase 02 | Condicional e comparação | Abrir somente com vidas acima de zero | Abrir a segunda barreira |
| Fase 03 | Loop e limite | Repetir a ação exatamente `limite` vezes | Abrir a terceira barreira |
| P01 | Comparação com limite inclusivo | Ativar a ponte com pelo menos três células | Materializar a ponte sobre o vão |
| P02 | Negação lógica | Desligar lasers quando o sensor não detecta PATCH | Remover a barreira de lasers |
| P03, rodada 1 | Condição simples | Atacar quando o escudo estiver desligado | Remover um segmento do Guardião |
| P03, rodada 2 | Conjunção | Combinar escudo desligado e energia suficiente | Remover o último segmento e abrir o portal |

As três fases iniciais são trechos sequenciais do mesmo mapa. Depois delas, o jogador cruza a ponte, evita drones e vãos, desliga a armadilha, ativa o checkpoint e entra na arena.

## PATCH, perigos e Guardião

PATCH move-se lateralmente, pula, tem três pontos de vida e reaparece no início ou no checkpoint após morrer. A animação procedural distingue repouso, corrida, salto, pouso e dano.

Drones patrulham parte do percurso. O contato causa dano, respeitando um breve período de invulnerabilidade. Vãos derrubam PATCH; lasers bloqueiam o caminho até P02 ser resolvido.

O Guardião começa protegido, dispara projéteis e tem dois segmentos. O terminal da arena pausa o combate enquanto aberto. Cada solução válida abre uma janela de vulnerabilidade e remove um segmento. Se PATCH morrer, o encontro reinicia, enquanto as passagens anteriores permanecem resolvidas. Após o segundo segmento, o portal é ativado.

## Interface dos terminais

O modo **Fragmentos** apresenta campos de escolha. O modo **Escrever código** recebe um único trecho curto em **Python, JavaScript, C ou Java**. Ambos usam os casos de teste declarados no desafio e liberam dicas progressivas após erro.

O modo escrito interpreta um subconjunto didático dessas linguagens dentro do Godot. São aceitas as formas previstas para atribuição, expressão condicional e cabeçalho de loop. A proposta atual é completar o trecho pedido, não escrever ou executar um programa completo. A validação não chama compiladores ou runtimes externos.

Cada desafio é definido em JSON com objetivo, conceito, regra, casos de teste, dicas e ação permitida. Um acerto só produz uma ação do mundo após todos os casos passarem.

## Apresentação

O protótipo usa resolução de referência 1280 × 720, arte geométrica desenhada por código, HUD de vida e objetivo, música de exploração e arena e efeitos para terminais, dano, acerto e vitória. O aspecto visual ainda é de protótipo e pode ser refinado após os playtests.

## Estado e validação

A implementação, os testes automatizados e o pacote Windows local estão concluídos para esta versão. A suíte continha 96 verificações em 05/11/2026; na Iteração 2 passou a 165 e roda no GitHub Actions. O [SGDD](SGDD.md) e o [roadmap](ROADMAP.md) registram as mudanças da Iteração 2. Faltam playtests externos para medir clareza, ritmo, dificuldade e duração real, seguidos dos ajustes apontados por essas sessões. O [plano](../PLANO_INICIAL.md) e o [roteiro manual](../tests/MANUAL.md) detalham essa validação.
