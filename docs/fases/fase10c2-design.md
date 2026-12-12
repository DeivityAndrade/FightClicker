# Fase 10c2 — A arte do Gato Preto: O LENÇOL (design)

Base: `fase10c2-escopo.md` (23 critérios, E1–E5), `fase10c2-storyboard.md` (tempos do pano, §6.6), `fase10c-conceito.md` §1.2/§2,
`fase9a-design.md` (plano B), `fase10c1-design.md` (Visitante, `art_prize`). Textos: `fase10c2-textos.md` (Roteirista).
Simulador: `tools/sim/fase10c2_sim.py` (seções `forca planob raros ver honesta ident teto exportar`). Casos exatos: `tests/data/fase10c2_casos.json`.

Nome: **O LENÇOL** (decisão do dono; o Roteirista tinha sugerido PANO CEGO) = a passiva, tipo de dados `sheet`. Amostra de arte do pano
aprovada pelo dono (critério 20). Onde o `fase10c2-textos.md` diz PANO CEGO, ler O LENÇOL.

---

## 1. Em uma frase
A 3ª opção de 2ª arte (só depois de vencer o Visitante, com o `lin_mentor`): **a cada 3 golpes que você leva, um pano escuro cobre o adversário
por 1,2 s**; coberto, ele não ataca nem esquiva, você bate em dobro de ritmo e, com ele abaixo de 40% da vida, cada soco seu tem chance de K.O.
Como toda 2ª arte, só entra **como plano B** contra quem trava o seu jeito, e só se for melhor (regra da 9a, sem mudança).

## 2. Decisões
| # | Decisão | Fica assim |
|---|---|---|
| E1 | O LENÇOL à noite | **Uma regra só** (recomendação do Diretor): a 2ª arte escolhida vale de dia e de noite |
| E2 | Pano de dia | o mesmo pano escuro |
| E3 | Como fecha a luta | o pano sai primeiro (0,15 s), ele cai à vista, K.O. padrão. O motor não muda: o `finish` é `sheet_ko` no tempo do golpe |
| E4 | Visitante | **sem trava** (o raro dele com a arte ficou em 8% ≤ 20%, §8.3). Nada de `plan_b_pano_slip` |
| E5 | D1, D3, D4 | confirmados: plano B só quando travam; Soberano e Açougueiro travam tudo; sem minigame |
| **E6 (novo)** | Quem trava os 6 jeitos ganha a entrada `locks.sheet` | **Soberano, Açougueiro e também o Magno** (`adv_sumico` trava os 6 jeitos). Sem a entrada, o pano viraria plano B contra os três (a regra da 9a só fecha o plano B com entrada no tipo dele). Com ela as lutas ficam idênticas (§8.6) e a fase 1 do Cornélio (= Magno) também. Visual do Magno: ele some, o pano não teria onde cair; a entrada resolve |
| **E7 (novo)** | **3 pontinhos, não 4** | Com 4, o pano caiu em só 53–60% das lutas com plano B no jogador ×2 e em várias ×1 a luta acabava antes (critério 13). Com 3 o pano cai em 93–100% (§8.4). O storyboard troca "4" por "3": os pontinhos apagam 1 a cada 0,4 s |
| **E8 (novo)** | Custo fixo: **dano −20% a luta inteira** (`damage_mult 0,8`) | É o "preço" da passiva, como a Contragolpista (0,80) e a Mão Rápida (0,88). Sem ele o pano era a melhor 2ª arte em 5–6 das 6 combinações (critério 16) |
| **E9 (novo)** | O James estuda o pano | Se a escola vence o James com o plano B O LENÇOL, ele estuda `sheet` (regra da 9a2: "plano B incluso"). Entrada nova `study.sheet` (§6.4). Na prática nada trava (o seu jeito principal não é `sheet`): ELE ESTUDOU: O LENÇOL. VOCÊ MUDOU: SÓ A GUARDA |

## 3. A mecânica (7º laço do motor)

### 3.1 Quando o laço roda
Só quando a passiva em uso na luta (`cen.pas`) tem `type == "sheet"`, ou seja, quando `motor_para()` escolheu o motor B com a 2ª arte
`gato_preto`. Sem a arte, ou contra quem não trava, nenhuma luta muda (critério 7).

### 3.2 Regras (ordem dos eventos = a do motor de hoje)
O laço é o laço sem arte (`_rodar_base`: 4 sorteios por ataque `r_esq, r_crit, r_var, r_arte`, contragolpe antes do ataque no empate, jogador antes
do adversário) com o **pano** como pseudo-evento (tipo −1) que **não sorteia** e vem **antes** de tudo no empate.

| Regra | Detalhe |
|---|---|
| **Contador** | `pano += 1` a cada golpe **dele que entra** em você (acerto, crítico ou contragolpe) e **não te derruba**. Esquiva sua não conta. Não conta enquanto o pano está pendente (lançando ou esperando o round), coberto, ou cheio sem tempo |
| **Cheio** (`pano == hits_to_fill`) | `pano = 0`; `L = t + launch_s` (o pano voa); `fim = min(L + cover_s, fim_do_round(L))` |
| **Pouco tempo no round** | se `fim_do_round(L) − L < min_cover_s`: no último round → `full_no_time = true` (pontinhos cheios piscando até o fim, o pano nunca cai, nada mais conta); senão `L = fim_do_round + round_wait_s` (depois do LUTEM!) e `waited = true` |
| **Cobre** (evento em `L`) | grava `covers += [[t_do_acerto, L, fim, waited]]`; o seu próximo ataque sai **na hora** (`prox_jog = min(prox_jog, L)`); o dele vai para **`max(prox_dele, fim)`** (não ataca coberto; se o ataque dele caía no meio, sai no fim da cobertura) |
| **Coberto** (`L ≤ t < fim`) | seus ataques: esquiva dele = 0, intervalo = `attack_interval × cover_interval_mult` (1,8 × 0,5 = 0,9 s). Dano normal (tática, crítico, guarda dele) |
| **K.O. debaixo do pano** | golpe seu coberto que **não** derruba por dano, com a vida dele `≤ ko_life_max × vida_max` → `attempts += 1`; se `r_arte < ko` → K.O., `finish = "sheet_ko"` |
| **Fim da cobertura** | no `fim` (o resto se perde no gongo: a cobertura nunca atravessa o round). Os pontinhos já estão zerados; o próximo golpe dele acende o 1º |
| **O golpe que te derruba** | não acende pontinho e nunca dispara o pano |
| **Guarda dele** (Bento, Visitante, James) | vale debaixo do pano como fora (o soco do Visitante quica no 1º round: número cinza) |
| **Vida inicial** (`cen.life0`, 10b) | vale igual |

### 3.3 Fórmulas
```
F   = clamp(2 · Força_sua / (Força_sua + Resistência_dele), ko_strength_min, ko_strength_max)   # atributos efetivos da luta
ko  = min(ko_cap, ko_base · F · tactics[tática].ko_mult)
fim_do_round(L) = (floor(L / round_length) + 1) · round_length   (no último round = time_limit)
prévia "enche em" ≈ hits_to_fill · attack_interval / acerto_dele,   acerto_dele = 1 − esquiva_sua_contra_ele
como 2ª arte (plano B): ko_base·m, ko_cap·m;  m = plan_b.base_mult (0,6) + nós plan_b_bonus (até 0,8). O resto fica inteiro
```
O pano depende **do adversário**: contra quem acerta muito (lento ou forte demais para esquivar) enche em ~5 s; contra quem erra, quase nunca.
Força fecha (K.O.); Resistência é o que te deixa de pé até encher.

### 3.4 Números (dados: `data/linhagem.json` → `black_cat_art.passive`)
| Campo | Valor | O que é |
|---|---|---|
| `type` | `"sheet"` | tipo novo (o 7º laço) |
| `damage_mult` | **0,8** | seu dano a luta inteira (E8) |
| `taken_mult` / `interval_mult` / `need_ahead` | 1,0 / 1,0 / 0 | como as outras passivas (lidos por `aplicar_passiva`) |
| `hits_to_fill` | **3** | golpes dele para encher (E7) |
| `launch_s` | 0,3 | do 3º golpe até cobrir (storyboard L1–L3) |
| `cover_s` | **1,2** | tempo coberto |
| `cover_interval_mult` | 0,5 | seu intervalo coberto (0,9 s) |
| `min_cover_s` | 0,4 | menos que isso no round → espera o próximo |
| `round_wait_s` | 0,9 | espera depois do gongo (= o letreiro do round) |
| `ko_life_max` | **0,4** | K.O. só com ele ≤ 40% da vida |
| `ko_base` / `ko_cap` | **0,30 / 0,45** | chance por golpe coberto (×1); plano B ×0,6 = 0,18 / 0,27; ×0,8 = 0,24 / 0,36 |
| `ko_strength_min` / `max` | 0,5 / 1,5 | o fator de força |
| `tactics.{aggressive,defensive,counter}.ko_mult` | 1,0 / 1,0 / 1,0 | (gancho para ajuste; hoje neutro) |

Ladder de ajuste se o QA ou o dono acharem forte: 1º `ko_base/ko_cap` (0,30/0,45 → 0,25/0,38), 2º `cover_s` (1,2 → 1,0), nunca o destrave.

## 4. Respostas ao storyboard (§6.6) e casos de borda
| Pergunta | Resposta |
|---|---|
| Pano só com ele de pé, solto e visível | **No motor ele está sempre de pé e solto** com o plano B O LENÇOL: o laço `sheet` não tem clinch, queda nem chão (esses são das passivas principais, que não rodam no plano B) e nenhum adversário agarra sozinho. O único "sumido" é o Magno, que pela E6 nunca vê o pano. A tela não precisa de espera: o pano cai em `covers[i][1]` |
| Ele não ataca nem esquiva coberto; K.O. à vista | sim (§3.2). O resultado do K.O. é o do motor; a tela tira o pano em 0,15 s antes de congelar |
| Gongo durante a cobertura | o resto **se perde** (`t1` = fim do round). Pontinhos já zerados |
| O contador atravessa o round? | **sim** (2 pontinhos no fim do round 1 continuam no round 2). Cheio com menos de 0,4 s no round: o pano cai 0,9 s depois do início do próximo (`waited`). No último round: `full_no_time` |
| O que enche | só golpe **dele que entra** em você (acerto, crítico, contragolpe). Defesa/esquiva não. O golpe que derruba não |
| Visitante: ESCORREGOU! com o pano | nunca acontece: no plano B o seu jeito de agarrar não roda. BOING! fica mudo coberto (storyboard §3) |
| Critério 13 | medido no §8.4 |

Tempos da tela (storyboard §7), só com a troca da E7: **3 pontinhos**, apagam 1 a cada `cover_s / 3` = 0,4 s; cobertura cortada no gongo apaga
o que sobrou junto com a saída de 0,15 s.

## 5. Escolha, noite, save, aviso, minigame
| Item | Regra |
|---|---|
| **Quem vê a 3ª escolha** | `segundas_artes_para(arte)` = as de hoje + `"gato_preto"` quando `permanent.black_cat.world.night_final.won ≥ 1` (derivado, `art_prize` da 10c1). A fileira inteira continua exigindo o `lin_mentor` (efeito `second_art`) como hoje |
| **Mentor** | não há mentor do roster: o cartão mostra o capuz no prego, `ENSINA: O CAPUZ` (`art_gato_preto_teacher`). Sem fala de mentor (`linhagem.mentor.lines` não tem `gato_preto`: pular). Marco `second_art_gato_preto_taught` como as outras |
| **Passiva do plano B** | para as artes de hoje = passiva 1 de `arts.json`; para `gato_preto` = `linhagem.black_cat_art.passive`. `gs.motor_b` montado igual (× `mult`, `extra 0`) |
| **Noite** (E1) | a 2ª arte escolhida vale na noite como de dia. Na noite o pano só pode entrar contra: Cornélio (lê o seu jeito), Visitante (trava 5 jeitos) e os da rua/Ringue com 1 trava (`adv_iron_chin`, `adv_wide_base`, `adv_slippery`). Magno/Açougueiro: E6 |
| **Save** | `career.second_art` aceita `"gato_preto"`. Validação: sem `night_final.won ≥ 1` → removida com o aviso de sempre. Nada novo gravado |
| **Aviso único** `night_final_art_notice` | quem vence o Visitante com a 10c2: 1 linha a mais na janela de prêmio do FIM DA LENDA. Quem já tinha vencido: aviso 1 vez ao abrir o Esconderijo. "1 vez" = marco da escola `night_final_art_notice` (a lista de marcos de sempre; a janela de prêmio também grava o marco) |
| **Minigame** (critério 19) | `treino_fora._fator_arte`: se a 2ª arte **não tem** minigame (`invite.kinds[*].art` nunca é `gato_preto`), o fator da principal é **1** (sorteio idêntico a quem não tem 2ª arte). Regra nova de 1 linha, só dispara com `gato_preto` |
| **Meta 7b2** | vitória com plano B não conta (como hoje) |
| **James** | `tipo_da_luta` devolve `sheet` quando venceu no plano B O LENÇOL; `study.sheet` (§6.4); `NOME_JEITO["sheet"]` = `passive_gato_preto_name` |

## 6. Contrato de dados (o que o Programador cria; os valores são do Designer)

### 6.1 `data/linhagem.json`
```json
"black_cat_art": {
  "_doc": "10c2: a 2a arte do Gato Preto (O LENCOL). Aparece como 3a escolha com night_final.won >= 1 (derivado). So plano B. Passiva = o 7o laco (type sheet, docs/fases/fase10c2-design.md §3).",
  "id": "gato_preto",
  "requires": {"night_final_won": 1},
  "teacher_text": "art_gato_preto_teacher",
  "name_text": "art_gato_preto_name",
  "icon": "art_gato_preto",
  "passive": {
    "id": "gato_preto_1", "name": "passive_gato_preto_name", "line": "passive_gato_preto_line",
    "type": "sheet", "damage_mult": 0.8, "taken_mult": 1.0, "interval_mult": 1.0, "need_ahead": 0,
    "hits_to_fill": 3, "launch_s": 0.3, "cover_s": 1.2, "cover_interval_mult": 0.5, "min_cover_s": 0.4, "round_wait_s": 0.9,
    "ko_life_max": 0.4, "ko_base": 0.3, "ko_strength_min": 0.5, "ko_strength_max": 1.5, "ko_cap": 0.45,
    "tactics": {"aggressive": {"ko_mult": 1.0}, "defensive": {"ko_mult": 1.0}, "counter": {"ko_mult": 1.0}}
  }
}
```
e em `plan_b.fields`: `"sheet": ["ko_base", "ko_cap"]`. Os nomes de chave de texto e o ícone são sugestão (o Programador alinha com o Roteirista).
O simulador já lê `black_cat_art.passive` e `plan_b.fields.sheet` quando existirem.

### 6.2 Entradas `locks.sheet` (E6, só dados)
| Arquivo | Adversário | Entrada |
|---|---|---|
| `data/league_national.json` | `adv_champion` (Soberano) | `"sheet": {"ko_base": 0.5, "ko_cap": 0.5}` |
| `data/ronda.json` | `adv_acougueiro` (Açougueiro) | `"sheet": {"ko_base": 0.5, "ko_cap": 0.5}` |
| `data/ronda.json` | `adv_sumico` (Magno) | `"sheet": {"ko_base": 0.6, "ko_cap": 0.6}` |
O valor não é usado (o plano B nunca entra contra quem tem a entrada); só existir importa. A prévia segue "ELE TRAVA OS DOIS JEITOS".
Conferir o validador de passiva do adversário (`_validar_passiva_adv`): aceitar o tipo `sheet` em `locks`/`study`.

### 6.3 Tela do pano (storyboard §6.5) — `data/linhagem.json` → `black_cat_art.sheet_view`
`{"fly_s": 0.10, "cover_s": 0.10, "out_s": 0.20, "ko_out_s": 0.15, "wiggle_fps": 5, "sink_s": 0.10, "pips": 3, "pip_drain": true,
"size_by_height": [64, 96, 124]}` — o tempo coberto **não** fica aqui: vem do resultado (`covers`). `pips` tem de ser igual a `hits_to_fill`
(o validador confere).

### 6.4 James (`data/league_national.json`, `adv_blindado_study.study`)
`"sheet": {"ko_base": 0.25, "ko_cap": 0.25}` (E9).

## 7. Motor e API (Programador)
| Onde | O quê |
|---|---|
| `scripts/luta.gd` | `_rodar_sheet` (7º laço, §3.2) chamado de `_rodar_arte` quando `P.type == "sheet"`; mesmos 4 sorteios por ataque; o evento de cobrir não sorteia |
| Resultado | `finish "sheet_ko"`, `covers` (`[[t_do_acerto, t0, t1, waited]]`), `full_no_time`, `attempts`; eventos com `sheet` (pontinhos depois do golpe), `covered`; evento `{t, who: -1, type: "sheet_on", until}` |
| Estado / prévia (`estado_arte`) | `{kind "sheet", hits_to_fill, cover_s, launch_s, str_factor, ko_chance, ko_life, opp_hit, fill_s}`; a prévia mostra "PLANO B: {nome}" (já existe) |
| `scripts/estado/linhagem.gd` | lista `gato_preto`; passiva do plano B vinda de `black_cat_art`; validação do save; `tipo_da_luta` |
| `treino_fora.gd` | fator 1 quando a 2ª arte não tem minigame (§5) |
| Motivo da derrota | `pano < 3` e nunca cobriu → `reason_passive_pano_short` ({n} de 3); cobriu e ele ficou de pé → `reason_passive_pano_held`; nunca ≤ 40% → `reason_passive_pano_never_hurt` (o Roteirista troca 4 → 3 e 60% → 40%) |
| Testes | `tests/test_fase10c2.gd` lendo `tests/data/fase10c2_casos.json` (§9); `foto.gd` idêntica sem a arte; save de teste próprio |
| Mapa | `docs/codigo/mapa.md` ganha a seção 10c2 |

## 8. Medições (simulador `tools/sim/fase10c2_sim.py`)
Pontos de medida da 9a/9b: vetor de atributos com que o robô da 9b lutou a liga mundial (`fase9b_vetores.json`), × fator; Visitante ×50,
Cornélio ×30 (vetor do Bento, calibre da 10c1/10b). Melhor tática; 200 sementes (Visitante 500).

### 8.1 Critério 15 — mais fraca que uma principal (O LENÇOL ×1 como se fosse a passiva principal, contra o adversário livre)
| Vetor (×0,85) | contra | mediana das 6 principais | O LENÇOL ×1 |
|---|---|---|---|
| Boxe Mão rápida | Bento / Pião | 84% / 45% | 90% / 6% |
| Boxe Contragolpista | Bento / Pião | 89% / 66% | 92% / 34% |
| JJ Finalização | Bento / Pião | 58% / 42% | 76% / 31% |
| JJ Por cima | Bento / Pião | 70% / 42% | 82% / 32% |
| MT Canela | Bento / Pião | 62% / 22% | 36% / 2% |
| MT Clinch | Bento / Pião | 92% / 25% | 96% / 2% |
Abaixo da mediana em 7 de 12 pontos; **na média −9,8 pontos** (24 pontos com o ×1,0: −5,6). Acima só contra o Bento livre, que bate forte e
enche o pano sozinho — o caso em que o pano existe. Contra quem erra (Pião, ágil) ele quase nunca cai. Leitura: mais fraca que uma principal na
média, e muito dependente do adversário (é o desenho da arte).

### 8.2 Critério 16 — o dia de quem tem a arte (Cadeado, Pião, Maré, Bento ×0,85, plano B ×0,6; escolha do robô)
| Combinação | 2ª arte A | 2ª arte B | O LENÇOL | Melhor |
|---|---|---|---|---|
| Boxe Mão rápida | Fin 35,8% | Canela 33,9% | 29,2% | Fin |
| Boxe Contragolpista | Fin 50,4% | Canela 50,4% | 50,7% | empate triplo |
| JJ Finalização | Mão 32,2% | Canela 32,6% | 33,5% | O LENÇOL |
| JJ Por cima | Mão 36,5% | Canela 36,5% | 38,5% | O LENÇOL |
| MT Canela | Mão 29,6% | Fin 28,2% | 25,6% | Mão |
| MT Clinch | Mão 39,6% | Fin 38,2% | 37,9% | Mão |
Contagem: Mão 2,0, Fin 1,3, Canela 0,3, O LENÇOL 2,3 → **maior fatia 39% (≤ 50%)**, O LENÇOL melhor em **3 de 6 (≤ 3)**, sempre por ≤ 2 pontos.
Tempo até o Bento: a arte só existe depois do Visitante, que vem depois do cinturão mundial → **não muda** (21% da 9b, ≤ 28%).
Tabela completa (com ×1,0 e ×0,8): `python tools/sim/fase10c2_sim.py planob`.

### 8.3 Critério 17 — raros com a arte (desafio, a maior das 3 táticas)
| Raro | Ponto de calibre | Sem 2ª arte | Com O LENÇOL ×0,6 / ×0,8 | Meta |
|---|---|---|---|---|
| Visitante (VENÇA COM METADE DA VIDA) | ×50 | 2–8% | **2–8% / 2–8%** (vitória sobe até +11: MT Clinch 39 → 50%) | ≤ 20% |
| Cornélio | ×30 | 2–9% | **1–15% / 1–15%** (Boxe Mão rápida 4 → 15%) | ≤ 20% |
| Ringue (Açougueiro, Vampiro, Lobo) | — | — | **iguais**: o Açougueiro tem `locks.sheet` (E6) e os outros não travam nada (sem plano B) | — |
| Chave mundial: Magno / Nonato | — | — | **iguais**: Magno E6; Nonato só tem guarda | — |
Visitante: sem trava (E4). A vitória normal sobe em quem já tinha plano B fraco contra ele (Clinch, Contragolpista); o desafio não.

### 8.4 Critério 13 — o pano cai ≥ 1 vez antes do fim (300 lutas, melhor tática, ×0,6)
| Caso | Lutas em que o pano cai | 1º pano (mediana) |
|---|---|---|
| Plano B escolhido (JJ Por cima × Bento ×0,85; MT Clinch × Bento ×0,85; MT Clinch × Visitante ×50) | **100% / 100% / 93%** | 4,8–5,7 s |
| Forçado em todas as 12 combinações-adversário, jogador ×1 | 92–100% | 4,8–5,7 s |
| Jogador ×2 | o plano B **nunca é escolhido** (a principal já vence 100%); forçado: 3–82% (a luta acaba por dano em ~6 s) | — |
Com 4 pontinhos o forçado ×1 caía para 53–100%: daí a E7. No ×2 a regra "só se for melhor" já tira o pano da luta, então o jogador forte não vê
um pano que não precisa.

### 8.5 Critério 8 — prévia honesta (1.000 lutas, sementes novas)
Bento ×0,8/0,85/0,9/0,95 e Visitante ×48/50/52/55, as 6 combinações (48 pontos): 17 com plano B O LENÇOL, **média 2,0 pontos, pior 6,1**
(JJ Por cima × Bento ×0,85: prévia 30,5%, real 24,4%). Os outros 16 ≤ 4,8. O 6,1 é a "maldição do vencedor" da regra da 9a (o motor B é
escolhido porque foi melhor **nas mesmas 200 sementes** da prévia; com 2.000 sementes a principal seria a melhor ali). Sem a arte o pior ponto
da mesma grade já é 6,4 (MT Canela × Visitante ×55, idêntico à 10c1). **Para o QA:** medir o critério 8 nos pontos do 9a/10c1 (Bento ×0,85,
Visitante ×50); se o JJ Por cima × Bento ×0,85 passar de 5, é o caso conhecido acima, não erro do motor.

### 8.6 Critério 7 — idênticas
Soberano, Açougueiro e Nonato, 6 combinações × 3 táticas × 200 sementes, com e sem O LENÇOL de 2ª arte (×0,8): **18 de 18 idênticas**.

### 8.7 Critério 18 — teto (24 jogadores, tudo junto + 2ª arte ×0,8, 4/s e 3/s, CENTRO cheio e vazio)
Robô de força com a arte ligada desde o começo da campanha (pior caso: nas campanhas depois do Visitante a escada recomeça nos regionais com a
2ª arte), LINHAGEM cheia (×0,8), plano B pela regra de sempre. Pior trecho por combinação, 4/s:
| Combinação | CENTRO cheio: tudo_max / + O LENÇOL | CENTRO vazio (R1): tudo_max / + O LENÇOL |
|---|---|---|
| Boxe Mão rápida | 7,4% / 7,5% | 5,9% / 8,8% |
| Boxe Contragolpista | 8,2% / 6,1% | 5,2% / 5,0% |
| JJ Finalização | 6,8% / 6,8% | 5,0% / 5,3% |
| JJ Por cima | 4,9% / 6,0% | 5,7% / 6,0% |
| MT Canela | 3,8% / 3,8% | 7,5% / 7,5% |
| MT Clinch | 5,5% / 7,3% | 5,1% / **10,4%** |
**Critério 18: pior trecho com O LENÇOL = 7,5% (≤ 10%).** R1 (só informado, como pede o escopo): 10,4% no MT Clinch contra a Sabão regional
(`adv_slippery` trava o Clinch → o pano entra de plano B). No Boxe Mão rápida a 3/s CENTRO vazio as **outras** 2ªs artes já dão 11,5–11,6% e
O LENÇOL também 11,6%: o R1 é do CENTRO vazio, não da arte. Comando: `SIM_10C2_TETO=1 SIM_NF=24 SIM_CPS=4 SIM_CTR_F=1,0 python -I
tools/sim/fase10c2_sim.py teto` (`SIM_10C2_TETO_B=sheet,boxing,bjj,muay_thai` compara com as outras 2ªs artes).

## 9. Casos de teste (`tests/data/fase10c2_casos.json`)
Gerado por `fase10c2_sim.py exportar` com os números da §3.4.
| Bloco | Conteúdo |
|---|---|
| `passive`, `plan_b_fields`, `plan_b` | a passiva e as versões ×0,6/0,7/0,8 |
| `exatos` (128) | 120 lutas aleatórias (com guarda 1–2 rounds e `life0` < 1 em parte) + 8 bordas: `pontos_com_2_panos`, `ko_debaixo_do_pano`, `terceiro_golpe_derruba_sem_pano`, `contra_ataque_com_pano`, `guarda_1_round_life0`, `espera_o_round` (launch 0,5 → espera 0,9 s), `cheio_sem_tempo_no_fim`, `cobertura_cortada_no_gongo`. Fins: 83 dano, 25 pontos, 20 `sheet_ko`; 115 com pano |
| Uso | `Luta.lutar_com_sorteios` com `passive` do caso; adversário só com `guard` quando não nulo; `life0` = vida inicial. Esperado **exato (1e-6)**: `win, ko, t_ko, t_end, pct_*, finish, attempts, covers, full_no_time, events` (`[t, quem (-1 = cobre), tipo, contragolpe, dano, vida_depois (no sheet_on: t1), pontinhos depois, coberto, finish]`) e `est` |
| `rule` (36) | `usa_b(tipo_principal, "sheet", passiva_dele)`: Bigorna, Soberano, Açougueiro, Nonato, Visitante, trava > 1 |

## 10. UI/UX (com a skill `alinhamento-ui`)
| Tela | O quê |
|---|---|
| Academia, fileira 2ª ARTE | 3º cartão **ENSINA: O CAPUZ** (capuz no prego); fileira alinhada com 3 e 4 cartões |
| Prévia | "PLANO B: {nome}" (1 linha, já existe); Soberano/Açougueiro/Magno: "ELE TRAVA OS DOIS JEITOS" |
| HUD da luta | **3 pontinhos** 7×7 (passo 9 px) + ícone 9×9 ao lado da sua vida; piscam cheios; apagam 1 a cada 0,4 s coberto |
| Pano em cena | camada por cima do adversário (pivô dele, `size_by_height`); K.O./gongo esperam a saída de 0,15 s; régua de avisos do storyboard §4 |
| Aviso único | janela de prêmio do FIM DA LENDA (+1 linha) e aviso ao abrir o Esconderijo |
| Estados do `ui_audit` | academia com 3/4 cartões, prévia com plano B, HUD 0/1/3 pontinhos, pano em cena P/M/G, aviso em cena |

## 11. Para o dono decidir
Já decidido: nome **O LENÇOL**; amostra do pano aprovada.
1. **E6, E7, E8, E9** (§2): a entrada do Magno, 3 pontinhos (não 4), dano −20% e o James estudando o pano.

## 12. Resumo
- **O LENÇOL:** 3 golpes levados → o pano cobre o adversário **1,2 s** (0,3 s depois do 3º golpe); coberto ele não ataca nem esquiva
  e você bate a cada 0,9 s; com ele ≤ 40% da vida, cada soco coberto tem **18–27% de K.O.** no plano B (×0,6; 30–45% ×1). Custo: **dano −20%**.
- Só plano B, de dia e de noite; sem trava no Visitante; Soberano, Açougueiro e Magno travam (E6).
- Medidas: melhor 2ª arte em **3 de 6** combinações, maior fatia **39%**; abaixo da principal mediana na média (−9,8 pontos); raros **≤ 15%**
  (Visitante 8%, Cornélio 15%); pano cai em **93–100%** das lutas com plano B; prévia: média 2,0, pior 6,1 (caso conhecido); 18/18 idênticas;
  teto 7,5% (≤ 10%; R1 CENTRO vazio 10,4%, informado).
