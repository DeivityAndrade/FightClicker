# Fase 10c1 — Gato Preto: o capítulo final, o CAPITÃO NAUFRÁGIO (design)

Designer de Jogo, 2026-12-10. Branch `fase-10c`. Base: `fase10c-conceito.md` (aprovado com D1–D13 recomendados), amostras aprovadas
`docs/arte/mockups/fase10c_naufragio_amostra.png` e `fase10c_cenas.png` (cena A, "a avenida vira rio", com o convés navegando), `fase10b-design.md`,
`fase10a-design.md`, `docs/codigo/mapa.md`.
Simulador: `tools/sim/fase10c1_sim.py` (novo; roda em cima do `fase10b_sim.py`, **só acrescenta**). Dados: `data/ronda.json → nights.world.final`
(bloco novo, **`hidden: true`**: o jogo de hoje não lê nada dele) e a opção de estilo `world_vela` em `data/disciples.json` (`enabled: false`).
Casos: `tests/data/fase10c1_casos.json` (189). **[ROT]** = texto do Roteirista; **[ART]** = Diretor de Arte / Artista.

## 0. A ideia em uma frase
O capitão do mapa de 1800 chega pela avenida que já foi rio. Na entrada **a avenida alaga e o navio sai navegando com o ringue no convés**.
Os ataques dele vêm em **ondas de 3**: a água sobe, a **ONDA** bate forte, e na **MARÉ BAIXA** ele fica aberto. **A resposta é a tática.**
Quando ele cai, **a vela vira o lençol**, o vulto some e o navio estaciona na frente da padaria. É a última página do álbum.

## 1. Regras fixas (as da chave mundial; o que muda está em negrito)
| Regra | No Naufrágio |
|---|---|
| Opcional, relógio parado, 1 capuz = 1 noite, `_rng_ronda`, atributos crus, gravação única no LUTAR, lenda da noite 1–4 | iguais à 10a/10b |
| Onde | só complexo e templo (`nights.world.locations`); **cartão próprio "CAPÍTULO FINAL"** no Esconderijo, depois do cartão do Cornélio (não é degrau 4) |
| Destrave | **Cornélio vencido + 1 campanha depois** (§6; decisão nova DN1) |
| Luta | **1 fase**, passiva **A MARÉ** (§3). Ele **não lê nem trava**: plano B nunca entra (medido: 0 diferenças, §5.6) |
| **Prévia** | **500 sementes** (`fighter.preview_samples`), 3 táticas, 1 número por tática (o mesmo motor da luta) |
| Perder | gasta o capuz, REVANCHE, 1 pista do Capivarão (até `clues.max` 2). Não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Capuz no complexo/templo | volta enquanto o Naufrágio estiver aberto e **por vencer ou com o desafio pendente** (a mesma regra de `chave_mundial_tem_noite`, agora olhando também o `final`) |

## 2. O que o jogador vê (em ordem)
| Momento | Relógio | O que acontece | Muda a luta? |
|---|---|---|---|
| Cartão no Esconderijo | — | "CAPÍTULO FINAL" com o navio desenhado no quadro de cortiça. Trancado pela campanha: `O NAVIO AINDA ESTÁ SUBINDO O RIO` | não |
| **Entrada: A AVENIDA VIRA RIO** (`moment.river`) | parado | semáforo verde; **todos os bueiros cospem água** em fileira até o horizonte; a água sobe pelo meio-fio e chega na quilha; as amarras estouram uma a uma; o navio range, **desencalha e sai navegando** com o ringue no convés; o capitão grita `rio à vista!`. **A água do convés já fica no degrau 1** (é o 1º degrau da maré). `river_s` 6,0 na 1ª vez, `river_s_short` 2,0 depois, pulável | não |
| Durante a luta | anda | o fundo corre em loop (padaria, boteco do Seu Amadeu, **garagem com o Osmar na janela**); o viaduto passa: `abaixa o mastro!` e o mastro dobra (só fundo) | não |
| 1º ataque dele | anda | a água sobe ao degrau 2 e aparece **MARÉ SOBE!** | não (sinal) |
| ONDA (2º ataque, depois 1 a cada 3) | anda | 1,0 s antes ele **levanta a âncora** (aviso); a onda passa pela avenida e bate no casco; **ONDA!** | sim (é a passiva) |
| MARÉ BAIXA (1,8 s depois de cada ONDA) | anda | ele puxa a âncora de volta, a água desce ao degrau 1; **MARÉ BAIXA** | sim |
| Vitória do vulto | parado | a última ONDA não vem; o capitão cai sentado; o vulto sobe no mastro, **solta a vela** e ela cobre o navio como um lençol; ela se levanta: **o vulto sumiu**; a água desce pelos bueiros (glub); o navio **assenta na frente da padaria**; `isso aqui é terra firme?` | não |
| Derrota do vulto | parado | o navio dá meia-volta e volta a encalhar onde estava; o pombo pousa no chapéu | não |
- **O golpe da noite O LENÇOL (10b) continua** em toda vitória; aqui ele **vira a cena da vela** (é o mesmo gesto, no tamanho do navio).
- **Mesma semente, mesmo resultado:** tudo da tabela que diz "não" é só tela.

## 3. A passiva A MARÉ (`adv_mare_cheia`)
> Nome de tela "A MARÉ" (aprovado). **Atenção [ROT]:** já existe a lutadora **Marisol Maré** (liga mundial, `adv_tide`, "A maré sempre volta").
> O id interno é outro (`adv_mare_cheia`); o Roteirista decide se o letreiro fica "A MARÉ" ou "MARÉ CHEIA".

### 3.1 A regra (o que a prévia e a luta fazem)
1. **Conta da maré:** começa em `start` (1: a enchente da entrada já é o 1º degrau). Cada **ataque normal dele** (não o contragolpe) soma 1,
   **no mesmo ponto em que `attacks[quem] += 1`** (antes do teste de esquiva). Esquivado ou não, conta.
2. **ONDA:** o ataque em que a conta fica **múltipla de `every` (3)**. Com `start` 1: o **2º, 5º, 8º...** ataque dele.
   - a sua esquiva contra ela: `esq_onda = min(dodge_cap, esq × wave_dodge_mult)` (a onda é larga: 0,35 da esquiva normal);
   - se acerta: `dano × wave_mult` (na linha da guarda da 8a1, depois do spread).
3. **MARÉ BAIXA:** da ONDA (acertando ou não) até `t_onda + low_s`: **todo golpe seu que acerta nele** (inclusive contragolpe) sai `× low_mult`.
4. **Nenhum sorteio novo.** O `rng` gasta exatamente igual. Sem `tide`: laço idêntico (provado: §4).

### 3.2 Os números resolvidos (fórmula exata)
Para o **seu jeito principal** `tipo` (tipo da passiva da arte; sem arte = `""`), `n` pistas e a **sua tática** `tat`:
```
w0 = tide.wave_mult       × types[tipo].wave_mult       (ausente = 1)
l0 = tide.low_mult        × types[tipo].low_mult
d0 = tide.wave_dodge_mult × types[tipo].wave_dodge_mult
s0 = tide.low_s
para i em 1..n: w0 += clue.steps[i-1].wave_mult (ausente 0); s0 += clue.steps[i-1].low_s (ausente 0)
w0 = max(1, w0); s0 = max(0, s0)
wave_mult  = w0 × tactics[tat].wave_mult        low_mult = l0 × tactics[tat].low_mult
wave_dodge = d0 × tactics[tat].wave_dodge_mult  low_s    = s0
```

| Campo (`tide`) | Valor | O que é |
|---|---|---|
| `start` / `every` | **1 / 3** | a enchente é o degrau 1; a ONDA é a cada 3 degraus |
| `wave_mult` | **2,5** | a ONDA bate 2,5× |
| `wave_dodge_mult` | **0,35** | a onda é larga: 35% da esquiva normal |
| `low_s` | **1,8 s** | maré baixa (= 1 intervalo de ataque: cabe 1 golpe seu) |
| `low_mult` | **2,0** | na maré baixa você bate 2× |

**A tática (a lição):**
| Tática | `tactics` | Leitura para o jogador |
|---|---|---|
| **DEFENSIVO** | `wave_mult` 0,5; `low_mult` 0,5 | **aguenta a ONDA** (bate pela metade: 1,25×), mas fechado **não aproveita a maré baixa** (1×) |
| **CONTRA-ATAQUE** | `wave_dodge_mult` 2,0 | **esquiva a ONDA** como um golpe comum (0,35 × 2 = 0,7, sobre a esquiva já dobrada da tática) e o contragolpe cai na maré baixa (2×) |
| **AGRESSIVO** | — | **leva a ONDA inteira** (2,5×) e **aposta na maré baixa** (2×, com o dano da tática) |

**Igualação por jeito (`types`, só calibre; mesmo papel da leitura igualada do Cornélio):**
| Jeito | `types` | Por quê |
|---|---|---|
| Boxe Mão rápida (`fast_hands`) | — | |
| Boxe Contragolpista (`counter_punch`) | `wave_mult` 1,1; `low_mult` 1,2; `wave_dodge_mult` 0,8 | a esquiva da passiva já é alta: sem isso o desafio passa de 20% |
| JJ Finalização (`submission`) | — | |
| JJ Por cima (`top_control`) | `wave_mult` 1,15 | o capitão é lento (agilidade baixa): a queda entra fácil |
| MT Canela (`shin`) | `wave_mult` 0,6; `low_mult` 1,2 | a resistência alta dele segura as marcas: sem isso fica 14% |
| MT Clinch (`thai_clinch`) | `wave_mult` 1,3 | o clinch contra o pesado rende muito |
- Sem isso a faixa no ponto de calibre ia de **14% (Canela) a 47% (Clinch)**; com isso, **36–47%**.

### 3.3 Aparece em toda luta (lição do B3/R5)
| Sinal | Quando | Medido no calibre (×50) | Medido com o jogador ×4 (×200, R5) |
|---|---|---|---|
| Entrada A AVENIDA VIRA RIO (água no degrau 1) | toda luta, relógio parado | **100%** | 100% |
| **MARÉ SOBE!** | 1º ataque dele | **100%** | 59–70% → **regra `fall_wave`**: se ele cai antes de atacar, a queda levanta uma onda que lava o convés e mostra MARÉ SOBE! = **100%** |
| ONDA (âncora erguida 1,0 s antes) | 2º ataque dele | **98–100%** das lutas | 0–4% (quem derruba em 2–3 s não vê a ONDA; vê a entrada e o MARÉ SOBE!) |
- **Sem relógio na tela e nenhum gatilho "só se a luta passar de X s".** O aviso (`tell_s` 1,0) que cairia antes do fim da entrada começa no fim
  dela (a regra do tremor da cartola, 10a).

## 4. Custo no motor (Programador)
| Onde | Mudança | Risco |
|---|---|---|
| `luta.gd → preparar()` | se `_pas_adv(adv).tide` existe: `cen.tide = {start, every, wave_mult, wave_dodge, low_s, low_mult}` **resolvidos** (§3.2) com `passiva.type` e a tática | só contra quem tem `tide` |
| os 6 laços (`_rodar_base`, `_rodar_arte`, `_rodar_shin`, `_rodar_contra`, `_rodar_cima`, `_rodar_clinch`) | 3 pontos, iguais nos 6: (a) antes do laço: `var mn := tide.start; var mb := -1.0`; (b) logo depois de `cont.attacks[quem] += 1`: se `tide` e `quem == 1` e não é contragolpe: `mn += 1`; se `mn % every == 0`: `onda = true`, `mb = t + low_s`, `esq_deste = minf(c.dodge_cap, esq_deste × wave_dodge)`; (c) na linha da guarda (8a1), antes dela: `if onda and alvo == 0: d *= wave_mult; wave_hits += 1` / `elif tide and alvo == 1 and t <= mb: d *= low_mult` | **nenhum sorteio novo**; sem `tide` o laço é o de hoje. Prova: `foto.gd` igual + `run_tests` |
| resultado | `waves`, `wave_hits` (e no registro: `wave` no evento da ONDA, `tide_level` 0–2 no evento dele, `low_tide` no golpe seu que pegou a maré baixa) | só contra ele |
- **Simulador, seção `ident`:** sem `tide` = os laços da 10b em **280 lutas exatas (0 diferentes)**; com `tide` e todos os mult 1 = sem `tide`
  (**0 diferentes**: a conta não mexe no sorteio).
- Atenção ao porte: em `_rodar_clinch` e `_rodar_cima` a esquiva do momento é ajustada antes de `attacks += 1` (preso = 0; no chão × `bot_e`);
  a ONDA multiplica **essa** esquiva (0 continua 0). É o que o simulador faz.

## 5. Números (simulador)
Comandos (Python do Blender, `-I`): `fase10c1_sim.py ident sonda ver planob honesta exportar`. Alavancas: `SIM_10C_FAT`, `SIM_10C_FATH`, `SIM_10C_S`,
`SIM_10C_SOMA`, `SIM_10C_TIDE`, `SIM_10C_TYPES`, `SIM_10C_STEPS`, `SIM_10C_PIS`, `SIM_10C_N`.
**Ponto de calibre:** vetor do Bento ×50 de cada combinação (**~84T**). Na corrida da chave (`fase10a_sim.py chave`, 18 linhagens) as noites do
templo têm p75 55T, **p85 73T, p90 132T**: 84T fica em ~**p86** (o alvo do conceito era p85–p90).

### 5.1 O capitão
| id | Nome [ROT] | Perfil | Força | Agilidade | Resistência | Soma | Passiva |
|---|---|---|---|---|---|---|---|
| `night_final` | CAPITÃO NAUFRÁGIO | **FORTE** ("pesado": 0,44/0,20/0,36) | 40T | 18T | 32T | **90T = 1,94× o Cornélio** | `adv_mare_cheia` |
- Perfil: não existe "PESADO" nos dados (a tela mostra o texto cru e usa a cor do perfil); fica **FORTE** com a forma pesada. Se o Roteirista quiser
  "PESADO" na ficha, o UI/UX confere a cor antes.

### 5.2 Prévia por tamanho (0 pistas, melhor tática, 500 sementes)
| Combinação | ×46 (78T) | ×48 (81T) | **×50 (84T)** | ×52 (88T) | ×54 (91T) | ×56 (94T) | ×60 (101T) |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 19% | 29% | **39%** CON | 47% | 68% | 81% | 97% |
| Boxe Contragolpista | 18% | 27% | **36%** CON | 45% | 54% | 62% | 77% |
| JJ Finalização | 28% | 34% | **39%** DEF | 47% | 55% | 59% | 84% |
| JJ Por cima | 28% | 37% | **45%** DEF | 52% | 60% | 68% | 94% |
| MT Canela | 22% | 33% | **47%** AGR | 58% | 69% | 79% | 95% |
| MT Clinch | 25% | 34% | **45%** DEF | 54% | 63% | 69% | 83% |
| **Mediana (faixa)** | 25% (18–28) | 34% (27–37) | **45% (36–47)** | 52% (45–58) | 63% (54–69) | 69% (59–81) | 94% (77–97) |
- **Critério 7 (30–50%) cumprido:** 36–47% nas 6. **Ninguém imbatível:** toda combinação tem 1 tática ≥ 50% a partir de ×52–×54 (88–91T),
  dentro da mesma estadia no templo.

### 5.3 A lição da tática (×50, 0 pistas; AGR / DEF / CON)
| Combinação | AGR | DEF | CON | Melhor − pior |
|---|---|---|---|---|
| Boxe Mão rápida | 22% | 21% | **39%** | 17 |
| Boxe Contragolpista | 18% | 24% | **36%** | 18 |
| JJ Finalização | 4% | **39%** | 4% | 35 |
| JJ Por cima | 39% | **45%** | 26% | 19 |
| MT Canela | **47%** | 30% | 35% | 16 |
| MT Clinch | 13% | **45%** | 27% | 32 |
- **≥ 15 pontos nas 6** (16–35). E a melhor tática **varia**: CONTRA no Boxe, DEFENSIVO no JJ e no Clinch, AGRESSIVO na Canela. A prévia mostra
  as 3 lado a lado (é a lição: "qual tática respeita a maré").
- Fora do ponto (×46 e ×56+) a diferença cai a 3–13 em algumas (todas perto de 0% ou de 100%): normal.

### 5.4 Duração e o que se vê (×50, melhor tática)
| Combinação | Luta (med; p90) | MARÉ SOBE! | Chega à 1ª ONDA | ONDAS por luta (med) | ONDAS que acertam (média) |
|---|---|---|---|---|---|
| Boxe Mão rápida | 5,4 s (7,2) | 100% | 99% | 1 | 0,80 |
| Boxe Contragolpista | 6,3 s (9,0) | 100% | 100% | 1 | 0,86 |
| JJ Finalização | 13,5 s (15,3) | 100% | 100% | 3 | 2,65 |
| JJ Por cima | 14,9 s (16,0) | 100% | 100% | 3 | 2,69 |
| MT Canela | 4,5 s (5,8) | 100% | 100% | 1 | 0,97 |
| MT Clinch | 9,0 s (9,4) | 100% | 99% | 1 | 1,36 |
- **Honesto:** no Boxe e na Canela a luta costuma se decidir na **1ª ONDA** (4,5–6,3 s de luta; na tela ≥ 5 s pelo `min_ko_time`, mais a
  entrada). O alvo do conceito era 8–20 s; não alonguei porque o tempo vem do motor de todas as lutas. Se o dono achar curto, a alavanca é
  `tide.start` 0 (a 1ª ONDA vira o 3º ataque, ~5,4 s), que pede recalibrar `types` e sobe o desafio da Mão rápida (o AGRESSIVO derruba antes da onda).

### 5.5 Prévia honesta (×50: prévia de 500 × 1.000 lutas reais com sementes novas)
| Combinação | Tática | Prévia 500 | Real | Diferença | (prévia 200) |
|---|---|---|---|---|---|
| Boxe Mão rápida | CON | 38,6% | 38,9% | +0,3 | +0,9 |
| Boxe Contragolpista | CON | 35,8% | 39,6% | +3,8 | +5,6 |
| JJ Finalização | DEF | 39,2% | 38,0% | −1,2 | −2,0 |
| JJ Por cima | DEF | 45,0% | 44,3% | −0,7 | +1,8 |
| MT Canela | AGR | 46,8% | 47,2% | +0,4 | −0,3 |
| MT Clinch | DEF | 45,4% | 44,1% | −1,3 | −3,9 |
- **500 sementes: −1,3 a +3,8** (critério ±5). Com 200 a Contragolpista erraria 5,6: por isso o chefe final usa 500 (lição da 10b).

### 5.6 Plano B
- 120 casos (6 combinações × 2ª arte × mult 0,6 e 0,8) × 3 táticas: **0 diferenças** contra "sem 2ª arte". Ele não trava; `usa_b` nunca entra.
  A 10c2 (O LENÇOL) não muda isso: também é plano B.

## 6. Destrave (decisão nova DN1)
- **Pedido:** Cornélio vencido + "lenda máxima" (`legend_min` acima de 150), para abrir 1–2 campanhas depois.
- **Medido (corrida da chave da 10a, 18 linhagens):** depois do Cornélio a lenda **quase para** (+0 a +8 em 3 campanhas: no complexo/templo o
  capuz some quando a chave fecha, e as campanhas adiantadas pulam a cidade). E a lenda de quem chega lá vai de **176 a 255**. Um `legend_min`
  novo seria **ou espera sem fim (acima de ~260) ou nada (abaixo de ~180)**.
- **Recomendo `requires: {won: night_w3, after_campaigns: 1}`:** abre **na campanha seguinte à 1ª vitória sobre o Cornélio**
  (`campanha atual ≥ night_w3.first_win_campaign + 1`, campo que o save já tem). Lógica: "o navio leva uma campanha para subir o rio". Continua
  valendo tudo o que a chave pede (cinturão mundial, Vampiro, lenda 150).
- **Resultado na mesma corrida:** das 9 linhagens que chegam ao Cornélio, 6 ficam fortes para o Naufrágio (≥ 84T no templo) **1 a 6 campanhas
  depois (mediana ~2,5)**; 3 venceram o Cornélio na 16ª–18ª e não chegam até a 20ª. Ou seja: o capítulo final é o **fim de uma linhagem longa**,
  nunca uma espera vazia (quem destrava e está fraco treina no templo; a prévia avisa).
- **Falta mostrada:** Cornélio não vencido = o cartão nem aparece; vencido nesta campanha = cartão com `world_final_lock_river`
  ("O NAVIO AINDA ESTÁ SUBINDO O RIO").
- Alternativa: `after_campaigns: 0` (abre na hora; em 5 de 9 linhagens dá para lutar na mesma campanha).

## 7. Pistas do Capivarão (2, só à noite)
- Cada **derrota** para o Naufrágio ainda não vencido dá 1 pista (até 2). A pista *i* soma `clue.steps[i-1]` (§3.2):
| Pista | Fala [ROT] (proposta do conceito) | Efeito |
|---|---|---|
| 1 | `ele conta as ondas\nnos dedos.` | a ONDA bate menos: `wave_mult` −1,0 (2,5 → 1,5; piso 1) |
| 2 | `depois da terceira\nele fica olhando o mapa.` | a maré baixa dura mais: `low_s` +1,5 (1,8 → 3,3 s) |
- `clues.lock_add` e `guard_add` não valem (ele não tem trava nem guarda).

| Combinação (×50) | 0 pistas | 1 pista | 2 pistas |
|---|---|---|---|
| Boxe Mão rápida | 39% | 64% | 80% |
| Boxe Contragolpista | 36% | 47% | 69% |
| JJ Finalização | 39% | 46% | 46% |
| JJ Por cima | 45% | 59% | 61% |
| MT Canela | 47% | 54% | 63% |
| MT Clinch | 45% | 58% | 58% |
| **Mediana** | **45%** | **58%** | **63%** |
- **+7 a +25 pontos com 1 pista.** A pista 2 (maré baixa longa) só serve a quem ataca na maré baixa (AGR/CON): o JJ e o Clinch, que lutam no
  DEFENSIVO, não ganham nada com ela. É de propósito: a pista diz **"mude de tática"** (a mesma lição). A rede do azarado, não o caminho normal.

## 8. Desafio raro (D12): **VENÇA SEM SER PEGO POR NENHUMA ONDA**
- `challenge {type no_wave}`: vitória com `wave_hits == 0` (toda ONDA esquivada **ou** ele caiu antes da 1ª). Lido no resultado da luta; a prévia
  mostra a chance nas mesmas 500 sementes (`cond`).
| | ×50 (calibre) | ×54 | ×60 |
|---|---|---|---|
| Maior chance entre as 3 táticas, 0 pistas | **0–20%** (Boxe 20/20, Clinch 15, Canela 12, JJ 0–1) | 0–25% | 2–31% |
- **Raro (≤ 20%) no ponto de calibre.** Ele pede a tática CONTRA-ATAQUE (esquiva a ONDA) ou força para derrubar antes da ONDA. No JJ é quase
  impossível (a luta é longa e vem 3 ondas): é o desafio "de outra arte" para quem quiser voltar com outro discípulo. As pistas não mexem na esquiva.
- **Prêmio do desafio:** troféu raro, página rara `comic_w4_rare`, estilo `world_vela` (§9).

## 9. Prêmios (só visual e lore; nada de dia)
| Quando | Prêmio | Onde |
|---|---|---|
| Cartão abre | `capi_final_unlock` (e a pista de onde `night_final_clue` = `tem um navio no meio da avenida.\nninguém sabe como chegou.`) | Esconderijo |
| 1ª luta (vitória ou derrota) | fala nova do **Osmar** no dia seguinte (`osmar_rio`, uma vez): `essa avenida já foi rio. meu pai pescava aí.` [ROT] | escola |
| **1ª vitória** | ficha no Dossiê; **página `comic_w4` "O NAVIO NA AVENIDA"** (Seu Amadeu: desenhou o navio **dentro do boteco**); **página final `comic_final` "A CIDADE DESENHOU"** (§9.1); **carimbo FIM DA LENDA** na capa do álbum; troféu **âncora com o ponto de interrogação** no **lugar 3** da prateleira; título da imprensa `press_title_final`; marco no menu (camada `mastro_vela`: o mastro com a vela de varal atrás da parede de cartazes); `capi_final_win` e `capi_album_end` (`acabou o álbum.\nvou comprar outro.`) | Dossiê, álbum, prateleira, menu |
| Desafio | troféu raro (âncora dourada), página rara `comic_w4_rare` (o rio colorido a lápis), estilo **`world_vela`** (camiseta azul-marinho com o branco-vela; `top_color`, já gravada em `disciples.json` com `enabled false`) | prateleira, álbum, próximo discípulo |

### 9.1 A última página: **"A CIDADE DESENHOU"** (`comic_final`, `panels` 7, sem versão rara)
- Uma página **a várias mãos**: cada quadrinho de uma testemunha que já existe (Dona Neide, garoto do pão, Seu Amadeu, vendedor de espetinho, Seu
  Tião, Dona Gilda) e um canto torto do **Capivarão** ("desenhei com a luva"). Cada um desenhou o vulto **de um jeito** (alto, baixo, gordo, com
  orelhas de gato, como uma sombra). **Último quadro:** o navio parado na frente da padaria, de manhã cedo, a vela pendurada no mastro como um
  lençol no varal. Ninguém nele.
- Legenda [ROT] (sugestão do conceito): `NINGUÉM SABE QUEM ELE É. TODO MUNDO SABE ONDE ELE MORA: AQUI.`
- **Nada revela quem é o vulto** (Fase 11): os 6 desenhos diferentes são a prova de que ninguém sabe.
- **Ordem no álbum:** capa → `comic_w1..w3` (chave) → `comic_w4` → `comic_final` (sempre a última). As 2 vêm de `nights.world.final.comic_pages`.

### 9.2 FIM DA LENDA (`cover_stamp`)
- Com `night_final.won ≥ 1` a capa `comic_world_cover` ganha o carimbo **FIM DA LENDA** [ART] por cima (derivado; sem campo novo).

### 9.3 A arte do Gato Preto (10c2): quem já venceu ganha quando ela entrar
- `art_prize` documenta: a arte é **derivada de `night_final.won ≥ 1`** (nada gravado). Na 10c1 **nada aparece** (nem "em breve").
- Quando a 10c2 entrar, quem já venceu o Naufrágio ganha a arte na hora e vê **uma vez** `night_final_art_notice` ("O CAPUZ APRENDEU UM JEITO"
  [ROT]); o "visto" desse aviso é campo da 10c2.

## 10. O quadro do Naufrágio (pedido: 224×200 ou a âncora em camada separada)
**Recomendo: o corpo no quadro de chefe que já existe, 128×136 com pivô (64,130), e a âncora (com a corrente) numa camada separada. O pombo
também vai em camada separada.** Motivos (motor e UI):
| Ponto | 224×200 | Corpo 128×136 + âncora em camada |
|---|---|---|
| Pivôs na luta | `fight_layout`: jogador em x 296 e adversário em 346 (**50 px**). Um quadro de 224 com o pivô no meio cobre o vulto inteiro | igual a Bento, Cornélio, Magno, Nonato |
| Pontos de tela | `head_point` [4, −80] é **um só para todos** (× escala): MARÉ SOBE!, números, balão de fala e suor nascem ali. Com 200 de altura a cabeça fica em ~−180 e tudo nasce no peito | funciona sem mudança |
| ONDA | a âncora erguida passa de 136 px de altura: no quadro único, o quadro inteiro (todas as ações) teria de crescer por causa de 1 pose | a camada da âncora sai do quadro à vontade, presa ao `hand_back` de cada quadro (o manifest **já tem `hands` por quadro**) |
| Folha | 6+ ações × quadros a 224×200 = folha 3,5× maior | folha do corpo do tamanho das outras; a âncora tem 4–6 quadros próprios (pendurada, erguida, batendo, arrastando) |
| Precedente | o único quadro largo (`night_w3_transform`, 192×136) é de **1 momento**, não de todas as ações | o Cornélio já usa `hands` e `magno_at` para encaixe |
- **Exceção permitida:** as folhas de **momento** (vela caindo, navio desencalhando, K.O. sentado com a vela) podem ter quadro próprio grande, como
  o `night_w3_transform`, porque tocam com o relógio parado e não usam `head_point`.
- Pedido ao Artista: a âncora com o seu pivô no **olhal** (onde a corrente prende) e um campo `anchor_at` por quadro (ou usar `hand_back`), mais a
  ordem de camada (atrás do corpo na guarda; na frente na ONDA). O pombo: 3 quadros (pousado, assustado, voando) presos em `pombo_at` por quadro.

## 11. Contrato de dados, API e save
### 11.1 `data/ronda.json → nights.world.final` (gravado; **`hidden: true`** até ligar)
| Campo | Valor | Uso |
|---|---|---|
| `hidden` | `true` (→ `false` ao ligar) | com `true` o jogo **não lê nada** do bloco (ele fica fora de `fighters`: nem "???") |
| `card` | `{title world_final_card, subtitle world_final_card_sub, art final_card_ship}` | cartão CAPÍTULO FINAL |
| `requires` | `{won night_w3, after_campaigns 1}` | §6 (além do `requires` da chave) |
| `comic_pages` | `comic_w4` (com `image_rare`), `comic_final` (`panels` 7, sem rara) | §9; vão depois das 3 da chave |
| `cover_stamp` | `{id fim_da_lenda, image comic_cover_stamp_fim, text comic_cover_stamp_text}` | §9.2 |
| `capivarao_lines` | `unlock, seen, win, loss, album_end, where` | [ROT] |
| `osmar_line` | `{id osmar_rio, trigger night_final_fought, repeat once}` | fala da escola |
| `art_prize` | `{id gato_preto, from 10c2, notice night_final_art_notice}` | só documentação na 10c1 |
| `fighter.id` / `approach` | `night_final` / `world_final` (gap 1,1–1,7; aviso 0,45; olhar 1,8; finta 0,35) | aproximação de 1 ocorrência |
| `fighter.name/nickname/anon/profile` | `night_final_name/_nick/_anon`, `FORTE` | [ROT] |
| `fighter.preview_samples` | **500** | prévia e risco deste lutador |
| `fighter.strength/agility/endurance` | 40T / 18T / 32T | §5.1 |
| `fighter.passive` | `{id adv_mare_cheia, tide {start 1, every 3, wave_mult 2,5, wave_dodge_mult 0,35, low_s 1,8, low_mult 2, tactics {...}, types {...}}}` | §3 |
| `fighter.challenge` | `{type no_wave, text world_ch_final}` | §8 |
| `fighter.clue` | `{steps [{wave_mult −1}, {low_s 1,5}]}` | §7 |
| `fighter.clue_lines` | `night_final_clue` (onde), `_clue_1`, `_clue_2` | [ROT] |
| `fighter.dossier`, `clipping`, `entrance_banner` | ids `night_final_*` | [ROT/ART] |
| `fighter.moment` | `{id river, when entrance, river_s 6, river_s_short 2}` | §2 |
| `fighter.signal` | `{rise_text world_mare_sobe, wave_text world_onda, low_text world_mare_baixa, tell_s 1, levels 3, fall_wave true}` | §3.3 |
| `fighter.lines` | `{enter, win, lose, bridge}` | falas do capitão [ROT] |
| `fighter.style` | `{id world_vela, field top_color, option world_vela}` | desafio |
| `fighter.trophy` | `{id ancora_interrogacao, slot 3, sprite/sprite_rare, name/name_rare}` | prateleira (lugar 3 livre) |
| `fighter.press_title`, `menu_layer` | `press_title_final`, `mastro_vela` | como os outros chefes |

### 11.2 Save (continua **v13**, só opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.world.night_final` | `{won, lost, first_win_campaign, challenge, clues}` (a ficha da 10a) | `won ≥ 1` sem `night_w3.won ≥ 1` = conserta o w3 (e w2, w1) como vencidos (degrau nunca volta); `clues` 0–2; tipos errados = padrão com aviso |
- Páginas, carimbo, troféu, título, marco, estilo, fala do Osmar (marca de diálogo de sempre) e a arte da 10c2: **derivados**. Nada gravado à parte.
- **Sem o conteúdo novo** (bloco `hidden` ou save sem a ficha): nenhum campo aparece; `foto.gd` (que já apaga `permanent.black_cat`) fica
  **idêntica** à main. A opção `world_vela` nasce `enabled false` (como a `world_lua_torta` da 10b): não entra no sorteio.

### 11.3 API (no `scripts/estado/chave_mundial.gd`; repasses de 1 linha no GameState; mapa atualizado)
| Função | O que faz |
|---|---|
| `final_aberto() -> bool` / `final_falta() -> String` | §6 (`""`, `"won"`, `"after_campaigns"`) |
| `adv_final(pistas = -1) -> Array` | `[F, A, R, passiva]`; a passiva leva `tide` + `tide.clues = pistas` + `tide.steps` (o `preparar()` resolve §3.2) |
| `chance_final(jog, tatica, n = 500) -> Dictionary` | `{chance, wins, n, cond_wins (desafio), waves_mean}` |
| `briga_previa("night_final")` | ganha `tide_line` (as 3 táticas lado a lado), `preview_n` 500, `river_seen` |
| `briga_lutar` / `luta_atual()` | o resultado ganha `waves`, `wave_hits`; o registro, `wave`, `tide_level`, `low_tide`; `moment` (`river_s` ou curto), `signal`, `lines` |
| `night_prize` | os da 10b + `comic_new` [`comic_w4`, `comic_final`], `cover_stamp_new`, `trophy`, `press_title`, `menu_layer` |
- `chave_mundial_tem_noite`: verdadeiro também com o final aberto e (por vencer ou desafio pendente).
- Motivo da derrota: `reason_final_wave` ("A ONDA TE PEGOU {n} VEZES") + dica de tática (`tip_final_tactic`: a tática de maior chance na prévia).

## 12. O que o Programador e a UI/UX precisam fazer (o Designer não editou código)
| Onde | Mudança |
|---|---|
| `scripts/luta.gd` | §4 (preparar + 3 pontos nos 6 laços + `waves`/`wave_hits`/eventos) |
| `scripts/ronda_data.gd` | ler `nights.world.final` (só com `hidden false`): `requires.after_campaigns`, `tide` (validar números > 0, `every ≥ 2`, `start` 0..every−1), `clue.steps`, `challenge no_wave`, `preview_samples`, `comic_pages`, `cover_stamp` |
| `scripts/estado/chave_mundial.gd` | §11.3; `hidden` → `false` |
| `ui/tela_esconderijo.gd` | cartão CAPÍTULO FINAL (trancado / aberto / DESAFIO), prateleira lugar 3, álbum com as 2 páginas e o carimbo |
| `ui/luta_mundo.gd`, `ui/tela_luta.gd` | entrada A AVENIDA VIRA RIO, fundo que anda (camadas), água em 3 degraus, MARÉ SOBE! / ONDA! / MARÉ BAIXA, âncora em camada, pombo, `fall_wave`, vitória com a vela, derrota |
| `ui/janela_previa_briga.gd` | as 3 táticas com a linha da maré |
| `tests/test_fase10c1.gd` (novo) | §13; o T4 usa `tests/data/fase10c1_casos.json` como o da 10a/10b |
| `tools/ui/audit/` | cartão (3 estados), prévia, entrada, ONDA, maré baixa, prêmio, álbum final (skill `alinhamento-ui`) |

## 13. Casos de teste (Programador / QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | bloco `hidden: true` | jogo idêntico à main; `foto.gd` idêntica; nenhum cartão novo |
| T2 | Cornélio **não** vencido | sem cartão CAPÍTULO FINAL |
| T3 | Cornélio vencido **nesta** campanha | cartão trancado `world_final_lock_river`; sem IR |
| T4 | luta exata (estatística) | `fase10c1_casos.json` (189: sem arte + 6 combinações × 0/1/2 pistas × 3 tamanhos × 3 táticas): `chance_200` e `challenge_200` a ≤ 15 pontos por caso, média ≤ 0,04; `tide` resolvido **exato** |
| T5 | identidade | lutas sem `tide` = main nas mesmas sementes (todas as artes, com e sem passiva dele); com `tide` e todos os mult 1 = sem `tide` |
| T6 | conta da maré | no registro: a 1ª ONDA é o **2º** ataque normal dele; depois o 5º, 8º; contragolpe dele não conta; ONDA esquivada também abre a maré baixa |
| T7 | maré baixa | golpe seu com `t_onda < t ≤ t_onda + low_s` tem `low_tide` e dano × `low_mult` (resolvido); fora disso não |
| T8 | táticas | DEFENSIVO: ONDA × 1,25 e maré baixa × 1; CONTRA: esquiva da ONDA = esquiva × 0,7; AGRESSIVO: × 2,5 e × 2 |
| T9 | jeitos | Canela: ONDA × 1,5 (AGR), maré baixa × 2,4; Contragolpista: × 2,75, × 2,4, esquiva × 0,28 (CON 0,56); sem arte: os de base |
| T10 | prévia honesta | 1.000 lutas a ×50 do Bento de cada combinação: real a ±5 pontos da prévia de 500 |
| T11 | sinais (`qa_10c1_luta_real.gd --blocos`) | entrada 100%; MARÉ SOBE! 100% (1º ataque ou `fall_wave`), também com o jogador ×4; ONDA com aviso de 1,0 s |
| T12 | perder 3× | `clues` 2 (não passa); ONDA 1,5× e maré baixa 3,3 s na prévia e na luta |
| T13 | vencer | ficha, `comic_w4` + `comic_final` (a última do álbum), carimbo FIM DA LENDA, troféu lugar 3, título, marco `mastro_vela`, falas do Capivarão; `chave_mundial_tem_noite` só com o desafio pendente |
| T14 | desafio | vencer com `wave_hits` 0 → troféu raro, `comic_w4_rare`, estilo `world_vela` no próximo discípulo |
| T15 | plano B | com 2ª arte: a luta e a prévia iguais às de quem não tem (ele não trava) |
| T16 | save sujo | `night_final.won` 1 sem w3 = conserta w3/w2/w1; `clues` 9 = 2; tipos errados = padrão com aviso |
| T17 | gravação única | fechar na entrada, no meio ou na cena da vela: nada duplicado nem perdido |
| T18 | critério 2 | o mesmo save no templo, com e sem a noite do Naufrágio: só `permanent.black_cat`, `career.black_cat_hood` e a Lanterna mudam |
| T19 | Osmar | depois da 1ª luta, a fala `osmar_rio` sai 1 vez no dia seguinte; nenhuma fala antiga muda |

## 14. Textos (ids para o Roteirista; todos novos)
| Grupo | Ids |
|---|---|
| Nomes | `night_final_name` (CAPITÃO NAUFRÁGIO), `night_final_nick`, `night_final_anon` |
| Cartão | `world_final_card` (CAPÍTULO FINAL), `world_final_card_sub`, `world_final_lock_river` (O NAVIO AINDA ESTÁ SUBINDO O RIO) |
| Aproximação | `world_occ_final`, `world_spot_final` |
| Letreiros | `night_final_entrance` |
| Falas do capitão | `night_final_line_enter` (`rio à vista!`), `night_final_line_bridge` (`abaixa o mastro!`), `night_final_line_win` (`isso aqui é terra firme?`), `night_final_line_lose` |
| Sinais | `world_mare_sobe` (MARÉ SOBE!), `world_onda` (ONDA!), `world_mare_baixa` (MARÉ BAIXA) — conferir o choque com a **Marisol Maré** |
| Prévia | `night_final_tide_line` (a linha da maré nas 3 táticas, ex.: "DEFENSIVO AGUENTA A ONDA · CONTRA ESQUIVA · AGRESSIVO BATE NA MARÉ BAIXA"), `night_final_clue_effect_1`, `_2` |
| Desafio | `world_ch_final` (VENÇA SEM SER PEGO POR NENHUMA ONDA) |
| Pistas | `night_final_clue` (onde: `tem um navio no meio da avenida.\nninguém sabe como chegou.`), `night_final_clue_1`, `night_final_clue_2` |
| Motivo da derrota | `reason_final_wave` ({n} ONDAS), `tip_final_tactic` ({tática}) |
| Dossiê | `night_final_rap` (a frase de ficha aprovada na 2C), `night_final_headline`, `night_final_witness`, `night_final_clipping` |
| Álbum | `comic_w4_title` (O NAVIO NA AVENIDA), `comic_w4_artist` (Seu Amadeu), `comic_w4_caption`, `comic_final_title` (A CIDADE DESENHOU), `comic_final_artist` (várias mãos), `comic_final_caption`, `comic_cover_stamp_text` (FIM DA LENDA) |
| Prêmios | `trophy_final_name`, `trophy_final_rare_name`, `press_title_final` (ex.: "O VULTO QUE AFUNDOU UM NAVIO EM TERRA FIRME"), nome do estilo `world_vela` |
| Capivarão | `capi_final_unlock`, `capi_final_seen`, `capi_final_win`, `capi_final_loss`, `capi_album_end` (`acabou o álbum.\nvou comprar outro.`), `capi_final_where` |
| Escola | `osmar_rio` (`essa avenida já foi rio. meu pai pescava aí.`; procurar antes fala antiga sobre rio/enchente/mar) |
| 10c2 (só reservar) | `night_final_art_notice` (O CAPUZ APRENDEU UM JEITO) |

## 15. Peças [ART]
- **Capitão (folha no quadro 128×136, pivô 64,130):** guarda, ataque, **ONDA** (âncora erguida 1,0 s e batendo), dano, **K.O. sentado**, **maré baixa**
  (puxando a âncora), vitória dele, entrada. Tapa-olho com olho desenhado, barba em 2 tranças, chapéu de 3 pontas rasgado.
- **Camadas:** âncora + corrente (4–6 quadros, `anchor_at`), pombo (3 quadros, `pombo_at`), bandeira da âncora com "?".
- **Arena do convés** (`arena_noite_final`): parada (avenida, bueiro, sulco, placa `ZONA PORTUÁRIA 38 KM`, semáforo, ônibus) e **navegando** (loop
  de fachadas: padaria, boteco, **garagem com o Osmar**; viaduto; lua refletida); água do convés em **3 degraus**; respingo na amurada.
- **Momento A AVENIDA VIRA RIO:** bueiros cuspindo em fileira, água subindo, amarras estourando, navio desencalhando (não se corta).
- **Vitória:** vela caindo como lençol, vulto sumindo, água descendo pelos bueiros, navio assentando na frente da padaria (não se corta).
- **Derrota:** meia-volta e reencalhe; pombo no chapéu.
- Cartão CAPÍTULO FINAL (navio no quadro de cortiça), retrato do Dossiê, troféu normal/raro (lugar 3), páginas `comic_w4`/`_rare` e
  **`comic_final` (7 quadros, 7 traços)**, carimbo FIM DA LENDA, camada `mastro_vela` do menu (`assets/sprites/menu/parede.json`), sinais
  MARÉ SOBE!/ONDA!/MARÉ BAIXA no padrão dos letreiros da noite.

## 16. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| DN1 | Destrave | **Cornélio vencido + 1 campanha depois** ("o navio sobe o rio"): a lenda quase não cresce depois do Cornélio (+0 a +8), então um `legend_min` novo seria espera sem fim ou nada | `after_campaigns` 0 (abre na hora) |
| DN2 | A 1ª ONDA | **no 2º ataque dele** (a enchente da entrada já é o 1º degrau): a ONDA aparece em 98–100% das lutas e o AGRESSIVO não pula o desafio derrubando antes dela | no 3º ataque (`start` 0): lutas um pouco mais longas, desafio da Mão rápida sobe a ~31% |
| DN3 | Igualar por jeito | **`types`** (força da ONDA/maré baixa por jeito: 36–47% nas 6) | sem igualar: 14% (Canela) a 47% (Clinch) |
| DN4 | Quadro do capitão | **corpo 128×136 + âncora e pombo em camadas**; quadros grandes só nos momentos | 224×200 (cobre o vulto, quebra o `head_point`) |
| DN5 | Nome da passiva | "A MARÉ" (aprovado), com o Roteirista conferindo a **Marisol Maré** | "MARÉ CHEIA" |

## 17. Resumo
- **Capitão Naufrágio**, 40T/18T/32T (**90T = 1,94× o Cornélio**), 1 fase, cartão próprio CAPÍTULO FINAL. Abre **na campanha seguinte ao
  Cornélio** (DN1). Prévia de **500 sementes** (honesta: −1,3 a +3,8 pontos).
- **A MARÉ:** a enchente da entrada é o degrau 1; o **2º ataque** dele é a **ONDA** (2,5×, esquiva 0,35×), depois 1 a cada 3; **MARÉ BAIXA** 1,8 s em que
  você bate 2×. **Tática:** DEFENSIVO aguenta (ONDA 1,25×, sem maré baixa); CONTRA esquiva (0,7×) e pune; AGRESSIVO leva a ONDA e bate na maré
  baixa. Nenhum sorteio novo; sem `tide` o motor é idêntico (280 lutas, 0 diferentes).
- **Calibre (×50 do Bento, ~84T, ~p86 do templo):** **36–47%** nas 6, melhor tática variando (CON no Boxe, DEF no JJ e no Clinch, AGR na Canela),
  **melhor − pior 16–35 pontos**. Pistas: 1 → mediana 58%, 2 → 63%. **Desafio (nenhuma ONDA): 0–20%.**
- **Toda luta:** entrada A AVENIDA VIRA RIO (100%), MARÉ SOBE! (100%, com `fall_wave` para quem derruba antes), ONDA em 98–100%.
- **Prêmios só visuais:** ficha, `comic_w4` + **`comic_final` "A CIDADE DESENHOU"** (última página), carimbo **FIM DA LENDA**, âncora com "?" no
  lugar 3, título, mastro com a vela no menu, camiseta `world_vela`. A arte do Gato Preto chega na 10c2, **derivada da vitória**.
- Save v13 só com `permanent.black_cat.world.night_final`; `foto.gd` idêntica. Dados gravados com `hidden: true`.
