# Roteiro de teste manual e playtest — CODE//BREAK

Build/commit: __________  Data: __________  Testador/observador: __________

## Passada funcional

Marque OK, falhou ou não testado e registre o que aconteceu. Faça pelo menos uma passagem inteira sem usar atalhos de desenvolvimento.

| Passo | Resultado esperado | Estado / observação |
| --- | --- | --- |
| Iniciar pelo menu | PATCH aparece com vida 3/3 e objetivo da fase de variáveis. | |
| Mover, parar e pular | Controle previsível; segundo vão pode ser pulado. | |
| Resolver Fase 01 | Variável `carga` recebe energia + 2; primeira barreira abre. | |
| Resolver Fase 02 | Condição de vidas abre a segunda barreira. | |
| Resolver Fase 03 | Loop executa `limite` vezes; terceira barreira abre. | |
| Trocar modo e linguagem | Fragmentos e editor escrito funcionam em Python, JavaScript, C e Java. | |
| Executar cada linguagem | Em ao menos um terminal, um trecho válido em cada linguagem passa nos mesmos casos. | |
| Digitar trecho errado | Sintaxe inválida ou caso reprovado gera feedback; nenhum dano ou ação no mundo. | |
| Fechar/reabrir editor escrito | Rascunho permanece por desafio e linguagem. | |
| Alternar linguagens com rascunhos | O texto de uma linguagem não substitui o texto guardado em outra. | |
| Solicitar dicas | Após erro, dicas progressivas aparecem sem resolver o desafio automaticamente. | |
| Aproximar-se de drones | Drones patrulham; contato tira vida; salto permite evitá-los. | |
| Observar animações | PATCH tem corrida, salto, pouso, piscar e dano; drones e Guardião têm movimento. | |
| Acessar P01 e errar | Um caso de teste falha; vida não diminui; ponte permanece desligada. | |
| Fechar/reabrir P01 | Escolhas anteriores permanecem. | |
| Resolver P01 | Ponte aparece e passa a ter colisão. | |
| Acessar P02 e errar | Mensagem explica um estado do sensor; lasers continuam ativos. | |
| Resolver P02 | Lasers desligam e deixam de bloquear a passagem. | |
| Passar pelo checkpoint | Mensagem de ativação aparece. | |
| Sofrer dano e morrer na arena | Vida diminui; ao zerar, PATCH retorna ao checkpoint com 3/3; P01/P02 continuam resolvidos; chefe reinicia. | |
| Abrir terminal do chefe | Projéteis e combate param durante a edição. | |
| Resolver primeira rodada | Um segmento é removido; chefe volta ao estado protegido. | |
| Resolver segunda rodada | Último segmento é removido; portal abre. | |
| Entrar no portal | Tela de encerramento aparece. | |
| Jogar novamente | Três barreiras, ponte, lasers, chefe, portal e checkpoint voltam ao estado inicial. | |
| Pausar e retomar | Movimento e projéteis param e retornam. | |

## Playtest de Game Design

Faça duas rodadas com cerca de 5–8 participantes no total, misturando iniciantes e pessoas familiarizadas com programação. O observador só ajuda se a pessoa pedir ou ficar bloqueada; registre o momento e a razão da ajuda. Peça que ela pense em voz alta quando se sentir confortável. Na segunda rodada, repita os trechos corrigidos depois da primeira.

### Registro por participante

- Perfil (sem nome): ____________________  Familiaridade com programação: nenhuma / básica / alta
- Tempo até o primeiro terminal: ______  Tempo até P01: ______  Tempo total: ______
- Modo usado: fragmentos / escrito / ambos  Linguagem(ns): ____________________
- Tentativas em Fase 01: ______  Fase 02: ______  Fase 03: ______
- Tentativas em P01: ______  P02: ______  P03 rodada 1: ______  P03 rodada 2: ______
- Pedidos de ajuda: ______  Mortes no chefe: ______
- Onde hesitou ou ficou bloqueado: _______________________________________________
- Que mudança no mundo percebeu após cada acerto: _______________________________
- Clareza (1–5): ______  Diversão (1–5): ______
- Comentário espontâneo: _______________________________________________________

### Perguntas após jogar

1. Qual era o objetivo de cada terminal? As três fases iniciais pareceram diferentes entre si?
2. O que mudou no cenário ou no chefe quando sua condição passou nos testes?
3. Os resultados esperados e obtidos ajudaram a corrigir os erros? O que ficou confuso?
4. Você sentiu que corrigiu o mundo ou que respondeu a um questionário? Por quê?
5. Os drones, os vãos e o chefe pareceram justos? Que mudança melhoraria mais a próxima versão?

Depois de cada rodada, agrupe os problemas por frequência e impacto. Corrija bloqueios de progressão e falta de clareza antes de adicionar conteúdo. Anote a mudança aplicada e repita os trechos afetados na rodada seguinte.
