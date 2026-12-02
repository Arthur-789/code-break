# Roteiro de teste manual e playtest — CODE//BREAK

Build/commit: __________  Data: __________  Testador/observador: __________

## Passada funcional

Marque OK, falhou ou não testado e registre o que aconteceu. Faça pelo menos uma passagem inteira sem usar atalhos de desenvolvimento.

| Passo | Resultado esperado | Estado / observação |
| --- | --- | --- |
| Iniciar pelo menu | PATCH aparece na sala 1-1 com vida ■■■, Escudo ◆ e 0 células. | |
| Mover, pular, segurar e soltar ESPAÇO | Controle previsível; soltar cedo faz um pulo mais baixo; o primeiro vão é pulável. | |
| Pulso (J) no Bit-Rato | O Bit-Rato some e dá +1 célula; o Pulso tem recarga curta. | |
| Resolver 1-1 (variáveis) | carga = 4 aparece; o elevador sobe quando PATCH está em cima e leva à borda. | |
| Dash (K ou SHIFT) | Atravessa o vão largo do início de 1-2 (só pulando não dá). | |
| Coletar células | Cada cápsula dá +1 célula uma única vez. | |
| Encostar no drone | Primeiro golpe quebra o Escudo de Cache (vida não cai); o escudo volta após alguns segundos sem dano. | |
| Resolver a porta de 1-2 | `vidas > 0` abre a porta de segurança. | |
| Resolver a ponte com menos de 3 células | Terminal aprova o código e avisa que falta energia; a ponte aparece pela metade. | |
| Completar 3 células | A ponte se materializa e continua sólida mesmo gastando células depois. | |
| Reprogramar o drone de 1-3 | Pulso atordoa ({ }); E abre o terminal de reprogramação; o drone vira plataforma turquesa e dá +2 células. | |
| Subir na borda alta | Do drone-plataforma, PATCH alcança a borda com a cápsula. | |
| Lasers de 1-3 | Causam dano e bloqueiam projéteis até P02 ser resolvido. | |
| Torreta | O cano pisca antes do tiro; Pulso no momento certo rebate o projétil (+1 célula) e o projétil rebatido atordoa a torreta. | |
| Reprogramar a torreta (opcional) | `corrupcao > 50` deixa a torreta turquesa e ela para de mirar em PATCH. | |
| Trocar modo e linguagem | Fragmentos e escrita funcionam em Python, JavaScript, C e Java; rascunhos ficam separados por linguagem. | |
| Errar no terminal | Feedback mostra esperado × obtido; nenhuma vida ou ação no mundo é perdida. | |
| Entrar na arena | O Guardião desce (DESPERTANDO...) e começa a atirar. | |
| Fase 1 do Guardião | `not escudo_ativo` abre a janela: NÚCLEO EXPOSTO; 2 Pulsos no Guardião derrubam um segmento. | |
| Deixar a janela fechar | Mensagem explica que o código continua aprovado; E no terminal reabre a janela sem editor. | |
| Fase 2 do Guardião | Bit-Ratos saem do Guardião; o terminal exige 3 células (rebatidas) e as gasta. | |
| Fase 3 do Guardião | Linha tracejada no chão avisa o laser; pular evita o dano; `escudo_ativo or energia < 3` abre a última janela. | |
| Morrer na arena | PATCH volta ao início de 1-4 com vida cheia; salas anteriores continuam resolvidas; o Guardião reinicia. | |
| Entrar no portal | Tela SETOR 01 RESTAURADO. | |
| Pausa (ESC) | Mundo para; dificuldade Assistido dá 4 de vida; texto do HUD 125/150% não sobrepõe; tremor pode ser desligado; Reiniciar sala funciona. | |
| Jogar novamente | Elevador, porta, ponte, lasers, inimigos, células e Guardião voltam ao estado inicial. | |

## Playtest de Game Design

Faça duas rodadas com cerca de 5–8 participantes no total, misturando iniciantes e pessoas familiarizadas com programação. O observador só ajuda se a pessoa pedir ou ficar bloqueada; registre o momento e a razão da ajuda. Peça que ela pense em voz alta quando se sentir confortável. Na segunda rodada, repita os trechos corrigidos depois da primeira.

### Registro por participante

- Perfil (sem nome): ____________________  Familiaridade com programação: nenhuma / básica / alta
- Tempo até o primeiro terminal: ______  Tempo até P01: ______  Tempo total: ______
- Modo usado: fragmentos / escrito / ambos  Linguagem(ns): ____________________
- Tentativas em 1-1: ______  1-2 porta: ______  1-2 ponte: ______  1-3 lasers: ______
- Tentativas no Guardião, fase 1: ______  fase 2: ______  fase 3: ______
- Reprogramou o drone? ______  Usou parry? ______  Usou dash? ______
- Pedidos de ajuda: ______  Mortes por inimigo: ______  Mortes no chefe: ______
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
