# CODE//BREAK — Game Design Document v1.0

**Disciplina:** Projeto de Jogos Digitais · BCC · UFAPE
**Data:** 02/12/2026 · **Estado:** design-alvo para as iterações 3 a 5
**Histórico:**

| Versão | Data | Conteúdo |
| --- | --- | --- |
| [v0.1](<../GDD_CODE_BREAK_v0.1 (1).pdf>) | 21/10/2026 | Proposta conceitual |
| [v0.2](GDD_v0.2.md) | 05/11/2026 | Vertical slice jogável |
| v1.0 | 02/12/2026 | Jogo completo: 3 setores, combate híbrido, inimigos e chefes |

**Documentos relacionados:** [SGDD](SGDD.md) (Setor 01 atual em texto corrido), [One-Page GDD](ONE_PAGE_GDD.md), [Roadmap e backlog](ROADMAP.md).

**Estrutura deste documento.** Ela segue os GDDs analisados na disciplina:

| Referência | O que veio dela |
| --- | --- |
| *Super Mario Bros.* (Adam Jones) | Conceito → mecânicas → física → personagens → interface → arte → som → história → níveis |
| *Silent Hill 2* (Oliver Cooke) | Fichas de inimigos com tabelas por dificuldade e puzzles listados por local |
| *Burnt Out Cop* (Infinite Lives) | Resumo executivo, combate detalhado, IA de inimigos e fases divididas em estágios |
| *VFX Style Guide* de *League of Legends* | Regras de clareza visual para ataques e efeitos |

Legenda de estado ao longo do texto:

| Marca | Significado |
| --- | --- |
| ✅ | Já existe no protótipo |
| 🔁 | Existe e será refeito |
| 🆕 | Novo |

---

## 1. Resumo executivo

### 1.1 High concept
Um robô de manutenção atravessa um mundo digital corrompido e **reescreve as regras do cenário com código**. Pontes surgem, armadilhas desligam e inimigos viram aliados quando a lógica está certa.

### 1.2 Promessa ao jogador
> "Eu não respondo perguntas para avançar. Eu modifico as regras daquele mundo para conseguir avançar."

### 1.3 Ficha técnica

| Parâmetro | Definição |
| --- | --- |
| Gênero | Plataforma 2D de ação, puzzles de programação e chefes |
| Público | 14+; iniciantes em programação e jogadores que gostam de lógica |
| Plataforma | PC (Windows) com teclado; resolução de referência 1280 × 720 |
| Engine | Godot 4.7.2, GDScript, desafios orientados a dados (JSON) |
| Duração | 30–45 min (3 setores × 4 salas); cada setor jogável em 10–15 min |
| Modos | Campanha (Normal e Assistido) e rejogar setor com ranking |
| Linguagens do terminal | Python, JavaScript, C e Java (subconjunto didático) |

### 1.4 Diferenciais (USPs)
1. **O código tem consequência física.** Cada acerto altera algo visível: ponte, laser, elevador, inimigo, chefe.
2. **Inimigos reprogramáveis.** Atordoar um inimigo abre sua "porta de debug"; corrigir a lógica dele o transforma em plataforma, escudo ou aliado.
3. **Combate e código no mesmo recurso.** As **células de energia** ganhas lutando são a entrada real das condições dos terminais (`celulas >= 3`, `energia >= 3`).
4. **Quatro linguagens, a mesma lógica.** O jogador escolhe Python, JavaScript, C ou Java; o desafio e o teste são os mesmos.
5. **Erro não pune.** Uma tentativa errada mostra os casos de teste, nunca tira vida, e o mundo pausa enquanto o jogador pensa.

### 1.5 Pilares de design

| Pilar | Expressão concreta |
| --- | --- |
| Programar é agir | Todo terminal altera uma propriedade percebida do cenário, de um inimigo ou do chefe. |
| Aprender antes de ser cobrado | Cada conceito e cada inimigo aparecem primeiro num espaço seguro. |
| Feedback imediato e justo | Casos ✓/✕ com esperado × obtido, dicas progressivas, nenhum dano por erro de código. |
| Ritmo híbrido | Plataforma e combate em tempo real; o terminal **sempre pausa** o mundo. |
| Todo ataque é legível 🆕 | Nenhum golpe sem aviso visual; cor e silhueta dizem o que machuca e o que é rebatível. |

### 1.6 Fora do escopo
Curso completo de programação, editor livre de programas, execução de código real, mundo aberto, multiplayer, economia/loja e salvamento online.

---

## 2. Mecânicas centrais

### 2.1 Core loop em dois níveis

**Sala (1–3 min).** Explorar → enfrentar ou evitar inimigos → coletar células → reconhecer o bloqueio → abrir o terminal → testar o código → **ver o mundo mudar** → avançar.

**Setor (10–15 min).** Três salas, cada uma ensinando um conceito e um inimigo novos → arena do chefe, que cobra os conceitos do setor em combate → núcleo do setor restaurado → próximo setor.

### 2.2 Fluxo do jogo

```text
TÍTULO → (Novo jogo | Continuar | Selecionar setor | Opções)
  → INTRO "Incidente" → SETOR 01 (1-1 → 1-2 → 1-3 → 1-4 Guardião)
  → interlúdio SINAL → SETOR 02 (2-1 → 2-2 → 2-3 → 2-4 Kernel Loop)
  → interlúdio SINAL → SETOR 03 (3-1 → 3-2 → 3-3 → 3-4 Compilador)
  → FINAL "Malha restaurada" → créditos → ranking dos setores
```

- O progresso é salvo ao entrar em cada sala, que também é um checkpoint. 🆕
- Ao morrer, o jogador volta ao início da sala com vida cheia. Terminais já resolvidos continuam resolvidos.
- Na arena, apenas o chefe reinicia (✅ como hoje).

### 2.3 Condições de vitória e derrota

| Situação | Regra |
| --- | --- |
| Vencer uma sala | Passar pela saída, desbloqueada pelo terminal principal |
| Vencer um setor | Derrotar o chefe e entrar no portal |
| Perder vida | Contato com inimigo, projétil, laser ou espinho (1 ponto); o Escudo de Cache absorve o primeiro golpe |
| Morrer | Vida zerada ou queda em abismo → reinício da sala (ou do encontro, na arena). Não há *game over* nem perda de progresso. |

---

## 3. PATCH — movimento, combate e defesa

PATCH é uma rotina de manutenção: pequeno, rápido e frágil. Não é um soldado. O kit de combate existe para **controlar** inimigos e ganhar tempo, e **o código é o que resolve**.

### 3.1 Movimento (✅ valores atuais de `player_controller.gd`)

| Atributo | Valor | Observação |
| --- | --- | --- |
| Velocidade máxima | 300 px/s | Aceleração de 1800 px/s² e atrito de 2200 px/s² |
| Gravidade | 1250 px/s² | |
| Impulso do pulo | 510 px/s | Altura máxima ≈ 104 px; alcance horizontal ≈ 245 px |
| Coyote time | 0,11 s | |
| Buffer de pulo | 0,12 s | |
| Hitbox | 28 × 46 px | O sprite pode ser maior; a hitbox não cresce |
| Pulo variável 🆕 | Soltar o Espaço corta a subida pela metade | Dá controle fino de altura |

### 3.2 Kit de combate 🆕

| Ação | Tecla | Regra | Recarga |
| --- | --- | --- | --- |
| **Pulso de Depuração** | `J` | Arco de 60 px à frente (40 px de altura). Destrói inimigos frágeis e atordoa os comuns por 1,5 s. | 0,35 s |
| **Parry** | `J` nos primeiros 0,15 s do pulso | Rebate projéteis de **núcleo branco** de volta ao atirador, com o dobro da velocidade, e gera **+1 célula** | — |
| **Dash** | `K` ou `Shift` | 160 px em 0,18 s, invulnerável nos primeiros 0,12 s. Um dash no ar por salto. | 0,8 s |
| **Escudo de Cache** | passivo | Absorve 1 golpe; regenera após 6 s sem sofrer dano | 6 s |
| **Reprogramar** | `E` perto de inimigo atordoado | Abre o mini-terminal do inimigo (mundo pausado); o acerto converte o inimigo | — |
| **Interagir** | `E` | Terminais, placas e fragmentos de log (✅) | — |

**Por que um kit pequeno.** Três ações bastam para criar decisões (atacar, desviar ou rebater) sem competir com o tempo de pensar no código. Não há armas, munição nem combos: o Pulso é ferramenta, não arma de dano escalável.

### 3.3 Vida, dano e recuperação

| Regra | Normal | Assistido |
| --- | --- | --- |
| Pontos de vida | 3 | 4 |
| Escudo de Cache | 1 carga, 6 s | 1 carga, 4 s |
| Invulnerabilidade após dano | 1,1 s (✅) | 1,5 s |
| Knockback | 180 px/s para trás, 220 px/s para cima | igual |
| Recuperar vida | Ponto de restauração no início de cada sala; +1 vida ao reprogramar 3 inimigos na mesma sala | igual |

**Feedback de dano** (os quatro juntos, nunca só cor):
1. *Hitstop* de 60 ms.
2. Tremor de tela de 4 px por 0,15 s.
3. PATCH pisca, e o anel do escudo se parte em fragmentos.
4. Som de dano e número de vida pulsando no HUD.

### 3.4 Células de energia 🆕
São o recurso que liga combate e programação.

| Fonte | Células |
| --- | --- |
| Destruir um inimigo frágil | +1 |
| Rebater um projétil (parry) | +1 |
| Reprogramar um inimigo | +2 |
| Cápsula de energia no cenário | +1 |

As células aparecem no HUD (máximo de 9) e **entram como variável real** nos terminais. A ponte da sala 1-2 testa `celulas >= 3` contra os casos de teste **e** contra o valor atual do jogador. Se os testes passam mas o jogador tem só 2 células, a ponte aparece "faltando energia": o código está certo, mas o mundo ainda não tem o necessário. Isso ensina a diferença entre lógica correta e estado atual. Terminais que gastam células avisam antes de executar.

---

## 4. Sistema de programação

### 4.1 Terminais (✅ base atual)

1. O terminal mostra título, conceito, objetivo, estado do mundo (as variáveis com seus valores) e casos de teste.
2. Botões Executar, Dica e Voltar.
3. Errar mostra cada caso com ✓/✕, valor esperado e obtido.
4. Após o primeiro erro, abre-se o sistema de **3 dicas**: conceito → caso concreto → estrutura com exemplo.
5. O rascunho fica guardado por desafio e por linguagem.

### 4.2 Tipos de desafio

| Tipo | Interação | Estado | Uso |
| --- | --- | --- | --- |
| Lacuna (Fragmentos) | Escolher operador, valor ou trecho em listas | ✅ | Introdução de cada conceito |
| Escrita | Digitar um trecho curto em uma das 4 linguagens | ✅ | Alternativa em todos os terminais |
| Depuração | Clicar na **linha errada** de um programa curto e corrigi-la | 🆕 | Armadilhas, inimigos e chefes |
| Reordenar blocos | Arrastar 3–5 instruções para a ordem correta | 🆕 | Loops e funções (sequência importa) |
| Mini-terminal de inimigo | Depuração de 1 linha na "porta de debug" | 🆕 | Reprogramação |

### 4.3 Regras de validação (✅ mantidas)
- O texto do jogador **nunca** é executado. Uma gramática fechada por tipo de desafio interpreta o trecho e o compara com os casos de teste (`scripts/code_runner.gd`).
- Formas equivalentes são aceitas (comutatividade, comparação invertida, parênteses, `range(n)`, `i += 1`…). Erros de lógica (off-by-one) e sintaxe de outra linguagem continuam rejeitados.
- Um acerto só dispara uma **ação nomeada** da lista permitida (`world_action_dispatcher.gd`), nunca comandos vindos da resposta.

### 4.4 Progressão curricular
Um conceito novo por sala. Cada setor tem um tema de pensamento:

| Setor | Tema | Conceitos |
| --- | --- | --- |
| 01 · Inicialização | Estado e decisão | variável, atribuição, comparação, `if/else`, `not`, `and`/`or` |
| 02 · Laços | Repetição | `for` com `range`, `while` e condição de parada, contador, listas e índice, off-by-one |
| 03 · Núcleo | Abstração | `if/elif/else`, função com parâmetro e `return`, chamada repetida, composição |

O loop, que hoje está no Setor 01 (Fase 03 ✅), **passa para o Setor 02**, onde ganha espaço para variações. O Setor 01 fica focado em estado e decisão.

---

## 5. Inimigos

### 5.1 Regras de design
Regras derivadas do *VFX Style Guide* de *League of Legends* e do princípio de apresentação segura de *Super Mario Bros.*:

1. **Silhueta única por comportamento.** Deve ser possível reconhecer o inimigo em preto e branco, a 1 tela de distância.
2. **Elemento primário × secundário.** A parte que machuca (ferrão, cano, núcleo) é a mais saturada e brilhante. Detalhes decorativos ficam em tons escuros.
3. **Aviso visual ≥ 0,4 s antes de todo ataque:** postura, brilho no elemento primário e som. Ataques de chefe usam ≥ 0,6 s.
4. **Linguagem de cores fixa:**

   | Cor | Significado |
   | --- | --- |
   | Turquesa | Do jogador, seguro, reprogramado |
   | Magenta/laranja | Corrompido, perigoso |
   | **Núcleo branco** | Projétil rebatível |
   | **Vermelho sólido com borda escura** | Não rebatível: desviar |
5. **Um inimigo novo por sala**, apresentado num trecho sem vão nem outros inimigos.
6. **Hitbox de dano ≤ 80% do sprite**; a hitbox que recebe o Pulso é do tamanho do sprite. Erros de pixel favorecem o jogador.
7. **Atordoado é óbvio:** o inimigo fica cinza-azulado, mostra o ícone `{ }` e para de causar dano por contato.
8. **Reprogramado é aliado:** o inimigo muda para turquesa e para de causar dano por contato.

### 5.2 Fichas de inimigos

Formato das fichas, adaptado de *Silent Hill 2*:

| Campo | Significado |
| --- | --- |
| **Pulsos** | Quantos Pulsos de Depuração atordoam ou destroem o inimigo |
| **Contato** | Dano por encostar |
| "—" | Não se aplica |

#### Bit-Rato 🆕 · Setor 01+
Glitch rastejante que corre pelo chão e vira na borda das plataformas. É o "Goomba" da Malha: ensina o Pulso.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Velocidade | 70 px/s | 90 px/s |
| Pulsos para destruir | 1 | 1 |
| Contato | 1 | 1 |
| Recompensa | +1 célula | +1 célula |

- **Visual:** corpo baixo e alongado, magenta, olhos brancos, cauda de pixels quebrados.
- **Aviso visual:** nenhum, pois só causa dano por contato.
- **Reprogramável:** não (é frágil demais).

#### Drone Sentinela 🔁 · Setor 01+
O drone atual. Patrulha em seno no ar, num trecho fixo.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Amplitude de patrulha | 48–60 px (✅) | 48–60 px (✅) |
| Pulsos para atordoar | 1 | 1 |
| Tempo atordoado | 2,5 s | 1,5 s |
| Contato | 1 | 1 |

- **Visual:** esfera escura com núcleo magenta e asas batendo (✅), mais um feixe de "sensor" visível embaixo 🆕.
- **Reprogramação:** depuração de `if sensor_ve_patch: perseguir()` para `if not sensor_ve_patch: parar()`. O drone para no lugar e vira **plataforma flutuante** turquesa.
- **Uso no level design:** atravessar vãos maiores que o pulo e alcançar plataformas altas.

#### Torreta Firewall 🆕 · Setores 01–02
Canhão fixo em parede ou teto. Dispara em linha reta na direção de PATCH.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Aviso visual (cano acende) | 0,9 s | 0,6 s |
| Intervalo entre disparos | 3,0 s | 2,0 s |
| Velocidade do projétil | 170 px/s | 245 px/s |
| Projétil | núcleo branco (rebatível) | núcleo branco (rebatível) |
| Pulsos para atordoar | 2 (ou 1 projétil rebatido) | 2 (ou 1 projétil rebatido) |

- **Reprogramação:** lacuna `alvo = ___` (`patch` → `inimigo`). A torreta passa a disparar em inimigos próximos, em turquesa.
- **Lição de combate:** o parry. Rebater o próprio projétil é a forma mais rápida de atordoar.

#### Verme de Laço 🆕 · Setor 02
Corpo de 3–6 segmentos que percorre um circuito fechado, repetindo um ciclo de N passos.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Segmentos | 3 | 5 |
| Velocidade | 80 px/s | 110 px/s |
| Pulsos | Imune, exceto na cabeça (1 pulso atordoa o corpo todo) | igual |
| Contato | 1 | 1 |

- **Visual:** a cabeça com núcleo magenta é o elemento primário; os segmentos são escuros.
- **Reprogramação:** reordenar blocos do ciclo (`mover`, `contar`, `parar se i == n`). Corrigido, o verme **congela** e vira uma escada de segmentos.

#### Gerador Fork-Bomb 🆕 · Setor 02
Gerador de inimigos, inspirado nos *generators* de *Burnt Out Cop*: uma "porta" que expele Bit-Ratos sem parar.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Intervalo de geração | 4,0 s | 2,5 s |
| Máximo de Bit-Ratos vivos | 2 | 4 |
| Pulsos | Não sofre dano | Não sofre dano |
| Aviso visual | Porta pisca 0,5 s antes | igual |

- **Desligamento:** só pelo terminal da sala. O código é `while ativo: gerar()`, um loop infinito, e o jogador corrige a condição de parada (`while ativo and gerados < limite`). É a materialização do bug "loop sem fim".

#### Null Pointer 🆕 · Setor 03
Fantasma que fica **invisível** e só se materializa ao atacar.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Tempo visível antes do ataque | 1,0 s | 0,6 s |
| Ataque | Investida em linha reta | igual |
| Pulsos | O Pulso **revela** o inimigo por 3 s; 2 pulsos atordoam | igual |
| Contato | 1 | 1 |

- **Visual:** contorno tracejado com um "?" no centro; ao aparecer, ganha núcleo vermelho sólido (investida não rebatível).
- **Reprogramação:** `if alvo != null:` antes de `investir(alvo)`. O inimigo para de atacar o vazio e vira um **sensor aliado** que revela os outros Null Pointers da sala.

#### Guarda de Exceção 🆕 · Setor 03
Sentinela com escudo frontal, que avança e golpeia.

| Atributo | Assistido | Normal |
| --- | --- | --- |
| Aviso visual do golpe | 0,8 s (escudo levanta) | 0,5 s |
| Golpe | Arco de 70 px, vermelho sólido | igual |
| Pulsos | Imune pela frente; 2 pelas costas; 1 se pulsar durante o aviso (parry) | igual |
| Contato | 1 | 1 |

- **Lição de combate:** o dash atravessa o Guarda e dá acesso às costas.
- **Reprogramação:** depuração de um `if/else` sem o caso `else` (a "exceção não tratada"). O Guarda passa a proteger PATCH, bloqueando projéteis à frente dele.

### 5.3 Tabela-resumo

| Inimigo | Setor | Pulsos | Rebatível | Reprogramação → resultado |
| --- | --- | --- | --- | --- |
| Bit-Rato | 01+ | 1 destrói | — | — |
| Drone Sentinela | 01+ | 1 atordoa | — | condição → plataforma |
| Torreta Firewall | 01–02 | 2 / parry | sim | alvo → torreta aliada |
| Verme de Laço | 02 | 1 na cabeça | — | ordem do ciclo → escada |
| Gerador Fork-Bomb | 02 | imune | — | parada do `while` → desligado |
| Null Pointer | 03 | revela + 2 | não | `!= null` → sensor aliado |
| Guarda de Exceção | 03 | costas 2 / parry | não | `else` → escudo aliado |

---

## 6. Chefes

Todos os chefes usam a mesma máquina de estados (🔁 a partir de `boss_controller.gd`):

```text
OCIOSO → ENTRADA → PROTEGIDO ⇄ EDIÇÃO (terminal, mundo pausado)
                       ↓ acerto
                  VULNERÁVEL (janela de Pulso) → próxima FASE … → DERROTADO
```

**Regras gerais:**
- Cada chefe tem **3 fases**. Cada fase termina com um terminal **e** uma janela de vulnerabilidade de 3 s, em que o Pulso causa dano direto ao núcleo. O código abre a defesa; o jogador conclui com ação.
- Barra do chefe no HUD com segmentos ■/□ e estado em texto (✅ Iteração 2).
- Morrer reinicia o encontro; o progresso anterior da sala é mantido (✅).
- **Entrada dramática** (*set piece* ao estilo *Burnt Out Cop*): cada chefe tem uma animação de entrada de 2–3 s, e a música muda.

### 6.1 Setor 01 — Guardião do Firewall 🔁
Robô-muralha com núcleo pulsante, braços-canhão e anel de escudo. Ensina que **condições abrem defesas**.

| Fase | Padrão de ataque | Terminal | Vulnerabilidade |
| --- | --- | --- | --- |
| 1 | Projéteis retos alternando 2 alturas (✅) **com núcleo branco**: rebatê-los carrega células | `not escudo_ativo` (✅ P03 rodada 1) | 3 s; 2 Pulsos no núcleo derrubam 1 segmento |
| 2 | Soma 2 Bit-Ratos que saem dos ombros | `not escudo_ativo and energia >= 3` (✅ P03 rodada 2); **a energia vem do parry** | 3 s |
| 3 | Laser varrendo o chão (aviso de 0,8 s na linha do chão) mais projéteis | Depuração: `if escudo_ativo or energia < 3: bloquear()` → achar o `or` que deveria ser `and` | Janela final → DERROTADO |

- **Avisos visuais:** braço erguido e cano brilhando por 0,6 s antes do disparo; linha tracejada no chão antes do laser.
- **Derrota:** o núcleo explode em partículas turquesa (✅), o setor "religa" (o fundo clareia) e o portal abre.

### 6.2 Setor 02 — Kernel Loop 🆕
Uma máquina cíclica, um anel de 4 braços que gira. Ataca numa **sequência fixa que se repete**: martelo esquerdo, martelo direito, onda baixa, pausa. Ensina que **padrões repetidos podem ser previstos com loops**.

| Fase | Padrão | Terminal | Efeito |
| --- | --- | --- | --- |
| 1 | Sequência de 4 golpes repetida (aviso de 0,6 s cada) | `for i in range(4): proteger(padrao[i])`: lista e índice | Ergue plataformas seguras no tempo certo durante 1 ciclo |
| 2 | Sequência acelera e ganha uma 5ª etapa | Corrigir off-by-one: `range(1, 5)` → `range(0, 5)` | Idem; a janela abre no fim do ciclo |
| 3 | Dois anéis em fases diferentes | `padrao[i % 4]`: índice com resto (opcional na versão escrita; guiada por blocos) | Trava os dois anéis → DERROTADO |

### 6.3 Setor 03 — O Compilador Corrompido (chefe final) 🆕
Entidade que **compila ataques**: cada ataque aparece primeiro como um "token" no ar (`LASER`, `ONDA`, `ENXAME`). Ensina **abstração**: uma função que decide a defesa para qualquer entrada.

| Fase | Padrão | Terminal |
| --- | --- | --- |
| 1 | Tokens aleatórios entre 2 tipos | `def defender(ataque): if ataque == "LASER": return "pular" else: return "dash"` |
| 2 | 3 tipos de token | Completar com `elif` |
| 3 | Tokens combinados, mais os inimigos dos setores anteriores (Drone, Torreta, Null Pointer) | Reaproveitar a função: chamar `defender()` dentro de um loop sobre a lista de tokens |

**Regra de justiça:** o token aparece ≥ 1,0 s antes do ataque, com texto e ícone, para quem não lê rápido. Ao final, a função escrita pelo jogador é mostrada na tela de vitória ("Este foi o seu código.").

---

## 7. Inteligência artificial

Formato e ideias baseados em *Burnt Out Cop*:

| Tópico | Regra |
| --- | --- |
| **Consciência** | Inimigos começam em rotina (patrulha, ciclo, ronda). Drones e Guardas têm um **cone de sensor visível** e só passam a "alerta" (perseguir, golpear) quando PATCH entra nele. Não existe percepção invisível. |
| **Reação ao alerta** | Ponto de exclamação e som curto. Inimigos próximos alertam em 0,3 s; os distantes, em 1 s. |
| **Geradores** | Só o Gerador Fork-Bomb cria inimigos, sempre com limite de vivos. Nenhuma sala tem inimigos infinitos fora de um gerador visível. |
| **Entradas** | Inimigos entram por portas, tubos ou "renderização" (pixels se juntando por 0,5 s). Nada surge em cima de PATCH. Raio mínimo de entrada: 200 px. |
| **Set pieces** | Entradas de chefe; a "religação" do setor; o drone reprogramado servindo de ponte. |
| **Limite de pressão** | Máximo de 3 inimigos ativos na tela (4 nas arenas). Nunca dois avisos de ataque começando no mesmo quadro. |
| **Estados (Enemy)** | PATRULHA → ALERTA → AVISO → ATAQUE → RECUPERAÇÃO; qualquer estado → ATORDOADO → (REPROGRAMÁVEL) → ALIADO ou volta a PATRULHA |

---

## 8. Estrutura do mundo e level design

### 8.1 Regras de level design
1. O jogador sempre **vê o objeto** que o terminal vai alterar; a câmera enquadra terminal e consequência (✅ v0.1 §24).
2. **Vão que exige puzzle ≥ 420 px.** O pulo cobre ≈ 245 px e o pulo com dash ≈ 405 px; vãos menores podem ser atravessados sem resolver o terminal.
3. Cada sala apresenta **1 inimigo novo e 1 conceito novo**, nessa ordem: o inimigo em espaço seguro, depois o terminal.
4. Trechos de respiro sem inimigos entre picos de ação. O terminal fica sempre num lugar seguro: nenhum inimigo alcança PATCH ao abrir ou fechar.
5. Cada sala começa num ponto de restauração (checkpoint e vida).
6. Fragmento de log opcional fora do caminho principal, que nunca bloqueia a progressão.

### 8.2 Setor 01 — Inicialização (azul-noite)
Um setor desligado da Malha. Tutorial de movimento e combate e conceitos de estado e decisão. Reaproveita o mapa atual, reorganizado.

| Sala | Duração-alvo | Inimigo novo | Puzzle principal | Efeito no mundo | Origem |
| --- | --- | --- | --- | --- | --- |
| **1-1 Despertar** | 2–3 min | Bit-Rato | Variável: `carga = energia + 2` | **Elevador** sobe `carga` andares; só o valor 4 alcança a saída (o valor importa visualmente) | Fase 01 🔁 |
| **1-2 Ponte de Energia** | 2–3 min | Drone Sentinela | Comparação: `celulas >= 3` com as células coletadas | Ponte se materializa (420 px de vão) | P01 🔁 |
| **1-3 Corredor Instável** | 3 min | Torreta Firewall; 1ª reprogramação (drone → plataforma) | `not sensor_ativo` + `if/else` para o estado dos lasers | Lasers desligam; drone vira plataforma para o fragmento de log | P02 🔁 + Fase 02 |
| **1-4 Arena do Firewall** | 4–5 min | Guardião | 3 fases (§6.1) | Portal | P03 🔁 |

Mapa esquemático:

```text
1-1  [início]─Bit-Rato─[terminal VAR]─[ELEVADOR ↑ carga]─[saída alta]
1-2  [células ×3]─Drone─[terminal ≥]═══vão 420 px═══[saída]
1-3  [Torreta]─[drone p/ reprogramar]─[terminal not/if-else]─|||lasers|||─[saída]
                     └─(drone-plataforma)─▲[log 01]
1-4  [checkpoint]─[ARENA: Guardião]─[terminal central]─[portal]
```

### 8.3 Setor 02 — Laços (âmbar industrial)
Uma fábrica que repete tudo. Conceitos de repetição.

| Sala | Inimigo novo | Puzzle principal | Efeito no mundo |
| --- | --- | --- | --- |
| **2-1 Esteira** | Verme de Laço | `for i in range(limite)` (antiga Fase 03 ✅ reaproveitada) | Esteira move exatamente `limite` plataformas; com `<=` uma plataforma cai no vão (o off-by-one fica visível) |
| **2-2 Fábrica Fork-Bomb** | Gerador | `while ativo and gerados < limite`: condição de parada | Gerador desliga; os Bit-Ratos restantes podem ser limpos |
| **2-3 Matriz de Lasers** | — (Torretas e Vermes combinados) | Lista e índice: `lasers[i]` do único laser apagado, com teste de limite (`len(lasers) - 1`) | Abre a passagem certa numa grade de 5 lasers |
| **2-4 Arena do Kernel Loop** | Kernel Loop | 3 fases (§6.2) | Portal |

### 8.4 Setor 03 — Núcleo (violeta)
O coração da Malha. Conceitos de abstração.

| Sala | Inimigo novo | Puzzle principal | Efeito no mundo |
| --- | --- | --- | --- |
| **3-1 Roteador** | Null Pointer | `if/elif/else` para rotear energia conforme a cor do pacote | 3 portas; cada ramo correto acende uma |
| **3-2 Fábrica de Funções** | — | `def plataforma(n): return n * 2`, chamada 3 vezes com entradas diferentes | Cada chamada constrói uma plataforma de altura diferente: uma escada |
| **3-3 Sala de Exceções** | Guarda de Exceção | Função com condição: `def pode_passar(chave, nivel)` | Porta-cofre abre; reprogramar o Guarda dá um escudo aliado para o corredor seguinte |
| **3-4 Núcleo** | Compilador | 3 fases (§6.3) | Final |

### 8.5 Fragmentos de log (colecionáveis) 🆕
Um por sala (12 no total). Cada fragmento traz duas coisas:
- 2–3 linhas da história da Malha, contadas pelo SINAL;
- um **desafio bônus** opcional de 1 linha, que vale +1 célula.

Coletar os 12 libera um epílogo extra.

---

## 9. Física, estatísticas e dificuldade

### 9.1 Tabela de dificuldade

| Parâmetro | Assistido | Normal |
| --- | --- | --- |
| Vida | 4 | 3 |
| Recarga do Escudo de Cache | 4 s | 6 s |
| Velocidade de projéteis | 70% | 100% |
| Avisos de ataque | +50% de duração | padrão |
| Dicas | Disponíveis desde a 1ª abertura | Após o 1º erro (✅) |
| Inimigos simultâneos | máx. 2 | máx. 3 |

A dificuldade pode ser trocada a qualquer momento no menu de pausa, sem penalidade.

### 9.2 Ranking por setor 🆕
Ao fim de cada setor, uma tela de resultados mostra:
- tempo;
- tentativas de terminal;
- mortes;
- inimigos reprogramados;
- fragmentos coletados.

A nota vai de **S** a **C**, só para rejogar, sem afetar a progressão. "Selecionar setor" permite tentar melhorar.

---

## 10. Interface

### 10.1 HUD

| Elemento | Posição | Estado |
| --- | --- | --- |
| Vida (ícones) e anel do Escudo de Cache | Canto superior esquerdo | 🔁 hoje em texto |
| Células de energia (ícones, até 9) | Abaixo da vida | 🔁 |
| Objetivo atual | Topo central | ✅ |
| Mensagens de estado | Centro superior | ✅ |
| Chefe: segmentos ■/□, nome e estado do escudo em texto | Canto superior direito | ✅ |
| Aviso de interação "[E] …" | Base central | ✅ |
| Recarga de Pulso e Dash (dois arcos discretos ao redor de PATCH) | No personagem | 🆕 |

### 10.2 Telas e fluxograma

```text
[Título] ─► [Seleção: Novo / Continuar / Setor / Opções]
   │                    └► [Opções: dificuldade, volume, escala de texto, controles]
   ▼
[Intro] ─► [Jogo] ⇄ [Pausa] ─► (Continuar | Opções | Reiniciar sala | Menu)
             │ ⇄ [Terminal] (Fragmentos | Escrita | Depuração | Blocos)
             ▼
        [Resultados do setor] ─► [Interlúdio SINAL] ─► [próximo setor]
             ▼ (após o Setor 03)
        [Final] ─► [Créditos] ─► [Título]
```

### 10.3 Terminal (✅ base; 🆕 itens marcados)
- Painel com o objetivo, uma coluna de **estado do mundo** 🆕 (variáveis e seus valores atuais), código, casos de teste e dicas.
- Seletor de modo e de linguagem (✅), com a linguagem lembrada entre terminais.
- Resultados com ✓/✕, esperado × obtido (✅).
- **Mini-terminal de inimigo** 🆕: janela menor, com 1 linha, aberta sobre o inimigo atordoado.

---

## 11. Arte e efeitos visuais

### 11.1 Direção
Pixel art estilizada, silhuetas simples e leitura acima de tudo (✅ v0.1 §27). O protótipo atual é geométrico, desenhado por código. A meta da Iteração 5 é trocar por sprites mantendo **as mesmas hitboxes e cores de função**.

### 11.2 Paletas por setor

| Setor | Fundo | Estrutura | Corrupção | Interativo (fixo) |
| --- | --- | --- | --- | --- |
| 01 Inicialização | azul-noite `#0a1024` | aço `#18273d` | magenta `#e55c86` | turquesa `#6ce8e6` |
| 02 Laços | marrom industrial `#1a1209` | âmbar `#5a3d1c` | laranja `#ff8a3d` | turquesa `#6ce8e6` |
| 03 Núcleo | violeta profundo `#140a24` | lilás `#3b2a5c` | vermelho `#ff4d6a` | turquesa `#6ce8e6` |

**Regra:** o turquesa é exclusivo do jogador e do que é seguro ou reprogramado, em todos os setores. O que muda de setor para setor é a cor da corrupção.

### 11.3 Regras de VFX (adaptadas do *VFX Style Guide* de *League of Legends*)
1. **Elemento primário** de cada efeito comunica a jogabilidade: área do Pulso, linha do laser, raio do golpe. Contorno nítido e maior contraste.
2. **Elemento secundário** reforça o tema (faíscas, pixels, glitch) com menos saturação e nunca esconde o primário.
3. **Ruído visual mínimo durante ataques:** partículas decorativas reduzem para 50% enquanto houver um aviso de ataque na tela.
4. **Glitch com moderação:** nenhum flash de tela inteira acima de 3 Hz; opção para desligar o tremor de tela.
5. **Acerto no terminal** tem sempre um efeito no mundo: linha de energia do terminal até o objeto alterado, por 0,5 s.

### 11.4 Lista de animações por personagem

| Personagem | Animações |
| --- | --- |
| PATCH | parado, correr, pular, cair, pousar, dash, pulso, parry, dano, morte, interagir |
| Inimigos | patrulha, alerta, aviso, ataque, atordoado, reprogramado |
| Chefes | entrada, idle por fase, cada ataque com aviso, vulnerável, dano, derrota |

---

## 12. Som e música

| Categoria | Itens | Estado |
| --- | --- | --- |
| Música | Exploração por setor (3 variações do tema), arena por chefe (3), menu, final | 🔁 hoje: exploração e arena sintetizadas |
| SFX do jogador | passo, pulo, pouso, dash, pulso, parry (som "ping" distinto), escudo quebrando, dano | 🔁 / 🆕 |
| SFX de terminal | abrir, executar, sucesso, erro, dica | ✅ |
| SFX de inimigos | um som de **aviso único por inimigo**, alerta, atordoado, reprogramado | 🆕 |
| SFX de mundo | ponte, lasers, elevador, gerador, portal, religação do setor | 🔁 |

**Regra:** toda informação sonora crítica (aviso, dano, acerto) também é visual (✅ v0.1 §28).

---

## 13. Narrativa

### 13.1 Premissa
A Malha é um mundo artificial mantido por rotinas. Uma atualização falhou e corrompeu três setores: dados viraram bloqueios, rotinas viraram inimigos. PATCH, a menor rotina de manutenção, acorda num setor desligado. Ele é guiado por **SINAL**, um assistente de depuração fragmentado.

### 13.2 Personagens

| Personagem | Papel |
| --- | --- |
| **PATCH** | Avatar. Não fala; se expressa com o olho e a antena. |
| **SINAL** 🆕 | Assistente. Mensagens curtas (1–2 linhas) no canto da tela, que dão contexto e apresentam conceitos. Funciona como a "voz" das dicas. Fica mais completo a cada setor restaurado. |
| **Guardião do Firewall** | Protetor do Setor 01, preso numa regra rígida: "bloquear tudo". |
| **Kernel Loop** | Rotina de agendamento presa num ciclo eterno. |
| **O Compilador** | Quem tenta "recompilar" a Malha sozinho. Antagonista final, que acredita estar consertando o mundo. |

### 13.3 Beats

| Momento | Beat |
| --- | --- |
| Intro | O incidente; PATCH desperta; SINAL: "Encontrei uma rotina ainda ativa. Você." |
| Setor 01 | Religar a energia; o Guardião não deixa ninguém passar; derrotá-lo religa o setor. |
| Interlúdio 1 | SINAL recupera memória: a atualização veio do Núcleo. |
| Setor 02 | A fábrica repete tarefas sem sentido; quebrar o Kernel Loop devolve o tempo à Malha. |
| Interlúdio 2 | SINAL descobre que o Compilador iniciou a atualização. |
| Setor 03 | O Compilador tenta reescrever tudo; PATCH escreve as próprias funções para responder. |
| Final | A Malha reinicia; uma nova região aparece no horizonte (✅ v0.1 §6) e o código do jogador aparece na tela. |

Os textos ficam em `data/dialogue/*.json`, um arquivo por setor, para facilitar revisão e tradução.

---

## 14. Acessibilidade

| Recurso | Estado |
| --- | --- |
| Indicação por texto e símbolo, nunca só por cor (✓/✕, ■/□, "VULNERÁVEL") | ✅ |
| Terminal sempre pausa o jogo; sem cronômetro para programar | ✅ |
| Modo Assistido trocável a qualquer momento | 🆕 |
| Escala de texto (100/125/150%) para HUD e terminal | 🆕 |
| Remapeamento de teclas (`J`, `K`, `E`, Espaço) | 🆕 |
| Desligar tremor de tela e reduzir flashes | 🆕 |
| Legendas para sons críticos ("[aviso: torreta]") | 🆕 |

---

## 15. Arquitetura técnica

A base orientada a dados é mantida. A evolução por módulo:

| Módulo atual | Evolução | Iteração |
| --- | --- | --- |
| `scripts/main.gd` | Vira um orquestrador fino; HUD, menus e áudio saem para `ui/hud.gd`, `ui/menus.gd` e `audio_manager.gd` | 3 |
| — | **`GameState`** (autoload): setor e sala atuais, células, puzzles resolvidos, fragmentos, dificuldade, salvamento | 3 |
| `scripts/level_01.gd` | Constantes viram **salas** em `scenes/rooms/*.tscn` e `data/rooms/*.json` (terminais, gatilhos, inimigos, saída) | 3 |
| `scripts/player_controller.gd` | Ganha pulso, parry, dash, Escudo de Cache e pulo variável | 3 |
| — | **`Enemy`** (classe base com a máquina de estados do §7) mais uma subclasse por inimigo | 3–5 |
| `scripts/boss_controller.gd` | Vira **`BossBase`** (fases, avisos, janela de vulnerabilidade) com subclasses Guardião, Kernel Loop e Compilador | 3–5 |
| `scripts/code_runner.gd` | Novos `code_kind`: `while`, `list_index`, `elif`, `function`; tipos de desafio Depuração e Blocos | 4–5 |
| `scripts/world_action_dispatcher.gd` | Novas ações: `elevador`, `reprogramar_*`, `gerador_off`, `porta_*`, `plataforma_funcao`… | 3–5 |
| `scripts/puzzle_manager.gd` e `data/puzzles/*.json` | Mantidos; ganham o campo `world_inputs` (ex.: `celulas`) | 3 |
| `tests/test_game.gd` | Mantido; ganha testes por sala, inimigo e chefe; CI no GitHub Actions (✅) | contínuo |

**Princípio de segurança (✅):** nenhuma resposta do jogador é executada. Novos tipos de desafio continuam sendo gramáticas fechadas com casos de teste.

---

## 16. Produção

### 16.1 Escopo por iteração
O backlog detalhado, com tarefas, papéis e critérios de aceite, está em [ROADMAP.md](ROADMAP.md).

| Iteração | Entrega jogável |
| --- | --- |
| 3 | Kit de combate, arquitetura (`GameState`, salas, `Enemy`, `BossBase`), Setor 01 reorganizado (Bit-Rato, Torreta, reprogramação do Drone, Guardião em 3 fases) |
| 4 | Setor 02 completo (Verme, Gerador, Kernel Loop), SINAL e diálogos, Depuração e Blocos, novos `code_kind` |
| 5 | Setor 03 completo (Null Pointer, Guarda, Compilador), pixel art e VFX, modo Assistido, ranking, balanceamento, v1.0 |

### 16.2 Prioridade (MoSCoW)

| Deve ter | Deveria ter | Poderia ter | Não terá |
| --- | --- | --- | --- |
| Kit de combate; 3 setores com chefe; 7 inimigos; reprogramação; células como entrada dos puzzles; modo Assistido | Depuração e Blocos; SINAL; fragmentos de log; ranking | Remapeamento completo; epílogo; seleção de setor com notas | Editor livre, execução real de código, multiplayer, loja |

### 16.3 Riscos

| Risco | Mitigação |
| --- | --- |
| Combate rouba o foco do código | Kit mínimo (3 ações); todo chefe e inimigo blindado exige terminal; pausa sempre no terminal |
| 3 setores não cabem no prazo | Setor 03 tem versão reduzida (2 salas + chefe); a regra "conteúdo novo só após playtest" continua (v0.1 §37) |
| Novos `code_kind` ficam complexos | Cada tipo começa no modo Fragmentos; a escrita só entra com testes de equivalência |
| Inimigos injustos | Regras do §5.1 viram checklist de revisão; métrica de "morte sem entender por quê" no playtest |
| Arte atrasa | Hitboxes e cores de função fixadas agora; trocar sprites não muda a jogabilidade |

### 16.4 Playtests
- Uma rodada por iteração, com 3–5 participantes e o roteiro de [tests/MANUAL.md](../tests/MANUAL.md).
- Métricas novas para o combate: mortes por inimigo, uso de parry, inimigos reprogramados e tempo atordoado sem reprogramar (quem não descobriu a mecânica).
- Registro em `docs/playtests/`.
