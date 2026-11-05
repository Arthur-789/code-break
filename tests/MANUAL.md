# Roteiro de teste manual e playtest — CODE//BREAK

Build: __________  Data: __________  Testador/observador: __________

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
| Digitar trecho errado | Sintaxe inválida ou caso reprovado gera feedback; nenhum dano ou ação no mundo. | |
| Fechar/reabrir editor escrito | Rascunho permanece por desafio e linguagem. | |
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

Faça duas rodadas com 5–8 participantes no total, de preferência misturando iniciantes e pessoas familiarizadas com condicionais. O observador só ajuda se a pessoa pedir ou ficar bloqueada; registre o momento e a razão da ajuda. Peça que ela pense em voz alta quando se sentir confortável.

### Registro por participante

- Perfil (sem nome): ____________________  Familiaridade com programação: nenhuma / básica / alta
- Tempo até encontrar P01: ______  Tempo total: ______
- Tentativas em P01: ______  P02: ______  P03 rodada 1: ______  P03 rodada 2: ______
- Pedidos de ajuda: ______  Mortes no chefe: ______
- Onde hesitou ou ficou bloqueado: _______________________________________________
- Que mudança no mundo percebeu após cada acerto: _______________________________
- Clareza (1–5): ______  Diversão (1–5): ______
- Comentário espontâneo: _______________________________________________________

### Perguntas após jogar

1. Qual era o objetivo de cada terminal?
2. O que mudou no cenário ou no chefe quando sua condição passou nos testes?
3. Qual trecho pareceu confuso, lento ou injusto?
4. Você sentiu que corrigiu o mundo ou que respondeu a um questionário? Por quê?
5. Que mudança melhoraria mais a próxima versão?

Depois de cada rodada, agrupe os problemas por frequência e impacto. Corrija bloqueios de progressão e falta de clareza antes de adicionar conteúdo. Anote a mudança aplicada e repita os trechos afetados na rodada seguinte.
