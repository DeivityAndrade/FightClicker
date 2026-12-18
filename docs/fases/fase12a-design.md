# Fase 12a — A escada sem fim (ESCADA DE PAPEL) e o nó repetível: design

Designer de Jogo, 2026-12-17. Worktree `fase-12`. Base: `fase12-escopo.md` (D1–D9 aprovadas, critérios 1–10), `fase12-nomes.md` (nomes
provisórios do Roteirista), `fase11a-design.md` (vetor do John e `art_mult`), `fase11b-design.md` (revanche), `fase10f2-design.md` (região
DOJO, Legado por campanha), `docs/codigo/mapa.md`.
Simulador: **`tools/sim/fase12a_sim.py`** (em cima do `fase11a_sim.py`; só acrescenta). Dados: **`data/escada.json`** (novo; só valores).
Casos exatos: **`tests/data/fase12a_casos.json`**.
Nomes provisórios (Roteirista): modo **ESCADA DE PAPEL**, unidade **ANDAR**, de 10 em 10 **ANDAR MARCADO**, **RECORDE DA ESCOLA** (placa
"ATÉ AQUI: ANDAR {n}"), nó **Costume da casa** (`TREINO +{n}%`). Aqui só uso **chaves** de texto; o Roteirista fecha os textos.
**[ROT]** = Roteirista. **[UI]** = Designer UI/UX. **[ART]** = Diretor de Arte. **[PRG]** = Programador.

## 0. Em uma frase
Depois da vitória sobre o John, o dojo ganha a **ESCADA DE PAPEL**: um andar por luta, sem fim, com a campanha viva (treina entre as lutas).
Cada andar tem um adversário **fixo** (o mesmo em toda campanha), montado com peças que já existem e **um traço conhecido**; a cada 10
andares, um **chefe conhecido**. Perder não custa nada. O andar é da campanha; o **RECORDE DA ESCOLA** é para sempre, e **só andar acima do
recorde paga Legado** (pouco). O Legado que sobra vai para o nó repetível **Costume da casa** (treino ×1,10 por nível).

| Peça | Quando | O que faz |
|---|---|---|
| ESCADA DE PAPEL | no dojo, depois do marco `cena_vitoria_final` | botão → prévia do próximo andar → LUTAR (≤ 2 cliques) |
| Andar comum | andares que não são múltiplos de 10 | corpo + cor + nome em 2 partes + **1 traço** do elenco; força pela curva (§3) |
| ANDAR MARCADO | 10, 20, 30… | um campeão conhecido em rodízio de 4 (Kid Navalha, James, Soberano, Bento), versão curta |
| Recorde da escola | sempre | maior andar vencido por qualquer discípulo; só andar acima dele paga Legado |
| Costume da casa | árvore, região DOJO, depois do fim | nó repetível: treino ×1,10 por nível; 20k → teto 60k |

**Nada muda antes do fim:** sem o marco `cena_vitoria_final` nenhuma peça existe (nem botão, nem nó, nem campo novo no save).

## 1. Decisões que já valem
| # | Decisão | Fica assim |
|---|---|---|
| D2 | onde | só no dojo, depois de vencer o John; a campanha segue viva |
| D3 | o que paga | só andar acima do recorde da escola; abaixo, 0 |
| D4 | adversários | combinação de peças que existem + 1 traço conhecido + chefe a cada 10 |
| D5 | Legado que sobra | um nó repetível depois do fim |
| Nomes | Roteirista (`fase12-nomes.md`) | provisórios; o dono vê junto com este design |

## 2. Acesso e fluxo
### 2.1 Quando a escada existe
`escada_disponivel()` = **todas**:
1. `no_dojo()`;
2. marco `cena_vitoria_final` gravado (a 1ª vitória da escola sobre o John já virou cena);
3. `data/escada.json` existe e é válido (ausente/ruim = jogo da 11b, com aviso no log);
4. nenhuma janela, fala, cena, luta ou Ronda aberta (a regra de sempre do LUTAR!).
- A trava da Carreira 1 vem de graça: o John lutador nunca tem o marco (a 1ª vitória é de um discípulo).
- Na campanha da 1ª vitória sobre o John a escada abre **na mesma campanha**, assim que a cadeia de cenas do fim termina
  (`vitoria_final_terminou()`). O jogador está com ~11 min de dojo (11a: mediana 10:30).

### 2.2 O botão e os cliques (critério 5)
- No dojo, depois do fim, a faixa de baixo tem: **PASSAR O POSTO** (o botão grande de hoje, `acao_principal()` modo `retire`, sem mudança) e,
  ao lado, **ESCADA DE PAPEL** [UI decide o lugar; a revanche continua no John da esteirinha].
- **ESCADA DE PAPEL → prévia do andar** (1 clique) → **LUTAR** (2º clique) → letreiro curto do andar ("ANDAR 12", virada de página) → luta.
- A prévia é a de sempre (200 sementes por tática, melhor marcada, traço dele com o ícone), com 3 linhas a mais: `ANDAR {n}`,
  `RECORDE DA ESCOLA: ANDAR {r}` e "PRÓXIMO MARCADO EM {k}" (k = andares até o próximo múltiplo de 10; no próprio marcado, a linha do chefe).
  Se o andar está acima do recorde, a linha `+{L} DE LEGADO NO POTE` (§5); abaixo, nada.
- **API nova** (módulo novo `scripts/estado/escada.gd`, repasses de 1 linha): `escada_disponivel()`, `escada_info()` →
  `{floor, next_floor, record, record_campaign, record_art, next_marked_in, legacy_next, legacy_campaign}`, `escada_previa()`,
  `escada_lutar(tatica)`, `escada_voltar()`, `escada_andar(n, arte)` (a montagem pura do §3, para testes e tela).

### 2.3 Vencer, perder, a sala
| Momento | O que acontece |
|---|---|
| Luta | fora da escada da campanha e de `gs.luta` (como a `final_lutar` da 11a): não mexe em `indice_escada`, dias, calendário nem guarda; semente = `gs.rng.randi()` (1 sorteio, como a revanche). A sala fica **parada durante a tela** (como em toda luta; trava de 120 s se a tela esquecer `escada_voltar()`) |
| Vitória | `career.endless_floor += 1`; se o andar > recorde: recorde novo (§5) e Legado do andar no pote. **Sem dinheiro, fama, atributo nem dia.** Janela curta: andar vencido, "RECORDE!" quando for, PRÓXIMO ANDAR (abre a prévia do seguinte) e VOLTAR AO DOJO |
| Derrota | **custo zero**: nada muda (nem andar, nem atributo, dinheiro, dia, Legado). "Faltou" + motivo do traço (os textos `reason_opp_*`/`tip_opp_*` que o traço já tem) + VOLTAR AO DOJO. Tenta de novo quando quiser |
| Entre as lutas | a campanha vive: relógio, equipe, clique, compras, volta da vitória; o PASSAR O POSTO continua a 1 clique |
| Passar o posto | o andar da campanha some com ela (o próximo discípulo começa no andar 1); o recorde fica |
- **Subida rápida (E1, recomendado):** andares **até o recorde da escola** já foram vencidos pela escola. Na prévia de um andar ≤ recorde com
  chance ≥ 90% na melhor tática aparece **SUBIR DIRETO**: o jogo resolve em sequência, sem a tela de luta, cada andar ≤ recorde com chance ≥ 90%
  (melhor tática de cada um, mesmo motor, 1 semente por luta), até a 1ª derrota, o 1º andar < 90% ou o recorde. Mostra uma lista curta
  ("ANDAR 12 ✓ … ANDAR 31 ✓"). Andar acima do recorde **sempre** tem a sua luta na tela. A sala não anda durante a subida (é instantânea; as
  lutas são as de verdade). Se a prévia de 200 sementes por andar pesar, o teste dos 90% pode usar menos sementes [PRG mede], mas cada luta é a
  luta real. Motivo: medido no §6.3, **~70% das lutas de uma
  estadia são andares abaixo do recorde** (~50 lutas de ~15 s = ~12 min de tela repetida por campanha).

## 3. O adversário do andar (D4; luta clara)
### 3.1 Regra geral
Tudo sai de **fórmulas de números inteiros** sobre o número do andar `n` (sem `rng`): o mesmo andar dá o mesmo adversário em qualquer campanha,
save ou máquina (critério 9). Os valores estão em `data/escada.json`.

### 3.2 Força
```
m(n)      = first_floor_mult × Π_{j=2..n} g(j)          (a força do andar em "Johns")
g(j)      = crescimento da faixa de j:  andares 2–30: 1,09 | 31–60: 1,10 | 61 em diante: 1,11
first_floor_mult = 1,10                                   (o andar 1 é o John vencido + 10%)
comum     : vetor = referência ⊙ perfil(corpo) × m(n) × art_mult[arte principal]
marcado   : vetor = (vetor_do_chefe ÷ soma) × soma(referência) × m(n) × mult_do_chefe × art_mult[arte principal]
referência = [250T, 110T, 250T]  (o John da 11a);  art_mult = Boxe 0,9 · JJ 1,0 · MT 1,15 (o mesmo da 11a, invisível; prévia honesta)
```
| Andar | 1 | 5 | 10 | 15 | 20 | 30 | 40 | 50 | 60 | 80 | 100 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| m(n) (× John) | 1,10 | 1,55 | 2,39 | 3,68 | 5,66 | 13,4 | 34,7 | 90,1 | 234 | 1,9k | 15k |
- O `art_mult` é o mesmo do John (Boxe chega ao dojo com menos renda; ver 11a §7.3). Sem ele, o Boxe Mão rápida ficaria ~2 andares atrás do MT.
- Números ficam finitos para sempre (andar 2.000 ≈ 2×10⁹⁰ × John); o `NumFormat` já mostra 1,23e15.

### 3.3 Corpo, perfil, cor, nome (andar comum)
| Peça | Fórmula | Lista (`escada.json`) |
|---|---|---|
| corpo | `bodies[(n × 3 + (n div 10)) mod 10]` | 10 corpos do elenco (tabela abaixo) |
| cor | `tints[(n × 5 + 1) mod 6]` | 6 paletas [ART] `endless_tint_1..6` |
| 1º nome | `first[(r × 7) mod 30]`, `r = n mod 30` | 30 chaves `endless_first_01..30` [ROT] |
| apelido | `nick[(r × 11 + q) mod 30]`, `q = n div 30` | 30 chaves `endless_nick_01..30` [ROT] |
| epíteto | a partir do andar 50: `epithets[(n div 10) mod 3]`; antes, nenhum | 3 chaves `endless_epithet_1..3` [ROT] |
- Nome na tela = 1º nome + apelido (+ ", " + epíteto). Se passar de 16 letras, só o apelido (+ epíteto), regra do Roteirista.
- **Medido (andares 1–900):** 810 andares comuns, **810 pares de nome distintos**; **0** repetições de 1º nome ou de apelido a ≤ 10 andares.
| Corpo (arte que se reaproveita [ART]) | Perfil | F / A / R × referência |
|---|---|---|
| `opp_strong` (Brutão do Posto), `opp_reg_1` (Zé Bigorna) | forte | 1,25 / 0,80 / 0,95 |
| `opp_fast` (Dinho Pulga), `opp_reg_3` (Rony Sabão), `opp_nac_1` (Teodoro Lince) | rápido | 0,85 / 1,60 / 0,85 |
| `opp_tank` (Seu Muralha), `opp_nac_2` (Orlando Jequitibá), `opp_gym_1` (Tonhão do Tatame) | duro | 0,95 / 0,85 / 1,30 |
| `opp_mun_1` (Cássio Trinco), `opp_mun_3` (Marisol Maré) | equilibrado | 1,00 / 1,00 / 1,00 |
- O perfil segue o corpo (quem parece forte bate forte): lê na hora. Medido: o perfil muda a chance em ±10 pontos no máximo, conforme a arte.
- [ART] confirma que os 10 corpos estão no rig comum e aceitam troca de cor; se algum não der, troca por outro do elenco **com o mesmo perfil**.

### 3.4 O traço (um só; ícone e sinal que já existem)
Andares de um bloco de 10 (`b = (n−1) div 10`, posição `i = (n−1) mod 10`, de 0 a 8; a posição 9 é o marcado) usam **os 9 traços uma vez cada**:
```
início(b) = (b × 7 + 3) mod 9          passo(b) = [1, 2, 4, 5, 7, 8][(b × 5 + 2) mod 6]
traço(n)  = traits[(início(b) + i × passo(b)) mod 9]
```
| Traço (id existente) | Nome no jogo | Em quem pesa |
|---|---|---|
| `adv_iron_chin` | queixo de ferro | Boxe Mão rápida |
| `adv_cold_read` | leitura fria | Boxe Contragolpista |
| `adv_wide_base` | base larga | JJ Por cima |
| `adv_slippery` | ensaboado | MT Clinch |
| `adv_oak_leg` | perna de pau | MT Canela |
| `adv_blindado` | guarda fechada (1º round, ×0,6) | todos |
| `adv_padlock` | cadeado | Boxe (as 2) |
| `adv_spin` | pião | JJ (as 2) |
| `adv_tide` | maré | MT (as 2) |
- Cada bloco tem o mesmo conjunto: toda arte encontra os seus 2–3 traços "ruins" por bloco, então o recorde é justo entre artes.
  **Medido:** nenhum traço igual em andares vizinhos; os 100 primeiros blocos têm os 9.
- A passiva vem **inteira do dado de sempre** (`locks`/`guard` do adversário dono do id); ícone, sinais (AGUENTOU!, GUARDA FECHADA…), linha da
  prévia e motivo da derrota são os que já existem (`UiTema.info_passiva_adv`). Nenhum traço novo; nenhum `read`/`study`/roteiro em andar comum.
- A trava do traço abre o **plano B** (2ª arte) como em qualquer luta (regra 9a). Nada novo.

### 3.5 ANDAR MARCADO (a cada 10)
Rodízio de **4 campeões da escada** (as passivas mais simples do elenco: só `guard`/`locks`/`read`, nenhum roteiro):
| Andar | Chefe (id) | Passiva (a de sempre) | `mult` do chefe |
|---|---|---|---|
| 10, 50, 90… | Kid Navalha (`opp_gym_2`) | nenhuma (o 1º campeão; só a forma do corpo) | 1,20 |
| 20, 60, 100… | James Blindado (`opp_james`) | guarda fechada (`adv_blindado`, sem `study`) | 1,13 |
| 30, 70, 110… | Aurélio Soberano (`opp_nac_champ`) | trava em todos os jeitos | 1,04 |
| 40, 80, 120… | Bento Arrimo (`opp_mun_champ`) | leitura: guarda 2 rounds + trava do **seu jeito principal** (como `passiva_lida`) | 0,91 |
```
vetor do marcado = (vetor do chefe ÷ soma do vetor do chefe) × soma(referência) × m(n) × mult_do_chefe × art_mult
```
- `mult` = o que faz cada chefe pesar **o mesmo que um andar comum** daquela altura. Medido (6 combinações, 209 pontos de estadias reais aos
  15/30/45 min, e de novo com o jogador ×1,77 para andares 45–70): o `mult` que **empata** com o andar comum é Kid 1,18–1,20, James 1,13,
  Soberano 1,04, Bento 0,90–0,91 (artes a ±8%). O que faz o marcado ser "meta curta" é o rosto conhecido, o letreiro e o **Legado ×3** (§5),
  não força a mais: com +1 andar de força (1ª calibração) ele virava parede para quem passa o posto com 5 min sem andar novo (o recorde
  empilhava em 49: 228 de 2.000 estadias paravam ali).
- **Por que não os chefes do torneio secreto** (urso, Prensa, Vigia), da 1ª versão: medido, eles viram **muro**. Calibrados num ponto só, a força
  deles não acompanha a escala: na hora em que o jogador passa o andar comum anterior com ≥ 60%, a Prensa e o Vigia ainda dão 0–10% (o jogador
  precisava de 5–9 andares de força a mais), e o recorde ficava parado em 49 e 59 por 5–8 campanhas. Além disso as telas de roteiro foram feitas
  para a liga secreta (risco "chefes fora do lugar" do escopo). Ficam para a 12b se o Diretor quiser.
- Versão curta sempre: letreiro com o nome do chefe (como a 2ª vez de cada um), sem cena de entrada, sem fala do James, sem troféu, sem desafio.
- Fica de fora de propósito: John (D7) e os chefes da noite (Apagão, Açougueiro, Cornélio, Visitante, dono do torneio), que são da **Torre dos
  Chefes** (12b); assim a torre continua especial.

## 4. Recorde da escola (permanente)
- `permanent.endless = {record, record_campaign, record_art, record_name, record_look, marks}`: o maior andar vencido por qualquer discípulo,
  quem venceu (campanha, arte principal, nome, visual) e `marks` (lista dos marcos do recorde já alcançados: 10, 25, 50, 75, 100 e de 50 em 50;
  é o gancho da 12c, só registro aqui).
- Gravado **na mesma gravação** da vitória que passou o recorde. Mostrado: prévia, `escada_info()`, mural (linha `RECORDE DA ESCOLA: ANDAR {n}`
  [UI/ROT]) e, na 12c, placa e menu.
- **Mesmo andar, mesmo adversário** em toda campanha (§3): o recorde de um discípulo de Boxe e o de um de JJ são comparáveis (o `art_mult`
  iguala as artes).

## 5. Legado do recorde (D3; sem fazenda)
```
legado_do_andar(n) = 400 + 40 × n            (andar comum)
                   = 3 × (400 + 40 × n)       (andar marcado)
paga                ⇔ n > recorde da escola no momento da vitória (e o recorde passa a n)
vai para            o pote do fim da campanha (career.endless_legacy, somado em legado_em_jogo(); passa pela conta do APOSENTAR de sempre)
```
| Andar | 1 | 9 | 10 | 20 | 30 | 40 | 50 | 60 |
|---|---|---|---|---|---|---|---|---|
| Legado (se for recorde) | 440 | 760 | 2.400 | 3.600 | 4.800 | 6.000 | 7.200 | 8.400 |
- **Sem fazenda:** o Legado total que a escada pode dar a uma escola inteira é Σ legado_do_andar(1..recorde final), não importa quantas campanhas
  ou tentativas. Andar ≤ recorde paga **0** (teste do critério 8: Legado igual antes e depois). Perder paga 0 e custa 0.
- Nenhum teto por campanha é preciso (a soma já é limitada pelo recorde). Medido (§6.4): **33–46k** na 1ª campanha (andares 1–29/35), depois
  **15–21k** (mediana) em cada campanha que bate o recorde. Para comparar: uma campanha que chega ao dojo rende ~160k.

## 6. Curva e ritmo (simulador)
### 6.1 Como foi medido
Robô de sempre (pilha inteira até a 11b, 4 cliques/s), **8 linhagens × 6 combinações**, sementes 0–7, até a **campanha 20**; **toda** estadia no
dojo gravada de 15 em 15 s por **60 min** (atributos e renda; o robô compra como sempre). 45 de 48 linhagens chegaram ao dojo (campanha 8–20).
Sobre essas estadias, o **jogador típico** da escada:
- abre a prévia do próximo andar a cada 15 s e **luta quando a melhor tática dá ≥ 60%** (prévia do robô com 60 sementes); vence → olha o
  seguinte na hora; perde → espera 30 s de sala;
- **passa o posto** quando fica **5 min de sala sem andar novo** ou aos **45 min** de dojo (a volta da vitória fecha aos 40).
- Cada luta deixa a sala parada ~15–20 s (fora da conta de "minutos de sala").
- Nas tabelas 6.2 e 6.3 o robô fica a estadia inteira (para ver a curva); a regra de passar o posto vale no §6.4 (lá a prévia é olhada a cada 30 s).

### 6.2 A 1ª campanha depois do fim (critério 6)
A escada abre na vitória sobre o John (robô VERDE da 11a). "+15 min" = 15 min de sala depois de abrir.
| Combinação | Abre (min de dojo) | Andar em +5 / +10 / **+15** / +20 / +30 / +45 min | 1º andar (min de dojo) | 10 min sem andar novo antes dos 45 min? |
|---|---|---|---|---|
| Boxe Mão rápida | 11,2 | 5 / 10 / **15** / 19 / 26 / 34 | 11,5 | não |
| Boxe Contragolpista | 11,0 | 7 / 13 / **19** / 24 / 32 / 39 | 11,2 | não |
| JJ Finalização | 10,5 | 7 / 12 / **18** / 21 / 29 / 36 | 11,2 | não |
| JJ Por cima | 10,2 | 7 / 12 / **18** / 21 / 29 / 36 | 10,5 | não |
| MT Canela | 11,0 | 7 / 12 / **18** / 23 / 29 / 36 | 11,0 | não |
| MT Clinch | 10,5 | 6 / 13 / **18** / 24 / 32 / 37 | 11,2 | não |
| **Todas (45)** | **10,8** | 6 / 12 / **18** / 21 / 29 / 36 | 11,2 | **nenhum dos 45** |
- **Critério 6:** **18 andares em 15 min** (mediana das 45; combinações 15–19; meta 10–20). Ninguém fica 10 min sem andar novo antes dos 45 min.
- Depois dos 15 min a escada **desacelera** (parede macia): ~1 andar a cada 1–2 min até os 30 min, ~1 a cada 2–3 min depois. O treino sobe
  os atributos sem parar (a renda no dojo ainda cresce), então a parede é "cada andar pede mais treino", não um muro.

### 6.3 As estadias seguintes (o andar recomeça)
Estadia da campanha seguinte (a 2ª que chega ao dojo), sem nó repetível, andar 1 desde o minuto 0 de dojo:
| Combinação | Andar em +5 / +10 / +15 / +20 / +30 / +45 min de dojo | 1º andar (min) | Lutas em 60 min (med) |
|---|---|---|---|
| Boxe Mão rápida | 0 / 8 / 18 / 24 / 34 / 42 | 7,0 | 69 |
| Boxe Contragolpista | 0 / 11 / 19 / 26 / 36 / 43 | 5,8 | 70 |
| JJ Finalização | 0 / 10 / 21 / 27 / 36 / 43 | 5,8 | 69 |
| JJ Por cima | 0 / 9 / 18 / 25 / 34 / 43 | 6,2 | 65 |
| MT Canela | 0 / 10 / 18 / 26 / 35 / 42 | 6,0 | 67 |
| MT Clinch | 0 / 12 / 23 / 30 / 37 / 45 | 5,5 | 71 |
| **Todas (39)** | 0 / 9 / 19 / 26 / 36 / 43 | **6,0** | 68 |
- O discípulo seguinte chega ao dojo **mais forte** (região DOJO comprando, ~17% mais rápido até o dojo): o 1º andar sai aos ~6 min de dojo e a
  subida é mais rápida que na 1ª campanha.
- ~65 lutas numa estadia de 60 min, **~70% delas em andar abaixo do recorde**: é o motivo da subida rápida (E1).

### 6.4 A escola depois do fim (critério 7)
Linhagem sintética (200 por combinação): a 1ª campanha é uma estadia real; as seguintes sorteiam, **com a mesma chance medida de chegar ao dojo**
(32–48% das campanhas depois do fim), uma estadia real das campanhas seguintes da mesma combinação, com o **nó repetível no nível comprado**
(atributos × 1,10^nível; não conta que o nó também acelera o caminho até o dojo: a conta é conservadora). Legado do nó: o do recorde sempre; o
da campanha (o do simulador, com a estadia cortada aos 10 min de dojo) **a partir da 6ª campanha** (antes disso vai para a região DOJO, 10f2).
| Combinação | 1ª campanha: andar (med; p10–p90) | Legado do recorde na 1ª | Chegam ao dojo (campanhas depois do fim) | Recorde depois de 2 / 5 / 10 / 20 campanhas | 1º recorde passado: campanhas (med; p90) | … em campanhas que chegam ao dojo (med; p90) | Campanhas 6–20 que chegam ao dojo e batem o recorde | Campanhas para +10 andares (med) | Nível do nó em 5 / 10 / 20 |
|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 29; 27–32 | 33k | 48% | 32 / 49 / 55 / 68 | 3; 8 | **1**; 3 | 59% | 3 | 3 / 10 / 26 |
| Boxe Contragolpista | 35; 26–40 | 46k | 32% | 38 / 45 / 51 / 61 | 5; 10 | **2**; 3 | 62% | 6 | 2 / 9 / 20 |
| JJ Finalização | 34; 31–41 | 45k | 39% | 41 / 47 / 52 / 63 | 3; 8 | **1**; 3 | 56% | 4 | 2 / 10 / 22 |
| JJ Por cima | 34; 22–34 | 45k | 45% | 34 / 47 / 54 / 65 | 3; 8 | **2**; 3 | 50% | 3 | 2 / 10 / 25 |
| MT Canela | 33; 28–38 | 43k | 44% | 38 / 51 / 56 / 68 | 3; 7 | **1**; 2 | 59% | 3 | 3 / 10 / 25 |
| MT Clinch | 34; 32–43 | 45k | 48% | 45 / 45 / 52 / 63 | 2; 6 | **1**; 2 | 39% | 3 | 2 / 9 / 24 |
- **Onde o jogador típico para:** na 1ª campanha, no andar **~33** (29–35 por combinação; ele passa o posto aos ~45 min de dojo ou com 5 min sem
  andar novo). Depois do fim cada estadia dura ~45 min de sala com ~70 lutas (~50 delas abaixo do recorde: a subida rápida as resolve).
- **Critério 7:** o discípulo seguinte **que chega ao dojo** passa o recorde na **1ª ou 2ª** dessas campanhas (mediana; p90 2–3). Contando todas as
  campanhas, a mediana é **3** (2–5): ~55% das campanhas depois do fim caem antes do dojo (economia da 10f2, não da escada). Depois que a árvore
  fecha, **~55% das campanhas que chegam ao dojo batem o recorde** (39–62%).
- **+10 andares:** 3–6 campanhas para o 1º salto (o 2º discípulo já chega com a região DOJO), depois **~10 campanhas por +10 andares** (o recorde
  vai de ~52 na 10ª a ~65 na 20ª): a escola sempre sobe, devagar, como num incremental.
- **O que limita o recorde:** a força (o nó e a região), não a paciência: a curva sobe ×1,09–1,11 por andar e o jogador ganha ~1 andar por
  nível do nó. Ficar mais tempo no dojo dá ~1 andar a cada 2–3 min depois dos 30 min, e só o recorde paga (§6.5).

### 6.5 Legado por hora: escada × passar o posto (critério 7)
| Combinação | Escada na 1ª campanha: Legado do recorde por hora de escada (med) | Campanha nova depois do fim: Legado por hora (passa o posto aos 10 min de dojo; inclui as que caem no caminho) | Razão |
|---|---|---|---|
| Boxe Mão rápida | 33k/h | 204k/h | 6,2× |
| Boxe Contragolpista | 46k/h | 179k/h | 3,9× |
| JJ Finalização | 45k/h | 195k/h | 4,3× |
| JJ Por cima | 45k/h | 206k/h | 4,6× |
| MT Canela | 39k/h | 218k/h | 5,6× |
| MT Clinch | 45k/h | 250k/h | 5,6× |
- **Passar o posto rende 4–6× mais Legado por hora** que subir a escada, mesmo na 1ª campanha (a que mais paga: todo andar é recorde). Nas
  seguintes a escada paga só os poucos andares novos (~15–21k por campanha que bate o recorde). O infinito não mata o prestígio: o jeito de subir
  mais é formar outro discípulo.

## 7. Nó repetível: Costume da casa (D5)
| Campo | Valor |
|---|---|
| id | `doj_habit` (nome `doj_habit_name`, descrição `doj_habit_desc`, efeito `doj_habit_effect` = "TREINO +{n}%" [ROT]) |
| Onde | região **DOJO**, `pos` [36, 0], vizinho de `doj_day` (Página seguinte): é o fim do ramo do dojo |
| Trava | **`final`** = marco `cena_vitoria_final` (nova em `arvore.trava_aberta`). Antes do fim o nó não aparece no mapa (nem selado) |
| Repetível | sim: `level` em vez de comprado/não comprado; cada compra soma 1 nível; nunca acaba |
| Efeito (`habit_training`) | todo o treino (clique, auto-soco, equipe, minigames que dão treino) × **1,10^nível**; entra no mesmo ponto em que hoje entra o `mult_local` (um fator a mais, por cima de tudo) |
| Texto | `n = floor(100 × (1,10^nível − 1))`: nível 1 = +10%, 2 = +21%, 3 = +33%, 5 = +61%, 10 = +159% |
| Custo do próximo nível | `min(60.000, ceil(20.000 × 1,25^nível / 1.000) × 1.000)`: 20k, 25k, 32k, 40k, 49k, **60k** e 60k para sempre |
| Vale | na hora (regra P1c: comprado com a campanha viva vale já) |
- **Por que multiplicativo e não +10% somado:** a curva da escada cresce ×1,09–1,11 por andar; com ×1,10 por nível **cada nível vale ~1 andar,
  sempre**. Somado (+10%, +10%…), o 20º nível valeria 1/3 de andar e a escola pararia de passar o recorde (medido na 1ª rodada: recorde parado
  5–15 campanhas).
- **Por que o teto de 60k:** uma campanha que chega ao dojo e passa o posto aos 10 min rende **~160k** de Legado (medido: mínimo 159k, 131
  campanhas); com o teto em 60k **sempre há 2 níveis compráveis no fim de uma campanha que chegou ao dojo** (critério 10). A campanha que cai no
  caminho rende ~13k (mediana). Na média, ~1,3 nível por campanha depois que a árvore fecha.
- **Por que não mais barato:** com teto 40k o nível 20 chega na 10ª campanha e o 36º na 20ª (treino ×31): rápido demais para "efeito pequeno".
  Com teto 120k (1ª versão), ~0,7 nível por campanha: só 39–62% das campanhas que chegam ao dojo passavam o recorde e o 1º recorde demorava
  3–6 campanhas.
- **Freio (risco do escopo):** só depois do fim (a história nunca é afetada) e ~1 nível por campanha que chega ao dojo. Em 20 campanhas depois do
  fim: nível 20–26 (treino ×6,7–×13; mediana por combinação). O caminho até o dojo fica mais curto, mas as lutas da escada da campanha (Kid → dono) continuam
  as mesmas; é a recompensa do pós-jogo.

## 8. Save (continua **v13**; só campos opcionais)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `permanent` | `endless` | `{record: int ≥ 0, record_campaign: int, record_art: str, record_name: str, record_look: {...}, marks: [int]}` | ausente = `{0, -1, "", "", {}, []}`; `record ≥ 1` sem o marco `cena_vitoria_final` → descartado com aviso; `marks` só com valores ≤ `record` da lista de marcos |
| `career` | `endless_floor` | int ≥ 0 (andar vencido nesta campanha) | ausente = 0; fora do dojo ou sem o marco → 0; zera em `_zerar_carreira` |
| `career` | `endless_legacy` | int ≥ 0 (Legado do recorde já no pote desta campanha) | ausente = 0; zera em `_zerar_carreira` |
| `permanent` | `skill_levels` | `{doj_habit: int ≥ 0}` | ausente = 0; > 0 sem o marco → mantido, com aviso (como os nós de região); não entra em `skill_nodes` |
- Recorde e andar só são gravados quando > 0. A cópia do save do dono abre sem erro e **sem nada novo** (não tem o marco).
- `foto.gd`: acrescentar `endless`, `endless_floor`, `endless_legacy`, `skill_levels` ao que ele apaga; sem o marco a foto é idêntica à main.

## 9. Contrato (Programador)
### 9.1 `data/escada.json` (gravado; o Designer é dono dos valores)
Campos: `unlock` (marco e local), `reference` (vetor e `art_mult`), `curve` (`first_floor_mult`, `bands` [[a partir do andar, crescimento]]),
`profiles`, `bodies` [{id, profile}], `body_step`, `body_block_add`, `tints`, `tint_step`, `tint_add`, `traits` (9 ids de passiva existentes),
`trait_block` (início/passo), `names` (`first`, `nick`, passos, `epithets`, `epithet_from`), `marked` (`every`, `cycle` [{id, mult}],
`short_intro`), `record_legacy` (`per_floor`, `per_floor_n`, `marked_mult`), `fight`, `repeat_node` (id, chaves de texto, região, `pos`,
`neighbors`, `lock`, `effect` {type `habit_training`, value 0,1, stack `mult`}, `cost_base`, `cost_growth`, `cost_cap`).
Validação: `traits` = ids que existem em alguma passiva de adversário e **só** com `locks`/`guard`; `cycle` = ids de adversários existentes;
`bands` em ordem; `len(first)` × `len(nick)` com os passos primos com o tamanho (avisar se não).

### 9.2 Montagem (pura; testada contra os casos)
`escada_andar(n, arte)` → `{floor, marked, boss | (body, profile, tint, trait, first, nick, epithet), mult, vector [F, A, R], passive_id,
record_legacy}` com as fórmulas do §3 (inteiros; `div` = divisão inteira). A passiva do marcado é a do dado do chefe; a do Bento passa por
`_mundial.passiva_lida` (trava do jeito principal); a do James é a `adv_blindado` (sem `study`: não estuda a escola na escada). O vetor vai para o
motor como `[F, A, R, passiva]` (o 4º item de sempre).

### 9.3 Motor
**Nenhum laço novo, nenhuma conta nova de luta.** A luta é `motor_para(adv, tática)` com o vetor e a passiva do andar. Motivo da derrota,
faltou e sinais: os do traço/chefe (`nota_adversario` de sempre).

### 9.4 Testes (`tests/test_fase12a.gd`, headless, save em `user://test/f12a/`)
1. **Montagem:** os 72 andares de `floors` (1–65, 99–101, 250, 899–901): corpo, cor, traço, nomes, epíteto, chefe, `mult` e vetor por arte iguais
   (tolerância 1e-9 relativa).
2. **Mesmo andar, mesmo adversário** (critério 9): duas campanhas de teste (artes diferentes) montam o mesmo andar 1–40 igual (menos o vetor × `art_mult`).
3. **Lutas exatas:** os 18 `cases` (andares comuns, 3 artes, sorteios gravados): mesmo fim, vidas e eventos.
4. **Legado do recorde** (`record_legacy_cases`) e **sem fazenda** (critério 8): vencer andar ≤ recorde → `legado_em_jogo()` igual antes e depois.
5. **Custo zero:** perder 3× num save de teste no dojo: atributos, treino, dinheiro, fama, dia, andar e `legado_em_jogo()` iguais.
6. **Nó:** `node_costs` (25 níveis: custo e multiplicador); com a árvore cheia e uma campanha que chegou ao dojo (≥ 159k), sempre há nível comprável (critério 10).
7. **Acesso** (critério 5): sem o marco ou fora do dojo `escada_disponivel()` falso e `escada_lutar` recusa sem mudar nada.
8. **Chefes clicando de verdade:** abrir a prévia e LUTAR nos andares 10, 20, 30 e 40 com a tela de luta real (`--headless` não basta
   para a tela: janela no 2º monitor, `--position 1950,40 --max-fps 30`), até a janela de fim.

## 10. Pedidos
### Roteirista [ROT]
| Chave | O que |
|---|---|
| `endless_first_01..30`, `endless_nick_01..30` | os 30 + 30 de `fase12-nomes.md` §6 (na ordem que quiser; a fórmula garante os vizinhos) |
| `endless_epithet_1..3` | epítetos a partir do andar 50 |
| `endless_button`, `endless_floor_title` ("ANDAR {n}"), `endless_next_marked` ("PRÓXIMO MARCADO EM {k}"), `endless_record_line`, `endless_record_new`, `endless_legacy_line` ("+{n} DE LEGADO NO POTE"), `endless_climb_fast` (SUBIR DIRETO), `endless_win_next`, `endless_back` | telas da escada |
| `doj_habit_name` / `_desc` / `_effect` | Costume da casa / descrição / "TREINO +{n}%" |
| falas da escada (§7 do arquivo de nomes) | gatilhos `endless_first_open` e `endless_record` (1 fala por ocasião, sem `rng`: rodízio) |
### Diretor de Arte / UI [ART] [UI]
- 6 paletas `endless_tint_*` para os 10 corpos; número do andar e virada de página (a única arte nova, escopo); amostra ao dono antes.
- Botão ESCADA DE PAPEL no dojo depois do fim; prévia com as 3 linhas; janela de vitória curta (PRÓXIMO ANDAR); lista da subida rápida.
  Estados `f12a_*` (prévia de andar comum, marcado, recorde novo, derrota, subida rápida, nó na árvore) com **0 problemas** no `ui_audit`.
### Programador [PRG]
§2 (API e fluxo), §3 e §9.2 (montagem), §4–§5 (recorde e Legado), §7 (nó repetível: trava `final`, nível, efeito), §8 (save), §9.4 (testes);
`docs/codigo/mapa.md` atualizado.

## 11. Critérios da 12a → como provar
| # | Critério | Prova |
|---|---|---|
| 1 | Nada muda antes do fim | sem o marco, nenhuma peça (§2.1, §7 trava `final`, §8); `foto.gd` idêntica à main |
| 5 | Acesso ≤ 2 cliques; nada fora do dojo/antes do fim | §2.2 + teste 7 + `ui_audit` |
| 6 | 10–20 andares em 15 min na 1ª campanha; ninguém 10 min parado | §6.2: **18** (15–19 por combinação); 0 paradas de 10 min antes dos 45 min |
| 7 | Discípulo seguinte passa o recorde em ≤ 2 campanhas (med); passar o posto vale a pena | §6.4 e §6.5 |
| 8 | Sem fazenda; perder custa 0 | §5 + testes 4 e 5 |
| 9 | Mesmo andar, mesmo adversário | §3 (fórmulas sem `rng`) + teste 2 |
| 10 | Nó sempre comprável no fim de campanha que chegou ao dojo | §7 (teto 60k < 159k) + teste 6 |

## 12. Comandos
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_N12A=8 SIM_K12A=20 SIM_12A_OUT=$TEMP/f12a_est $PY -I tools/sim/fase12a_sim.py carreira     (~2 h, 6 combinações; todas as estadias de 60 min)
SIM_12A_OUT=$TEMP/f12a_est $PY -I tools/sim/fase12a_sim.py montagem subida                      (~2 min)
SIM_12A_COMBOS=boxing:1,boxing:2,bjj:1,bjj:2,muay_thai:1,muay_thai:2 SIM_12A_OUT=$TEMP/f12a_est $PY -I tools/sim/fase12a_sim.py escola   (~20 min; escola_rel refaz o relatório do cache; SIM_12A_NODE="base,cresc,teto")
$PY -I tools/sim/fase12a_sim.py exportar                                                         (grava tests/data/fase12a_casos.json)
```

## 13. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| E1 | Re-subida dos andares que a escola já venceu | **SUBIR DIRETO**: andares ≤ recorde com prévia ≥ 90% resolvem em sequência sem a tela (mesmo motor; para na 1ª derrota, no 1º < 90% ou no recorde) | toda luta com a sua tela (~50 lutas repetidas por campanha, ~12 min) |
| E2 | Chefe do andar marcado | **4 campeões da escada** (Kid Navalha, James, Soberano, Bento), com a força de um andar comum e Legado ×3 | incluir urso, Prensa e Vigia (medido: viram muro; telas de roteiro fora do torneio) |
| E3 | Costume da casa | **treino ×1,10 por nível** (cada nível ≈ 1 andar), custo 20k → teto **60k** (~1,3 nível por campanha) | +10% somado por nível (o recorde para depois de ~10 campanhas) / teto 120k (mais lento: o 1º recorde demora 3–6 campanhas) |
| E4 | Onde começa a escada | **andar 1 = o John + 10%** (na 1ª campanha ele abre na vitória; nas seguintes o 1º andar sai aos ~6 min de dojo) | andar 1 mais baixo (metade do John: andares já na chegada, mais lutas repetidas) |

## Resumo
- **ESCADA DE PAPEL** no dojo depois do fim: 1 clique abre a prévia do próximo andar, 2º clique luta. Campanha viva entre as lutas; perder custa
  0; a sala para só durante a tela. Andar da campanha recomeça a cada discípulo; **RECORDE DA ESCOLA** é permanente.
- **Adversário fixo por andar**, por fórmulas inteiras sem `rng`: 10 corpos do elenco (perfil forte/rápido/duro/equilibrado), 6 cores, nome
  1º nome + apelido (810 pares distintos em 900 andares, nada repetido a ≤ 10 andares), **1 traço** dos 9 que já existem (cada bloco de 10 tem os
  9). **Andar marcado** a cada 10: Kid Navalha → James → Soberano → Bento, com a força de um andar comum.
- **Força:** andar 1 = John × 1,10; ×1,09 por andar até o 30, ×1,10 até o 60, ×1,11 depois; × `art_mult` (Boxe 0,9 / JJ 1,0 / MT 1,15).
  1ª campanha: **18 andares em 15 min** (15–19 por arte), ninguém 10 min parado; o típico para no andar ~33.
- **Legado só no recorde:** 400 + 40 × andar (marcado ×3), no pote do fim; abaixo do recorde 0. ~33–46k na 1ª campanha, ~15–21k por recorde depois.
  Passar o posto rende **4–6× mais Legado por hora** que a escada.
- **Costume da casa** (região DOJO, depois do fim): treino ×1,10 por nível, 20k → teto 60k (sempre comprável numa campanha que chega ao dojo:
  ~160k). Com ele, o discípulo seguinte que chega ao dojo passa o recorde na 1ª–2ª dessas campanhas (3 contando as que caem no caminho) e a
  escola sobe ~10 andares a cada ~10 campanhas.
- **Save v13**: `permanent.endless`, `career.endless_floor|endless_legacy`, `permanent.skill_levels.doj_habit`, todos opcionais.
- **4 decisões para o dono (E1–E4)**, todas com recomendação.


## Aprovação do dono (2026-12-17)

O dono aprovou E1–E4 como recomendado e os nomes do Roteirista (ESCADA DE PAPEL, ANDAR / ANDAR MARCADO, RECORDE DA ESCOLA, Costume da casa, TORRE DE CARTAZES, PRATELEIRA).


## Aprovação da amostra (2026-12-17)

O dono aprovou a amostra de arte da 12a (docs/arte/mockups/fase12a_amostra.png): 6 paletas, folha do andar, virada de página, placa do recorde e ícones.
