# CODE//BREAK — Short Game Design Document (SGDD)

**Versão:** Iteração 2 · 02/12/2026
**Base:** modelo SGDD de Motta e Trigueiro Junior (SBGames 2013), recomendado para projetos acadêmicos nos slides de GDD da disciplina. Complementa o [GDD v0.1](<../GDD_CODE_BREAK_v0.1 (1).pdf>) e o [GDD v0.2](GDD_v0.2.md).

> Este SGDD descreve o **Setor 01 da Iteração 2** (vertical slice). A Iteração 3 reorganizou o setor conforme o GDD v1.0: veja o [relatório da Iteração 3](iteracoes/ITERACAO_03.md). O jogo completo (3 setores, combate híbrido, novos inimigos e chefes) está no [GDD v1.0](GDD_v1.0.md).

## Enredo em uma frase

A Malha, um mundo digital, sofreu uma falha. PATCH, uma pequena rotina de manutenção, precisa reescrever a lógica corrompida do Setor 01 e vencer o Guardião do Firewall para religar o núcleo.

## O jogo, do início ao fim

Convenção do SGDD, que substitui as cores do artigo:

| Marcação | Significado |
| --- | --- |
| **negrito** | arte e interface |
| _itálico_ | programação e mecânica |
| [colchetes] | música e sons |

O jogo abre na **tela de título CODE//BREAK** com subtítulo, **lista de controles** e o **botão INICIAR**. Ao clicar, _o jogador assume o controle_ e começa a [música de exploração]. Aparece o **HUD**: **vida de PATCH (3/3)** no canto superior esquerdo, **objetivo atual** no topo e **mensagens de estado** no centro.

PATCH, um **robô turquesa com antena e olho expressivo**, surge no início do **cenário noturno da Malha** (**grade digital, torres ao fundo, piso com faixas**). Ele _corre com aceleração e atrito_, _pula com coyote time e buffer de pulo_ e tem **animações de corrida, salto, pouso, piscar e dano**. À frente há **três terminais turquesa**, identificados pelos **selos 01 VAR, 02 IF e 03 LOOP**, cada um seguido de uma **barreira magenta listrada**. _Perto de um terminal liberado_, o **aviso "[E] ACESSAR TERMINAL"** aparece. _Ao apertar E_ [som de terminal], _o mundo pausa_ e abre a **janela do terminal**.

O terminal mostra **título, conceito, objetivo, casos de teste e dois modos**:

- **Fragmentos:** _escolher operadores e valores em listas_.
- **Escrever código:** _digitar um trecho em Python, JavaScript, C ou Java_. _O interpretador didático aceita formas equivalentes_ (por exemplo, `2 + energia` ou `0 < vidas`) e _nunca executa o texto do jogador_.

O jogador clica em **Executar**. Se um caso falha [som de erro], o terminal **lista cada caso com ✓/✕, valor esperado e obtido** e libera o **botão de dica**, com _até três dicas progressivas_ (conceito, caso concreto, estrutura). _Errar não tira vida e não muda o mundo_. _O rascunho fica guardado por desafio e linguagem_. Quando todos os casos passam [som de sucesso], o terminal fecha, **a barreira se apaga** e _perde a colisão_.

1. **Fase 01, Variáveis:** _guardar em `carga` o valor `energia + 2`_.
2. **Fase 02, Condicionais:** _abrir a passagem só com `vidas > 0`_.
3. **Fase 03, Loops:** _repetir a carga exatamente `limite` vezes_.

_Cada terminal só aceita interação depois que o anterior foi resolvido_.

Depois das fases, o HUD mostra **ENERGIA / 3 CÉLULAS** e o objetivo **Restaure a ponte**. Diante de um **vão magenta** fica o terminal **P01, Ponte**: _ativar a ponte com `celulas >= 3`_. Resolvido, uma **ponte turquesa se materializa** e _passa a ter colisão_.

O **corredor instável** vem em seguida, com **plataformas suspensas**, um **segundo vão** que _derruba PATCH e o devolve ao checkpoint_ e **dois drones magenta** que _patrulham em seno e tiram 1 vida no contato_ [som de dano], com _invulnerabilidade breve e piscar_. Uma **barreira de três lasers vermelhos** _causa dano e bloqueia a passagem_ até que o terminal **P02, Lasers** seja corrigido: _a condição invertida vira `not sensor_ativo`_. Então os **lasers se desligam**.

Logo depois, uma **bandeira turquesa** _ativa o checkpoint_ ("Checkpoint ativado antes da arena."). Ao entrar na **arena**, o **Guardião do Firewall** desperta. É um **robô grande com núcleo pulsante, braços e anel de escudo magenta**. A música muda para a [trilha da arena]. O HUD mostra **GUARDIÃO ■ ■ / ESCUDO ATIVO**. _O chefe dispara projéteis em duas alturas_, que o jogador _pula para desviar_.

No **terminal da arena**, _o combate pausa_ (**COMBATE PAUSADO**):

- **Rodada 1:** _atacar quando `not escudo_ativo`_.
- **Rodada 2:** _combinar `not escudo_ativo and energia >= 3`_.

Cada acerto faz **o escudo piscar**, **um segmento cair** [som de impacto no chefe] e o HUD mostrar **VULNERÁVEL!** por instantes. _Se PATCH morre, volta ao checkpoint com vida cheia_, o chefe reinicia e as passagens anteriores continuam abertas.

Com o segundo segmento destruído [som de vitória], o Guardião vira **um núcleo de partículas turquesa** e o **portal à direita acende**. _Entrar no portal_ leva à **tela SETOR RESTAURADO**, que resume os conceitos praticados e traz o **botão JOGAR NOVAMENTE**. _Esse botão reinicia todo o setor_. _ESC pausa e retoma a qualquer momento_ (**tela PAUSADO**).

## Listas de produção

Estado em 02/12/2026: ✅ implementado · 🟡 provisório (protótipo) · ⬜ pendente.

### Arte e interface

| Elemento | Estado |
| --- | --- |
| Tela de título, pausa e vitória | 🟡 layout simples por código |
| HUD: vida, energia, objetivo, estado, aviso de interação | ✅ |
| HUD do chefe: segmentos ■/□ e estado do escudo em texto | ✅ |
| Janela do terminal: modos, campos, editor, casos ✓/✕, dicas | ✅ |
| PATCH: corrida, salto, pouso, piscar, dano | 🟡 animação procedural geométrica |
| Drones e Guardião (estados protegido/vulnerável/derrotado) | 🟡 procedurais |
| Cenário: grade, torres, piso, vãos, barreiras, ponte, lasers, bandeira, portal | 🟡 procedurais |
| Pixel art final na paleta do GDD (fundo escuro, turquesa, magenta/laranja) | ⬜ Iteração 5 |
| Assistente SINAL e quadros narrativos (incidente, núcleo restaurado) | ⬜ Iteração 4 |

### Música e sons

| Elemento | Estado |
| --- | --- |
| Música de exploração e da arena | 🟡 sintetizadas (`tools/generate_audio.py`) |
| Sons de terminal, sucesso, erro, dano, impacto no chefe e vitória | 🟡 sintetizados |
| Trilha e efeitos finais revisados | ⬜ Iteração 5 |

### Programação

| Rotina | Estado |
| --- | --- |
| Movimento com aceleração, coyote time e buffer de pulo | ✅ |
| Vida, dano, invulnerabilidade, morte, checkpoint e respawn | ✅ |
| Puzzles em JSON, validador guiado e interpretador didático de 4 linguagens | ✅ |
| Aceitação de formas equivalentes no modo escrito | ✅ Iteração 2 |
| Rascunhos por desafio e linguagem, dicas progressivas | ✅ |
| Despachante de ações seguras (barreiras, ponte, lasers, escudo) | ✅ |
| Máquina de estados do Guardião e projéteis | ✅ |
| Pausa, menus, reinício completo | ✅ |
| Regressão automatizada e CI no GitHub Actions | ✅ |
| `GameState` e cenas separadas (GDD v0.1 §29/§32) | ⬜ Iteração 3 |
| Acessibilidade: escala de texto, dificuldade assistida | ⬜ Iteração 3 |
| Setor 02 e novos conceitos | ⬜ Iteração 4 |

## Fluxo do Setor 01

```text
[TÍTULO] → [Fase 01 VAR] → [Fase 02 IF] → [Fase 03 LOOP] → [P01 PONTE / vão]
        → [corredor: plataformas, vão, drones] → [P02 LASERS] → [CHECKPOINT]
        → [ARENA: Guardião, rodada 1 → rodada 2] → [PORTAL] → [SETOR RESTAURADO]
```

| Trecho | Posição x (px) | Ameaça | Desafio |
| --- | --- | --- | --- |
| Tutorial | 0–680 | nenhuma | Fases 01–03 |
| Ponte | 680–990 | vão | P01 |
| Corredor | 990–2145 | vão, 2 drones, lasers | P02 |
| Checkpoint | 2320 | — | — |
| Arena | 2510–3380 | projéteis | P03 (2 rodadas) |
| Portal | 3380+ | — | — |
