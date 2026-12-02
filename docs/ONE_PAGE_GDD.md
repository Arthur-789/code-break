# CODE//BREAK — One-Page GDD

> **"Eu não respondo perguntas para avançar. Eu modifico as regras daquele mundo para conseguir avançar."**

| | |
| --- | --- |
| **Gênero** | Plataforma 2D + puzzles de programação + chefe |
| **Público** | Iniciantes em programação e jogadores interessados em lógica (14+) |
| **Plataforma** | PC (Windows), teclado e mouse, 1280 × 720 |
| **Engine** | Godot 4.7.2 · GDScript · desafios orientados a dados (JSON) |
| **Sessão** | Um setor curto. Duração-alvo a definir nos playtests (estimativa do GDD: 12–18 min) |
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

## Conteúdo do Setor 01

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
`A/D` ou setas: mover · `Espaço`: pular · `E`: terminal · `Esc`: pausar/fechar.

## Arte e som
Atual: formas geométricas desenhadas por código e áudio sintetizado. Meta: pixel art com fundo escuro, interativos em turquesa e corrupção em magenta/laranja; música eletrônica discreta e trilha mais intensa na arena.

## Fora do escopo
Curso completo de programação, editor livre de programas, mundo aberto, multiplayer, economia, armazenamento online.

## Próximos passos
Ver [ROADMAP.md](ROADMAP.md): Iteração 2 (validação e processo) → 3 (playtest e arquitetura) → 4 (Setor 02 e SINAL) → 5 (polimento e entrega).
