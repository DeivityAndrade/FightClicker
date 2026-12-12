# Fase 10c2 — O LENÇOL na luta: storyboard curto (pano, cobertura, saída, casos de borda)

Diretor de Cutscenes, 2026-12-12. Branch `fase-10c2`. Base: `fase10c2-escopo.md` (§4, critérios 9–14, E1–E4), `fase10c1-storyboard.md`
(regras R1–R5, régua dos avisos), `fase10a-design.md` (lençol do Magno), `fase10b-design.md` §8 (golpe final O LENÇOL), `fase9a-design.md`
(PLANO B!), `docs/arte/direcao-visual.md` §30 e Canela (HUD de passiva), `docs/cutscenes/linguagem.md`.
Números (N, tempo coberto, X%, chance) são do Designer **[DES]**. Textos são rascunho **[ROT]**. Peças **[ART]** (Diretor de Arte), **[PER]**
(Artista de Personagens), **[UI]** (Designer UI/UX), **[PRG]** (Programador).

**Decisões tomadas como base (recomendação do Diretor, a confirmar com o dono):** E1 a 2ª arte vale de dia e de noite; E2 o mesmo pano escuro
de dia e de noite (nada de toalha); E3 o pano sai primeiro e o adversário cai à vista, K.O. de sempre; E4 sem trava especial no Visitante.

**Isto não é cutscene:** é animação de luta com o relógio andando. Não para a luta, não tem PULAR, não tem balão nem voz. O jogador continua
clicando o tempo todo. A tela só **mostra** o evento que o motor já decidiu (mesma semente, mesmo resultado).

---

## 0. As 6 regras do pano (o que o Naufrágio ensinou)

| # | Regra | Como vale aqui |
|---|---|---|
| P1 | **Viu o pano, entendeu.** | A sequência inteira se lê sem o texto: pontinhos enchem quando você apanha → o pano voa do **seu** lado → cobre **ele** → você bate e o pano afunda → o pano volta |
| P2 | **Cobertura completa em ≤ 0,3 s.** | Do 1º quadro do voo até o adversário inteiro coberto: 0,20 s. O sprite dele some no quadro em que o pano chega ao chão; nada de pé ou cabeça de fora |
| P3 | **Um aviso de texto por vez, ≥ 1,2 s entre avisos.** | DEBAIXO DO PANO! entra na mesma régua de PLANO B!, BOING!, ESCORREGOU!, JÁ VI! (§4) |
| P4 | **O K.O. nunca acontece debaixo do pano.** | Se o golpe decide a luta, o pano é arrancado em 0,15 s **antes** do congelamento; o K.O. é o de sempre, com o corpo à vista (E3) |
| P5 | **O cenário e a câmera não mexem.** | Só o pano, o adversário e os 4 pontinhos. Tremida só no impacto, a de sempre |
| P6 | **Nada parecido com o lençol do Magno.** | Magno: lençol **branco liso**, cobre o **ringue inteiro**, na **entrada**, relógio parado. Este: pano **escuro de barra recortada com debrum vermelho**, cobre **só o adversário**, **no meio da luta**, sai do **seu** lado |

---

## 1. O pano (aparência, igual de dia e de noite)

- **Pano escuro** da família da capa do vulto: base `d1`, dobras com volume em `d2`, contorno `ink`. **Barra recortada** (os mesmos vãos da capa,
  `ronda-personagens-manifest.md`) com um **debrum vermelho** de 1 px na barra (o vermelho do punho da luva da noite). Luz de 1 passo (`g0`) só
  na borda de cima, para ler nas arenas escuras da noite.
- Ninguém confunde com o Magno: cor (escuro × branco), borda (recortada com vermelho × lisa), tamanho (um corpo × o ringue).
- **De onde sai:** do **ombro de trás do seu lutador** (ponto fixo por arte, conferido no manifest **[PRG]**). Nenhuma pose nova do jogador:
  o pano nasce dobrado atrás do ombro, como se ele o tirasse das costas. À noite o vulto **continua de capa** (o pano é outro pano).
- **A silhueta por baixo** está desenhada no próprio pano (cabeça, ombros, braços em guarda, o pano chegando ao chão com sombra própria).
  Enquanto o pano está em cena, **o sprite do adversário e a sombra dele ficam escondidos**: é isso que garante "nada de fora por erro".
- **3 tamanhos** (escolhidos pela altura do corpo do adversário no manifest; um id de dados pode forçar o tamanho **[DES/PRG]**):

| Tamanho | Para quem | Medida de partida (o Diretor de Arte ajusta pela maior silhueta do grupo) |
|---|---|---|
| **P** | os menores: regionais baixos, o coelho do Cornélio | cobre corpo de até ~64 px de altura |
| **M** | humanos de porte normal: a maioria do dia, James, os mundiais | até ~96 px |
| **G** | vilões da noite e grandes (quadro 128x136, pivô 64,130): o Visitante (112 px com antena), o Bento | até ~124 px; no Visitante e no Bento, opcional um calombo próprio (antena / ombros largos) para a silhueta ser **dele** |

O pano cai **no pivô de base do adversário** (o ponto dos pés no corner), nunca onde ele estiver no meio de um golpe.

---

## 2. A sequência quadro a quadro (dia e noite iguais)

**t = 0** é o quadro em que o adversário acerta o **N-ésimo golpe** (alvo N = 4 [DES]).

### 2.1 Os pontinhos enchendo (o tempo todo da luta)

| Quadro | Quando | O que se vê | Som |
|---|---|---|---|
| A1 | a luta começa | **4 pontinhos apagados** ao lado da **sua** vida, com o ícone 9x9 do pano antes deles (posição final [UI]; a ideia é a do Embalo do Boxe e da Canela) | — |
| A2 | cada golpe que **você leva** | o pontinho seguinte **acende**: 1 quadro de clarão (0,1 s) e fica aceso. O golpe e o dano são os de sempre | nenhum novo (o golpe já tem som) |
| A3 | golpes que você **defende ou esquiva** | nada muda (só acerto conta) [DES] | — |

Leitura: são 4, grandes o bastante para contar sem zoom (7x7, passo 9 px, como o Embalo). Cor acesa: o vermelho do debrum, com borda `cream`,
para destacar de dia e de noite.

### 2.2 Pano cheio: lançamento e cobertura (≤ 0,3 s)

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| L1 | 0,00–0,10 | o 4º pontinho acende e **os 4 piscam juntos 1 vez** (cheio). O adversário termina o golpe e **volta à guarda** no pivô dele (corta o resto da animação dele se preciso) | — |
| L2 | 0,10–0,20 | **o pano voa:** sai dobrado do seu ombro e cruza o ringue em arco alto (2 quadros: dobrado girando; abrindo em cima da cabeça dele) | `sheet_whoosh` |
| L3 | 0,20–0,30 | **o pano cai e cobre:** 1 quadro do pano abrindo para baixo já maior que ele; no quadro seguinte (0,25) chega ao chão, o sprite dele some e fica só **a silhueta coberta** | flap abafado (fim do mesmo som) |
| — | 0,30 | **coberto.** A partir daqui ele não ataca e não esquiva [DES] | — |

O critério 10 se mede de L2 a L3: **0,20 s** do 1º quadro do voo ao corpo inteiro coberto (folga de 0,1 s para o limite de 0,3 s).

### 2.3 Debaixo do pano: você bate livre (~1,2 s [DES])

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| C1 | 0,30 | **DEBAIXO DO PANO!** [ROT] sobe do alto do pano (o caminho de sempre dos avisos: ícone 16x16 + texto, sobe 8 px, some em 0,7 s), se a régua da §4 deixar | — |
| C2 | 0,30–1,50 | **a silhueta mexe:** 2 quadros alternados a 5 fps (um braço empurra o pano à esquerda; depois à direita). É ele se debatendo, cego | — |
| C3 | cada acerto seu | o pano **afunda** onde o soco bate (1 quadro `afunda`, 0,1 s) e o número de dano sai **ao lado** do pano, branco, no lugar de sempre. Os golpes do seu estilo são os de sempre | o soco de sempre, **abafado** (−4 dB, com filtro) |
| C4 | 0,30–1,50 | **os 4 pontinhos se apagam um por um** (1 a cada 0,3 s): é o relógio do pano, sem barra nova | — |

### 2.4 O pano sai (0,2 s)

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| S1 | 1,50–1,60 | o pano **levanta pela barra** (1 quadro) e o adversário reaparece no pivô dele, no quadro **`dano`** (o que ele já tem) | `sheet_whoosh` mais agudo |
| S2 | 1,60–1,70 | o pano voa de volta e some atrás do seu ombro (1 quadro, dobrado). Ele segura `dano` até 1,70 e volta à guarda | — |
| — | 1,70 | luta normal; pontinhos zerados; o próximo golpe que você levar acende o 1º | — |

**Tempo total de um pano:** 1,7 s, dos quais ~1,2 s com ele coberto.

---

## 3. Casos de borda

| Caso | O que a tela faz | Pedido |
|---|---|---|
| **K.O. durante a cobertura** (o "jeito", E3) | O golpe que decide **afunda o pano** (C3, 1 quadro) → o pano é **arrancado** para cima e some em 0,15 s (S1+S2 comprimidos) → ele está à vista no `dano` → **congela e cai como sempre** (letreiro de K.O. padrão, gongo final). O letreiro só aparece com o corpo no chão (já é assim). Atraso total antes do congelamento: 0,15 s | [PRG] o evento de K.O. espera o pano sair; [DES] o resultado não muda |
| **K.O. à noite durante a cobertura** | Primeiro o pano sai (0,15 s), **depois** o golpe final da noite de sempre (a capa cobre o vulto, ele reaparece acertando, 10b) e o K.O. dele. **Os dois panos nunca estão em cena juntos** | [PRG] |
| **Gongo de fim de round durante a cobertura** | O pano sai **no gongo** (0,15 s), antes do letreiro do round seguinte. O tempo coberto que sobrou se perde e os pontinhos zeram [DES confirma] | [DES] |
| **Gongo final (vitória ou derrota por pontos) durante a cobertura** | O pano sai no gongo (0,15 s), depois `TEMPO!` e o fim de sempre (à noite, a capa do vulto no gongo, 10b). Nada coberto no letreiro final | — |
| **O 4º golpe que você leva é o que te derruba** | Não há pano: a derrota é a de sempre. Os pontinhos podem acender, mas o lançamento nunca começa depois do golpe que derruba o jogador | [DES] |
| **Adversário no meio de golpe, esquiva ou avanço quando enche** | Em L1 a animação dele corta para a guarda **no pivô dele** e o pano cai ali. Nada de pano caindo no meio do ringue | [PRG] |
| **Adversário que agarra** (Clinch, Pegada, "por cima" do JJ, qualquer estado com os dois corpos juntos ou no chão) | O pano **espera**: os 4 pontinhos ficam acesos **piscando a 2 fps** (pronto) e o lançamento começa no 1º quadro em que ele está de pé e solto. Pano nunca cobre os dois lutadores | [DES] o evento `pano` só sai com o adversário livre; a tela segue o evento |
| **Adversário invisível ou "sumido"** (Magno no sumiço, qualquer passiva que esconde o corpo) | Mesma espera: pontinhos piscando até ele aparecer | [DES] |
| **Visitante: BOING!** (1º round, soco quica, E4 sem trava) | Debaixo do pano os acertos ainda quicam: o número de dano sai **cinza** ao lado do pano, o pano afunda igual. **Sem texto BOING!** enquanto o pano está em cena (DEBAIXO DO PANO! já ocupou o aviso). O "momento da borracha" (máscara escorrega, 1 vez por luta) **não toca debaixo do pano**: se o 1º acerto que quica for coberto, o momento fica para o 1º acerto à vista | [PRG] |
| **Visitante: se o E4 virar "trava leve"** (só se o raro passar de 20%) | O pano **escorrega na borracha**: cobre (L3) e, em vez de ficar 1,2 s, desliza para o chão ao lado dele em 0,3 s (1 quadro `escorrega`), com **ESCORREGOU!** no lugar do DEBAIXO DO PANO! (o aviso que já existe). Só desenhar se a decisão vier | [DES], [ART] condicional |
| **Visitante: ESCORREGOU! da trava de agarrar** | Se o seu jeito de agarrar for travado com ele coberto (o motor decide se isso pode acontecer), o pano fica e o ESCORREGOU! obedece à régua da §4 (ganha do DEBAIXO DO PANO! se caírem juntos) | [DES] |
| **Pontinhos cheios no intervalo do round** | Ficam como estão (cheios piscando ou não) e o pano lança no 1º quadro do round seguinte, depois do `LUTEM!` [DES confirma se o contador atravessa o round] | [DES] |
| **Jogador ×2 (clicando muito rápido)** | Nada muda no pano; os afundados podem se emendar (cada um 0,1 s, o seguinte reinicia o quadro) | — |
| **Soberano e Açougueiro** (travam os dois jeitos) | Nenhum pontinho e nenhum pano: o HUD da passiva nem aparece | — |

---

## 4. Convivência com os outros avisos (critério 11)

- **No máximo 1 aviso de texto na tela e ≥ 1,2 s entre o fim de um e o começo do próximo**, contando DEBAIXO DO PANO!, PLANO B!, BOING!,
  ESCORREGOU!, JÁ VI!.
- **Prioridade quando caem juntos:** ESCORREGOU! (muda o plano do jogador) > DEBAIXO DO PANO! > JÁ VI! > BOING! > PLANO B!. O perdedor é
  **descartado**, não fica na fila (a imagem já conta).
- PLANO B! sai na entrada (≤ 1 s); o pano só pode encher depois de 4 golpes levados, então na prática nunca colide.
- **DEBAIXO DO PANO! em toda cobertura**, sempre sujeito à régua. Se a régua bloquear, o pano cobre sem texto: o pano é a leitura (P1).
- Enquanto o pano está em cena, **nenhum outro aviso** do adversário (ele não ataca nem esquiva; o BOING! fica mudo, §3).
- Letreiros grandes (K.O., FINALIZOU!, TEMPO!, rounds) ficam acima de tudo e **nunca** aparecem com o pano em cena (§3: o pano sai antes).

---

## 5. Os 3 tamanhos na tela (conferência de leitura)

Para a amostra do Diretor de Arte e para as capturas do QA (critério 10), sempre os mesmos 3 casos, de dia e de noite:

| Caso | Adversário | Arena | O que conferir |
|---|---|---|---|
| Pequeno | o menor regional (ou o coelho do Cornélio) | uma arena de dia clara | pano P cobre tudo; DEBAIXO DO PANO! não encosta no HUD de cima |
| Médio | um mundial ou o James | arena de dia | pano M; números de dano ao lado do pano, sem cobrir o pano |
| Grande | o Visitante (128x136) no Campo do Brejo escuro; o Bento de dia | noite e dia | pano G lê no escuro (luz `g0` + debrum vermelho); topo do pano e aviso dentro da tela |

Em cada caso, 4 capturas: L2 (voando), L3 (coberto), C3 (afundando com o número ao lado), S1 (saindo com ele no `dano`). Mais uma sequência de
K.O. durante a cobertura (critério 12: corpo à vista quando o letreiro aparece).

---

## 6. Pedidos

### 6.1 Diretor de Arte [ART]
| Peça | Quadros | Observação |
|---|---|---|
| `sheet_fly` | 2 (dobrado girando; abrindo) | um só tamanho, ~32x24; o mesmo nos 3 casos |
| `sheet_cover_p` / `_m` / `_g` | 6 cada: `cai` (abrindo para baixo), `mexe_a`, `mexe_b`, `afunda`, `levanta` (pela barra), + sombra no chão própria | pivô na base (mesmo pivô do adversário). Silhueta de cabeça, ombros e braços em guarda reconhecível |
| opcional `sheet_cover_visitor`, `sheet_cover_bento` | os mesmos 6 | só se o G genérico não "for dele" na amostra (antena / ombros) |
| condicional `sheet_slip` | 1 | só se o E4 virar trava leve (§3) |
| `ui_sheet_pip` 7x7 | 4 (apagado `d2`; aceso vermelho com borda `cream`; clarão; cheio-pisca) | passo 9 px |
| `icon_sheet` 16x16 e 9x9 | 1 cada | o pano dobrado com o debrum vermelho; o 16 sobe com o aviso, o 9 vai no HUD, na prévia e no motivo da derrota |
| Prancha lado a lado | — | pano × lençol do Magno, e o pano nos 3 tamanhos parado e em 3 quadros (a amostra que vai ao dono, escopo §4) |

### 6.2 Artista de Personagens [PER]
**Nenhuma pose nova obrigatória.** O adversário usa só `guarda` e `dano`, que todos já têm; o jogador não muda de pose (o pano sai do ombro).
Pedido pequeno: conferir em cada arte do jogador (dia e vulto da noite) o **ponto do ombro de trás** de onde o pano nasce, para o manifest.

### 6.3 Roteirista [ROT]
- `DEBAIXO DO PANO!` (aviso, até 16 caracteres, cabe no caminho dos avisos).
- Atenção ao nome: a passiva e o **golpe final da noite** (10b) se chamam ambos **O LENÇOL**, e o Magno tem um lençol branco. Sugiro ao
  Roteirista conferir se a passiva ganha nome próprio (o escopo já marca "nome provisório"); a tela não depende do nome.

### 6.4 Sons [PRG, `tools/sfx`, gerados por código, originais]
| Som | O que é | Obrigatório |
|---|---|---|
| `sheet_whoosh` | pano cortando o ar + flap abafado no fim (~0,25 s); na saída tocado 2 semitons acima | **sim** (é o "1 som curto do pano" do escopo) |
| soco abafado | **sem arquivo novo**: os socos de sempre com filtro de graves e −4 dB enquanto o pano está em cena | sim (por código, na hora) |

Gerar depois de todos os sons existentes (semente fixa), como na 10c1-sons.

### 6.5 Programador e UI/UX [PRG] [UI]
- O pano é uma camada por cima do adversário, com o sprite e a sombra dele escondidos de L3 a S1; pivô do pano = pivô dele.
- Tempos deste documento como dados (proposta, o Designer fecha): `sheet {fly_s 0.10, cover_s 0.10, covered_s <DES ~1.2>, out_s 0.20,
  ko_out_s 0.15, wiggle_fps 5, sink_s 0.10, pips 4, pip_drain true, size_by_height [64, 96, 124]}` e o `sheet_size` opcional por adversário.
- A régua de avisos (§4) com a ordem de prioridade.
- O K.O., o gongo e a vitória por pontos esperam o pano sair (§3).
- [UI] posição dos 4 pontinhos e do ícone ao lado da sua vida, e do DEBAIXO DO PANO! nos 3 tamanhos, pela `alinhamento-ui` (estados: HUD com
  0/2/4 pontinhos, pano em cena P/M/G, aviso em cena).

### 6.6 Designer de Jogo [DES] — o que este storyboard pede ao motor
1. O evento do pano só acontece com o adversário **de pé, solto e visível** (§3); até lá, o contador fica cheio.
2. Durante a cobertura, ele não ataca nem esquiva (escopo) e **o K.O. não fica escondido**: o resultado é o mesmo, a tela só atrasa o
   congelamento em 0,15 s.
3. Confirmar: gongo durante a cobertura perde o resto; o contador atravessa o round ou zera; só acerto (não defesa) enche.
4. Medir (critério 13) "luta com plano B O LENÇOL em que o pano cai ≥ 1 vez antes do fim", também com o jogador ×2.

---

## 7. Resumo dos tempos

| Momento | Duração | Para a luta? |
|---|---|---|
| Pontinho acendendo | 0,1 s de clarão | não |
| Cheio → coberto (L1–L3) | 0,30 s (voo + cobertura: 0,20 s) | não |
| Coberto (C1–C4) | ~1,2 s [DES] | não |
| Saída (S1–S2) | 0,20 s | não |
| Saída antes do K.O. / no gongo | 0,15 s | não (o K.O. e o gongo seguem os de sempre) |
| **Pano inteiro** | **~1,7 s** | **não** |
