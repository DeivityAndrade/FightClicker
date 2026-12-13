# Fase 10d1 — O convite e o urso ARMANDO PARDO: storyboard (convite, entrada, luta, K.O., derrota, prêmio)

Diretor de Cutscenes, 2026-12-13. Branch `fase-10d`. Base: `fase10d-escopo.md` (critérios 3, 7, 14, 15), `fase10d1-design.md` (§2.2, §3, §4, §6,
§7, N1–N5, D1–D7), `fase10d1-textos.md`, `fase10c1-storyboard.md` (R1–R5), `fase10c2-storyboard.md` (régua dos avisos, pano), `cenas-curtas.md`
§3b (vinheta do banco), `balao-e-voz.md` (velocidade da fala), `linguagem.md` (voz do urso).
Arte de referência: urso v2 aprovado (`docs/arte/mockups/fase10d_urso_amostra_v2.png` e `_x3`), arena **HANGAR DO DIRIGÍVEL PARADO**
(`fase10d_arena_propostas_b_hangar.png`; amostra final em andamento: `fase10d_arena_hangar_amostra.png`).
Marcas: números do Designer **[DES]**, textos **[ROT]**, cenário/objetos **[ART]**, poses **[PER]**, telas **[UI]**, motor/dados/sons **[PRG]**.

**A luta não é cutscene.** O relógio anda, não há PULAR nem balão durante a luta. A tela só **mostra** o que o motor já decidiu (mesma semente,
mesmo resultado; a lista `bear.moves`, `bear.stands`, `bear.paws` e o `posture` dos eventos já vêm prontos do `luta.gd`, design §10.3).
Cenas de verdade (puláveis) são só três: o convite no templo (balão), a entrada do urso e a volta ao templo com ele treinando.

---

## 0. As 6 regras do urso (a lição do Naufrágio)

| # | Regra | Como vale aqui |
|---|---|---|
| U1 | **Em pé = patada vem.** Durante o relógio da luta o urso **só fica em 2 patas no aviso e na patada**. Nunca em pé na guarda, na esquiva, no dano de 4, na entrada depois do sino | Uma imagem, um significado. A entrada e o pós-luta podem ter outras poses; entre `LUTEM!` e o fim, não |
| U2 | **De 4 = arranhão ou nada.** Todo arranhão sai de 4 (ou de baixo, ou preso). Ele nunca levanta para arranhar | O arranhão é baixo, curto, de lado |
| U3 | **O aviso tem 3 canais, e o texto é o último.** Pose (o urso dobra de altura: 66 → 118 px), som (`bear_stand`) e só depois o texto EM PÉ! | Se a régua ou o letreiro do round calar o texto, a pose e o som continuam: o aviso nunca some |
| U4 | **Aberto = números dourados.** A janela de 1 s depois da patada se lê pela pose `aberto` (cabeça baixa, bafo) e pelos seus números de dano em dourado | Sem texto novo (não cabe na régua, §4) |
| U5 | **K.O. e derrota à vista, primeiro e sozinhos** (R4 da 10c1). Congela, cai, letreiro, gongo. Nada cobre o corpo | Também quando o K.O. cai no meio do aviso |
| U6 | **O cenário não anda** (R1). Só a torcida mexe. Os destroços do banco ficam no canto dele a luta toda, atrás do pivô, sem tocar nele | Nada no fundo do hangar pisca ou muda de cor durante a luta |

---

## 1. O convite no templo (≤ 15 s, pulável)

**Gatilho:** `mudar()` para o templo com o urso pela frente nesta campanha (Bento vencido) **ou** carregar um save nessa situação. O marco
`secret_invite_seen` é gravado ali (design §2.2). A fala `cl_torneio_secreto` toca **1 vez na linhagem**; o envelope e a data aparecem em toda
campanha que chegar ao templo com o urso pela frente.
**Nenhuma mecânica depende da fala:** a data está no calendário e no papel; quem pula a fala ou fecha o balão não perde nada.

### 1.1 Quadro a quadro (1ª vez na linhagem)

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| V1 | 0,00 | a chegada ao templo de sempre (a transição que já existe). No **mesmo quadro** em que a sala aparece: o **envelope amarelado** já está enfiado na alça da mala do Osmar (`temple_obj_suitcase_spot`) e o calendário mostra **PRÓXIMA LUTA SECRETA: 14 DIAS** (`secret_next`) | o de sempre da chegada |
| V2 | 0,30 e 0,80 | o envelope dá **2 brilhos** de 1 px (canto do selo, branco `cream`, 0,15 s cada). Só nesta 1ª vez; nas campanhas seguintes ele está lá, quieto | nenhum |
| V3 | 1,00 | na próxima vaga livre de fala (se outra fala do templo estiver tocando, espera ela acabar), o **balão do Osmar** (falante `coach`, preso a ele, sem cena) | — |
| V4 | 1,00–3,20 | o texto aparece aos poucos: `um dos nocautes da mala,` (pausa 0,12 na vírgula) / `foi um urso. de verdade.` (pausa 0,28 no ponto). 49 caracteres a ~28/s + pausas ≈ 2,2 s | voz `coach` (blip a cada 2 letras, timbre de sempre do Osmar) |
| V5 | 3,20–6,10 | o balão fica para leitura (`max(1,2; 0,06 × 49)` = 2,9 s) e some sozinho | — |

**Total ≈ 6,1 s** (limite 15 s). O jogo nunca para: o saco, os botões e o relógio seguem durante V1–V5.

**Pular:** modo passivo de sempre (`balao-e-voz.md` §5): clique na sala fora do saco completa o texto; o balão some no fim da leitura. Clique no
saco nunca consome a fala. Abrir qualquer janela (incluindo o papel do envelope) fecha o balão: a fala é dada como vista (o marco já foi gravado).

**Pose do Osmar (opcional, [PER]):** se houver o quadro "olha de lado" já feito para ele, usar em V3–V5 (olha para a mala). Se não houver,
nenhuma pose nova: o balão basta.

### 1.2 O envelope (toda campanha que chega com o urso pela frente)

| Ação | O que acontece |
|---|---|
| Hover | dica `secret_invite_hover` (ENVELOPE NA MALA. SELO DE 30 ANOS), padrão dos `temple_obj_*_hover` |
| Clique | abre o **papel** (janela pequena no meio, padrão do convite mundial `league_world_invite_title`): título `secret_invite_title`, as 6 linhas `secret_invite_p1..p6` alinhadas à esquerda como um formulário, `{n}` = dia da luta; botão OK centrado. Som de papel (reusar o de abrir carta, se já houver; senão `paper_open`, §8.4) |
| Depois da vitória sobre o urso nesta campanha | o envelope **some** (D2). Volta na próxima campanha que chegar ao templo |

A **data** aparece em 3 lugares com o mesmo número: calendário, linha do cartão e linha 4 do papel. Conferir os três na mesma captura do QA.

---

## 2. A entrada do urso (vinheta do banco)

Regra do escopo: completa ≤ 5 s **só na 1ª luta da linhagem contra ele** (`won + lost == 0`); depois curta ≤ 1,5 s; pulável; **mesma semente =
mesmo resultado com e sem vinheta** (o relógio da luta fica parado em `-intro_seconds` enquanto a vinheta dura, como já faz `_pre = "entrada"`).
R3 da 10c1: **a entrada termina no letreiro do nome**; depois vem o `1º ROUND` / `LUTEM!` + sino de sempre (1,5 s, `intro_seconds`).

Ele é o lutador da direita (como na amostra da arena). O **banco do córner** fica no canto da direita, dentro das cordas, atrás do pivô dele.

### 2.1 Completa (1ª vez): 3,6 s + o intro de sempre

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| E1 | 0,00–1,00 | o ringue com o discípulo já no córner da esquerda, em guarda. O urso **entra de 4** pela direita da tela (ciclo `anda_de4`, 4 quadros a 8 fps) até o córner dele, calmo, de calção | passos pesados (2 por ciclo, graves); torcida de sempre |
| E2 | 1,00–1,60 | vira de costas para o poste e **senta no banco** (quadro `sentado_banco`, sentado sobre o traseiro, patas dianteiras apoiadas nos joelhos; **não** é a pose em pé: é larga e baixa) | madeira rangendo (`bench_creak`) |
| E3 | 1,60–2,00 | o banco **quebra**: 2 quadros do banco (`banco_quebra_a`, `_b`), o urso desce 6 px no mesmo quadro, poeirinha nos pés, tremida de 1 px da câmera | estalo de madeira (`bench_break`) |
| E4 | 2,00–2,80 | **ele continua sentado nos destroços** (`sentado_destrocos`), sem expressão, 1 piscada aos 2,40. Na mesa do juiz (canto de baixo à direita, já na amostra), uma linha pequena sobe do papel: **BANCO DANIFICADO. ANOTADO.** (`secret_urso_bench_line`, fonte pequena, 0,8 s, sem caixa grande) | silêncio da torcida; 1 tosse (reusar um "ooh"/tosse da torcida se houver, senão `crowd_cough`) |
| E5 | 2,80–3,60 | **o nome:** letreiro grande no alto (o mesmo `_texto_banner` 2x das outras entradas). 1ª vez: `O INSCRITO Nº 12` / `PROFISSÃO: URSO` (`secret_urso_entrance_anon`) | 1 batida grave de tambor (reusar a das entradas) |
| → | 3,60 | some o letreiro; entra o intro de sempre: `1º ROUND` (−1,45), `LUTEM!` + sino (−0,70). **No `LUTEM!` ele sai dos destroços direto para 4 patas** (quadro `levanta_dos_destrocos`, 0,2 s) e fica em `de4` no pivô dele. Os destroços ficam no canto | sino de início |

### 2.2 Curta (2ª luta em diante): 1,2 s + o intro de sempre

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| C1 | 0,00–0,50 | ele **já está sentado nos destroços** no córner (a pilha pode crescer: 1 banco quebrado a mais por tentativa, até 3, `cenas-curtas.md`, opcional [ART]) | torcida |
| C2 | 0,50–1,20 | o letreiro do nome (o que o HUD mostra: `O INSCRITO Nº 12 / PROFISSÃO: URSO` até a 1ª vitória; depois `ARMANDO PARDO / PEGA O BANCO E SENTA`) | batida de tambor |
| → | 1,20 | intro de sempre; no `LUTEM!` ele vai a 4 patas, como na completa | sino |

**Nome no HUD e no letreiro:** anônimo até a 1ª vitória da linhagem, como o Visitante (10c1). **[DES/ROT] confirmar** (o design §6 só diz
"1ª vez / depois"; a recomendação é seguir o HUD, que a amostra já mostra como `O INSCRITO Nº 12`).

### 2.3 Pular
Clique, ESPAÇO ou ESC a partir de **0,3 s** de vinheta: corta para o estado final (ele sentado nos destroços, banco quebrado no canto) e entra o
`1º ROUND`. O intro de 1,5 s não é pulável (é o de toda luta). Pular não muda nada na luta (teste T9 do design).

---

## 3. A luta, quadro a quadro

### 3.0 Medidas da tela (urso v2)
O v2 aprovado mede **de 4 = 66 px, em pé = 118 px, patada = 100 px, arranhão = 66 px** (o design §12 ainda cita as do v1: 62/126/106/68;
**[PRG/ART] usar as do v2**). Quadro e pivô: os do manifest da folha final ([ART/PER]). O discípulo fica com ~64–72 px: de 4 o urso tem a altura
dele; em pé, quase o dobro. **Essa diferença de altura é o aviso.**

Relógio dos rounds (`fights.json`): `LUTEM!` de −0,70 a 0,15; `2º ROUND` de 5,33 a 6,23; `3º ROUND` de 10,67 a 11,57.

Linha do tempo base (design §3.2, ele começa aos 0,9 s; a outra semente começa aos 1,8 s):
`0,9 levanta · 1,9 PATADA · 1,9–2,9 aberto · 3,5 arranhão · 4,7 arranhão · 5,3 levanta · 6,3 PATADA · 7,9 · 9,1 · 9,7 levanta · 10,7 PATADA · …`

### 3.1 Guarda de 4 patas (o estado normal)

| Quadro | O que se vê | Som |
|---|---|---|
| G1 | `de4`: 3 quadros a 3 fps (ombros sobem e descem, cabeça balança 1 px). Corpo largo e baixo, cabeça na altura do peito do discípulo | respiração grave, só a cada ~2 s, baixa (−20 dB) |
| G2 — você acerta | `dano_de4` (1 quadro, 0,12 s): a cabeça recua, o pelo do ombro arrepia. Número de dano de sempre (branco) | o soco de sempre, com um "pof" de pelo por baixo (filtro, sem arquivo novo) |
| G3 — ele esquiva | `esquiva_de4` (1 quadro, 0,2 s): recua o corpo de 4. **Nunca levanta para esquivar** (U1). Sem contragolpe dele (N5) | o "fiu" de esquiva de sempre |
| G4 — trava (Mão rápida / Canela) | o golpe leve "afunda" no pelo: o número sai **cinza** e o aviso `opp_block` de sempre (texto do Roteirista), sujeito à régua (§4) | o soco abafado |

`GUARDA BAIXA` (`fight_urso_guard`) **não aparece na luta** (D1: de 4 não é guarda; um rótulo fixo seria mais um texto para ler).

### 3.2 EM PÉ! — o aviso (exatamente 1,0 s, `stand_s`)

**t = 0** é o início do aviso (T − 1,0, T = hora da patada). Só começa se o motor disse que ele está livre (design §3.2).

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| S1 | 0,00–0,15 | `levanta`: 1 quadro de transição (meio corpo, patas dianteiras saindo do chão) | **`bear_stand`**: grunhido grave curto + o tablado do ringue rangendo (~0,35 s). É o 2º canal do aviso: quem não olha, ouve |
| S2 | 0,15–0,85 | `em_pe` (118 px): de pé, boca aberta, patas dianteiras para a frente. 2 quadros a 4 fps (o peito enche e esvazia). **A sombra no chão estreita** (de largura de 4 para estreita de pé) | — |
| S3 | 0,00–0,70 (se a régua deixar) | o texto **EM PÉ!** (`fight_urso_stand`) sobe **acima da cabeça dele em pé** (y fixo na altura da cabeça em pé, para não pular de lugar), pelo caminho de sempre dos avisos (ícone 16x16 + texto, sobe 8 px, some em 0,7 s) | — |
| S4 | 0,85–1,00 | `arma`: a pata da frente vai para trás e para cima (1 quadro). É a antecipação: o golpe vem agora | — |
| — | 1,00 | **PATADA** (§3.3) | |

**Você acerta durante o aviso:** `dano_em_pe` (1 quadro, 0,12 s, ele balança **de pé**, não desce). Acertar não cancela a patada (só derrubar,
prender ou cobrir cancela, §3.6). Mostrar ele descendo aqui seria mentir.

### 3.3 A PATADA (o golpe pesado)

| Quadro | Tempo (desde T) | O que se vê | Som |
|---|---|---|---|
| P1 | 0,00–0,10 | `patada_a` (100 px): a pata desce em arco por cima, com o **arco de golpe** branco-azulado (o que está na amostra v2). Impacto em T | `bear_paw` (deslocamento de ar pesado) + o impacto |
| P2 — acertou | 0,00 | **crítico de sempre** (número grande de crítico, é o único caso de número grande além do crítico normal: a patada **é** crítico, `paw_crit`). Tremida de 2 px (a do crítico). O discípulo no quadro de dano de sempre | `hit_heavy` / `punch_crit` de sempre |
| P2 — Defensiva segurou o crítico | 0,00 | o discípulo em guarda fechada (pose de bloqueio de sempre); número **normal**, não de crítico (o `crit_guard` tirou o crítico). Tremida de 1 px | `block` de sempre |
| P2 — você esquivou (Contra-ataque) | 0,00 | o arco passa no vazio; o discípulo no quadro de esquiva de sempre. **0,5 s depois, o contragolpe** cai dentro da janela (número dourado, §3.5) | "fiu" + o soco de sempre |
| P3 | 0,10–0,20 | `patada_b`: o peso continua para a frente (pata no chão, corpo descendo). Começa a descida | — |

**Texto PATADA!** (`fight_urso_paw`): **não sai** quando o EM PÉ! saiu (estaria a 0,3 s do fim dele, a régua não deixa). Sai **só como reserva**:
quando o EM PÉ! foi calado pelo letreiro do round ou pela régua, e a régua deixa na hora T (§4). A patada já se explica sozinha: arco, número de
crítico, tremida.

### 3.4 Os 2 ARRANHÕES

| Quadro | Tempo (desde o arranhão) | O que se vê | Som |
|---|---|---|---|
| A1 | 0,00–0,08 | `arranha_a`: de 4, a cabeça baixa e o ombro avança (antecipação curta). **Continua de 4** (U2) | — |
| A2 | 0,08–0,25 | `arranha_b` (66 px): a pata da frente varre baixo, com **3 riscos de garra** creme (o da amostra v2) e linhas de velocidade atrás dele. Número pequeno (o dano é ×0,5), branco; crítico só se o sorteio der (raro, número de crítico de sempre) | `bear_scratch` (rasgo curto e seco, agudo, o oposto do `bear_paw`) |
| A3 | 0,25 | volta ao `de4` | — |

Intervalo entre eles: 1,6 s depois da patada, 1,2 s entre os dois (com Canela, mais longo; design §3.2). **Sem texto ARRANHÃO! na luta** (§4): o
arranhão é rápido, baixo e pequeno; a imagem e o som bastam, e o texto roubaria a vaga do EM PÉ! seguinte. O id `fight_urso_claw` fica para a
prévia e o Dossiê, se o Roteirista quiser.

### 3.5 Ele desce e fica ABERTO por 1 s (a hora de bater)

A janela vale de T a T + 1,0 (`open_s`), acertando a patada ou não.

| Quadro | Tempo (desde T) | O que se vê | Som |
|---|---|---|---|
| D1 | 0,10–0,20 | `desce`: as patas da frente batem no chão, poeirinha dos dois lados das patas | `bear_land` (baque grave, curto) |
| D2 | 0,20–1,00 | **`aberto`**: de 4, **cabeça baixa abaixo do ombro, boca aberta, língua de fora**, e um **bafo** (nuvenzinha branca de 3 quadros) saindo da boca a cada 0,4 s. 2 quadros a 4 fps. É a única pose de 4 com a cabeça baixa: lê como "cansado" de longe | `bear_breath` (bafo ofegante, 2 vezes) |
| D3 — seus acertos na janela | qualquer acerto seu em (T, T+1,0] | **número dourado** (cor nova `open`, ex. `Y2` com borda escura), tamanho normal +1 passo de "pop" (sobe 2 px a mais), e `dano_de4` dele com 1 quadro a mais de recuo. **Não** usa o tamanho de crítico (regra do Polimento 1: número grande só no crítico) | o soco de sempre com o grave reforçado (+2 dB) |
| D4 | 1,00 | `fecha`: a cabeça volta à altura normal (1 quadro, 0,1 s) e volta ao `de4`. Os números deixam de ser dourados no mesmo instante | — |

**Como o jogador percebe:** a luta é assistida (o clique só pula/acelera cenas), então "a hora de bater" é **ver** o seu lutador entrar na
janela: depois de toda patada, o urso de cabeça baixa ofegando e os seus números ficando dourados. A lição vai para a escolha de tática da
próxima luta (Contra-ataque: a esquiva vira golpe dourado; Agressivo: bate forte no aberto). A linha da prévia `opp_urso_fight_line`
("EM PÉ: A PATADA VEM. QUANDO DESCE, BATA") diz isso antes, e o motivo `down` diz depois (§5).

### 3.6 A patada que vira arranhão (ele não estava livre o aviso inteiro)

Regra do motor (N3): a patada só sai se ele ficou livre e em pé o aviso todo. Na tela, **nunca há EM PÉ seguido de nada**: o aviso começa e é
**interrompido à vista** por uma coisa que o jogador fez, e o arranhão sai no lugar.

| Caso | O que se vê | Quando sai o arranhão | Som |
|---|---|---|---|
| **Já não estava livre** quando o aviso começaria (no chão, preso, coberto) | **ele não levanta** (sem S1–S4, sem som, sem texto). O ataque sai na hora T como arranhão da posição em que está | em T | `bear_scratch` |
| **Derrubado no meio do aviso** (Por cima) | a queda de sempre do Por cima, com o urso indo de `em_pe` para **`chao`** (de costas, patas para cima, 2 quadros). As patas dianteiras, que estavam em `arma`, caem junto. Em T ele **arranha de baixo** (`chao_arranha`, riscos para cima) | em T | queda de sempre + `bear_scratch` |
| **Preso no clinch no meio do aviso** | o clinch de sempre; o urso vai para **`preso`** (de 4, cabeça presa debaixo do braço do discípulo; nunca em pé no clinch). Em T, **arranhão preso** (uma pata varre a perna, `preso_arranha`) | em T | `bear_scratch` abafado |
| **Coberto pelo pano no meio do aviso** (O LENÇOL) | o pano cai **sobre ele em pé** (silhueta alta, `sheet_cover_urso_alto`) e, no quadro seguinte (0,1 s), **a silhueta afunda para a de 4** (`sheet_cover_urso_baixo`): a patada morreu debaixo do pano. Ele não ataca coberto. No fim da cobertura o pano sai (0,2 s, 10c2 §2.4) e **o arranhão sai na hora**, de 4 | no fim da cobertura | `sheet_whoosh` + `bear_scratch` |
| **Finalização** (depois do 1º acerto seu com a pegada na metade) | a queda visual da 7a1: ele vai para `chao` e **fica no chão até o fim**. Nunca mais levanta: sem aviso, sem patada, só `chao_arranha` | nos horários de sempre | `bear_scratch` |

Nos 4 primeiros casos o texto EM PÉ!, se já tinha saído, **termina a vida normal** (não é cortado no meio: cortar texto pisca e confunde). Não
há texto de "cancelou": a queda, o clinch e o pano já são golpes que o jogador conhece e vê.

### 3.7 O K.O.

O K.O. de toda luta do dia, **primeiro e sozinho** (U5).

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| K1 | 0,00 | congelamento de sempre no golpe decisivo (número de sempre, dourado se caiu na janela) | o impacto |
| K2 | 0,00–0,50 | `ko_cai`: **de onde ele estiver** — de 4 ele tomba de lado; **em pé** (K.O. no meio do aviso) ele cai para trás, alto e lento (2 quadros), e **a patada não sai** | — |
| K3 | 0,50 | `ko_chao`: deitado de lado, patas soltas, olhos em X fechados (sério, sem estrelinha cômica), poeira e tremida de 2 px. Letreiro **K.O.** de sempre no meio | queda grave + gongo final + torcida de pé |
| K4 | 0,50–fim | a pose de vitória de sempre do discípulo; o corpo do urso fica no chão à vista até a janela de fim | — |

Vitória por pontos (`TEMPO!`): o fim de sempre; o urso fica `de4` com o `aberto` (ofegando), sem levantar.

---

## 4. A régua de avisos de texto

Avisos de texto desta luta: **EM PÉ!** (sempre o principal), **PATADA!** (só reserva), o aviso de trava `opp_block` (Mão rápida e Canela) e, no
LENÇOL, **DEBAIXO DO PANO!**. `PLANO B!` sai na entrada, antes de t = 0 ([PRG] conferir que termina antes de 0,15 s).

| Regra | Valor |
|---|---|
| Um aviso de texto por vez | sempre |
| Espaço entre avisos | **≥ 1,2 s entre o fim de um e o começo do próximo** (vida do aviso 0,7 s → começo a começo ≥ 1,9 s), igual à 10c2 §4 |
| Letreiro do round na tela (`LUTEM!`, `2º ROUND`, `3º ROUND`, `TEMPO!`, K.O.) | **nenhum aviso aparece com ele em tela.** O aviso **espera** o letreiro sair se ainda sobrarem ≥ 0,5 s do aviso dele; senão é **descartado** |
| Reserva para o EM PÉ! | como os horários de `bear.stands` já vêm prontos, um aviso de prioridade menor (trava, DEBAIXO DO PANO!) **só sai se o próximo EM PÉ! ainda couber depois dele** (começa ≥ 1,9 s depois). Se não couber, o menor é descartado |
| PATADA! (reserva) | só se o EM PÉ! daquela patada **não saiu** e a régua e o letreiro deixam em T |
| Prioridade | EM PÉ! > PATADA! (reserva) > DEBAIXO DO PANO! > trava > PLANO B!. O perdedor é **descartado**, nunca entra na fila |
| Sem texto | arranhão, janela aberta, guarda de 4, patada perdida |

**Os 2 casos que vão acontecer sempre** (são horários de luta comum, não raros):
- **Começo aos 0,9 s:** a 2ª subida é aos 5,3 e o `2º ROUND` fica de 5,33 a 6,23. O EM PÉ! não cabe (sobrariam 0,07 s): **sem texto**, mas a pose
  e o `bear_stand` tocam aos 5,3 normalmente. Aos 6,3 o letreiro já saiu: sai **PATADA!** de reserva. Na 3ª, a patada aos 10,7 cai **dentro** do
  `3º ROUND` (10,67–11,57): sem EM PÉ! e sem PATADA!; só imagem e som.
- **Começo aos 1,8 s:** a 3ª subida (10,6) e a patada (11,6) caem coladas no `3º ROUND`: sem EM PÉ!; PATADA! de reserva aos 11,6. O letreiro
  saiu aos 11,57 e não é aviso, então não pede 1,2 s de folga: basta ele não estar em tela. **[UI] conferir na captura Q12** se 0,03 s de
  diferença lê como "um depois do outro"; se não ler, a reserva também exige ≥ 0,3 s depois do letreiro (e aí essa patada fica sem texto).

Por isso a regra U3: **o aviso que importa é a pose e o som**; o texto é ajuda da 1ª vez. A 1ª subida (0,9 ou 1,8 s) sempre tem o texto, então a
palavra EM PÉ! aparece em 100% das lutas.

**Posição:** EM PÉ! e PATADA! sobem de cima da cabeça dele **em pé** (y fixo); o `[UI]` confere com a `alinhamento-ui` que não encostam no HUD de
cima nem no letreiro do round (que fica no meio), com o urso em pé de 118 px no pivô.

---

## 5. A derrota: por que você perdeu, numa linha

| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| X1 | 0,00 | o fim de sempre: K.O. do discípulo (congela, cai, letreiro de derrota de sempre) ou `TEMPO!` | gongo final |
| X2 | 0,00–0,80 depois do letreiro | o urso **volta de 4 ao canto e senta nos destroços** (`anda_de4` + `sentado_destrocos`). Nenhum rugido, nenhuma pose em pé: ele é sério, a piada é ele voltar para o banco quebrado | passos pesados |
| X3 | 0,80 | a janela de fim de sempre (`janela_fim.gd`): **a 1ª linha debaixo de DERROTA é o motivo** (abaixo) e a dica embaixo | — |

| Motivo (design §4, a 1ª que valer) | Linha [ROT] | O que o jogador viu na luta que confirma |
|---|---|---|
| `fur` (jeito travado, sem plano B) | O PELO GROSSO SEGUROU O GOLPE LEVE | números cinza e o aviso de trava |
| `paw` (patadas ≥ 50% do dano) | A PATADA PEGOU: ELE AVISOU EM PÉ | os números de crítico nas patadas |
| `down` (≥ 1 patada, nenhum acerto seu na janela) | ELE DESCEU E VOCÊ NÃO BATEU | nenhum número dourado na luta |
| `claws` (o resto) | OS ARRANHÕES SOMARAM MAIS QUE A PATADA | muitos números pequenos |

Dica: `tip_opp_adv_urso` (lista de 2), a de sempre. Sem fala do urso; sem cena extra. A derrota é fim de campanha (regra das ligas).
X2 pode ser pulado com o mesmo clique que já pula o pós-luta (a partir de 0,3 s).

---

## 6. O prêmio e o urso treinando no templo

### 6.1 Vitória
| Quadro | Tempo | O que se vê |
|---|---|---|
| W1 | depois do K.O. (§3.7) | a janela de prêmio de sempre: título **URSO VENCIDO** (`secret_urso_prize_title`), linha **NOCAUTE REGULAR. BANCO IRREGULAR.** (`secret_urso_prize_line`), $ 800.000 e 1.300 de fama, ícone do troféu **PERNA DE BANCO DOURADA** (`urso_claw` no design; o nome em tela é `trophy_urso_name`). Raro (desafio da Defensiva): **PERNA DE BANCO ASSINADA** + o aviso do raro |
| W2 | ao fechar | 1ª vitória da linhagem: marco da escola `secret_urso_menu_mark`; manchete `press_title_urso` no lugar de sempre das manchetes. A escada termina (CAMPANHA COMPLETA, como depois do Bento). **Nada anuncia outro lutador** |

### 6.2 A volta ao templo (1ª vez com ele lá)
| Quadro | Tempo | O que se vê | Som |
|---|---|---|---|
| T1 | 0,00 | a sala do templo de sempre. O **envelope não está mais** na mala (D2). O urso **já está** no `temple_bear_partner_spot` (canto longe do saco, dos botões, do HUD, do caixote e do Osmar), **segurando o tronco** | — |
| T2 | sempre | loop `tronco` (4 quadros a 4 fps: empurra o tronco, solta, empurra). Ele pode ficar em pé aqui (é o templo, não a luta) | um baque baixo de madeira a cada ciclo, a −22 dB (som de fundo, não chama atenção) |
| T3 | a cada crítico do clique | **1 gesto curto** (`reage`, 2 quadros, 0,4 s): vira a cabeça para o saco e volta. No máximo 1 vez a cada 1,5 s (os críticos em série não viram tique) | nenhum |
| Hover | — | `temple_obj_urso_hover` (ARMANDO TREINA NO CANTO. NINGUÉM PEDIU.). Não pega clique |

Sem fala nova do Osmar (o escopo dá 1 fala à fase, já usada no convite). Em toda chegada ao templo das campanhas seguintes ele está lá, no
mesmo canto, desde o 1º quadro. Antes da 1ª vitória, o canto está vazio.

---

## 7. Resumo dos tempos

| Momento | Duração | Pulável? | Para o jogo? |
|---|---|---|---|
| Convite (brilho + fala) | ≈ 6,1 s, 1 vez na linhagem | sim (passivo) | não |
| Entrada completa | 3,6 s + intro 1,5 s | sim (após 0,3 s) | só antes do relógio |
| Entrada curta | 1,2 s + intro 1,5 s | sim | só antes do relógio |
| Aviso EM PÉ | 1,0 s | — | não |
| Patada + descida | 0,2 s | — | não |
| Janela aberta | 1,0 s (de T) | — | não |
| Arranhão | 0,25 s | — | não |
| Derrota: urso volta ao banco | 0,8 s | sim | não |
| Urso no templo | loop | — | não |

---

## 8. Pedidos

### 8.1 Artista de Personagens [PER] (skill `padrao-personagem`, acabamento do v2)
Já na amostra v2: `de4`, `em_pe`, `patada`, `arranha` (1 quadro cada). Pedido (todos com o mesmo pivô de base, calção vermelho visível):

| Pose | Quadros | Uso |
|---|---|---|
| `de4` | 3 (respira) | guarda |
| `anda_de4` | 4 | entrada, derrota |
| `levanta` | 1 | S1 |
| `em_pe` | 2 (peito enche/esvazia) | S2 |
| `arma` | 1 | S4 (pata para trás) |
| `patada_a`, `patada_b` | 2 | P1, P3 (a v2 vira `patada_a`) |
| `desce` | 1 | D1 |
| `aberto` | 2 (cabeça baixa, língua, boca aberta) + bafo 3 quadros (efeito separado) | D2 — **a pose que mais importa depois do em pé** |
| `fecha` | 1 (pode ser o `de4` com cabeça subindo) | D4 |
| `arranha_a`, `arranha_b` | 2 | A1, A2 (a v2 vira `arranha_b`) |
| `dano_de4`, `dano_em_pe` | 1 + 1 | levou golpe (o em pé **não desce**) |
| `esquiva_de4` | 1 | esquiva (nunca em pé) |
| `chao`, `chao_arranha` | 2 + 1 | Por cima, Finalização |
| `preso`, `preso_arranha` | 1 + 1 | Clinch (de 4, cabeça presa) |
| `ko_cai` (de 4 e de pé), `ko_chao` | 2 + 2 + 1 | K.O. |
| `sentado_banco`, `sentado_destrocos`, `levanta_dos_destrocos` | 1 + 2 (piscada) + 1 | entrada, derrota |
| `tronco`, `reage` | 4 + 2 | templo |

Conferir também no manifest: quadro e pivô da folha final; a altura em pé é a mesma em todos os quadros `em_pe`/`arma` (o y do EM PÉ! é fixo).

### 8.2 Diretor de Arte [ART]
- Hangar: **banco do córner** (inteiro, `banco_quebra_a/b`, destroços; opcional pilha de 1–3), na direita, dentro das cordas, atrás do pivô do urso.
  A mesa do juiz (já na amostra) com espaço para a linha pequena do E4. O fundo não pode ter nada piscando durante a luta (U6); o letreiro
  "TORNEIO DO NÃO CONSTA" e o dirigível ficam acima da cabeça dele em pé (118 px) sem encostar.
- Templo: **envelope** na alça da mala (nas variantes por hora, `temple_obj_suitcase_<hora>`), com 1 px de brilho para V2.
- Pano do LENÇOL para o urso: `sheet_cover_urso_alto` (em pé) e `sheet_cover_urso_baixo` (de 4, largo), os 6 quadros da 10c2 em cada um; o
  genérico G não serve (a silhueta de 4 é larga, não alta).
- Efeitos: arco da patada, riscos do arranhão, bafo (3 quadros), poeira do `desce`, cor `open` do número dourado (com a `alinhamento-ui`).
- Ícone 16x16 do aviso EM PÉ! (a silhueta em pé) e o troféu **perna de banco** (comum e assinada).

### 8.3 Roteirista [ROT]
Nada novo obrigatório. Confirmar: (1) o nome do letreiro fica anônimo até a 1ª vitória (como o Visitante); (2) `fight_urso_claw` e
`fight_urso_guard` não aparecem na luta (podem ir para a prévia/Dossiê); (3) `trophy_urso_name` vs id `urso_claw` do design (só o id muda).

### 8.4 Sons [PRG, `tools/sfx`, gerados por código, originais, semente fixa, depois dos existentes]
| Som | O que é | Obrigatório |
|---|---|---|
| `bear_stand` | grunhido grave (~70 Hz, a família da voz do `linguagem.md`) + rangido do tablado, ~0,35 s | **sim** (canal 2 do aviso) |
| `bear_paw` | ar deslocado pesado, ~0,2 s | sim |
| `bear_scratch` | rasgo seco e agudo, ~0,12 s | sim |
| `bear_land` | baque grave curto | sim |
| `bear_breath` | bafo ofegante, ~0,25 s | sim |
| `bench_creak`, `bench_break` | madeira rangendo; estalo | sim (vinheta) |
| `crowd_cough`, `paper_open` | só se não houver equivalente para reusar | não |

### 8.5 Programador [PRG] e UI/UX [UI]
- **Tela da luta lê o motor, não decide nada:** poses pelos `bear.moves`, `bear.stands`, `bear.paws` e `posture` dos eventos; a janela pinta os
  números dourados em (T, T+`open_s`]. Mesma semente, mesmo resultado com e sem vinheta.
- **Tempos da tela como dados** (no `league_secret.json`, junto do `moment` do urso; nada "na mão"):
  `bear_screen {rise_s 0.15, arm_s 0.15, paw_hit_s 0.10, land_s 0.10, close_s 0.10, scratch_wind_s 0.08, scratch_s 0.17, idle_fps 3,
  stand_fps 4, open_fps 4, breath_every_s 0.4, open_color "Y2"}` e
  `moment {full: [{t 0.0, walk_in}, {t 1.0, sit}, {t 1.6, break}, {t 2.0, sit_still, judge_line "secret_urso_bench_line"}, {t 2.8, name}],
  full_s 3.6, short_s 1.2, skip_after_s 0.3, debris_stack_max 3}`.
- A régua de avisos (§4) com a reserva do EM PÉ! e a espera/descarte pelo letreiro do round; o mesmo `_aviso_t` do pano e do Visitante.
- Convite: brilho V2 só na 1ª vez; a fala pela vaga livre (`tick_fala`); o papel como janela com a `alinhamento-ui`.
- `ui_audit` (estados novos): templo com/sem envelope, com/sem urso; papel aberto; luta com urso `de4`, `em_pe` + EM PÉ!, `patada`, `aberto` +
  número dourado, `arranha`, `chao`, `preso`, pano alto e baixo; letreiro do nome anônimo e com nome; janela de fim com cada um dos 4 motivos.

### 8.6 Designer [DES]
Nada pendente para a tela. Só confirmar a troca do nome (anônimo até a 1ª vitória) e que a patada sempre leva o tratamento de crítico na tela
quando o `crit_guard` não a segurou.

---

## 9. Capturas que o QA deve conferir (a luta **em movimento**)

Gravar quadros a 30 fps (`--position 1950,40 --max-fps 30`, save de teste próprio). Para cada linha, a pergunta-régua: **"dá para dizer o que o
urso vai fazer 1 s antes?"**

| # | O que capturar | O que tem que estar certo |
|---|---|---|
| Q1 | chegada ao templo com o Bento vencido (save de teste no ponto certo) | envelope e "PRÓXIMA LUTA SECRETA: 14 DIAS" **no mesmo quadro** da chegada |
| Q2 | a fala do convite (1ª vez) e uma 2ª chegada (outra campanha) | fala ≤ 15 s, voz por letra; na 2ª, envelope sem brilho e sem fala |
| Q3 | papel do envelope aberto | 6 linhas inteiras, dia igual ao do calendário; `ui_audit` 0 |
| Q4 | save no ponto errado (complexo antes do Bento; templo de campanha passada) | nenhum envelope, nenhuma data nova |
| Q5 | entrada completa, quadro a quadro (E1–E5) e o `LUTEM!` | banco quebra; ele vai **de 4** no sino (nunca em pé); destroços no canto, sem tocar o pivô |
| Q6 | entrada curta e entrada pulada | ≤ 1,5 s; pular cai no `1º ROUND`; mesma semente = mesmo resultado (comparar `t_end` e vencedor) |
| Q7 | 1ª subida (0,9 s e outra semente com 1,8 s): S1, S2 com EM PÉ!, S4 | dobro da altura; texto acima da cabeça, dentro da tela, longe do HUD; o som toca |
| Q8 | patada: acertando (Agressivo), segurada (Defensiva), esquivada (Contra-ataque) | número de crítico / normal / esquiva + contragolpe dourado 0,5 s depois |
| Q9 | descida e janela (D1–D4) | cabeça baixa + bafo; **todo** número seu de T a T+1 dourado; nenhum dourado fora |
| Q10 | os 2 arranhões | sempre de 4, riscos baixos, sem texto |
| Q11 | 2ª subida colada no `2º ROUND` (semente de 0,9 s) | sem EM PÉ! por cima do letreiro; pose e som presentes; PATADA! de reserva aos 6,3 |
| Q12 | 3ª patada dentro do `3º ROUND` | **nenhum texto** com o letreiro; a pose em pé lê sozinha |
| Q13 | log de avisos da luta inteira (3 sementes por tática) | nunca 2 textos juntos; ≥ 1,2 s entre o fim de um e o começo do próximo |
| Q14 | patada perdida: Por cima (derruba no aviso), Clinch (prende no aviso), O LENÇOL (cobre em pé), Finalização (no chão) | o urso **nunca** em pé no chão/clinch; pano alto afunda para baixo; o arranhão sai em T ou no fim do pano; nenhuma patada depois de cancelada |
| Q15 | Mão rápida e Canela | números cinza + aviso de trava, respeitando a reserva do EM PÉ! |
| Q16 | K.O. de 4 e K.O. no meio do aviso | cai à vista, letreiro só com o corpo no chão, a patada não sai |
| Q17 | vitória por pontos | `TEMPO!`, urso ofegando de 4 |
| Q18 | as 4 derrotas (`fur`, `paw`, `down`, `claws`) | o urso volta ao banco; a linha do motivo é a 1ª da janela e combina com o que se viu |
| Q19 | prêmio (comum e raro) | título, linha, troféu, valores; nada anuncia o 2º lutador |
| Q20 | volta ao templo depois da 1ª vitória, e uma campanha seguinte | urso no canto desde o 1º quadro, envelope sumido; não cobre saco, botão, HUD nem texto; reage ao crítico no máximo 1 vez a cada 1,5 s; `foto.gd` igual com e sem ele |

Pergunta ao dono depois do teste: **"deu para entender o urso na 1ª luta?"**
