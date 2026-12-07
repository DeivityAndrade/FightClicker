# Fase 9a — Segunda arte (plano B): design

Designer de Jogo, 2026-12-06. Base: `fase9-escopo.md` (§3.1, critérios 1–8 e 21–23, §7 riscos, **Decisões do dono 2026-12-06**: D2 plano B
na luta, D3 libera com Legado depois do cinturão nacional e é ensinada por um mentor, D4 minigame com 2 artes; a CFG saiu da fase),
`fase7a1/7b1/7b2-design.md` (passivas), `fase8a1/8b1-design.md` (travas), `fase8b2-design.md` (ELITE e Legado), `fase8b4-design.md` +
`fase8b4-revisao.md` (P1–P7), `polimento2b-design.md` (vetor próprio) e `polimento2f-design.md` (teto).
Simulador: **`tools/sim/fase9a_sim.py`** (novo; roda em cima do `fase8b2_sim.py`, **só acrescenta**). Motor real: **`tools/sim/fase9a_motor.gd`**.
Dados: **`data/linhagem.json`** (novo: plano B, mentor, minigame, região LINHAGEM) e `data/ronda.json` (travas do Açougueiro).
**[TXT:...]** = chave para o Roteirista. **[ART]** = Diretor de Arte. **[UI]** = Designer UI/UX.

## 0. A ideia em uma frase
Depois do 1º cinturão nacional, a árvore ganha a região **LINHAGEM**. O 1º nó deixa a escola ensinar uma **2ª arte**, que um mentor do mural já
lutou. Na chegada à academia o jogador escolhe a arte principal, a passiva e, se quiser, a 2ª arte. Na luta nada muda, **até o adversário travar o
seu jeito**. Aí entra o **PLANO B**: a passiva 1 da 2ª arte, **mais fraca** (60% do "jeito" dela). Quem trava os dois jeitos (o campeão nacional e
o Açougueiro) continua travando. A sala, o clique e o aparelho continuam os da arte principal. Os minigames do Osmar passam a sortear entre os
das duas artes.

## 1. Regras fixas
1. **Plano B = passiva 1 da 2ª arte** (Mão rápida, Finalização ou Canela), nunca a 2ª passiva. Uma 2ª arte por carreira, nenhuma 3ª.
2. **Só na luta.** Regra de clique, aparelho assinatura, trunfo, nós de arte (ESTILO, `art_rule_bonus`, `art_fight_bonus`, `perk_bonus`), Choque
   e prêmio dos minigames: tudo da arte **principal**.
3. **Sem conta nova na luta.** O plano B é só **qual passiva vai para o motor**. Prévia, risco do HUD, motivo, "o que falta", AQUECIDO, luta e
   noite usam a mesma escolha: a prévia continua honesta por construção.
4. **Nada muda antes:** sem a 2ª arte, ou contra quem não trava, a luta é a de hoje (mesma semente, mesmo resultado).
5. Todos os números em `data/linhagem.json`. Arquivo ausente = jogo da P2f.

## 2. O plano B na luta
### 2.1 Quando entra (a regra)
```
trava_ativa(pv, tipo)  = pv.locks[tipo] existe E algum multiplicador dele < 1
usa_b(adv)             = tem 2ª arte E trava_ativa(pv, tipo da SUA passiva) E NÃO pv.locks.has(tipo do plano B)
                         (o lado do plano B olha só se a entrada EXISTE, qualquer valor: ver "Açougueiro e a Finalização" abaixo)
                         (pv = a passiva EFETIVA dele: o 4º item de _array_adversario; o James preparado já vem com o que estudou)
motor_para(adv, tat)   = motor_b se usa_b(adv) E chance(motor_b, adv, tat) > chance(motor, adv, tat), senão motor
                         (chance = a da prévia: sementes 1..risk.samples; empate = principal. Escolha POR TÁTICA)
motor_b.passiva        = cópia de arts[2ª arte].passive com  campo × mult  para cada campo de plan_b.fields[tipo]
motor_b.extra_passiva  = 0            (os nós de arte são da principal)
mult                   = min(max_mult, base_mult + Σ plan_b_bonus dos nós comprados) = 0,6 → 0,7 → 0,8
```
| Campos que o plano B enfraquece (`plan_b.fields`) | ×0,6 | ×0,8 (LINHAGEM cheia) |
|---|---|---|
| Mão rápida: `ko_per_streak` 0,02 / `ko_cap` 0,5 | 0,012 / 0,30 | 0,016 / 0,40 |
| Finalização: `sub_base` 0,3 / `sub_cap` 0,6 | 0,18 / 0,36 | 0,24 / 0,48 |
| Canela: `spin_ko` 0,65 / `crit_per_mark` 0,06 | 0,39 / 0,036 | 0,52 / 0,048 |
- São os mesmos campos que as travas dos adversários já usam (o "jeito" de cada passiva). Dano, ritmo, pegada e marcas ficam inteiros: o plano B
  luta do jeito da 2ª arte, mas **fecha a luta pior**.
- **"Só se for melhor", por tática:** sem essa parte, o plano B às vezes luta pior que a principal travada (JJ Finalização + Mão rápida contra
  o James: −37 pontos). Com ela o plano B **nunca piora** a chance: em cada tática a prévia mostra o melhor dos dois, e a luta usa o mesmo.
  O resultado gravado (`career.fight.plan_b`) diz qual foi usado. Custo: 2 prévias por tática, só contra quem trava.
- **Canela com `crit_per_mark`:** só com `spin_ko` a Canela era a 2ª arte dominante (58% das escolhas do robô); com a marca também enfraquecida
  cai para ≤ 50% (§3, escolha do robô).
- **"Trava ativa" com multiplicador < 1** (lado da SUA passiva): a entrada do Açougueiro na Finalização é ×1,25 (§5), então não conta como trava
  para quem luta com a Finalização (sem "ATRAPALHA", sem plano B: a principal já está livre).
- **Açougueiro e a Finalização (decisão da 9a2):** do lado do plano B, **qualquer** entrada em `locks` fecha o plano B, mesmo ≥ 1. Ele tem entrada
  nos 6 jeitos, então **nunca** abre plano B, como o Soberano. Motivo medido (motor real, `fase9a_motor.gd acougueiro_b`): com a regra antiga, a
  Finalização como plano B (×0,6 × 1,25) levava **Boxe Contragolpista de 42% para 80%** (desafio ×1,25: 14%) e Boxe Mão rápida 32 → 45%, MT
  Canela 32 → 41%, MT Clinch 30 → 43%: o Açougueiro saía da faixa 30–51% e a 2ª arte virava "escolha a Finalização para o Ringue".

### 2.2 Quem trava o quê (dados de hoje)
| Seu jeito (tipo) | Travado por (dia) | Travado por (noite) | Plano B entra? |
|---|---|---|---|
| Mão rápida (`fast_hands`) | Bigorna (0), James preparado se estudou | Portão (0) | sim, nesses |
| Contragolpista (`counter_punch`) | Lince (0,25), James preparado | — | sim |
| Finalização (`submission`) | James preparado | — | sim |
| Por cima (`top_control`) | Estaca (0,25), James preparado | Pneu (0,25), Lobo (0,25) | sim |
| Canela (`shin`) | Jequitibá (0,25), James preparado | — | sim |
| Clinch (`thai_clinch`) | Sabão (0,3), James preparado | Apagão (0,3) | sim |
| todos | **Soberano** (campeão nacional, metade de cada jeito) | **Açougueiro** | **não**: trava os dois jeitos |
- **James preparado:** ele estuda o jeito com que a escola o venceu por último. Com o plano B, a escola pode vencer com o jeito do plano B, e
  é **esse** tipo que fica gravado (`last_win_type`). Na volta ele estudou o plano B, e a principal entra livre. É o "ele me estudou, eu tenho
  outro" do escopo, sem regra nova.
- O James regional e o Vampiro só têm a guarda (não travam jeito): sem plano B.

### 2.3 O que o jogador vê
| Onde | O quê |
|---|---|
| Janela da arte (chegada à academia) | abaixo das 2 passivas, a fileira **2ª ARTE (PLANO B)** [TXT:second_art_title]: NENHUMA + as artes de algum mentor, cada uma com o retrato e o nome de quem ensina (`ENSINA: {nome}` [TXT:second_art_taught_by]) e 1 linha "ENTRA QUANDO TRAVAM O SEU JEITO" [TXT:second_art_hint] |
| Prévia (contra quem trava) | a linha de sempre "ATRAPALHA: {jeito}" e, logo abaixo, **"PLANO B: {passiva}"** [TXT:plan_b_preview_line]; o cartão da passiva mostra a do plano B (nome, linha, estado), já com os números enfraquecidos |
| Prévia (Soberano / Açougueiro, com 2ª arte) | "ELE TRAVA OS DOIS JEITOS" [TXT:plan_b_both_locked] no lugar do "PLANO B" |
| Luta | letreiro curto **PLANO B!** [TXT:plan_b_fight_banner] na entrada; golpes, estilo, HUD da passiva e sinais **da 2ª arte** (todos já existem: são os de quem luta com aquela arte) |
| Vitória / fim | linha "VENCEU NO PLANO B" [TXT:plan_b_win_line] quando foi; o motivo da derrota usa as notas da passiva do plano B (`passive_note`) |
| Sala, HUD, loja | nada muda |

### 2.4 Efeitos no resto
- **Meta da 2ª passiva (7b2):** vitória no plano B **não conta** (`contar_vitoria_passiva` só com o motor principal).
- **Liberar o Muay Thai** (vencer o `opp_gym_2`): não muda (não há trava ali).
- **AQUECIDO** vale nos dois motores (é atributo). O ganho mostrado na prévia (`treino_fora.gd:566`) usa `motor_para(adv)`.
- **Noite:** brigas, Apagão e Ringue usam a mesma regra (`briga_beco.gd` com `motor_para`). Só muda para quem tem a 2ª arte; o Açougueiro
  trava os dois, então a chave do Ringue fica igual no último degrau.

## 3. Quanto vale (critério 4)
Medida: `fase9a_sim.py planob` (motor do simulador, 200 sementes, melhor tática), treino = **mediana dos atributos com que o robô lutou com
aquele adversário** (12 linhagens de robô por arte principal, ver §8) ×1,0 e ×0,85. Na tabela, "sem" = a combinação sem 2ª arte (trava valendo),
"livre" = o mesmo adversário sem a passiva dele, e as duas 2ªs artes com o plano B a 0,6.

| Adversário | Combinação | Treino | Sem 2ª arte | Livre | Plano B ×0,6 / ×0,8 |
|---|---|---|---|---|---|
| Bigorna | Boxe Mão rápida | ×0,85 | 64% | 78% | Fin 64 / 67 · Canela 64 / 70 |
| James nac. | Boxe Mão rápida | ×0,85 | **14%** | 52% | Fin **48** / 56 · Canela **42** / 50 |
| Lince | Boxe Contragolpista | ×0,85 | 51% | 60% | Fin 56 / 62 · Canela 60 / 66 |
| James nac. | Boxe Contragolpista | ×0,85 | **27%** | 46% | Fin **50** / 56 · Canela **42** / 50 |
| James nac. | JJ Finalização | ×0,85 | 36% | 70% | Mão 36 / 36 · Canela 36 / 36 (nunca melhor) |
| Estaca | JJ Por cima | ×0,85 | 20% | 63% | Mão 20 / 20 · Canela 21 / 30 |
| James nac. | JJ Por cima | ×0,85 | 37% | 74% | Mão 37 / 37 · Canela 37 / 42 |
| Jequitibá | MT Canela | ×0,85 | 24% | 36% | Mão **41** / 44 · Fin 26 / 35 |
| James nac. | MT Canela | ×0,85 | 40% | 58% | Mão 40 / 40 · Fin 46 / 52 |
| Sabão | MT Clinch | ×0,85 | 36% | 82% | Mão 36 / 36 · Fin **62** / 68 |
| James nac. | MT Clinch | ×0,85 | **23%** | 80% | Mão 23 / 23 · Fin **58** / 62 |
- **×1,0 (treino de quem chega):** sem 2ª arte 86–100%; com o plano B 86–100% nas 22 linhas (ganho +0 a +10). Ninguém fica imbatível por
  causa do plano B: o teto é o treino, como hoje.
- **×0,85 (chegou fraco):** o plano B vale **+0 a +35 pontos**, sempre ≥ 0 (regra "só se melhor"). Fica abaixo do "livre" em 20 de 22 linhas;
  as 2 exceções (Canela × Lince a ×0,8: 66 contra 60; Finalização × James do Boxe Contragolpista a ×0,6: 50 contra 46) são a 2ª arte casando
  melhor com aquele adversário. Aceito ("eu tenho outro jeito").
- **JJ ganha pouco:** o James e a Estaca vencem o JJ na trocação, não no jeito; Mão rápida e Canela enfraquecidas não mudam isso (D6).
- **Escolha do robô** (2ª arte com maior chance média contra quem trava, ×0,85): Finalização 3 de 6 combinações, Mão rápida 2, Canela 1 →
  **maior fatia 50%** (meta ≤ 50%: no limite). Com a Canela só com `spin_ko` dava 58%.

## 4. Região LINHAGEM (destino do Legado)
Trava nova **`"lineage"`** = 1º cinturão nacional da linhagem (`permanent.national_belts >= 1` ou `cinturao_nacional()`). Nenhum nó antigo muda
(a ligação com `ctr_metro_8` é completada pelo `FightData`, como na ELITE). Enquanto a trava está fechada, a região **não aparece** no mapa
(nem os 4 nós, nem a linha até `ctr_metro_8`): assim a foto antes do cinturão é idêntica (§10).

| id | Tipo | Pos | Custo | Efeito | Texto do efeito |
|---|---|---|---|---|---|
| `lin_mentor` (raiz) | pequeno | [18, 3] | **5.000** | **`second_art`** 1 (novo) | SEGUNDA ARTE: PLANO B QUANDO TRAVAM O SEU JEITO |
| `lin_cruzado` | pequeno | [20, 5] | **8.000** | **`plan_b_bonus`** +0,1 (novo) | PLANO B MAIS FORTE (60% → 70%) |
| `lin_escola` | pequeno | [20, 1] | **8.000** | `gym_training_bonus` +0,25 (já existe) | TREINO FORA DA GARAGEM +25% |
| `lin_raizes` | marco | [22, 3] | **12.000** | **`plan_b_bonus`** +0,1 | PLANO B MAIS FORTE (70% → 80%) |
| **Total** | | | **33.000** | | |
- **Por que esses nós:** a raiz é o assunto da fase (a 2ª arte) e sai barata (5 mil), para chegar **1 campanha depois do cinturão** (critério 2: ≤ 2 min
  para comprar). Os 2 de plano B dão sentido a "o mentor ensina mais" e param em 80% (o plano B nunca fica igual à principal). O `lin_escola` é
  economia com um tipo que já existe, para a região valer também para quem não usa a 2ª arte (ninguém compra só para "não ter nada").
- `second_art` e `plan_b_bonus` são **tipos novos** de efeito (entram em `FightData.TIPOS_EFEITO`). `plan_b_bonus` comprado no meio da
  campanha vale na hora (P1c: refaz o `motor_b`). `second_art` comprado depois da chegada à academia vale **na próxima** chegada (a escolha é lá).

### 4.1 Quanto custar (Legado depois do 1º cinturão nacional)
- **Fluxo medido** (robô 8b2, 4 linhagens × 6 combinações × 18 campanhas, 4 cliques/s): o 1º nacional sai na campanha 7–9; depois dele a
  linhagem ganha **~20 mil de Legado por campanha** (média; mediana 13 mil; varia de 5 a 38 mil). A ELITE (60 mil) disputa o mesmo Legado e o
  robô compra o mais barato que cabe.
- **Preço pelo replay** (`tools/sim/fase9a_legado.py`: o mesmo Legado das corridas, só troca os preços):

| LINHAGEM (total) | Fecha (campanhas depois do 1º nacional: mediana; p25–p75) | Nunca fecha (em 18) | ELITE fecha (mediana) |
|---|---|---|---|
| 10/15/15/25 mil (65 mil, 1º rascunho) | nunca (mediana); 9–nunca | 18 de 36 | 10 |
| 6/9/9/15 mil (39 mil) | 8; 6–10,5 | 6 de 36 | 10 |
| **5/8/8/12 mil (33 mil)** | **5; 3–8** | **2 de 36** (JJ Finalização, que nem a ELITE fecha) | **9** |
| 4/6/6/10 mil (26 mil) | 5; 3–7 | 2 de 36 | 9 |
- **33 mil:** mediana 5 (meta 4–7). A raiz (5 mil) cabe na 1ª campanha depois do cinturão em quase todas as linhagens (critério 2). 26 mil
  fecha igual e só deixa a região barata demais.

## 5. O Açougueiro com o vetor próprio (critério 5)
### 5.1 Antes e depois (motor real, `fase9a_motor.gd inteira`, 400 sementes, melhor tática)
Vetor = mediana de quem venceu o Vampiro, por combinação (o mesmo do P2b). Desafio = vitória com ≥ 80% da vida, só nas táticas ≥ 50%.
| Combinação | Trava antes | Antes ×1,0 | **Trava nova** | **Depois ×1,0** | Desafio ×1,0 / ×1,25 |
|---|---|---|---|---|---|
| sem arte | — | 14% | — | 14% (exceção aceita na 8b4) | 0% / 2% |
| Boxe Mão rápida | K.O. ×0,5 | 32% | igual | **32%** | 0% / 10% |
| **Boxe Contragolpista** | K.O. ×0,5 | **76%** (P2b) / 70% | K.O. ×0,5 + **esquiva ×0,5 + força do contragolpe ×0,5 + dano ×0,8** | **42%** | 0% / 5% |
| **JJ Finalização** | sub ×0,5 | **15%** (P2b) / 16% | **sub ×1,25** (ele não trava a chave) | **35%** | 0% / 1% |
| JJ Por cima | queda ×0,5 | 51% | igual | **51%** | 0% / 9% |
| MT Canela | rodado ×0,5 | 32% | igual | **32%** | 0% / 4% |
| MT Clinch | clinch ×0,7 (P2b) | 30% (2.500 sementes: 28%; QA 9a1: 26,6%) | **clinch ×0,85** (9a1, BUG-2) | **33%** (2.500 sementes) | 0% / 5% |
- **Toda combinação com arte em 30–51%; desafio ≤ 10% para quem chega (≤ 20%: cumpre).** Com a 2ª arte o número é **o mesmo**: ele tem entrada em
  `locks` para todos os jeitos, então o plano B nunca entra contra ele (§2.1; a Finalização como principal já luta livre, com ×1,25).
- **Clinch (BUG-2 do QA da 9a1):** motor real, vetor próprio, 2.500 sementes, só a trava muda: ×0,7 = 28%, ×0,8 = 31%, **×0,85 = 33%**, ×0,9 =
  34%; desafio ×1,25 sempre 4–5%. ×0,8 fica colado no piso (o QA mede ~1,5 ponto abaixo do meu número); ×0,85 deixa folga. Os casos do
  Açougueiro (`fase8b4_casos.json` / T14) precisam ser gerados de novo com o `data/ronda.json` novo.
- **Números do QA da 9a1 no reteste (motor real, 2.500 sementes, ×1,0):** Mão rápida 31,2%, Contragolpista 44,7%, Finalização 33,2%,
  Por cima 50,3%, Canela 29,5% (borda, igual à main), Clinch 32,9%. **Exceções aceitas na revisão da 9a1:** Mão rápida com desafio ×1,25
  em 10,4% (vale o limite do escopo, 20%); Canela 29,5% como ruído, mas em observação: se o T14 de 2.500 sementes na 9a2 der < 29%, trava da
  Canela 0,5 → 0,55 só em `data/ronda.json`.
- **Força total intocada** (2,77B / 1,54B / 3,39B). Só as travas de 2 jeitos mudaram, em `data/ronda.json`.
- **Finalização:** nenhuma trava < 1 chega a 30% (sem trava nenhuma: 28%). O vetor de quem chega com a Finalização é o mais fraco (6,9B, quase
  tudo em RESISTÊNCIA). A saída é a Câmara Fria **não travar a chave** e ainda ceder um pouco: "no chão ele é pesado". O texto da passiva muda
  para esse jeito (§14). Alternativa no D4.

### 5.2 A trava passa a valer na passiva inteira (pedido ao Programador)
Hoje o motor aplica `locks[tipo]` **só nos campos que a prévia calcula** (`_estado*`: chance de K.O., queda, clinch, chave, esquiva). Os campos
lidos direto da passiva na luta (`damage_mult`, `taken_mult`, `counter_power`, `sub_life_max`…) ignoram a trava. Por isso o Contragolpista não
desce de ~64% nem com a esquiva zerada: o que pesa nele é o dano e o contragolpe.
- **Mudança:** em `preparar()`, usar `P_ef := _passiva_ef(adv)` também para a tática do jogador (`damage_mult`/`taken_mult`) e passar `P_ef` aos
  laços (`cen.pas`), no lugar de `passiva`. `est_sem` continua da passiva crua.
- **Por que não muda nada de hoje:** nenhuma trava existente usa campo fora de `_estado*` (conferido: nenhum `P.ko_*`, `P.td_*`, `P.clinch_*`,
  `P.escape_base`, `P.spin_ko`, `P.sub_*`, `P.dodge_add` é lido depois da linha 260 do `luta.gd`). Os simuladores (`fase8a1_sim.aplicar_travas`)
  sempre aplicaram a trava na passiva inteira, então eles não mudam. Prova: `foto.gd` idêntica e casos exatos 7a1/7b1/7b2/8a1/8b1 idênticos;
  só os casos do Açougueiro (`fase8b4_casos.json`) são gerados de novo.
- **Sem a mudança**, a trava nova do Contragolpista só pega a esquiva e o K.O.: fica em ~70% (fora da faixa). Alternativa no D3.

## 6. James e regionais: honesto e nunca imbatível com o plano B (critério 4)
Prévia × luta real com o plano B (`fase9a_sim.py honesta`, 1.000 lutas por linha, atributos ×0,6–1,4, tática sorteada, James estudando o
jeito principal): **22 linhas, pior diferença 1,2 ponto** (meta ≤ 5). Exemplos: Bigorna + Boxe Mão rápida + Canela 65,2 → 64,0; James nac. +
Boxe Mão rápida + Finalização 64,9 → 65,0; Sabão + MT Clinch + Finalização 63,8 → 63,6. Honesta por construção (prévia e luta usam o mesmo
`motor_para(adv, tática)`). **Nunca imbatível:** §3.

## 7. Minigame com 2 artes (D4)
- **Mesma vaga, mesmos convites.** A vaga `train` continua com o mesmo peso. Dentro dela: Choque peso 1; o minigame da principal
  `weight × (1 − split)`; o da 2ª arte `weight × split` (split 0,5). Quem não tem 2ª arte sorteia **idêntico** à P2f.
- **Medido** (`fase9a_sim.py minigame`, 30.000 convites por linha, a regra da P2d):
| Principal + 2ª arte | Choque | Minigame da principal | Minigame da 2ª | Demonstração | 3 iguais seguidos |
|---|---|---|---|---|---|
| qualquer + nenhuma (P2f) | 24,6% | 25,4% | — | 50,0% | 0 |
| qualquer + qualquer (as 6 combinações) | 24,1% | 13,1% | 12,8% | 50,0% | 0 |
- **Nunca 3 iguais seguidos:** a vaga `train` não sai 3 vezes seguidas (`max_repeat` 2), então nenhum minigame dela sai 3 vezes. Medido: 0.
- **Prêmio:** o do minigame jogado (mesma conta `max_seconds` 20 × produção × nota) dividido pelo **aparelho da arte principal**. AQUECIDO igual.
- **Teto ≤ 10%:** todos os 4 minigames de AQUECIDO têm o **mesmo** `max_seconds` (20), o mesmo piso e o mesmo AQUECIDO, e o prêmio vai pelo aparelho
  da principal. O `teto` usa a nota máxima: trocar qual minigame sai na vaga **não muda a conta** (é o mesmo argumento da P2d/P2e/P2f, que deu
  8,4% nas 3). Os nós da LINHAGEM: `lin_escola` é `gym_training_bonus` (a ELITE já mostrou que ele multiplica a base e as variantes por igual
  e abre margem); os outros 3 não mexem em treino. **Pior trecho esperado: 8,4% (igual à P2f). Folga 1,6 ponto mantida.** Se o QA medir > 10%,
  o 1º corte é o sorteio (split 0), depois `lin_escola` vira +0,1.

## 8. Equilíbrio (critério 6) e Legado (critério 7)
Medida: `fase9a_sim.py rodar` + `campanha` (robô 8b2, base P1d, 4 linhagens por linha, 18 campanhas, 4 cliques/s; com a 2ª arte o robô compra
a raiz e escolhe a 2ª arte pela regra do §3). As corridas usaram o preço antigo da LINHAGEM; o fechamento com 33 mil vem do replay (§4.1).

| Combinação (2ª arte) | 1º nacional (campanha) | Tempo até o campeão: antes do nacional / com a LINHAGEM | Campanhas com cinturão nacional depois |
|---|---|---|---|
| JJ Finalização (− / Mão / Canela) | 8 | 38:29 / 23:10 | 30% |
| JJ Por cima (−) | 9 | 44:42 / 19:54 | 54% |
| JJ Por cima (Mão / Canela) | 9 | 44:42 / 23:48 / 23:26 | 46% / 50% |
| Boxe Mão rápida (− / Fin / Canela) | 9 | 39:03 / 18:04–19:25 | 70–73% |
| Boxe Contragolpista (−) | 8 | 38:59 / 18:33 | 54% |
| Boxe Contragolpista (Fin / Canela) | 8 | 38:59 / 21:14 / 21:33 | 40% / 46% |
| MT Canela (− / Fin / Mão) | 7 | 36:46 / 21:29–22:34 | 45% |
| MT Clinch (−) | 8 | 39:39 / 21:05 | 50% |
| MT Clinch (Fin / Mão) | 8 | 39:39 / 22:11 / 21:04 | 42% / 56% |
- **Critério 6 (≤ 15%), 1ª medida (4 linhagens, LINHAGEM a 65 mil):** 18:04 a 23:48 = 32%; JJ Por cima e Boxe Contragolpista com a 2ª
  arte saíam 2:40–3:55 mais lentos.
- **Remedida da 9a2 (8 linhagens, LINHAGEM a 33 mil, regra nova do Açougueiro, 11 linhas):**

| Combinação | Sem 2ª arte | Com 2ª arte | Diferença | Cinturão nacional depois |
|---|---|---|---|---|
| JJ Por cima | 22:50 | 23:35 (Mão) / 22:50 (Canela) | +0:45 / 0:00 | 56% / 56% / 56% |
| Boxe Contragolpista | 22:14 | 20:58 (Fin) / 21:51 (Canela) | −1:16 / −0:23 | 46% / 50% / 46% |
| MT Clinch | 21:41 | 22:29 (Fin) / 22:07 (Mão) | +0:48 / +0:26 | 36% / 40% / 36% |
| Boxe Mão rápida (extremo rápido) | 19:20 | — | — | 64% |
| JJ Finalização (extremo lento) | 23:36 | — | — | 44% |
  A 2ª arte custa **no máximo +0:48** (meta: < 2 min), então **fica 33 mil** (26 mil não é preciso). Diferença entre a mais rápida e a mais
  lenta: 19:20 a 23:36 = **22%** (≤ 28% aceito pelo dono no D5; ainda > 15%). A LINHAGEM fecha em 4–7 campanhas (mediana) em todas as 11.
  A 1ª medida era o preço antigo + ruído de 4 linhagens. Ver D5.
- **Ganho do plano B na campanha:** pequeno no tempo (o Soberano e o Açougueiro travam os dois jeitos); ele aparece nas derrotas que deixam de
  acontecer no James e nos regionais que travam (§3, ×0,85).
- **Critério 7:** LINHAGEM fecha em **5 campanhas** (mediana; p25–p75 3–8; nunca em 3 de 72, todas do JJ Finalização) depois do 1º nacional,
  nas 18 linhas (replay a 33 mil); a ELITE segue em 9.

## 9. Save (continua **v13**; só campos opcionais)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `second_art` | id da arte ou ausente | desconhecida, igual à principal, sem o nó `lin_mentor`, sem mentor daquela arte no roster ou sem arte principal = removida (aviso) |
| `permanent` | `last_second_art` | id ou "" | só pré-seleciona; inválida = "" |
| marcos | `second_art_<arte>_taught` | marco | a fala do mentor daquela arte já passou (1 vez por arte na linhagem) |
| `permanent.nodes` | `lin_*` | ids | nó com trava fechada no save = mantido (como a ELITE) |
| `school.rival.last_win_type` / `prev_win_type` | aceita o tipo do plano B | — | já aceita os 6 tipos |
| `career.fight` (resultado da última luta) | `plan_b` | bool, ausente = false | só a tela de fim lê |
- A cópia do save do dono abre sem erro e sem nada novo (ele não tem o cinturão nacional).
- `foto.gd` apaga `career.second_art` e `permanent.last_second_art` (por segurança; sem cinturão eles nem existem).

## 10. Nada muda antes (critério 1)
- **Sem o cinturão nacional:** a região não aparece no mapa, não há 2ª arte, o sorteio dos minigames é o da P2f, o motor só muda pela §5.2 (que não
  muda nenhum resultado de hoje). **Foto idêntica à main.**
- **Com o cinturão e sem comprar a raiz:** lutas, prévia, economia e convites idênticos; só o mapa mostra a região LINHAGEM (como a ELITE na 8b2).
- **Mudança de propósito:** as travas do Açougueiro (só na noite do Ringue, depois do cinturão).

## 11. Contrato para o Programador
### 11.1 Dados (`data/linhagem.json`, lido por um `LinhagemData` novo ou junto do `EliteData`)
`unlock.requires` ("national_belt"), `plan_b {base_mult, max_mult, fields {tipo: [campos]}}`, `mentor {pick, line_seconds, max_seconds, lines {arte: [ids]}}`,
`minigame {second_art_split}`, `skill_tree {region, nodes}` (formato da ELITE). Arquivo ausente = nada da 9a.

### 11.2 Estado e API (repasses em GameState)
| Função / variável | O quê |
|---|---|
| `gs.segunda_arte` (String, `career.second_art`) | "" = sem; zera em `_zerar_carreira` |
| `gs.motor_b` (Luta) | refeito em `_academia._atualizar_passiva()` (e quando um nó `plan_b_bonus` é comprado no meio) |
| `_academia.motor_para(adv: Array, tatica: int) -> Luta` | a regra da §2.1 (trava + "só se melhor" naquela tática, com as sementes da prévia; cache por adversário+tática até o próximo treino/compra) |
| `_academia.plano_b_info(adv: Array) -> Dictionary` | `{}` ou `{art, type, name, mult, line}`; `both_locked: true` quando tem 2ª arte e ele trava os dois |
| `segunda_arte_liberada() -> bool` | nó `lin_mentor` comprado |
| `segundas_artes_para(arte_id) -> Array` | `[{id, name, mentor_name, mentor_campaign, mentor_look, passive_name, selected}]` (artes de algum mentor do roster, ≠ `arte_id`) |
| `escolher_arte(id, passiva := 0, segunda := "auto")` | "auto" = `last_second_art` se ainda vale; "" = nenhuma; id = escolhe. Inválida devolve false. Grava `last_second_art` |
| `mentor_da_arte(arte) -> Dictionary` | a entrada do roster com `art == arte` e mais `wins` (empate: a mais recente) |
| `fala_mentor_pendente() -> String` | arte cuja fala ainda não passou (depois de `escolher_arte` com 2ª arte); a UI mostra e chama `fala_mentor_dita(arte)` (grava o marco) |
### 11.3 Onde trocar `gs.motor` por `motor_para(adv)` (lista do grep de hoje)
`estado/luta.gd` (16 usos: prévia, risco, rótulo rápido, lutar, luta_atual, motivo, explicar, notas), `briga_beco.gd` (620–695: prévia e luta da
noite), `honra_mural.gd` 166–171 ("o que falta"), `treino_fora.gd` 566 (ganho do AQUECIDO), `depuracao.gd` 62, `textos.gd` 199 (o cartão da
passiva lê `motor.passiva`: receber o motor). **Não trocar:** `liga_nacional.tipo_do_jogador()` e `liga_regional.chaves_previa` (o "ATRAPALHA" fala
do seu jeito principal) e `save_validacao.gd` 269.
### 11.3b "ATRAPALHA" só com trava ativa (OBS-3 do QA da 9a1)
Hoje `liga_regional.gd:48` (`chaves_previa`) e `liga_nacional.gd:147` (`completar_info_luta`, `block_kind`) usam `locks.has(tipo)`. Com a
Finalização do Açougueiro (×1,25) isso mostra "ATRAPALHA" / "CADA JEITO SEU PESA PELA METADE" para quem luta com a Finalização, o que é falso.
- **Lado da SUA passiva (prévia, `opp_passive_hits`, `block_kind`, sinais por trava):** usar `trava_ativa(pv, tipo)` = entrada existe **e** algum
  multiplicador < 1. Com ×1,25: `opp_passive_hits` false, `block_kind` "", texto = `opp_passive_<id>_line_open` se existir
  ([TXT:opp_passive_adv_acougueiro_line_open], "GUARDA FECHADA NO 1º ROUND. NO CHÃO, ELE CEDE"), senão o "NÃO ATRAPALHA" de sempre.
- **Lado do plano B (`usa_b`, `both_locked`):** `locks.has(tipo do plano B)`, qualquer valor (§2.1). Uma função só em `_academia`
  (`trava_ativa(pv, tipo)`) usada pelos dois arquivos.
### 11.4 Na luta (`luta_atual()` / `lutar()`)
Chaves novas só com o plano B: `plan_b: true`, `plan_b_art`, `plan_b_banner`. `passive` e o estilo dos golpes vêm do motor usado (a 2ª arte).
`concluir_luta`: `contar_vitoria_passiva` só se não foi plano B; `gravar_vitoria_sobre_james` grava `motor_para(adv).passiva.type`.
### 11.5 Motor (§5.2)
Trava na passiva inteira em `preparar()` (≈ 10 linhas). Nada mais no motor.
### 11.6 Minigame
`treino_fora._escolher()`: com 2ª arte, o minigame cujo `invite.kinds[id].art == segunda_arte` é elegível na mesma vaga, e os pesos dos dois
da arte ficam `weight × (1 − split)` / `weight × split`. O prêmio (`_treino_e_aquecido`) continua pela divisão do aparelho da arte **principal**.

## 12. Casos exatos (`tests/data/fase9a_casos.json`, `fase9a_sim.py exportar`)
- `plan_b.passives`: os campos enfraquecidos por arte e mult (0,6 / 0,7 / 0,8).
- `rule`: 180 casos de `usa_b` (só a parte da trava) com os dados reais (todos os adversários do dia, o James com cada estudo, o Açougueiro), por exemplo:
  Mão rápida + Canela × Bigorna = **sim**; Mão rápida + Canela × Soberano = **não**; Finalização + Mão rápida × James que estudou a Finalização
  = **sim**; × James que estudou a Mão rápida = **não** (a principal está livre); qualquer combinação × Açougueiro = **não** (inclusive com a Finalização como 2ª arte: os 4 casos Boxe 1/2 e MT 1/2 + JJ foram de `true` para
  `false` na correção da 9a2; o resto dos 180 casos não mudou).
- `mult_by_nodes`: [] 0,6 · raiz 0,6 · +cruzado 0,7 · +raízes 0,8 · todos 0,8. `lineage_total` 33.000.
- Motor real (`fase9a_motor.gd`, mesmos números do §5.1 com 400 sementes): o teste T14 refeito confere os 7 números ×1,0 e ×1,25.
- Motor real, plano B por tática (`fase9a_motor.gd planob`, 200 sementes, vitórias principal / plano B): MT Canela + Boxe × Jequitibá
  (agressivo) **45 / 94**; Boxe Mão rápida + JJ × James que estudou a Mão rápida (agressivo) **27 / 97**; JJ Finalização + Boxe × James que
  estudou a Finalização: o plano B perde em todas as táticas → **a principal fica** (prova do "só se melhor").
- O Python difere do motor em até ~10 pontos nesse treino; nos testes o motor real manda.

## 13. Pedidos de arte e UI
### [ART]
- 4 ícones de nó (`skill_lineage_mentor`, `_cross`, `_school`, `_roots`) e o ícone da região `region_lineage`, no estilo dos ícones da árvore.
- **Nada de lutador novo:** o plano B usa as folhas que o discípulo já tem para cada arte. Conferir se toda folha de luta existe para as 3 artes
  com o mesmo visual do discípulo (hoje existem, porque qualquer discípulo pode escolher qualquer arte).
- Selo pequeno "PLANO B" (2 cores da paleta) para a prévia e o letreiro da luta (pode ser texto com moldura, sem desenho novo).
### [UI] (skill `alinhamento-ui` em toda tela mexida)
- **Janela da arte:** fileira "2ª ARTE (PLANO B)" com NENHUMA + até 2 opções (retrato pequeno do mentor + nome da arte + `ENSINA: {nome}`). Escolher
  em ≤ 30 s (critério 2): a fileira já vem marcada com a última escolha válida.
- **Prévia:** linha "PLANO B: {passiva}" abaixo do "ATRAPALHA"; o cartão da passiva com o selo PLANO B.
- **Luta:** letreiro PLANO B! na entrada (≤ 1 s, não para o relógio da luta), o resto é o HUD da passiva da 2ª arte.
- **Mural:** marca "ENSINA {ARTE}" no retrato do mentor de cada arte que já pode ser 2ª arte.
- **Fala do mentor:** caixa de diálogo de 2 balões (4 s cada, pulável, ≤ 15 s), com a voz do mentor (`voz_do_mentor`), depois do ESCOLHER, na 1ª
  vez de cada arte. Sem cena.
- **Mapa:** região LINHAGEM (posições do §4; o UI/UX pode ajustar sem mexer em custo e efeito).

## 14. Textos para o Roteirista
| Chave | Uso | Rascunho |
|---|---|---|
| [TXT:lin_node_mentor_name] / `_desc` | nó raiz | "O mentor ensina" / "quem lutou com ela ensina de graça. quase." |
| [TXT:lin_node_cruzado_name] / `_desc` | +plano B | "Treino cruzado" |
| [TXT:lin_node_escola_name] / `_desc` | economia | "Escola de duas artes" |
| [TXT:lin_node_raizes_name] / `_desc` | marco, +plano B | "Raízes" |
| [TXT:second_art_title], [TXT:second_art_none], [TXT:second_art_taught_by], [TXT:second_art_hint], [TXT:second_art_no_mentor] | janela da arte | "2ª ARTE (PLANO B)", "NENHUMA", "ENSINA: {nome}", "ENTRA QUANDO TRAVAM O SEU JEITO", "NENHUM MENTOR LUTOU OUTRA ARTE" |
| [TXT:plan_b_preview_line], [TXT:plan_b_both_locked] | prévia | "PLANO B: {passiva}", "ELE TRAVA OS DOIS JEITOS" |
| [TXT:plan_b_fight_banner], [TXT:plan_b_win_line] | luta, vitória | "PLANO B!", "VENCEU NO PLANO B" |
| [TXT:mural_teaches] | mural | "ENSINA {ARTE}" |
| [TXT:lin_mentor_<arte>_1/_2] (6 falas) | o mentor ensina (voz do mentor, ≤ 50 caracteres por balão, {discipulo}) | tom de quem já apanhou com aquilo; nada de lição longa |
| [TXT:opp_passive_adv_acougueiro_line_open] / `_hits_open` | prévia do Açougueiro para a Finalização | "GUARDA FECHADA NO 1º ROUND. NO CHÃO, ELE CEDE" |

## 15. Critérios de aceite da 9a → como provar
| # | Prova |
|---|---|
| 1 | `foto.gd` idêntica à main (sem cinturão); com cinturão e sem a raiz, `lutar()`/`previa()` iguais e só o mapa com a região |
| 2 | QA cronometra: árvore → raiz em ≤ 2 min; janela da arte com 2 escolhas em ≤ 30 s; só artes de mentor |
| 3 | prévia com "PLANO B: …" contra quem trava; mesma semente sem trava = mesmo resultado (`rule` + teste de identidade) |
| 4 | §3 e §6 (tática ≥ 50% e honesta ±5) |
| 5 | §5.1 (T14 refeito no motor real) |
| 6 | §8 |
| 7 | §4 e §8 (LINHAGEM fecha em 4–7; diff do `skill_tree.json`/`center.json`/`elite.json` = nenhum) |
| 8 | §7 (sorteio; convites por hora iguais; teto) |
| 21–23 | `run_tests`, `ui_audit --estrito` = 0, `teto` |

## 16. Decisões em aberto
| # | Decisão | Recomendação | Alternativa |
|---|---|---|---|
| D1 | Quando o plano B entra | **Automático: trava + "só se melhor" por tática** (nunca piora, prévia honesta) | O jogador liga/desliga o plano B na prévia |
| D2 | Quem ensina | **Só artes de mentor do roster** (o mural ganha função) | O Osmar ensina Boxe sempre, como rede |
| D3 | Motor: trava na passiva inteira (§5.2) | **Fazer** (≈ 10 linhas, foto idêntica) | Não mexer e aceitar o Contragolpista em ~70% contra o Açougueiro |
| D4 | Finalização contra o Açougueiro | **Sub ×1,25** ("no chão ele cede"; 15% → 35%) | Sem trava nenhuma (28%, abaixo de 30%) |
| D5 | Critério 6 (28% > 15%) | **Aceitar nesta fase**: vem do JJ Finalização sem a 2ª arte, não da 9a; medir de novo na 9b | Empurrão no JJ Finalização (fora do assunto da 9a) |
| D6 | JJ quase não ganha com o plano B | **Aceitar** (o JJ perde na trocação, não no jeito) | Campos do plano B por arte principal |
| D7 | Preço da LINHAGEM | **33 mil** (5/8/8/12) | 39 mil (fecha em 8) |
| D8 | Tamanho | **Dividir: 9a1** = §5.2 + travas do Açougueiro + T14; **9a2** = 2ª arte, LINHAGEM, mentor, prévia, minigame | Tudo junto |

## Resumo
- **Plano B:** passiva 1 da 2ª arte a 60% do jeito (70%/80% com os nós); só contra quem trava o seu jeito e só na tática em que for melhor.
  +0 a +35 pontos treinando ×0,85 (James nac. × Boxe Mão rápida 14% → 48%); ×1,0 quase nada muda. Soberano e Açougueiro travam os dois.
  Prévia honesta: pior 1,2 ponto.
- **LINHAGEM:** 4 nós, 33 mil de Legado (raiz 5 mil = a 2ª arte); abre com o 1º nacional; fecha em 5 campanhas (mediana).
- **Açougueiro:** Contragolpista 76% → 42% (trava na passiva inteira), Finalização 15% → 35%; todas as artes 30–51%, desafio ≤ 10%.
- **Minigame:** com 2 artes 13% / 13% na vaga do treino; teto igual (8,4%).
- **Save:** continua v13 (campos opcionais). Proposta: dividir em 9a1 (motor + Açougueiro) e 9a2 (o resto).

## Decisões do dono (2026-12-06)
Todas pela recomendação: D1 plano B automático (só contra quem trava e só onde melhora); D2 só mentores do mural ensinam;
D3 mexer no motor (trava na passiva inteira); D4 Finalização contra o Açougueiro com sub ×1,25; D5 aceitar o critério 6 (28%) e medir de novo na 9b;
D6 aceitar o JJ ganhar pouco com o plano B; D7 LINHAGEM 33 mil; D8 dividir em **9a1** (motor + travas do Açougueiro + T14) e **9a2** (2ª arte, LINHAGEM, mentor, prévia, minigame).
