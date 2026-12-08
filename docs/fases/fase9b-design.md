# Fase 9b — Liga mundial: design

Designer de Jogo, 2026-12-07. Base: `fase9-escopo.md` (§3.2, critérios 9–12 e 21–23, §7 riscos, **Decisões do dono 2026-12-06**: D5 o campeão
mundial é uma lenda das histórias do Osmar), **`fase9b-conceito-v2.md`** (Conceito 1, **Bento Arrimo, "O Poste do Cais"**, escolhido pelo dono em
2026-12-07; visual v3 aprovado em 2026-12-07; §1.1 homenagem x cópia), `fase9b-conceito.md` §2–3 (liga, arena, adversários, histórias; nomes
aprovados), `fase9a-design.md` (plano B; D5: critério 6 medido de novo aqui, 28% aceito), `fase9a1-revisao.md` (§7: toda trava medida no motor real;
nunca mexer na força total do Açougueiro), `fase8b1-design.md` (liga nacional, molde), `fase8b2-design.md` (complexo), `fase8b4-design.md` (o "momento").
Simulador: **`tools/sim/fase9b_sim.py`** (roda em cima do `fase9a_sim.py`, **só acrescenta**). Motor real: **`tools/sim/fase9b_motor.gd`** (lê
`tools/sim/fase9b_vetores.json`, gerado pelo simulador). Dados: **`data/league_world.json`** (novo).
**[TXT:...]** = texto do Roteirista (rascunhos do conceito já gravados no JSON). **[ART]** = Diretor de Arte / Artista. **[UI]** = Designer UI/UX.

## 0. A ideia em uma frase
Quem vence o campeão nacional muda para o complexo, e **do complexo sai a liga mundial**: 4 lutas no **ESTÁDIO DAS MIL BANDEIRAS**. Cada um dos 3
mundiais **fecha uma arte inteira** (os dois jeitos dela): quem luta com aquela arte precisa aguentar ou usar o **plano B** da 9a. O campeão,
**Bento Arrimo**, estivador de 66 anos, **lê o seu jeito principal e o trava**, e ainda fecha a guarda nos **2 primeiros rounds**: o plano B passa.
Vencer o Bento dá o **cinturão mundial**, "TEMPLO NA MONTANHA LIBERADO" (a mudança é da 9c) e zera a placa **DIAS SEM CAIR**.

| Ordem (índice) | id | Nome (aprovado) | Perfil | F / A / R | Total | Passiva (id) | O que faz |
|---|---|---|---|---|---|---|---|
| 14 | `opp_mun_1` | Cássio Trinco, **O Cadeado** | RÁPIDO | 4,8B / 5,6B / 5,6B | **16B** | `adv_padlock` | fecha o **Boxe**: K.O. de embalo ×0,25 e K.O. de contragolpe ×0,25 |
| 15 | `opp_mun_2` | Bartolomeu Eixo, **O Pião** | RESISTENTE | 17,5B / 14B / 38,5B | **70B** | `adv_spin` | fecha o **Jiu-jitsu**: finalização ×0,25 e queda ×0,25 |
| 16 | `opp_mun_3` | Marisol Maré, **A Maré** | FORTE | 140B / 70B / 140B | **350B** | `adv_tide` | fecha o **Muay Thai**: rodado ×0,25 e clinch ×0,3 |
| 17 | `opp_mun_champ` | **Bento Arrimo**, O Poste do Cais | RESISTENTE | 430B / 430B / **575B** | **1,435T** | `adv_legend_read` | **guarda 2 rounds ×0,6 + lê o seu jeito principal** (trava dele) |
Para comparar: Soberano (campeão nacional) 9,2B; Açougueiro 7,7B. Ao chegar ao complexo o robô tem ~9B e a Comissão técnica (8b2) multiplica o treino
por 16–93 em 10 min: o robô luta com o Cadeado com ~20B, com o Pião com ~70B, com a Maré com ~370B e com o Bento com ~1,4T (§8). A reserva
**A Costureira** (Ofélia Rebite) não entra: com 3 artes, 3 mundiais fecham uma cada.

## 1. Como a liga abre
- A escada passa a ser `opponents.json` (6) + `league_regional.json` (4) + `league_national.json` (4) + **`league_world.json` (4)**. O índice só cresce:
  14 = Cadeado, 17 = Bento, 18 = escada completa. **Arquivo ausente = jogo da 9a.** `after: "opp_nac_champ"`, `location: "elite"`.
- **Sem regra nova de abertura:** depois do Soberano o próximo adversário pede o complexo; o jogo já faz o resto (`estado_escada() == "move"`): o HUD mostra a
  mudança, o relógio **não conta** enquanto o jogador não muda (B3 da 5.3) e a data da 1ª luta mundial sai na chegada. Quem já está no complexo com o
  índice 14 (o "fim" da 8b2) abre com o Cadeado e **folga cheia** (`fight_day` −1 vira data nova, regra da 5.3).
- **Some o "CAMPANHA COMPLETA"** no complexo enquanto houver mundial: o HUD mostra `PRÓXIMA LUTA MUNDIAL: {d} DIAS` [TXT:league_world_next].
- **Janela de vitória do Soberano:** ganha o convite [TXT:league_world_invite_title] "CONVITE: LIGA MUNDIAL" / [TXT:league_world_invite_line]
  "O MUNDO INTEIRO VAI ASSISTIR. SEM PRESSÃO.", no lugar do `belt_national_soon` quando a liga existe.
- **Osmar:** marco `world_league_opened` na 1ª chegada ao complexo com a liga (1 vez na linhagem), 1 balão [TXT:cl_liga_mundial] (gatilho com
  `priority 9, defer`, como o `national_league_opened`; sai depois do `cl_primeiro_complexo`). Save antigo parado no complexo: ao carregar.
- **Dias de preparo** (regra da 5.3; `prep_days_bonus` e `league_prep_days_bonus` valem): **12 / 12 / 14 / 14** (6 / 6 / 7 / 7 min de sala; a liga
  cabe em ~26 min de complexo).
- Perder um mundial encerra a carreira como hoje (Legado ×0,5); passar o posto no vermelho do dia também. Convite do Osmar e AQUECIDO seguem.
  Patrocínio: +50% do prêmio base, como em qualquer vitória.

## 2. Arena mundial
`fight_arena: "arena_mundial"` (`arena_da_liga(opp)` já é por liga desde a 8b1). Nome aprovado: **ESTÁDIO DAS MIL BANDEIRAS** [TXT:arena_mundial_name];
telão **MUNDOVISÃO**. Os momentos do telão ao vivo (`screen_marks` da 8b1) valem também nos mundiais (mesma regra, liga `world`). [ART]: estádio
aberto, bandeiras inventadas, telão maior; a placa DIAS SEM CAIR aparece **no telão** (§5). Nada de arena da Fase 10.

## 3. As passivas dos 3 mundiais (só dado; motor de hoje)
Cada um **fecha uma arte** (`locks` nos 2 tipos dela). Mesmos campos e valores das travas nacionais (×0,25; clinch ×0,3, como o Sabão). Sem conta nova.
| Passiva | `locks` | Quem sofre | Quem escapa |
|---|---|---|---|
| `adv_padlock` (Cadeado) | `fast_hands {ko_per_streak 0,25, ko_cap 0,25}`, `counter_punch {ko_per_charge 0,25, ko_cap 0,25}` | Boxe (os 2 jeitos) | JJ, MT e o **plano B** do boxeador (Finalização ou Canela) |
| `adv_spin` (Pião) | `submission {sub_base 0,25, sub_cap 0,25}`, `top_control {td_base 0,25, td_cap 0,25}` | Jiu-jitsu | Boxe, MT e o plano B (Mão rápida ou Canela) |
| `adv_tide` (Maré) | `shin {spin_ko 0,25}`, `thai_clinch {clinch_base 0,3, clinch_cap 0,3}` | Muay Thai | Boxe, JJ e o plano B (Mão rápida ou Finalização) |
- **Por que "uma arte inteira":** o escopo pede que cada mundial trave um jeito diferente "para o plano B importar". Travar só 1 jeito deixa o outro
  jeito da mesma arte livre e o plano B quase nunca entra. Fechando a arte, **cada arte tem exatamente 1 mundial difícil**, e é nele que a 2ª arte aparece.
- **Ordem (Boxe → JJ → MT):** o Muay Thai, que chega ao Kid e ao nacional mais cedo (7–8), pega a trava no degrau mais alto. Sinais na luta: os de sempre
  por tipo (`SINAL_DA_TRAVA`: AGUENTOU!, LEU O CONTRA, SAIU DA CHAVE, NÃO CAIU, PERNA DE PAU, ESCAPOU!). Nenhum texto de sinal novo.
- Prévia: "ATRAPALHA: {jeito}" + "PLANO B: {passiva}" (9a2), sem chave nova. Motivo: `reason_opp_<id>` / `tip_opp_<id>` [TXT].

## 4. O campeão mundial: Bento Arrimo
### 4.1 A passiva `adv_legend_read` (sem conta nova no motor)
```
passiva_efetiva(Bento) = { id, guard: {rounds 2, taken_mult 0,6},  locks: { T: read[T] } }     T = tipo da SUA passiva PRINCIPAL (tipo_do_jogador())
                                                                                               sem arte (T = "") = só a guarda
read = { fast_hands {ko_per_streak 0,25, ko_cap 0,25}, counter_punch {ko_per_charge 0,25, ko_cap 0,25}, submission {sub_base 0,25, sub_cap 0,25},
         top_control {td_base 0,25, td_cap 0,25}, shin {spin_ko 0,25}, thai_clinch {clinch_base 0,3, clinch_cap 0,3} }
```
- É o mesmo caminho do James preparado (`liga_nacional.passiva_efetiva`): um ramo novo `pv.has("read")`. Prévia, risco, motivo e luta usam a mesma: **honesta
  por construção**. A guarda é a do Blindado (`guard.rounds × round_length` = 10,7 s dos 16 s); guarda + trava juntas já existem (James, Açougueiro).
- **Plano B:** o tipo do plano B **não tem entrada** em `locks` → `usa_b` é verdadeiro para todo mundo com 2ª arte → o plano B entra onde for melhor por
  tática (regra da 9a). **A 9b é a prova do plano B:** ele lê o jeito que você treinou; o outro, que o mentor ensinou, ele não leu.
- **Diferente do Soberano e do Açougueiro** (travam os 2 jeitos: plano B nunca entra). A prévia diz [TXT:opp_passive_adv_legend_read_hits_text]
  "ELE LÊ O SEU {JEITO}. GUARDA FECHADA ATÉ O 3º ROUND" e, com 2ª arte, "PLANO B: {passiva}".
- Nome/linha da passiva [TXT:opp_passive_adv_legend_read_name] "41 ANOS SEM CAIR", [TXT:..._line] "AGUENTA DOIS ROUNDS E JÁ SABE O SEU JEITO".
- **Perfil RESISTENTE, a maior resistência da liga** (575B). Por que estes números: §8.

### 4.2 O "momento" (só apresentação; `moment` no JSON)
| Quando | O quê | Tempo |
|---|---|---|
| Entrada, versão **full** (enquanto a escola nunca o derrubou) | telão: montagem em 3 quadros parados com granulado (`montage_stairs` escada de pedra do porto ao amanhecer, `montage_sacks` sacos de carga no armazém frio, `montage_eggs` ovos crus no copo americano) → luz cai → placa `ESTÁ HÁ {N} DIAS SEM CAIR` → ele entra a pé com toalha e banquinho, Seu Hermes atrás → larga o banquinho **no canto do desafiante** → tira o roupão | 3 × 1,5 + 2,0 + 3,0 + 1,5 = **11 s** (máx. 12) |
| Entrada, versão **short** (depois da 1ª queda) | placa (com os dias, §5) → entrada com o banquinho | 2,0 + 3,0 + 1,5 = 6,5 s |
| Toda entrada | pulável (segurar, como a abertura); relógio da luta parado (`_pre`), igual à apresentação do James | — |
| Vitória do jogador | ele cai **de joelho**, segura a corda e levanta (pose `knee_rope`; a luta já acabou); Seu Hermes joga a toalha no ombro dele; o telão **zera a placa**: `0 DIAS SEM CAIR` | `zero_s` 2,5 s, antes do cinturão |
| Derrota do jogador | fala de vitória dele; placa não muda | — |
- **Não muda a luta:** mesma semente, mesmo resultado com ou sem o momento (critério 12; teste igual ao T6 da 8b4). A prévia não sabe dele.
- Sons: só os que existem (`crowd`, `bell_start`, `metal_bump`) ou silêncio (sons novos = Fase 13). Ordem de corte de arte: a do conceito
  (montagem 3 → 2 quadros; Seu Hermes vira silhueta). **Não se corta:** a placa e o banquinho.

### 4.3 Falas (rascunho no JSON; o Roteirista refina)
| Momento | Chave | Rascunho | Regra |
|---|---|---|---|
| Entrada (1ª vez da linhagem) | `entry` | trouxe banquinho.\nvai precisar. | enquanto ninguém o derrubou |
| Entrada (depois da 1ª queda) | `entry_again` | de novo vocês?\ntrouxe o banquinho. | sempre depois |
| Vitória dele | `wins_line` | segunda eu pego\nno cais. boa luta. | — |
| Derrota dele | `loses_line` | olha só. o chão\né duro mesmo. | — |
| Osmar na prévia | `lg_osmar_previa` [TXT] | esse é o poste.\neu não menti, viu? | **1ª prévia do Bento na linhagem** (marco `world_champ_seen`); a 1ª semente do Arco 5 |
| Osmar depois da 1ª vitória | `lg_osmar_vitoria` [TXT] | trinta anos esperando\nalguém derrubar ele. | marco `world_belt_first` (1 vez) |
| James na prévia (opcional) | `lg_james_previa` [TXT] | o poste? olha os pés\ndele, não as mãos. | 1 vez na linhagem, só com o respeito do James (8b2) |
| Seu Hermes (opcional) | `lg_hermes` [TXT] | levanta, menino.\nsegunda tem turno. | balão no canto na derrota dele; corta se apertar |

## 5. Placa DIAS SEM CAIR (regras)
- **Nunca derrubado pela escola** (campo ausente): a placa mostra **14.976** (`sign.legend_days`; 41 anos). O número não anda: é a lenda.
- **Depois de uma queda:** mostra os **dias de campanha** desde a última vez que a escola o derrubou, somando campanhas:
```
sign = permanent.world_champ_sign = {campaign: C, day: D, banked: B}      (gravado na vitória sobre o Bento)
dias = B + (dia_campanha() − D        se numero_carreira() == C)
         + (dia_campanha()            se numero_carreira() >  C)
no FIM de toda carreira (aposentar, derrota, passar o posto, sucessão):  B += dia_final − (D se a carreira era a C, senão 0)
na vitória sobre o Bento:  sign = {campaign: numero_carreira(), day: dia_campanha(), banked: 0}
mostrado = min(dias, sign.cap)   (cap 99.999; formato com ponto de milhar: 87, 1.204)
```
  `dia_campanha()` já existe (`calendario.gd`, 30 s por dia). Sem calendário = 1 por campanha (não acontece no jogo).
- Exemplo: derrubado no dia 61 da campanha 12, que terminou no dia 70 (B = 9); na campanha 13 ele é enfrentado no dia 55 → placa **64 DIAS**.
  Se o jogador perde para ele, a placa continua contando; se vence, `0 DIAS SEM CAIR` e o campo é regravado.
- Vale também para a campanha da própria queda: se o jogador o enfrentasse de novo na mesma campanha (não acontece: a escada só anda) daria `dia − D`.

## 6. Cinturão mundial
- `world_belt: true` no dado; `cinturao_mundial()` = índice passou do Bento (não é salvo, como os outros).
- Tela de vitória: [TXT:belt_world_title] "CINTURÃO MUNDIAL", [TXT:belt_world_line], **[TXT:belt_world_unlock] "TEMPLO NA MONTANHA LIBERADO"** e
  [TXT:belt_world_soon] "A MUDANÇA CHEGA NA PRÓXIMA VERSÃO" (a mudança é da 9c), depois da placa zerada. Fim de carreira: 4 cinturões; `summary.belts` conta 4.
  Derrota para o Bento: [TXT:belt_world_lost] "O POSTE CONTINUA DE PÉ. VOLTE MAIS FORTE".
- Linhagem: `permanent.world_belts`, `first_world_belt_campaign`; `roster[].world_belt`; marco `world_belt_first`.
- **Prêmios** (dinheiro / FAMA): Cadeado $250.000 / 700 · Pião $300.000 / 800 · Maré $400.000 / 900 · Bento $600.000 / 1.200 (FAMA 3.600 por
  liga = +7.200 de Legado no pote). Dinheiro só compra LOJA/Comissão/reforços no complexo (não há mudança nesta fase). Honra: +7 por vitória (como hoje).
- **Legado:** pote de sempre (`fama × 2 + 100 se cinturão amador`), sem bônus pelo cinturão mundial. O Legado que sobra depois da LINHAGEM e da ELITE
  é o recado para a 9c (região TEMPLO), §8.4.

## 7. O que muda nas campanhas seguintes
- **Ele continua campeão:** a escada recomeça a cada discípulo; o Bento está lá de novo, com a **mesma força** (nada escala por queda).
- **Ele lê o jeito principal do discípulo de agora** (não o que o derrubou): diferente do James, que estuda a última vitória. Trocar de passiva não
  escapa dele; ter **2ª arte** é o que muda a luta.
- **Entrada:** depois da 1ª queda, versão short com a placa contando os dias e `entry_again` "de novo vocês?". O Osmar não repete a fala da prévia.
- **Placa:** §5 (volta a zero a cada vitória).
- **Cinturão:** `world_belts` soma; o texto de unlock do templo só tem a palavra "LIBERADO" na 1ª vez (depois: [TXT:belt_world_again] "O POSTE CAIU DE NOVO").

## 8. Números (simulador e motor real)
Robô da 9a (P1d `fim_meio` + liga nacional + complexo + ELITE + LINHAGEM + plano B), 4 cliques/s, 18 campanhas. Ele muda para o complexo **na hora** em
que vence o Soberano e segue o calendário mundial (antes da data só luta no VERDE; no dia luta no AMARELO e passa o posto no VERMELHO).
Comandos (Python do Blender, `-I`): `SIM_N9=12 SIM_K9=18 SIM_CPS=4 SIM_9B_LINHAS=... fase9b_sim.py rodar`, depois `campanha` e `vetores`;
motor real: `godot --headless --path . --script res://tools/sim/fase9b_motor.gd -- n=200`.

### 8.1 Como cheguei à força do Bento (4/s, sem 2ª arte; mediana de campanhas do 1º nacional ao 1º mundial)
| Versão | Cadeado / Bento (total) | Boxe Mão | Boxe Contra | JJ Fin | JJ Por cima | MT Canela | MT Clinch | Leitura |
|---|---|---|---|---|---|---|---|---|
| rascunho + guarda 2 rounds (8 jogadores) | 20B / 1,25T | 3 | 2 | 2 | 3 | **0** | 1 | fácil: metade dos MT Canela leva o mundial na mesma campanha do nacional |
| Cadeado ×0,8, Bento ×1,3 (8) | 16B / 1,63T | 3 | 4 | 5 | 3 | **6** | 3 | difícil demais |
| **Cadeado ×0,8, Bento ×1,15 (12 jogadores) = o gravado** | **16B / 1,435T** | **3** | **4** | **5** | **3** | **3** | **3** | **5 de 6 na meta 2–4**; JJ Finalização 5 (a mais lenta de sempre, D5 da 9a) |
- O Bento é um **degrau**: no treino com que o robô o enfrenta, a melhor tática dá 83–94%; com 15% a menos de atributo (×0,85) cai para 8–43% (§8.2).
  15% de atributo no complexo são 2–3 min de Comissão: quem perde sabe que "faltou pouco", não que é impossível.

### 8.2 Resultado com os números gravados (12 jogadores × 18 campanhas por linha, 4/s)
| Combinação | 1º nacional (camp.) | 1º mundial: campanhas depois (med; p25–p75; nunca em 18) | Tempo de jogo até o 1º mundial | Complexo até o Bento (campanhas seguintes) | Morto no complexo (p90; máx) | Clique ÷ renda no cinturão | Lutas | Campanhas com cinturão mundial depois do 1º |
|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 7 | **3**; 2–6; 0 | 356 min | 14:16 | 8:24; 8:57 | 198% | 8–19 s | 45% |
| Boxe Contragolpista | 8 | **4**; 3–7; 0 | 371 min | 14:51 | 7:30; 8:44 | 198% | 8–19 s | 40% |
| JJ Finalização | 9 | **5**; 1–7; 2 | 380 min | 11:59 | 7:54; 8:28 | 90% | 8,4–19 s | 40% |
| JJ Por cima | 8 | **3**; 3–4; 0 | 350 min | 12:29 | 7:08; 8:40 | 90% | 8–19 s | 38% |
| MT Canela | 7 | **3**; 2–6; 1 | 314 min | 11:42 | 6:58; 8:06 | 267–295% | 8–19 s | 33% |
| MT Clinch | 7 | **3**; 1–7; 1 | 329 min | 10:46 | 6:58; 8:10 | 294–295% | 8–19 s | 38% |
- **Critério 10:** mediana 3–5 (5 de 6 em 2–4); lutas 8–19 s; **tempo morto p90 ≤ 8:24, máximo 8:57** (meta ≤ 10 min, contando a liga); clique **90–295%**
  da renda (meta ≥ 25%). **Diferença entre as combinações** no tempo total até o 1º mundial: 314 a 380 min = **21%** (≤ 28% aceito no D5 da 9a; > 15%).
  Quem puxa a diferença é o JJ Finalização, como na 9a (vem de antes do complexo).
- **Onde se perde** (derrotas/postos passados, todas as campanhas no complexo): o Bento é o maior muro (2–11 derrotas e 3–9 postos passados por linha);
  o mundial que fecha a arte pesa para ela (Boxe: Maré e Cadeado; JJ: Pião 3–6 derrotas e 4–7 postos passados). Ninguém empaca para sempre.
- **Vigia da Comissão (escopo §3.2):** a liga foi medida com a Comissão como o robô a compra (cheia em ~10 min). Não ficou fácil: o corte reforço ×2 → ×1,5
  **não** é preciso.

### 8.3 Nunca imbatível e o plano B (motor real, 200 sementes, melhor tática; treino = mediana com que o robô lutou, ×1,0 e ×0,85)
| Adversário | ×1,0 sem 2ª arte (as 6) | ×0,85 quem ele trava: sem → com plano B ×0,6 / ×0,8 | ×0,85 quem ele não trava |
|---|---|---|---|
| Cadeado (Boxe) | 80–94% | Boxe Mão 5% → Fin **23 / 27**; Boxe Contra 40% → 40 | 21–42% |
| Pião (JJ) | 83–96% | JJ Fin 22% → Canela **24 / 36**; JJ Por cima 30% → Canela 30 / **38** | 10–60% |
| Maré (MT) | 91–96% | MT Canela 48% → Mão **72 / 73**; MT Clinch 57% → Mão **84 / 85**, Fin 68 | 45–60% |
| **Bento** (lê o principal) | **83–94%** | Boxe Mão 26% → Fin **45 / 52**, Canela 44 / 51; Boxe Contra 43% → 49–58; JJ Fin 22% → 22 / 28; JJ Por cima 33% → 33; MT Canela 8% → Fin 25 / 31; MT Clinch 21% → Fin **52 / 59** | — |
- **Critério 11 (1 tática ≥ 50% no treino mediano do degrau): cumpre nos 4** (80–96%). Desafio do Bento (vitória com ≥ 80% da vida) 0–4%: ele não cai fácil.
- **O plano B vale contra o Bento:** +0 a +31 pontos treinando ×0,85; o "livre" (sem a passiva dele) seria 37–93%, então a leitura + guarda pesa e o plano B
  devolve parte. **JJ quase não ganha** (o JJ perde na trocação, não no jeito: D6 da 9a, aceito).
- Prévia × luta real: **honesta por construção** (mesma `passiva_efetiva` e mesmo `motor_para`); na 9a deu 1,2 ponto. Medida `honesta` da 9b: **pendente** (§8.6).

### 8.4 Legado
- Legado por campanha depois do 1º mundial: mediana **14,5–23,7 mil**, média **27–32 mil** (a FAMA mundial soma 7.200 no pote). LINHAGEM fecha em 4–6 e
  ELITE em 5–7 campanhas depois do 1º nacional (mesma faixa da 9a: a 9b não atrapalha).
- **Recado para a 9c:** depois das duas regiões o Legado volta a sobrar (~27–32 mil por campanha, média). É o destino da região TEMPLO.

### 8.5 Nada muda antes
Por construção (§10): a liga é lida só com o índice ≥ 14, e o simulador junta os mundiais **depois** do Soberano. A seção `ident` existe no simulador;
rodar no QA (pendente, §8.6).

### 8.6 Pendente (não deu tempo nesta rodada; o QA confere na implementação)
| O quê | Como | Meta |
|---|---|---|
| Linhas com 2ª arte (6 combinações) | `fase9b_sim.py rodar campanha` com `SIM_9B_LINHAS=boxing:1:bjj,...` | custo da 2ª arte < 2 min; mediana 2–4 |
| 3 cliques/s | o mesmo com `SIM_CPS=3` | mediana 2–4 |
| Bento ×1,08 (405B/405B/540B), a rodada que estava em curso | `SIM_9B_ADV="opp_mun_champ=4.05e11,4.05e11,5.4e11"` | se trouxer o JJ Finalização para 4 sem levar ninguém abaixo de 2, gravar ×1,08 |
| Prévia × real | `fase9b_motor.gd -- honesta nh=200` | ≤ 5 pontos |
| Nada muda antes | `fase9b_sim.py ident` + `foto.gd` | 100% iguais |
| Teto | `teto` com 24 jogadores (a Comissão não entra no teto por construção, 8b2 §7.5) | ≤ 10% |

## 9. Save (continua **v13**; só campos opcionais, sem migração)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `ladder_index` (já existe) | agora até 18 | 0..tamanho da escada; save no complexo com 14 abre com o Cadeado e folga cheia |
| `permanent` | `world_belts`, `first_world_belt_campaign` | int ≥ 0 | ausente = 0; só gravados > 0 |
| `permanent` | **`world_champ_sign`** | `{campaign: int ≥ 1, day: int ≥ 1, banked: int ≥ 0}` | ausente = nunca derrubado (placa 14.976). `campaign` > campanha atual ou campos inválidos = campo removido com aviso. Só existe depois da 1ª vitória sobre o Bento |
| `escola.roster[]` | `world_belt` | bool | só gravado quando verdadeiro |
| marcos | `world_league_opened`, `world_champ_seen`, `world_belt_first`, `james_world_said` | marcos | falas saem 1 vez |
- Quem nunca chega ao complexo não ganha campo nenhum. A cópia do save do dono abre sem erro e sem nada novo.
- `tools/refatoracao/foto.gd` apaga `world_belts`, `first_world_belt_campaign`, `world_champ_sign` e `roster[].world_belt`.

## 10. Nada muda antes da mudança para o complexo (critério 9)
- **Por construção:** os mundiais estão depois do Soberano; nada da 9b é lido antes de `indice_escada ≥ 14`. A única mudança antes do complexo é o
  convite na janela de vitória do Soberano (texto).
- **Simulador (`fase9b_sim.py ident`)**: o mesmo jogador com e sem `league_world.json`, até a vitória sobre o campeão nacional, tudo igual (§8.5).
- **No jogo:** `foto.gd` idêntica à main com cada combinação até o Soberano.

## 11. Contrato para o Programador
### 11.1 Dados (`data/league_world.json`, gravado)
Formato do `league_national.json` + no campeão: `world_belt`, `passive.read` (mesmo formato do `study`), `entry_again`, `moment {id, montage_frames,
frame_s, sign_s, walk_s, stool_s, max_s, zero_s, loss_pose}`, `sign {legend_days, cap}`, `coach_preview_line`, `coach_win_line`, `james_preview_line`.
Arquivo ausente = 9a. Nacional ausente = sem mundial (o `after` não existe).
### 11.2 Código (ver `docs/codigo/mapa.md`)
| Onde | O quê |
|---|---|
| `FightData` | 4ª liga em `ligas` (`caminho_liga_mundial`, no fim dos parâmetros); `indice_cinturao_mundial()`; `_validar_travas` aceita `read` |
| `liga_nacional.passiva_efetiva(opp)` (ou módulo novo `liga_mundial.gd`) | ramo `read`: `{id, guard, locks {tipo_do_jogador(): read[tipo]}}`; `completar_info_luta` devolve `read_kind` (= `block_kind`) e `legend: true` |
| `linhagem.usa_b` | nada muda (a entrada do plano B não existe em `locks`) |
| Escada / HUD | `league_world_next`; "CAMPANHA COMPLETA" só depois do Bento |
| Cinturão | `cinturao_mundial()`, resumo da vitória `world_invite` (no Soberano), `world_belt`, `first_world_belt`; `permanent.world_belts...`; roster |
| Placa | `placa_dias() -> int` (§5; −1 = lenda → a UI mostra `legend_days`), `placa_info() -> {days, legend: bool, full_entrance: bool}`; gravar `world_champ_sign` no mesmo `salvar()` da vitória; somar `banked` no fim de carreira |
| `luta_atual()` / `lutar()` (só contra o Bento) | `legend_moment {full, frames, sign_days, sign_legend, times...}`, `legend_zero: true` na vitória, `loss_pose`; falas `intro_line` (`entry` / `entry_again`), `coach_line` na prévia (1ª vez), `james_line` |
| Marcos / gatilhos | `world_league_opened`, `world_champ_seen`, `world_belt_first`, `james_world_said` |
| Save | §9 + validação; `foto.gd` |
### 11.3 Casos exatos (`tests/data/fase9b_casos.json`, gerado pelo Programador com o motor real; o Designer confere os números)
- `passiva_efetiva` do Bento para os 6 tipos e sem arte (guarda sempre; trava só no tipo principal).
- `usa_b` contra o Bento = verdadeiro para as 18 combinações com 2ª arte; contra cada mundial = verdadeiro só para a arte que ele fecha.
- Placa: os 5 exemplos da §5 (nunca; mesma campanha; campanha seguinte; várias campanhas; vitória zera), `cap`.
- Momento: mesma semente com e sem o `legend_moment` = mesmo resultado.

## 12. Critérios de aceite da 9b → como provar
| # | Critério | Prova |
|---|---|---|
| 9 | Nada muda antes do complexo (foto igual); no complexo com o cinturão nacional aparece a data da 1ª luta mundial | `foto.gd` igual à main; `ident` (§8.5); QA vê `PRÓXIMA LUTA MUNDIAL: 12 DIAS` ao chegar |
| 10 | 1º cinturão mundial 2–4 campanhas depois do 1º nacional (mediana); lutas 8–20 s; tempo morto ≤ 10 min; clique ≥ 25%; combinações ≤ 15% (28% aceito) | §8.1–8.3 |
| 11 | Honesto e nunca imbatível nos 4 mundiais: 1 tática ≥ 50% no treino mediano do degrau; prévia × real ≤ 5 pontos | §8.3 (motor real); prévia × real pendente (§8.6) |
| 12 | Dono aprova a amostra (feito, v3); Osmar o reconhece em 1 fala; momento não muda a luta | marco `world_champ_seen` + T do momento (§11.3) |
| P1 | Plano B entra contra o Bento para toda combinação com 2ª arte e contra cada mundial só para a arte fechada | casos `usa_b` (§11.3) |
| P2 | Placa: 14.976 sem queda; dias corretos nos 5 exemplos; `0 DIAS SEM CAIR` ao vencer; campo opcional no save v13; save sem o campo abre igual | casos da placa + teste de save |
| P3 | Campanha seguinte: entrada short com `entry_again`; força igual; ele lê o jeito do discípulo de agora | teste + QA |
| 21–23 | `run_tests` verde; `ui_audit --estados todos --estrito` 0 problemas; `teto` ≤ 10% | QA |

## 13. Quem faz o quê
### Roteirista (`docs/fases/fase9b-textos.md`)
- Refinar os textos do JSON (Cadeado, Pião, Maré: `description`, `entry`, `wins_line`, `loses_line`; Bento: os 5 + `entry_again`).
- Chaves novas: `league_world_next`, `league_world_invite_title|line`, `arena_mundial_name`, `opp_passive_adv_padlock|spin|tide|legend_read_name|line|jeito`,
  `opp_passive_adv_legend_read_hits_text` ({JEITO}), `reason_opp_<id>` / `tip_opp_<id>` (4), `belt_world_title|line|unlock|soon|lost|label|again`,
  `legend_sign_text` "ESTÁ HÁ {N} DIAS SEM CAIR", `legend_sign_zero` "0 DIAS SEM CAIR".
- Falas: `cl_liga_mundial` (Osmar, chegada), `lg_osmar_previa`, `lg_osmar_vitoria`, `lg_james_previa`, `lg_hermes` (≤ 26 letras por linha).
- Conferir a tabela §1.1 do conceito (homenagem x cópia) em todo texto.
### Programador
- §11 inteiro: liga em `FightData`, ramo `read`, cinturão mundial, placa (§5) e o campo do save, marcos, chaves de `lutar()`/`luta_atual()`, `foto.gd`,
  `tests/test_fase9b.gd` com os casos §11.3. API para a tela em `docs/fases/fase9b-api.md`; mapa atualizado.
### Diretor de Arte / Artista de Personagens
- Arena (estádio, bandeiras, telão MUNDOVISÃO), placa amarela e preta (cheia e zerada), 3 quadros da montagem, Cadeado / Pião / Maré no rig comum
  com rosto e roupa próprios, Bento (poses do conceito §1.2), Seu Hermes, banquinho; ícones das 4 passivas e do cinturão mundial.
### UI/UX
- HUD `league_world_next`; prévia (linha do Bento + PLANO B); entrada (full/short, pulável); placa zerada antes do cinturão; janela do cinturão mundial;
  estados no `tools/ui/audit/estados_9b.gd`; skill `alinhamento-ui` até 0 problemas.
### QA
- Critérios §12; save no complexo com índice 14; derrubar o Bento duas vezes em campanhas diferentes e conferir a placa.

## 14. Decisões do Designer (revisar com o dono)
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Cada mundial trava o quê | **Uma arte inteira** (os 2 jeitos): o plano B tem onde aparecer | 1 jeito cada (o conceito sugeria): o outro jeito da arte passa livre e o plano B quase não entra |
| D2 | Força do Bento | **1,435T (×1,15)**: 5 de 6 combinações em 2–4 campanhas; JJ Finalização 5 | ×1,08 se a medida pendente trouxer o JJ para 4 |
| D3 | Ele lê qual jeito | **O principal do discípulo de agora** (não o da última vitória, como o James) | estudar como o James: repetiria o James |
| D4 | Montagem do telão | **Completa até a 1ª queda; depois só a placa e o banquinho** (6,5 s) | completa sempre (11 s toda campanha) |
| D5 | Placa | **Dias de campanha desde a última queda, somando campanhas** (campo `world_champ_sign` opcional, v13); 14.976 fixo até a 1ª queda | contar o tempo real (não combina com o "dia" do jogo) |
| D6 | Critério 10 (combinações 21% > 15%) | **Aceitar** (vem do JJ Finalização, como na 9a; ≤ 28% aceito) | empurrão no JJ fora do assunto da 9b |

## Resumo
- **Liga mundial** no complexo depois do Soberano: Cadeado (fecha o Boxe, 16B), Pião (fecha o JJ, 70B), Maré (fecha o MT, 350B) e **Bento Arrimo** (1,435T),
  dias 12/12/14/14, prêmios $250–600 mil e FAMA 700–1.200. Cada arte tem 1 mundial difícil, onde o plano B aparece.
- **Bento:** guarda ×0,6 nos 2 primeiros rounds + lê o seu jeito principal (×0,25); o plano B passa. No treino com que se chega, 83–94%; 15% mais fraco, 8–43%;
  com plano B até +31 pontos.
- **Ritmo (4/s):** 1º cinturão mundial **3–5 campanhas** depois do 1º nacional (5 de 6 em 2–4), tempo morto ≤ 9 min, clique 90–295%, diferença 21% (aceito ≤ 28%).
- **Placa DIAS SEM CAIR:** 14.976 até a 1ª queda; depois dias de campanha desde a última queda; `0 DIAS SEM CAIR` ao vencer. Save v13 com `permanent.world_champ_sign` opcional.
- **Pendente para o QA:** 2ª arte, 3/s, prévia × real, `ident`, teto e a rodada do Bento ×1,08 (§8.6).
