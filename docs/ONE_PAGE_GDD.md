# CODE//BREAK — One-Page GDD

> **"Eu não respondo perguntas para avançar. Eu modifico as regras daquele mundo para conseguir avançar."**

| | |
| --- | --- |
| **Gênero** | Plataforma 2D + puzzles de programação + chefe |
| **Público** | Iniciantes em programação e jogadores interessados em lógica (14+) |
| **Plataforma** | PC (Windows), teclado e mouse, 1280 × 720 |
| **Engine** | Godot 4.7.2 · GDScript · desafios orientados a dados (JSON) |
| **Sessão** | 3 setores × 4 salas, 30–45 min no total; cada setor em 10–15 min |
| **Equipe / contexto** | Projeto de Jogos Digitais · BCC · UFAPE |

## Premissa
A Malha, um mundo digital, foi corrompida. PATCH, uma rotina de manutenção, acessa terminais de depuração para reescrever a lógica do cenário e vencer o Guardião do Firewall.

## Core loop
Explorar → encontrar um bloqueio → abrir o terminal → testar o código → **ver o mundo mudar** → avançar.

## Pilares
1. **Programar é agir:** cada acerto abre, materializa, desliga ou derruba algo visível.
2. **Aprender antes de ser cobrado:** fases tutoriais curtas antes dos desafios aplicados.
3. **Feedback imediato e justo:** casos ✓/✕, esperado × obtido, dicas progressivas, nenhum dano por erro de código.
4. **Ritmo híbrido:** plataforma com perigos alternada com raciocínio sem cronômetro (o mundo pausa no terminal).

## Kit de PATCH
| Ação | Tecla | Uso |
| --- | --- | --- |
| Pulso de Depuração | `J` | Atordoa e destrói inimigos; no início funciona como parry e rebate projéteis de núcleo branco |
| Dash | `K` / `Shift` | Esquiva curta, com invulnerabilidade breve |
| Escudo de Cache | passivo | Absorve 1 golpe e se recarrega sozinho |
| Reprogramar | `E` em inimigo atordoado | Corrige a lógica do inimigo e o converte em plataforma, torreta aliada, sensor… |

**Células de energia** ganhas em combate entram como variável real nos terminais.

## Setores (design-alvo do [GDD v1.0](GDD_v1.0.md))
| Setor | Conceitos | Inimigos novos | Chefe |
| --- | --- | --- | --- |
| 01 · Inicialização | variável, comparação, `if/else`, `not`, `and`/`or` | Bit-Rato, Drone Sentinela, Torreta Firewall | Guardião do Firewall |
| 02 · Laços | `for`, `while`, listas e índice | Verme de Laço, Gerador Fork-Bomb | Kernel Loop |
| 03 · Núcleo | `if/elif/else`, funções | Null Pointer, Guarda de Exceção | O Compilador Corrompido |

## Conteúdo atual do Setor 01 (protótipo)

| Desafio | Conceito | Efeito no mundo |
| --- | --- | --- |
| Fase 01 | Variável e atribuição | Abre a 1ª barreira |
| Fase 02 | Comparação e `if` | Abre a 2ª barreira |
| Fase 03 | Loop e limite | Abre a 3ª barreira |
| P01 | `>=` com limite inclusivo | Materializa a ponte |
| P02 | Negação | Desliga os lasers |
| P03 | Condição simples e composta (`and`) | Derruba os 2 segmentos do Guardião |

## Terminal
Dois modos: **Fragmentos** (escolhas guiadas) e **Escrever código** em Python, JavaScript, C ou Java. É um subconjunto didático que aceita formas equivalentes e nunca executa o texto do jogador.

## Controles
`A/D` ou setas: mover · `Espaço`: pular · `J`: pulso · `K`/`Shift`: dash · `E`: terminal/reprogramar · `Esc`: pausar/fechar. (`J`, `K` e reprogramar entram na Iteração 3.)

## Arte e som
Atual: formas geométricas desenhadas por código e áudio sintetizado. Meta: pixel art com fundo escuro, interativos em turquesa e corrupção em magenta/laranja; música eletrônica discreta e trilha mais intensa na arena.

## Fora do escopo
Curso completo de programação, editor livre de programas, mundo aberto, multiplayer, economia, armazenamento online.

## Próximos passos
Ver [ROADMAP.md](ROADMAP.md): Iteração 3 (arquitetura, kit de combate e Setor 01 reorganizado) → 4 (Setor 02 e SINAL) → 5 (Setor 03, polimento e entrega).
