# Fase 10b — Gato Preto mundial: o chefe CORNÉLIO, 2 fases (design)

Designer de Jogo, 2026-12-10. Branch `fase-10b`. Escolha do dono: **proposta A, Cornélio** ("caralhooo gostei mt dos dois"; o Visitante fica
guardado para uma luta futura e não entra aqui). Base: `fase10b-propostas.md` (A), `fase10-escopo.md` (§4.2, critérios 1–6 e 20), `fase10a-design.md`
(§1, §5, §9, §13 B3), `fase10a-revisao.md` (o que a 10b herda, R5), `docs/codigo/mapa.md`, amostras aprovadas `docs/arte/mockups/fase10b_personagens.png`
e `fase10b_cenas.png`.
Simulador: `tools/sim/fase10b_sim.py` (novo; roda em cima do `fase10a_sim.py`, **só acrescenta**). Dados: `data/ronda.json → nights.world.fighters[2]`
(`night_w3`, ainda `hidden: true`: o jogo de hoje não muda até o Programador ligar) e a opção de estilo `world_lua_torta` em `data/disciples.json`.
Casos: `tests/data/fase10b_casos.json` (378). **[ROT]** = texto do Roteirista; **[ART]** = Diretor de Arte / Artista.

## 0. A ideia em uma frase
O 3º degrau da chave mundial é **uma luta só em 2 fases**: primeiro o **Magno "com tudo"** (casaca dourada); quando ele cai, o **coelho da cadeira se
levanta pela 1ª vez**, guarda o Magno na cartola, **a lona do circo sobe e a Lua Torta acende**, e o vulto luta com o **Cornélio** com a vida que
sobrou. **1 semente decide as 2 fases**, a prévia mostra **1 número**, perder em qualquer fase é a mesma derrota pequena.

## 1. Regras fixas (as da chave mundial da 10a; o que muda está em negrito)
| Regra | No chefe |
|---|---|
| Opcional, relógio parado, 1 capuz = 1 noite, `_rng_ronda`, atributos crus, plano B vale, gravação única no LUTAR | iguais à 10a |
| Onde | só complexo e templo (`nights.world.locations`); calibrado para o **templo avançado** (no complexo a prévia dá 0%) |
| Destrave | `night_w2` vencido (degrau 3 da chave; o "???" vira o cartão do chefe) |
| **Luta** | **2 fases na mesma luta**, 1 semente, 1 resultado (§3, §4) |
| Perder | **na fase 1 ou na fase 2 = a mesma derrota**: gasta o capuz, REVANCHE, 1 pista do Capivarão (até 2). Não volta degrau; não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Lenda da noite | a da briga: 1 a 4 (não muda) |
| Capuz no complexo/templo | volta enquanto o chefe estiver por vencer ou com o desafio pendente (`chave_mundial_tem_noite`, regra da 10a). Fechado tudo, some até a 10c |

## 2. As 2 fases (o que o jogador vê, em ordem)
| Momento | Relógio | O que acontece | Muda a luta? |
|---|---|---|---|
| Entrada | parado | letreiro `night_w3_entrance`; **o lençol do Magno** (a entrada B3 da 10a, `sheet_s` 1,0 / 0,6) com o Magno de **casaca dourada**; o coelho sentado na cadeira do meio, de braços cruzados | não |
| **Fase 1** | anda | o Magno "com tudo": passiva `adv_sumico` e sinais da 10a (cartola treme 1 s antes, truque de abertura no 1º ataque dele, 1 a cada 3, esquiva = sumiço, SUMIU!) | é a luta |
| Derrota na fase 1 | parado | o coelho **se levanta, olha, e senta de novo** com a carta `ainda não.` (`night_w3_card_not_yet`) | não |
| **Virada** | parado | o Magno cai → o coelho se levanta pela 1ª vez, pega a cartola, **o Magno é sugado para dentro** (amostra A3), puxa a corda: **a lona inteira sobe** e vai embora, aparece o céu e a **Lua Torta acende** no cacho de balões do caminhão (cenas A2/A3). `turn_s` 5,0 na 1ª vez, 2,0 depois, pulável | não |
| Carta (toda fase 2) | parado | ainda com o relógio parado, o coelho tira da cartola **a carta com o desenho do golpe principal do vulto** e mostra à plateia; carta `agora é a minha vez.` (`card_s` 1,2 / 0,6) | não |
| **Fase 2** | anda | o Cornélio, passiva **JÁ VI ISSO** (§5); a barra de vida do vulto **começa onde a fase 1 deixou** (D1); barra nova do coelho; arena = o mesmo picadeiro **sem a lona** (cena A3) | é a luta |
| Vitória do vulto | parado | a Lua Torta se apaga, o coelho tira da cartola **a lua de verdade** e devolve ao céu, aplaude devagar (carta `bravo.`), tira o Magno zonzo da cartola e os dois saem | não |
| Derrota na fase 2 | parado | o coelho guarda a carta, faz uma reverência curta e volta a sentar (carta `night_w3_card_lose`) | não |

## 3. Vida entre as fases (D1) — **recomendo: a vida continua**
### 3.1 As duas opções, medidas (ponto de calibre: vetor do Bento ×30 ≈ 50T, melhor tática, 200 sementes, 0 pistas, mesmos 2 lutadores)
| Combinação | **A. Vida continua** (total) | B. Vida cheia na fase 2 (total = honesto) | Vida do vulto ao fim da fase 1 |
|---|---|---|---|
| Boxe Mão rápida | **35%** | 55% | 85% |
| Boxe Contragolpista | **38%** | 57% | 79% |
| JJ Finalização | **40%** | 82% | 74% |
| JJ Por cima | **34%** | 77% | 74% |
| MT Canela | **31%** | 84% | 65% |
| MT Clinch | **38%** | 62% | 85% |
| **Mediana (faixa)** | **38% (31–40)** | 77% (55–84) | 74% (65–85) |
- **Com a vida continuando, o Magno pesa:** ele vence 0 lutas no ponto de calibre, mas tira **15–35% da vida**, e isso derruba o total de ~77% para
  ~38%. É o "Dark Souls" da proposta: o que você gastou no Magno conta.
- **Com a vida cheia, a fase 1 vira enfeite:** a 50T o Magno nunca vence e nada que acontece nele muda o resultado. Para voltar a 30–50% o coelho
  teria que subir para ~49T e a faixa abre (30–72%: com 49T, Clinch 30% e Canela 72%), porque a leitura por jeito (§5.2) foi igualada contando com a
  vida que cada arte perde no Magno. Teria que ser medida de novo.

### 3.2 Custo no motor (o que a vida que continua pede)
| Onde | Mudança | Risco |
|---|---|---|
| `scripts/luta.gd`, nos 6 laços (`_rodar_base`, `_rodar_arte`, `_rodar_shin`, `_rodar_contra`, `_rodar_cima`, `_rodar_clinch`) | **1 linha em cada**: `var vida := [vmax[0] * float(cen.get("life0", 1.0)), vmax[1]]` | nenhuma luta de hoje põe `life0` no cenário: `x * 1.0` é exato → **resultado idêntico**. Prova: `foto.gd` igual à main + `run_tests` |
| `rodar()` | nada: o `cen.duplicate()` do 8a1 já leva a chave `life0` | — |
| sorteio que continua | nada no `Luta`: `preparar()` e `rodar(cen, rng, ...)` já são públicos; quem roda as 2 fases passa **o mesmo `RandomNumberGenerator`** às duas | — |
| prévia | 200 sementes × até 2 fases = até **400 lutas** (o dobro); já roda em segundo plano | tempo de prévia ×2 |
| tela | barra do vulto começa parcial na fase 2; 2 barras do adversário (Magno e coelho); eventos em 2 blocos | UI/UX |
- **Efeito colateral (medido, honesto):** as portas de K.O. que pedem "estar na frente" (`need_ahead`, a "porta" da Mão rápida, Canela, Finalização) comparam
  vida em %, então o vulto que começa a fase 2 com 65% demora mais a abrir a porta. Isso já está no simulador (ele roda os mesmos laços com
  `life0`) e na prévia (que usa o mesmo motor): **é honesto**, só deixa o Magno mais importante.
- **Plano B honesto (opção B):** a fase 2 começa com a vida cheia (`between.carry_life: false`) e **nenhuma linha do motor muda** (só o `rng` que
  continua). A chance continua sendo medida nas mesmas sementes (não é "fase 1 × fase 2" calculado à parte: é a luta inteira, então é exata).
  Usar **só se a foto não fechar** com o `life0`; aí os números do §6 são refeitos (coelho ~49T e leitura igualada de novo).
- **Risco que fica com a opção A:** a vida que sobra do Magno muda de luta para luta (média de 65–85% conforme a arte). A
  prévia já conta isso; o jogador vê "A VIDA QUE SOBRAR DO MAGNO VAI PARA A FASE 2" (`world_boss_carry_line`) para não ser pego de surpresa.

### 3.3 Alavanca: respiro na virada (`between.heal`)
`life0 = min(1, vida ao fim da fase 1 + heal)`. Medido: **heal 0 → 38%** (31–40); **heal 0,15 → 56%** (50–59) no ponto de calibre. Fica **0**; se o
dono achar o chefe duro, é o 1º botão (não mexe em nada mais).

## 4. Semente e prévia honesta (D8)
- **1 semente, a luta inteira:** no LUTAR, `s = _rng_ronda` (como a 10a). `rng.seed = s`; fase 1 = `motor1.rodar(cen1, rng)`; se o vulto venceu,
  fase 2 = `motor2.rodar(cen2, rng)` **com o mesmo `rng`** (o sorteio da fase 2 continua o da fase 1). Tudo é decidido e gravado **numa gravação
  só** (fechar no meio não muda nada).
- **Motor de cada fase:** `motor_para(adv, tática, jog)` de cada fase, escolhido **antes da luta com a vida cheia** (regra 9a): o Magno trava os 6
  jeitos (plano B nunca); o coelho só lê o principal (plano B entra se a chance dele for maior).
- **Prévia = a mesma conta:** para cada tática, sementes 1..200, a luta inteira (fase 1 e, se venceu, fase 2 com `life0`). Mostra **1 número: a
  chance de vencer as 2 fases** + a linha **"2 FASES"** (`world_boss_two_phases`).
  - Antes de o jogador ver o coelho (`phase2_seen` falso): embaixo, pequeno, `FASE 2: ???` (`world_boss_phase2_hidden`). O número **já conta a
    fase 2** (honesto) e a surpresa fica.
  - Depois de ver: a linha pequena vira `FASE 1: x% · FASE 2: y%` (`world_boss_phase_line`), com x = vitórias na fase 1 / 200 e y = vitórias nas 2 /
    vitórias na fase 1 (condicional). O número grande continua sendo o total.
- **Desafio na prévia:** a chance de vencer com ≥ 40% da vida no fim, nas mesmas sementes (`cond`), como o resto da noite.
- **Honesta (medido, Bento ×30, 1.000 lutas com sementes novas):** diferença de −1,8 a +5,2 pontos nas 6 (Por cima +5,2 e Clinch +5,0 são ruído
  de 200 sementes; o critério é ±5, o QA confere no motor real com 1.000).

## 5. As passivas aparecem em coisas que toda luta tem (lição do B3)
### 5.1 Fase 1: o Magno
- **Passiva:** a `adv_sumico` da 10a, inteira (`phase1.passive_from: "night_w1"`), **sem pistas** (as pistas do chefe são do coelho).
- **Visível em 100% das lutas:** o **lençol na entrada** (relógio parado) e a casaca dourada.
- **No 1º ataque dele:** o truque de abertura (cartola treme 1 s antes, some, reaparece, SUMIU!). Medido: em **96–100%** das lutas no ponto de
  calibre ele ataca antes de cair.
- **Novo (R5):** se a fase 1 acaba **antes do 1º ataque dele** (jogador muito forte), o golpe que derruba o Magno **acerta fumaça**: ele some na
  queda e reaparece caído (o mesmo "sumiço" de sempre, só tela). Assim o truque aparece em **100%** das fases 1.

### 5.2 Fase 2: o Cornélio, "JÁ VI ISSO" (`adv_ja_vi`)
- **Conta:** a **leitura do Bento sem a guarda**: `locks = {tipo da SUA passiva: read[tipo]}`. O jeito do plano B fica sem entrada, então **o plano B
  escapa** (regra 9a, `usa_b`). Sem arte: nada (o coelho não tem o que ler).
- **A leitura trava o acabamento e, em 4 jeitos, também o dano da passiva** (o 9a1 já faz a trava valer na passiva inteira). Os valores foram
  **igualados** para o total ficar 31–40% nas 6 combinações (com a leitura igual para todos, a faixa ia de 32% a 87%):

| Jeito (tipo) | Campos lidos (× valor) | Leitura |
|---|---|---|
| Boxe Mão rápida (`fast_hands`) | `ko_per_streak` 0,25, `ko_cap` 0,25, `damage_mult` 0,58 | "já vi o seu jab": o embalo não derruba e o soco chega fraco |
| Boxe Contragolpista (`counter_punch`) | `ko_per_charge` 0,25, `ko_cap` 0,25, `damage_mult` 0,66 | |
| JJ Finalização (`submission`) | `sub_base` 0,5, `sub_cap` 0,5 | |
| JJ Por cima (`top_control`) | `td_base` 0,25, `td_cap` 0,25, `damage_mult` 0,92 | |
| MT Canela (`shin`) | `spin_ko` 0,5 | |
| MT Clinch (`thai_clinch`) | `clinch_base` 0,25, `clinch_cap` 0,25, `damage_mult` 0,76 | |

- **Visível em 100% das fases 2 (e todo vencedor passa pela fase 2):**
  1. **A carta na entrada da fase 2** (relógio parado): o desenho do golpe principal do vulto (o ícone da arte que o jogador usa). Com plano B
     escolhido para a fase 2, o coelho **vira a carta e ela mostra o golpe do plano B riscado**: `ESSA EU NÃO VI` (`world_ja_vi_plan_b`).
  2. **O 1º golpe do vulto na fase 2** (acerto, crítico ou esquiva do coelho: todo jogador ataca; medido **100%** das fases 2 em todos os tamanhos)
     mostra a carta erguida e o sinal **JÁ VI!** (`signal.first_hit_card`). Depois, **1 a cada 3** golpes do vulto (`card_every`) e **todo acerto
     que a leitura segurou** (`opp_block`, o mesmo caminho do SUMIU!/ATRAVESSOU).
  3. O resultado já está decidido; tudo isso é só tela (mesma semente, mesmo resultado).
- **Sem relógio na tela e nenhum gatilho "só se a luta passar de X s".**

### 5.3 R5 da 10a resolvido: quem é muito forte não pula o truque
| Tamanho do vulto (Bento ×) | ~soma | Total | Fase 1 dura (med) | Magno ataca antes de cair | Fase 2 dura (med) | Fases 2 com golpe do vulto |
|---|---|---|---|---|---|---|
| ×30 (calibre) | 50T | 31–40% | 2,7–8,6 s | 96–100% | 5,5–15,3 s | 100% |
| ×40 | 67T | 100% | 2,7–6,3 s | 90–100% | 4,5–12,2 s | 100% |
| ×60 | 101T | 100% | 0,9–3,1 s | 8–68% | 2,7–5,4 s | 100% |
| ×100 | 168T | 100% | 0,9 s | 2% | 2,1–3,1 s | 100% |
- O muito forte pula o **ataque** do Magno (2% a ×100), mas vê o **lençol** (100%), o **sumiço na queda** (§5.1) e, **sempre**, a virada, a lona, a
  Lua Torta, a carta e o JÁ VI! do 1º golpe. O Magno rápido **só adianta o coelho**.

## 6. Números (simulador)
Comandos (Python do Blender, `-I`): `fase10b_sim.py ident sonda planob ver honesta exportar`. Alavancas: `SIM_10B_FAT`, `SIM_10B_SOMA1/2`,
`SIM_10B_FORMA2`, `SIM_10B_READ`/`SIM_10B_READT`, `SIM_10B_HEAL`, `SIM_10B_CUT`, `SIM_10B_MINLIFE`, `SIM_10B_MODOS`, `SIM_10B_PIS`.
**`ident`:** os 6 laços com `life0` e `rng` que continua = os de antes em 280 lutas exatas (0 diferentes).

### 6.1 Os 2 lutadores (D3)
| Fase | id | Nome [ROT] | Perfil | Força | Agilidade | Resistência | Soma | Passiva |
|---|---|---|---|---|---|---|---|---|
| 1 | `night_w3_p1` | MAGNO SUMIÇO "COM TUDO" (casaca dourada) | RÁPIDO (0,3/0,5/0,2) | 10,5T | 17,5T | 7T | **35T** | `adv_sumico` (a do `night_w1`) |
| 2 | `night_w3` | CORNÉLIO / O COELHO DA LUA TORTA / O DA CARTOLA DE VERDADE | FORTE (0,38/0,28/0,34; "peito de barril, coxa de salto") | 17,7T | 13T | 15,8T | **46,5T** | `adv_ja_vi` |
- **Onde fica:** o Nonato é o vilão da noite **mediana** do templo (~16,5T); o chefe é do **templo avançado**. Pelas noites da 10a (templo: p10 2,8T,
  mediana 16,5T, p90 132T), ~50T é por volta do **p70** das noites do templo: o jogador chega lá ficando mais tempo no templo.

### 6.2 Prévia por tamanho (vida continua, 0 pistas, melhor tática; célula = total)
| Combinação | ×20 (34T) | ×25 (42T) | **×30 (50T)** | ×35 (59T) | ×40 (67T) |
|---|---|---|---|---|---|
| Boxe Mão rápida | 0% | 0% | **35%** | 92% | 100% |
| Boxe Contragolpista | 0% | 2% | **38%** | 90% | 100% |
| JJ Finalização | 0% | 9% | **40%** | 96% | 100% |
| JJ Por cima | 0% | 6% | **34%** | 96% | 100% |
| MT Canela | 0% | 0% | **31%** | 98% | 100% |
| MT Clinch | 0% | 2% | **38%** | 89% | 100% |
| **Mediana** | 0% | 2% | **38%** | 96% | 100% |
| Fase 1 (Magno) | 52–88% | 96–100% | 100% | 100% | 100% |
- **Critério 4 (chefe 30–50%) cumprido** no ponto de calibre: **31–40%**, todas as 6 dentro.
- A janela é curta (42T → 59T vai de 2% a 96%), como a da 10a (§8.2 de lá): o treino do templo cresce rápido. O jogador **escolhe a hora**
  (capuz no prego, prévia antes do LUTAR).

### 6.3 Plano B contra o coelho (D10; 0 pistas, ×30; mult 0,6 → 0,8 com a LINHAGEM cheia)
| Combinação | 2ª arte Boxe | 2ª arte JJ | 2ª arte MT |
|---|---|---|---|
| Boxe Mão rápida | — | 64% → 64% | 69% → 70% |
| Boxe Contragolpista | — | 65% → 65% | 70% → 73% |
| JJ Finalização | 40% → 40% (não entra) | — | 40% → 40% (não entra) |
| JJ Por cima | 34% → 34% (não entra) | — | 46% → 48% |
| MT Canela | 68% → 68% | 66% → 66% | — |
| MT Clinch | 94% → 94% | 94% → 94% | — |
- O plano B é **a resposta ao "JÁ VI ISSO"** (como contra o Bento): +12 a +56 pontos em 9 das 12. Na Finalização ele nunca é melhor (a leitura
  dela é só o acabamento). No Clinch o salto é grande (38% → 94%): a leitura dele pesa no dano, e o plano B escapa dela inteira.

### 6.4 Desafio (D6): **VENÇA AS 2 FASES COM 40% DA VIDA** (`clean_win`, `min_life` 0,4, lido no fim da fase 2)
| | ×30 | ×35 | ×40 |
|---|---|---|---|
| 0 pistas, melhor chance de desafio | **2–6%** | 14–40% | 65–98% |
| com `min_life` 0,5 (alternativa) | 0–5% | 4–30% | 45–86% |
- **Raro (≤ 20%) no ponto de calibre.** Como no Nonato, quem volta muito mais forte consegue: é o "volte mais forte" do Ringue.

## 7. Pistas do Capivarão (D5)
- Cada **derrota** (fase 1 ou 2) para o chefe ainda não vencido dá **1 pista** (até `clues.max` 2). **Cada pista afrouxa o coelho, só à noite:**
  cada campo da leitura **+ `lock_add` 0,2** (teto 1, a regra da 10a) **e a agilidade dele × (1 − 0,15 × pistas)** (`clue.agility_cut` 0,15, o
  mesmo campo do Magno). O Magno da fase 1 não muda.
- Falas [ROT]: 1) `o coelho pisca\nantes de puxar a carta.`; 2) `o baralho dele\ntem carta repetida.` (propostas).

| Combinação (×30) | 0 pistas | 1 pista | 2 pistas |
|---|---|---|---|
| Boxe Mão rápida | 35% | 79% | 96% |
| Boxe Contragolpista | 38% | 74% | 90% |
| JJ Finalização | 40% | 54% | 80% |
| JJ Por cima | 34% | 64% | 94% |
| MT Canela | 31% | 41% | 52% |
| MT Clinch | 38% | 80% | 92% |
| **Mediana** | **38%** | **69%** | **91%** |
- **Vale +10 a +44 pontos com 1 pista.** É a rede do jogador azarado (2 derrotas), não o caminho normal: a ×35 ninguém precisa dela.

## 8. Prêmios (só visual e lore; nada de dia) (D7, D9)
| Quando | Prêmio | Onde |
|---|---|---|
| Ver o coelho pela 1ª vez (chegou à fase 2) | `phase2_seen`; a prévia abre as 2 linhas; o Capivarão: `capi_w3_seen` [ROT] | Esconderijo |
| 1ª vitória | ficha no Dossiê (retrato, nome, frase de ficha, manchete, testemunha, pista em 1 linha, carimbo) + **página 3 do álbum** `comic_w3` "A NOITE EM QUE A LUA ERA DE PAPEL" (vendedor de espetinho; ele desenhou o vulto **dentro** da cartola) + **troféu** no lugar 2 da prateleira (`cartola_lua`: a cartola amassada com a meia-lua de latão) + **título da imprensa** `press_title_world` + **marco no menu** (camada `lua_torta`: a Lua Torta pendurada na parede de cartazes) + **golpe da noite O LENÇOL** | Dossiê, álbum, prateleira, menu |
| Desafio cumprido | troféu **raro** (a cartola com a lua acesa) + página rara `comic_w3_rare` + **estilo** `world_lua_torta` (camiseta azul-noite com a lua torta amarela; `top_color`) | prateleira, álbum, próximo discípulo |

### 8.1 O golpe da noite: **O LENÇOL** (`night_move`) — recomendo **só visual**
- Em **toda vitória da noite** (briga, Ringue, chave mundial; o SUSTO não tem luta), o golpe que decide vira **O LENÇOL**: a capa cobre o vulto,
  ele some e aparece do outro lado acertando. Vitória por pontos: no gongo ele faz o lençol e aparece no corner dele.
- **Não muda** evento, dano, sorteio, chance nem prévia. Não existe de dia (não conta no teto). É a "primeira peça da arte" que chega na 10c: a
  10c dá o poder; a 10b dá o gesto.
- **Alternativa (D7):** golpe com número (ex.: +5% de agilidade crua só à noite). Mexeria nos desafios raros já medidos (Ringue, chave) e pediria
  peça nova no motor; não recomendo.

## 9. Convivência com o dia e o teto
- Mesma regra da 10a: a noite troca 1 capuz por 1 noite com o relógio parado; sem treino a mais ou a menos; dinheiro só o nó Lanterna; lenda
  1–4 (nenhum nó usa lenda acima de 64); pistas só à noite; prêmios visuais; o golpe da noite é visual.
- **Teto:** nada muda no dia → o da 9c2/10a (8,4–8,7%). R1 (CENTRO vazio 10,7%) continua no Polimento; a 10b não piora.
- **Critério 1 (foto idêntica):** com `night_w3` ainda `hidden`, o jogo é o de hoje; depois de ligar, quem não tem a chave não vê nada, e o
  `life0` não entra em nenhuma luta antiga (§3.2). `foto.gd` já apaga `permanent.black_cat`.
- **Critério 2:** o mesmo save, com e sem a noite do chefe: muda só `permanent.black_cat`, `career.black_cat_hood` e o dinheiro da Lanterna.

## 10. Contrato de dados, API e save
### 10.1 `data/ronda.json → nights.world.fighters[2]` (gravado; `hidden: true` até ligar)
| Campo | Valor | Uso |
|---|---|---|
| `hidden` | `true` (→ `false` ao ligar) | com `true` o jogo só lê o id (cartão "???"): nada muda hoje |
| `approach` | `world_w3` (gap 1,0–1,5; aviso 0,4; olhar 1,8; finta 0,35) | aproximação de 1 ocorrência, como os outros |
| `name`, `nickname`, `anon`, `profile` | `night_w3_name/_nick/_anon`, `FORTE` | [ROT] |
| `strength/agility/endurance` | 17,7T / 13T / 15,8T | o Cornélio (fase 2) |
| `passive` | `{id adv_ja_vi, read {6 tipos}}` (tabela §5.2) | resolver para `locks {tipo principal: read[tipo]}` (a conta do Bento, `_mundial.passiva_lida`, sem a guarda) |
| `phase1` | `{id night_w3_p1, passive_from night_w1, name, nickname, profile RAPIDO, strength 10,5T, agility 17,5T, endurance 7T, look magno_dourado}` | o Magno da fase 1: passiva, `signal` e `moment` (lençol de entrada) vêm do `night_w1`; atributos daqui; sem pistas |
| `between` | `{carry_life true, heal 0, turn_s 5, turn_s_short 2, banner night_w3_turn}` | §3; `carry_life false` = plano B do motor |
| `challenge` | `{type clean_win, min_life 0,4, text world_ch_w3}` | lido no `pct_player` da fase 2 |
| `clue` | `{agility_cut 0,15}` (+ `clues.lock_add` 0,2 de sempre) | §7 |
| `clue_lines` | `night_w3_clue`, `_clue_1`, `_clue_2` | [ROT] (o `[0]` = a pista de onde: já existe `capi_boss_clue`) |
| `dossier`, `clipping`, `entrance_banner`, `phase2_banner` | ids `night_w3_*` | [ROT/ART] |
| `moment` | `{id big_top, when turn, card_s 1,2, card_s_short 0,6}` | §2 (a carta da fase 2) |
| `signal` | `{block_text world_ja_vi, first_hit_card true, card_every 3}` | §5.2 |
| `lines` | `{enter_card, win, lose, phase1_loss}` | cartas do coelho [ROT] |
| `style` | `{id world_lua_torta, field top_color, option world_lua_torta}` | opção já gravada em `disciples.json` (`enabled false`, `requires black_cat_style:world_lua_torta`) |
| `trophy` | `{id cartola_lua, slot 2, sprite/sprite_rare, name/name_rare}` | prateleira (lugar 2 está livre) |
| `press_title`, `menu_layer` | `press_title_world`, `lua_torta` | como o campeão do Ringue |
| `night_move` | `{id o_lencol, name, text, anim vulto_lencol}` | §8.1 |
| `comic.pages[2]` (a acrescentar ao ligar) | `{id comic_w3, fighter night_w3, image comic_w3, image_rare comic_w3_rare, title/artist/caption}` | álbum (a 10c acrescenta a última) |
| `menu` (parede) | camada `lua_torta` com `requires {black_cat_world_won: true}` | `assets/sprites/menu/parede.json` [ART] |

### 10.2 Save (continua **v13**, só opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.world.night_w3` | `{won, lost, first_win_campaign, challenge, clues, phase2_seen}` | a da 10a; `phase2_seen` bool opcional (ausente = falso; `won ≥ 1` → verdadeiro); w3 vencido sem w2 = conserta w2 e w1 (degrau nunca volta) |
| `career.fight` da noite (a luta gravada no LUTAR) | ganha `phases` ([r1, r2] ou [r1]), `phase_end` (1 \| 2), `life_start_2` | só nesta luta; ausente nas outras |
- Golpe da noite, troféu, título, marco, página, estilo: **derivados** (`won`, `challenge`). Nada gravado à parte.
- **Quem não tem o conteúdo novo:** nenhum campo novo aparece; `foto.gd` (que já apaga `permanent.black_cat`) fica **idêntica**.

### 10.3 API (no `scripts/estado/chave_mundial.gd`; repasses de 1 linha; mapa atualizado)
| Função | O que faz |
|---|---|
| `chefe_fases(jog, tatica, semente, registro) -> Dictionary` | a luta inteira: `motor1 = motor_para(adv1)`, `motor2 = motor_para(adv2)` (vida cheia); `rng.seed = semente`; `r1 = motor1.rodar(motor1.preparar(jog, adv1, t), rng, [], registro)`; se venceu: `cen2 = motor2.preparar(jog, adv2, t)`, `cen2.life0 = clampf(r1.pct_player + heal, 0, 1)` (ou 1 sem `carry_life`), `r2 = motor2.rodar(cen2, rng, [], registro)`. Devolve `{win, phase_end, life_start_2, pct_player (final), phases [r1, r2], plan_b_2}` |
| `chance_chefe(jog, tatica, n = 200) -> Dictionary` | sementes 1..n: `{chance, phase1, phase2 (condicional), cond_wins (desafio), life1_mean}` |
| `adv_fase(1 \| 2, pistas)` | o lutador de cada fase com as pistas aplicadas (fase 2: `lock_add` + `agility_cut`; leitura resolvida para o tipo do jogador) |
- `briga_previa("night_w3")` ganha: `phases 2`, `phase2_seen`, `phase1_chance`, `phase2_chance`, `carry_line`; `briga_lutar` usa `chefe_fases`;
  `luta_atual()` ganha `phases`, `phase_end`, `life_start_2`, `turn` ({turn_s, card_s, card_icon, plan_b_card}), `opp_phase1` ({name, look,
  passive, signal}); o motivo da derrota ganha `phase_end` e `life_start_2` (`reason_w3_fell_p1` / `reason_w3_fell_p2`) e usa o `nota_adversario`
  **da fase em que caiu**.
- Prêmio da noite (`night_prize`): os da 10a + `trophy`, `press_title`, `menu_layer`, `night_move_new` (1ª vitória), `phase2_seen_new`.

## 11. O que o Programador e a UI/UX precisam fazer (o Designer não editou código)
| Onde | Mudança |
|---|---|
| `scripts/luta.gd` | os 6 `var vida := [...]` com `life0` (§3.2); nada mais |
| `scripts/ronda_data.gd` | aceitar `phase1`, `between`, `signal.first_hit_card/card_every`, `lines`, `night_move`, `read` no lutador da chave; validar `phase1.passive_from` |
| `scripts/estado/chave_mundial.gd` | §10.3; `hidden` → `false`; `comic.pages` += `comic_w3`; leitura resolvida (sem arte = sem locks) |
| `ui/luta_mundo.gd`, `ui/tela_luta.gd` | entrada (lençol), fase 1, virada (§2), carta, fase 2 com a barra do vulto parcial, JÁ VI!, sumiço na queda (R5), golpe O LENÇOL nas vitórias da noite |
| `ui/janela_previa_briga.gd` | "2 FASES", número único, `FASE 2: ???` → `FASE 1 · FASE 2`, linha da vida que continua |
| `tests/test_fase10b.gd` (novo) | casos §12; o T11 usa `tests/data/fase10b_casos.json` como o da 10a (chance de 200 sementes a ≤ 15 pontos por caso, média ≤ 0,04) |
| `tools/ui/audit/` | estados da prévia (antes/depois de ver), virada, fase 2, prêmio |

## 12. Casos de teste (Programador / QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | `night_w2` **não** vencido | cartão "???" (como hoje); sem IR |
| T2 | w1 e w2 vencidos, no templo | cartão do chefe (DEGRAU 3 DE 3), prévia com "2 FASES" e `FASE 2: ???` |
| T3 | `phase2_seen` verdadeiro | prévia `FASE 1: x% · FASE 2: y%`; x·y ≈ total (mesmas sementes) |
| T4 | luta exata | `tests/data/fase10b_casos.json` (378: sem arte + 6 combinações × 0/1/2 pistas × 3 tamanhos × 2 modos × 3 táticas): `chance_200`, `phase1_200`, `challenge_200` a ≤ 15 pontos; atributos e passiva de cada fase **exatos** |
| T5 | mesma semente | a mesma luta 2 vezes (mesmo `s`) = mesmo `phase_end`, `life_start_2`, `pct_player`, eventos |
| T6 | `life0` | luta comum (sem `life0`) = resultado da main nas mesmas sementes (todas as artes, com e sem passiva dele); `foto.gd` idêntica |
| T7 | vida continua | `life_start_2` = `pct_player` da fase 1 (+ heal, teto 1); a barra do vulto começa ali |
| T8 | prévia honesta | 1.000 lutas no ponto de calibre (jogador ≈ 50T de cada combinação): real a ±5 pontos da prévia |
| T9 | perder na fase 1 | capuz gasto, `lost` +1, pista +1, carta `ainda não.`, `phase2_seen` não muda |
| T10 | perder na fase 2 | idem + `phase2_seen` verdadeiro; motivo diz "CAIU NO COELHO" e a vida com que começou |
| T11 | perder 3× | `clues` 2 (não passa); a leitura +0,4 (teto 1) e agilidade ×0,7 na prévia e na luta; o Magno da fase 1 igual |
| T12 | vencer | ficha, página `comic_w3`, troféu lugar 2, título, marco do menu, golpe O LENÇOL; `chave_mundial_tem_noite` verdadeiro só se o desafio está pendente |
| T13 | desafio | vencer com `pct_player` final ≥ 0,4 → troféu raro, página rara, estilo `world_lua_torta` no próximo discípulo |
| T14 | plano B | com 2ª arte e jeito lido: fase 2 com plano B se a chance dele (vida cheia) for maior; a carta mostra "ESSA EU NÃO VI"; fase 1 nunca usa plano B |
| T15 | sem arte | leitura sem `locks`; a luta é a do motor sem arte nas 2 fases |
| T16 | passivas em toda luta | `qa_10b_luta_real.gd --blocos`: lençol 100%; sumiço (ataque dele ou na queda) 100% das fases 1; carta 100% das fases 2; JÁ VI! no 1º golpe 100% das fases 2; também com o jogador ×3 (R5) |
| T17 | gravação única | fechar no meio da fase 1, da virada ou da fase 2: nada duplicado nem perdido |
| T18 | save sujo | `phase2_seen` texto, w3 vencido sem w2, `clues` 9 → validação do §10.2 |
| T19 | critério 2 | mesmo save no templo, com e sem a noite do chefe: só `permanent.black_cat`, `career.black_cat_hood` e a Lanterna mudam |
| T20 | golpe da noite | com o chefe vencido, vitória numa briga da cidade: o golpe final é O LENÇOL; resultado e chance iguais aos de quem não venceu o chefe |

## 13. Textos (ids para o Roteirista; todos novos)
| Grupo | Ids |
|---|---|
| Nomes | `night_w3_name` (CORNÉLIO), `night_w3_nick` (O COELHO DA LUA TORTA), `night_w3_anon` (O DA CARTOLA DE VERDADE), `night_w3_p1_name`, `night_w3_p1_nick` (o Magno "com tudo") |
| Aproximação | `world_occ_w3`, `world_spot_w3` |
| Letreiros | `night_w3_entrance` (fase 1), `night_w3_turn` (virada), `night_w3_phase2` (fase 2) |
| Cartas do coelho | `night_w3_card_enter` (`agora é a minha vez.`), `night_w3_card_win` (`bravo.`), `night_w3_card_lose`, `night_w3_card_not_yet` (`ainda não.`) |
| Sinais | `world_ja_vi` (JÁ VI!), `world_ja_vi_plan_b` (ESSA EU NÃO VI) |
| Prévia | `world_boss_two_phases` (2 FASES), `world_boss_phase2_hidden` (FASE 2: ???), `world_boss_phase_line` (FASE 1: {a}% · FASE 2: {b}%), `world_boss_carry_line` (A VIDA QUE SOBRAR DO MAGNO VAI PARA A FASE 2), `night_w3_clue_effect` (linha da pista na prévia) |
| Desafio | `world_ch_w3` (VENÇA AS 2 FASES COM 40% DA VIDA) |
| Pistas | `night_w3_clue_1`, `night_w3_clue_2` (o `night_w3_clue` pode repetir `capi_boss_clue`) |
| Motivo da derrota | `reason_w3_fell_p1`, `reason_w3_fell_p2` ({n}% da vida no começo da fase 2), `tip_w3_plan_b` (dica de plano B, como a do Bento) |
| Dossiê | `night_w3_rap` (frase de ficha da proposta), `night_w3_headline`, `night_w3_witness`, `night_w3_clipping` |
| Álbum | `comic_w3_title`, `comic_w3_artist`, `comic_w3_caption` |
| Prêmios | `trophy_world_name`, `trophy_world_rare_name`, `press_title_world`, `night_move_lencol_name` (O LENÇOL), `night_move_lencol_text`, nome do estilo `world_lua_torta` |
| Capivarão | `capi_w3_seen` (1ª vez que vê o coelho lutar), `capi_win_3`, `capi_loss_3` (opcional; o `capi_loss` de sempre serve) |
- **[ART]:** folha completa do Cornélio de pé (guarda, direto, dano, K.O./aplauso, tirar a carta, reverência), Magno dourado (só cor), Magno sugado
  pela cartola, lona subindo, arena da fase 2 (sem lona), Lua Torta acendendo/apagando, lua de verdade, cartas (6 ícones de golpe + plano B
  riscado), troféu normal/raro, páginas `comic_w3`/`_rare`, camada `lua_torta` do menu, animação O LENÇOL do vulto. (Faltas apontadas na
  amostra: orelha caída balançando no dano, capa solta na animação, redemoinho do momento em 4–6 quadros desenhados.)

## 14. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Vida entre as fases | **A vida continua** (o Magno tira 15–35% e pesa no resultado: 38% em vez de 77%). Motor: 1 linha em 6 laços, idêntico para as lutas de hoje | **Vida cheia na fase 2** (sem mexer no motor, só se a foto não fechar): a fase 1 vira enfeite a 50T e o coelho precisa ser remedido (~49T) |
| D2 | Respiro na virada | **0** (38% no ponto de calibre) | +15% de vida na virada (56%) |
| D3 | Força | **Magno 35T + Cornélio 46,5T**: 31–40% para quem está com ~50T (templo avançado) | coelho 45T (42–50%) |
| D4 | "JÁ VI ISSO" | **Leitura do Bento sem guarda, igualada por jeito** (acabamento + dano da passiva em 4 jeitos): as 6 ficam 31–40% | leitura igual para todos (só acabamento 0,25): 32–87% (Mão rápida e Clinch fáceis, Finalização difícil) |
| D5 | Pistas | **+0,2 na leitura e −15% de agilidade do coelho por pista** (1 pista: mediana 69%; 2: 91%) | só o `lock_add` (pista vale pouco no Boxe) |
| D6 | Desafio | **2 fases com 40% da vida** (2–6% no ponto de calibre) | 50% da vida (0–5%) |
| D7 | Golpe da noite | **O LENÇOL só visual**, em toda vitória da noite | com número (+5% agilidade só à noite): mexe nos desafios raros já medidos |
| D8 | Prévia | **1 número (total) + "2 FASES"; `FASE 2: ???` até ver o coelho, depois `FASE 1 · FASE 2` pequeno** | sempre só o número |
| D9 | Prêmios | **troféu (cartola com a meia-lua; raro: lua acesa), página "A NOITE EM QUE A LUA ERA DE PAPEL", título, Lua Torta na parede do menu, camiseta Lua Torta (desafio)** | sem estilo (menos arte) |
| D10 | Plano B contra o coelho | **Escapa da leitura, como contra o Bento** (com 2ª arte: 34–94%) | calibrar já contando o plano B (coelho mais forte; quem não tem 2ª arte fica abaixo de 30%) |

## 15. Resumo
- **Cornélio** é o 3º degrau da chave mundial: uma luta em **2 fases** (Magno "com tudo" 35T → coelho 46,5T), **1 semente**, **1 número na prévia**
  (honesta: ±5 pontos), perder em qualquer fase = a mesma derrota pequena (capuz + pista).
- **Vida continua** entre as fases (recomendado): o Magno tira 15–35% e o total fica **31–40% (mediana 38%) a ~50T**; com vida cheia daria 77% e
  a fase 1 seria enfeite. Custo: 1 linha em cada um dos 6 laços, idêntico para as lutas de hoje (provado no simulador: 280 lutas, 0 diferentes).
- **Passivas em toda luta:** lençol na entrada (100%), sumiço no 1º ataque do Magno ou **na queda** (100%), virada com a lona e a Lua Torta, **carta
  com o golpe do vulto** em 100% das fases 2 e **JÁ VI!** no 1º golpe (100%). Todo vencedor vê o coelho: **R5 resolvido**.
- **Pistas:** +0,2 na leitura e −15% de agilidade do coelho (1 pista: 69%; 2: 91%). **Plano B** escapa da leitura (34–94%). **Desafio** 40% da vida:
  2–6% no calibre.
- **Prêmios só visuais:** ficha, página 3, troféu (lugar 2), título, Lua Torta no menu, camiseta Lua Torta, **golpe da noite O LENÇOL** (só tela).
  Save v13 só com opcionais; `foto.gd` idêntica.
