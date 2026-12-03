# Polimento 1, parte P1d: mais coisa para comprar (design)

Escopo: `docs/fases/polimento1-escopo.md` (P1d). Simulador: `tools/sim/polimento1d_sim.py` (por cima do `polimento1c_sim`).
Casos exatos: `tests/data/polimento1d_casos.json` (`polimento1d_sim.py exportar`).
Marcas: **[ROT]** = o Roteirista dá nome e texto (os nomes daqui são provisórios); **[ARTE]** = o Diretor de Arte desenha.

## 0. O diagnóstico (P1c de hoje, simulador)
| O que medi | Hoje (P1c) | Por quê |
|---|---|---|
| Espera por **algo novo** para comprar (p90) | **12 a 28 min** na academia com 5+ vitórias | Treino e dinheiro sobram: as melhorias da academia acabam e o dinheiro fica parado ($10K–40K na academia, $48K–87K no centro) |
| Equipe na academia | ~7K/s contra ~400K/s de renda | Vizinho e Tio não crescem depois da garagem; não há gerador da academia |
| Metrônomo × equipe no centro | Metrônomo já é **2 a 3×** a equipe | O Metrônomo 5 bate 2,5 socos/s com o valor do clique inteiro; os Alunos rendem pouco perto disso |
| Árvore | 43 nós + 3 do centro + 3 do Gato Preto; ramos terminam em 3–4 de profundidade | — |

Conclusão: o que falta **não é poder**, é **lugar para gastar** na academia (Treino e dinheiro) e um fim de ramo que mude o jogo.
Por isso o P1d põe dois "ralos" contínuos na academia (Escolinha e Material da escolinha, que viram Legado) e deixa o poder novo
pequeno e com dono (um nó fundo por região que muda o jeito de jogar).

---

## 1. Árvore: 12 nós novos, um nível a mais em cada região
Todos `kind: milestone` (o ramo termina em algo que muda o jogo), exceto `ctr_metro_7`. Custo em Legado. "Prof." = profundidade
contada a partir da raiz da região (o nó novo é sempre **o mais fundo** da região). Posições livres conferidas no mapa de hoje.

| id | região | pos | vizinho (pré-requisito) | prof. (antes → agora) | custo | efeito (`effect`) | muda o jogo porque… |
|---|---|---|---|---|---|---|---|
| `body_second_wind` | body | [-4,-4] | body_heavy_hands | 3 → **4** | 1.500 | `frenzy_bonus` 3 | o FRENESI da Luva Dourada dura **6 → 9 s**: vale caçar a luva |
| `career_agent` | career | [4,-4] | career_purse_2 | 3 → **4** | 2.500 | `sponsor_early` 1 | o Patrocínio do centro é oferecido com **1 cinturão regional a menos** |
| `gar_mutirao` | garage | [-11,0] | gar_shoes | 4 → **5** | 1.200 | `crew_tier_mult` 2 em neighbor_kid e retired_uncle | Vizinho e Tio rendem **×2** a campanha inteira: a garagem vira equipe de verdade |
| `camp_bank` | campaign | [11,1] | camp_extra_day | 4 → **5** | 2.500 | `start_money` 800 | começa a campanha com **$800**: a 1ª luva e o Metrônomo 1–3 no 1º minuto |
| `gym_sparring_crew` | gym (trava `gym`) | [10,-10] | gym_partner | 4 → **5** | 3.000 | `arrival_generator` 5 em gym_sparring | ao chegar na academia, **5 Parceiros de sparring** já estão lá |
| `box_tempo` | boxing (`requires_art` boxing) | [0,-10] | box_bell | 3 → **4** | 3.000 | `perk_bonus` 0,35 | o ritmo da pera vai a **×1,85** (era ×1,5): o Boxe pede mais a pera |
| `bjj_mount` | bjj (`requires_art` bjj) | [0,10] | bjj_patience | 3 → **4** | 3.000 | `perk_bonus` 0,25 | a pegada do boneco vai a **×1,9** (era ×1,65) |
| `mt_spin` | muay_thai (`requires_art` muay_thai) | [9,6] | mt_oil | 2 → **3** | 3.000 | `perk_bonus` 4 | o chute rodado vai a **×16** (era ×12) |
| `ctr_metro_6` | center (trava `center`) | [14,-2] | ctr_door | 2 → **2** (ramo novo) | 6.000 | `metronome_cap` 6 | a loja do centro passa a vender o **Metrônomo 6** |
| `ctr_metro_7` | center | [16,-2] | ctr_metro_6 | → **3** | 9.000 | `metronome_cap` 7 | idem, nível 7 (`kind: small`) |
| `ctr_metro_8` | center | [18,-2] | ctr_metro_7 | → **4** | 13.000 | `metronome_cap` 8 | idem, nível 8 |
| `cat_lantern` | black_cat (trava `black_cat:5`) | [15,7] | cat_watch | 2 → **3** | 12.000 | `night_money` 2.000 | cada noite da Ronda paga **$2.000**: dinheiro para a loja do centro |

Regiões `style` e `link`: não ganham nó. `style_*` é a **porta** de cada arte (1 nó que abre a região da arte, que ganhou 1 nível
acima) e `link_*` são **pontes** entre regiões vizinhas, não ramos. Se o Diretor quiser contar as duas, o ramo novo de cada arte
começa no `style_*` dela.

**Aresta nos dois sentidos:** o vizinho antigo também passa a listar o nó novo (ex.: `body_heavy_hands.neighbors += ["body_second_wind"]`;
`ctr_door.neighbors += ["ctr_metro_6"]`; `cat_watch.neighbors += ["cat_lantern"]`).

### 1.1 Fórmulas dos tipos novos
| Tipo | Soma | Conta |
|---|---|---|
| `frenzy_bonus` | soma | duração do FRENESI = `frenzy_seconds (6) + Σ valor` |
| `sponsor_early` | soma | Patrocínio pede `max(0, requires_regional_belts − Σ valor)` cinturões |
| `crew_tier_mult` | multiplica, por `targets` | produção do gerador = `production × Π valor × reforços (§3.2)` |
| `start_money` | soma | dinheiro no começo da campanha `+= Σ valor` |
| `arrival_generator` | maior valor por `target` | ao mudar para a academia (ou ao comprar com a academia aberta): `qtd = max(qtd, valor)` |
| `perk_bonus` | soma, só com `requires_art` da arte jogada | ritmo / pegada: `bonus_max += Σ valor`; marcas (rodado): `spin_mult += Σ valor` |
| `metronome_cap` | maior valor (padrão 5) | nível máximo do Metrônomo à venda **no centro** |
| `night_money` | soma | a cada noite da Ronda: `dinheiro += Σ valor` (conta em `dinheiro_total`) |

### 1.2 "Vale na hora" (regra do P1c) para os tipos novos
| Tipo | Na campanha viva | Selo |
|---|---|---|
| `frenzy_bonus`, `perk_bonus`, `crew_tier_mult`, `metronome_cap`, `night_money`, `sponsor_early` | **AGORA** (lidos ao vivo; `perk_bonus` só jogando a arte do nó, senão PRÓXIMO como o `art_rule_bonus`) | VALE AGORA |
| `start_money` | **AGORA se sobe**: completa até 800 o que a campanha já recebeu do nó (na prática: dá $800 uma vez; nunca duas na mesma campanha) | PRÓXIMO se já recebeu |
| `arrival_generator` | academia aberta: **AGORA se sobe** (`qtd = max(qtd, 5)`); na garagem: vale ao mudar | garagem: `tree_line_outside_garage` |

---

## 2. Loja (dinheiro)
| id | nome provisório [ROT] | onde aparece | custo | efeito |
|---|---|---|---|---|
| `school_gear` | Material da escolinha | academia e centro, repetível | `$2.000 × 1,5^n` (n = já comprados na campanha) | **+25 Legado** no pote do fim da campanha, por unidade |
| `crew_click_2` | Megafone | só no centro, depois do Grito | $10.000 | Grito da equipe **+0,5 s** (`share` 1 → 1,5; com `link_shout` 1,5 → 2,0) |
| `metronome_l6` | Metrônomo 6 [ROT] | só no centro, com `ctr_metro_6` | $10.000 | intervalo **0,36 s** (2,78 socos/s) |
| `metronome_l7` | Metrônomo 7 [ROT] | só no centro, com `ctr_metro_7` | $20.000 | intervalo **0,33 s** (3,03 socos/s) |
| `metronome_l8` | Metrônomo 8 [ROT] | só no centro, com `ctr_metro_8` | $35.000 | intervalo **0,30 s** (3,33 socos/s; = `METRONOMO_INTERVALO_MIN`) |

- Tudo da loja é **da campanha** (zera no próximo discípulo), como luvas e Metrônomo hoje.
- **Material da escolinha** é o ralo de dinheiro: na academia o dinheiro parava em $10K–40K. Com `1,5^n` o 10º custa $77K: o
  jogador compra 4–8 por campanha. Legado entra **só no fim**, junto da fama (regra do dono mantida).
- **Medidos e cortados:** luvas 5 e 6 (a luva multiplica o clique **e o Metrônomo**; ×1,5 adiantava o James em ~2 campanhas) e o
  **Apito dourado** ($3.000, espera da Luva Dourada ×0,7): com o Segundo fôlego dava ~+35% no clique inteiro (mão + Grito) e abria a
  diferença entre as artes a 4/s (D1 24% → 12% sem ele).

---

## 3. Equipe (Treino)
### 3.1 Gerador novo
| id | nome provisório [ROT] | onde | custo | crescimento | produção |
|---|---|---|---|---|---|
| `gym_sparring` | Parceiro de sparring | academia e centro (some na garagem do próximo discípulo, como tudo) | 100.000 | 1,25 | **40/s** |
Mesma conta dos geradores de hoje: `custo = base × 1,25^qtd`; produção entra no `passivo()` com todos os bônus de equipe.
**[ARTE]**: sprite do Parceiro na sala (aparece no aparelho lateral, como os outros; `draw_thresholds` [1, 10]).

### 3.2 Reforços (compra única, em Treino; aparecem quando o gerador chega na quantidade)
| id | nome provisório [ROT] | precisa | custo | efeito |
|---|---|---|---|---|
| `crew_up_neighbor` | Vizinhos uniformizados | 25 Vizinhos | 300.000 | Vizinho **×2** |
| `crew_up_uncle` | Tios de chuteira | 25 Tios | 5.000.000 | Tio **×2** |
| `crew_up_students` | Turma da manhã | 10 Alunos | 500.000.000 | Alunos **×2** |
| `crew_up_students_2` | Turma da noite | 20 Alunos | 8.000.000.000 | Alunos **×2** (×4 com o anterior) |
`produção do gerador = production × crew_tier_mult (nó) × Π reforços comprados`. Reforço é da campanha (zera com o discípulo).

### 3.3 Escolinha (ralo de Treino)
| id | nome provisório [ROT] | onde | custo da aula n | efeito |
|---|---|---|---|---|
| `school_class` | Aula na escolinha | academia e centro, repetível | `500.000 × 1,15^n` Treino (n = aulas dadas na campanha) | **+15 Legado** no pote do fim, por aula |
`pote = fama × legacy_per_fame + bônus do cinturão + 15 × aulas + 25 × material` e depois o `legacy_bonus` de sempre
(camp_diary) por cima, como hoje. É o que cobre a espera da academia (§6): sempre há uma aula a 10–60 s de Treino.

---

## 4. Auto-clique (Metrônomo além do 5)
- **Não é sistema novo:** é o Metrônomo da loja com 3 níveis a mais (§2) liberados por 3 nós do centro (§1).
- **Fase escolhida: o centro** (a partir do 1º Cinturão do Vale, quando o centro abre). Antes disso não há nada: os nós têm trava
  `center` e os níveis 6–8 só aparecem na loja do centro.
- **Sobe aos poucos:** 2,5 → 2,78 → 3,03 → 3,33 socos/s (+11%, +9%, +10%), um nó e uma compra de cada vez. O robô compra o
  `ctr_metro_6` na 3ª–5ª estadia no centro (gasta Legado primeiro nos nós baratos); quem quer o auto-clique pode pegar na 2ª.
- **A mão continua valendo:** 1 clique (com o Grito, sem crítico) ≥ 25% da renda sem a mão (Metrônomo + equipe) em toda amostra
  (§6). O Megafone (+0,5 s de Grito por clique) é o contrapeso: ele só vale clicando.
- **Se a fase ficar grande demais, o auto-clique é o primeiro a sair para um P1e** (pacote: `ctr_metro_6/7/8`, Metrônomo 6–8,
  Megafone e os 2 reforços dos Alunos). O resto do P1d não depende dele.

---

## 5. Apagão: limiar de abertura
O P1d adianta o 1º James em ~1–2 campanhas (mais Legado e equipe). Sem mexer, o Apagão abriria cedo demais: mediana **6**,
p25 5–6, mais cedo na 4ª campanha. Pela ordem do Diretor, a 1ª alavanca é o limiar de abertura (dado da Ronda 2a) e bastou:
trunfos, adversários e a pera (`bonus_max` 0,5) **não mudam**.

Varredura (as noites de cada linhagem, 6 combinações × 4/3 por s × 8 jogadores × 12 campanhas; mediana / p25 / mais cedo; feita
antes dos últimos ajustes do robô; a 1ª linha e a escolhida foram remedidas no fim e deram o mesmo, §6.2):
| Limiar (além de lenda nível 5, os 3 bandidos e 1 cinturão) | `fim_meio` | `sala_p1c` |
|---|---|---|
| nada (hoje) | 6 / 6 / 4 | 6 / 5 / 4 |
| 2 cinturões regionais | 8 / 7 / 5 (94 de 96 abrem) | 7 / 7 / 5 (93 de 96) |
| lenda ≥ 80 | 7 / 6 / 5 | 7 / 6 / 4 |
| **lenda ≥ 100** | **8 / 7 / 6** (96 de 96) | **8 / 7 / 5** (96 de 96) |
| 2 cinturões e lenda ≥ 100 | 8 / 7 / 6 (94 de 96) | 8 / 7 / 5 (93 de 96) |
| 3 cinturões | 10 / 8 / 5 (85 de 96) | 10 / 8 / 6 (85 de 96) |

**Escolha: lenda ≥ 100** (`ronda.json` → chefe `requires.legend_min: 100`). Uma alavanca só, todo mundo abre dentro das 12
campanhas, e a lenda é o que a Ronda já conta. Com 2 cinturões, 2–3 linhagens em 96 não abrem (MT e Boxe Contragolpista a 3/s).
- Por que não um 6º nível de lenda: obrigaria recorte de jornal e camada de rua novos (`clipping_text_by_level`,
  `street_layers_by_level`). A chave nova é 1 teste a mais nos 3 lugares do `briga_beco.gd` que já olham `legend_level`.
- Texto do dossiê quando falta: `dossier_missing_legend_min` "PRECISA DE {n} DE LENDA" **[ROT]**.
- Confirmado rodando com o limiar ligado (§6.2).

---

## 6. Simulador: resultados contra cada critério
Robô de sempre (melhor razão ganho/preço) + os itens novos. Aula e material só com a **sobra**: o robô guarda antes a soma de todo
o poder pendente (aparelho novo, a próxima melhoria de cada aparelho, reforços; no dinheiro: luva, Metrônomo, Grito, Megafone).
Sem isso a Escolinha "roubava" a poupança antes da luta, o robô perdia mais e o "usa × ignora" do P1b caía para −38% (com a regra,
volta a +15%, igual ao P1c). É só o robô: o jogador decide. Sobre o
P1c (modos `fim_meio` = compra na tela de fim + no meio; `sala_p1c` = jogador da sala com o Legado guardado), lenda ≥ 100 ligada.
6 combinações × 4 e 3 cliques/s × 8 jogadores × 12 campanhas (192 linhagens). Comandos: `polimento1d_sim.py curva | usa | centro3
| teto | exportar` (variáveis no topo do arquivo; `SIM_P1D=0` = P1c de hoje).

### 6.1 Placar
| # | Critério | Meta | P1d | Hoje (P1c) | |
|---|---|---|---|---|---|
| 1 | Algo **novo** comprável em até 2 min, do início ao centro (p90 por combinação) | ≤ 2 min | **1,2–1,3** (no centro 0,2) | 16,7–18,7 (no centro 2,3–4,2) | ok |
| 2 | Árvore: +1 nível em cada região, ramo que leva a algo | todas | 10 de 10 regiões de ramo (§1) | — | ok |
| 3a | Auto-clique antes da fase escolhida | nada | nada fora do centro (trava `center` + loja do centro) | — | ok |
| 3b | Sobe aos poucos | — | 2,5 → 2,78 → 3,03 → 3,33 socos/s, 3 nós + 3 compras; o robô chega ao 6 na 3ª–5ª estadia | — | ok |
| 3c | 1 clique ≥ 25% da renda sem a mão (pior amostra de cada estadia) | ≥ 0,25 | **mín. 0,50**, p10 0,56 (JJ 0,50–0,53; Boxe/MT 0,98–1,08) | 0,47 (JJ) | ok |
| 3d | Equipe ≥ Metrônomo no centro (Metrônomo / equipe) | ≤ 1 | últimos 5 min de cada estadia: **0,76**, equipe na frente em **82%** das estadias; média da estadia 1,09 (JJ 0,80–0,89; MT 1,02–1,34; Boxe 1,10–1,29) | últimos 5 min 1,57 (equipe na frente em 9%); estadia 1,83 | ok (§6.4) |
| 4 | Mediana por arte (D1 do P1b: Treino em 25 min de centro, quem usa) | ≤ 15% | **11% (4/s) e 11% (3/s)** (16 jogadores) | 3% / 8% (P1b) | ok |
| 5a | Apagão (pior de `fim_meio` e `sala_p1c`): mediana ≥ 8, p25 ≥ 6, nenhuma combinação < 6 | — | **8 / 7**; pior combinação **7** | 7 / 7 | ok |
| 5b | Teto (7a2 + Ronda) | ≤ 10% | **9,7%** com os números finais (sem o Apito, Megafone +0,5 s); pior trecho: MT Canela 3/s, centro vazio, Muralha (1ª luta, antes do conteúdo do P1d) | ≤ 10% (Ronda 2a2) | ok |
| — | Tempo morto p90 por combinação | ≤ 10 min | **6,5–9,2** | 8,0–9,0 | ok |
| — | Prova do centro a 3/s, mesmo save (usa × ignora o aparelho da arte) | usa > ignora | ritmo de Treino do centro até o fim da campanha, usa / ignora: **Boxe +24% a +28%, JJ +29% a +31%, MT +51% a +64%** (24–43 pares por linha; 12 de 12 linhas, MT Clinch `sala_p1c` +62%) | — | ok |

### 6.2 Apagão por combinação (lenda ≥ 100 ligada; mediana / p25 / mais cedo da campanha em que abre; v = 1ª vitória, mediana)
| Combinação | 4/s `fim_meio` | 4/s `sala_p1c` | 3/s `fim_meio` | 3/s `sala_p1c` |
|---|---|---|---|---|
| Boxe Mão rápida | 8 / 7 / 6; v8 | 7 / 7 / 6; v7 | 8 / 7 / 6; v8 | 8 / 7 / 6; v8 |
| Boxe Contragolpista | 8 / 8 / 6; v8 | 8 / 7 / 6; v8 | 7 / 6 / 6; v7 | 7 / 6 / 5; v7 |
| Jiu-jitsu Finalização | 7 / 7 / 6; v7 | 8 / 6 / 6; v8 | 8 / 7 / 6; v8 | 8 / 8 / 6; v8 |
| Jiu-jitsu Por cima | 8 / 7 / 6; v8 | 7 / 7 / 6; v7 | 8 / 8 / 7; v9 | 9 / 7 / 6; v9 |
| Muay Thai Canela | 8 / 7 / 6; v8 | 8 / 7 / 5; v9 | 7 / 7 / 6; v7 | 8 / 7 / 6; v9 |
| Muay Thai Clinch | 8 / 7 / 6; v8 | 9 / 7 / 7; v9 | 8 / 7 / 6; v8 | 8 / 7 / 6; v8 |
Total: `fim_meio` mediana 8, p25 7, mais cedo 6 (96 de 96 abrem); `sala_p1c` mediana 8, p25 7, mais cedo 5 (95 de 96).
1ª vitória: mediana 8 (p25–p75 7–9). Sem o limiar seria mediana 6, p25 5, mais cedo 4.

### 6.3 A curva (mediana por combinação, os 4 casos de cps × modo)
| Combinação | 1º Kid (campanha) | 1º James (campanha; min de sala) |
|---|---|---|
| Boxe Mão rápida | 2 | 4–7; 129–180 |
| Boxe Contragolpista | 2 | 5–6; 138–179 |
| Jiu-jitsu Finalização | 2–3 | 6–7; 165–191 |
| Jiu-jitsu Por cima | 2–6 | 5–8; 142–186 |
| Muay Thai Canela | 2 | 7; 158–189 |
| Muay Thai Clinch | 2 | 4–8; 123–207 |
Hoje (P1c, 3/s `sala_p1c`, mesma medida): Kid na 2ª–7ª, James na **7ª (Boxe Mão rápida), 10ª (JJ Por cima), 10ª (MT Canela)**;
no P1d **5ª, 7ª, 7ª**. O P1d adianta o James em **2–3 campanhas** (é o Legado das aulas/material e a equipe da academia); o limiar
do §5 segura o Apagão onde estava. Se o Diretor quiser o ritmo de antes, a alavanca é o Legado da Escolinha e do Material
(15 → 10 e 25 → 15), sem tirar as compras. A 8b1 é remedida depois do P1d, como o escopo manda.

Esperas por fase (Boxe Mão rápida, 3/s, p90): garagem 0,2–1,2 min; academia com 4–9 vitórias 0,0–2,3 min; centro 0,5 min.
O que segura a academia é a Escolinha (sem ela o p90 volta a 15,7 min, ablação). A espera conta "algo novo": aparelho, melhoria,
1º de um gerador, +1 de equipe que dá ≥ 1% da renda, aula, reforço, luva, Metrônomo, Grito, Nelson, Megafone, material e nó
pago com o Legado guardado (e qualquer um deles que o robô já tenha comprado desde a amostra anterior).

### 6.4 Equipe × Metrônomo (critério 3d)
- **Hoje o Metrônomo já é maior que a equipe no centro** (1,8× na estadia; a equipe só fica na frente em 9% das estadias).
- No P1d a equipe cresce durante a estadia (Parceiro, reforços, Turma da manhã/noite) e o Metrônomo não: nos últimos 5 min o
  Metrônomo é **0,76** da equipe e a equipe fica na frente em **82%** das estadias. Na média da estadia inteira ainda dá 1,09
  (o começo da estadia, antes dos reforços dos Alunos). No Jiu-jitsu a equipe já fica na frente a estadia toda.
- A equipe **com o Grito** (o Grito é a equipe gritando a cada clique) é 40–60% da renda do centro, contra 8–18% do Metrônomo.
- Se o Diretor exigir ≤ 1 também na média da estadia, a alavanca mais limpa é baratear a `crew_up_students` (500M → 200M), que chega
  mais cedo; não medi (move um pouco o D1 a favor do Jiu-jitsu).

### 6.5 D1 e uso do aparelho
D1 (medida do P1b: Treino ganho nos 25 primeiros min de centro, mediana por arte, quem usa; 16 jogadores × 8 campanhas):
| cps | Boxe | Jiu-jitsu | Muay Thai | Diferença |
|---|---|---|---|---|
| 4 | 13,0B | 13,3B | 14,4B | **11%** |
| 3 | 9,4B | 9,1B | 10,0B | **11%** |
O centro rende ~1,8× o do P1b (7,3B → 13B em 25 min a 4/s): é a equipe nova, os reforços e o Megafone.

O que foi cortado/ajustado por causa do D1 (o Muay Thai é o que mais ganha com tudo que aumenta o clique inteiro, porque o chute
rodado multiplica também o Grito):
| Mudança | D1 a 4/s |
|---|---|
| com Apito dourado e Megafone +1 s | 24% |
| sem o Apito | 12% |
| sem o Apito e Megafone +0,5 s (final) | **11%** (3/s: 11%) |
O nó do rodado (`mt_spin`) quase não mexe (×12 → ×16 muda < 5%); ficou.

Quem usa × quem ignora o aparelho da arte (P1b, mesmas sementes, 10 min de sala depois de montar o aparelho, mediana):
| | Boxe | Jiu-jitsu | Muay Thai |
|---|---|---|---|
| academia, 1ª campanha | +13% a +16% | +3% a +10% | +10% a +15% |
| academia, campanhas seguintes | +60% a +121% | +24% a +59% | +48% a +97% |
| centro, 10 min | +22% a +43% | +4% a +61% | +19% a +55% |
Igual ao P1c (Boxe e MT +14–15% na 1ª campanha; o JJ abaixo de 15% na montagem, como o P1b já registrou).

---

## 7. Contrato de dados (Programador)
**`data/skill_tree.json`**: 8 nós de §1 (body, career, garage, campaign, gym, boxing, bjj, muay_thai) com `name`, `description`,
`effect_text`, `icon` (provisórios abaixo) e as arestas de volta. **`data/center.json` → `skill_tree.nodes`**: `ctr_metro_6/7/8`.
**`data/ronda.json` → `skill_tree.nodes`**: `cat_lantern`.
**`data/ronda.json` → chefe `requires`** += `"legend_min": 100` (lenda da linhagem, o número; além do `legend_level` 5 de hoje).
O `briga_beco.gd` testa nos 3 lugares que já olham `legend_level`; texto `dossier_missing_legend_min` (§5).

**`FightData.TIPOS_EFEITO`** += `frenzy_bonus`, `sponsor_early`, `crew_tier_mult` (pede `targets: [ids]`), `start_money`,
`arrival_generator` (pede `target`), `perk_bonus` (pede `requires_art`), `metronome_cap`, `night_money`. Valores ≥ 0 (validador de hoje).
`metronome_cap` nunca passa do número de níveis do Metrônomo.

**`data/shop.json`**:
- `metronome.levels` += 3 níveis com `"min_location": "center"` (os de hoje sem o campo = qualquer lugar). O nível N > 5 só fica à
  venda com `N ≤ metronome_cap`.
- `crew_click.upgrades: [{id: "crew_click_2", cost: 10000, share: 0.5, min_location: "center"}]` (lista, para caber outro depois).
- `school_gear: {base_cost: 2000, growth: 1.5, legacy: 25, min_location: "gym"}`.

**`data/generators.json`**: `gym_sparring` com `"location": "gym"` (aparece na academia e no centro); e
`crew_upgrades: [{id, generator, need, cost, mult}]` (§3.2). **`school_class`** pode ficar em `generators.json` ou num
`data/school.json` (`base_cost 500000, growth 1.15, legacy 15, min_location "gym"`): escolha do Programador.

**Save (continua v13, campos opcionais com padrão):** em `career`: `crew_upgrades: []`, `school_classes: 0`, `school_gear: 0`,
`crew_click_upgrades: 0`, `start_money_given: false`; `generators.gym_sparring` como os outros. Save antigo
abre com tudo zerado. Validador: inteiros ≥ 0, ids conhecidos, sem repetição.

**Casos exatos:** `tests/data/polimento1d_casos.json` (Metrônomo 6–8 e onde vende; Grito com Megafone; Luva Dourada com o
Segundo fôlego; trunfos com `perk_bonus`; Parceiro, reforços, escolinha, material, chegada na academia, mutirão, banco, lanterna,
patrocínio cedo e o limiar do Apagão).

### 7.1 UI/UX
- Mapa da árvore: os limites da câmera crescem (nós em x −11 a 18, y −10 a 10); `ui_audit` no zoom mínimo e máximo.
- Loja: Material (mostra "+25 LEGADO NO FIM" e quantos já comprou), Megafone, Metrônomo 6–8 (só no centro).
- Equipe: Parceiro de sparring; linha de reforço sob o gerador quando chega na quantidade; Escolinha (mostra "+15 LEGADO NO FIM" e
  quantas aulas).
- O pote previsto da tela de fim soma aulas e material.

### 7.2 Textos [ROT]
Nomes e descrições de: 12 nós, Material da escolinha, Megafone, Metrônomo 6–8, Parceiro de sparring, 4 reforços, Escolinha.
Chip da sala **"LEGADO: N NÓS"** (`legacy_nodes_label`): proposta **"ÁRVORE: N NÓS"** (sem a palavra LEGADO num contador de nós).

### 7.3 Ícones [ARTE]
10 ícones de nó (12 nós; os 3 do Metrônomo dividem um: `skill_body_second_wind`, `skill_career_agent`, `skill_gar_mutirao`, `skill_camp_bank`, `skill_gym_sparring_crew`,
`skill_box_tempo`, `skill_bjj_mount`, `skill_mt_spin`, `skill_ctr_metro` (um para os 3), `skill_black_cat_lantern`), ícones de loja
(`icon_school_gear`, `icon_megaphone`; Metrônomo 6–8 reusa o do Metrônomo), ícones de equipe
(`icon_gym_sparring`, `icon_crew_upgrade`, `icon_school_class`) e o sprite do Parceiro de sparring na sala.

---

## 8. Resumo
- **Árvore:** 12 nós novos, 1 nível a mais em cada uma das 10 regiões de ramo; cada um muda o jogo (FRENESI mais longo,
  patrocínio cedo, garagem ×2, começar com $800, 5 Parceiros na chegada, trunfo da arte mais forte, Metrônomo 6–8, $2.000 por noite).
- **Loja:** Material da escolinha ($2.000 × 1,5^n, +25 Legado), Megafone ($10K, +0,5 s de Grito), Metrônomo 6–8 ($10K/$20K/$35K).
  Cortados por medida: luvas 5–6 e Apito dourado.
- **Equipe:** Parceiro de sparring (100K, ×1,25, 40/s), 4 reforços ×2, Escolinha (500K × 1,15^n Treino, +15 Legado).
- **Auto-clique:** só no centro, 2,5 → 3,33 socos/s em 3 passos; clique ≥ 50% da renda sem a mão; equipe na frente do Metrônomo
  no fim de 82% das estadias. Se a fase pesar, sai para um P1e.
- **Apagão:** lenda ≥ 100 (`legend_min`) → mediana 8, p25 7, pior combinação 7. Trunfos, adversários e pera sem mudança.
- **Números-chave:** espera p90 1,2–1,3 min (hoje 17–19); morto p90 ≤ 9,2; D1 11%/11%; teto 9,7%; prova do centro a 3/s: quem usa o aparelho ganha +24% a +64% (12 de 12); James
  2–3 campanhas mais cedo (alavanca: Legado das aulas/material).
