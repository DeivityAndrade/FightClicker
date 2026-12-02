# Polimento 1, parte P1c: comprar nó no meio da campanha (design: regra e medida)

Designer de Jogo, 2026-12-02. Base: `docs/fases/polimento1-escopo.md` (P1c, critérios 1 a 7), `docs/fases/polimento1-revisao.md`
(pedido da `foto.gd` com o trunfo) e o código de hoje (`scripts/estado/arvore.gd`, `carreira.gd`, `sucessao.gd`).
O zoom e o arrastar são do UI/UX (em paralelo); aqui só a regra, a medida, o save e as listas de trabalho.
Simulador novo: `tools/sim/polimento1c_sim.py` (só acrescenta). Casos exatos: `tests/data/polimento1c_casos.json`.

## 0. A regra em uma frase
Durante a campanha, o jogador abre a árvore e gasta **só o Legado guardado**; o nó comprado **vale na hora**. Os nós "começa com…"
também valem na hora: **completam até o número do nó** (nunca tiram nada); se o jogador já tem igual ou mais, a tela diz
**"VALE NO PRÓXIMO DISCÍPULO"**. O Legado que a campanha atual vai render continua entrando só no fim (como hoje).

### 0.1 O que já existe e o que muda
- Hoje a árvore **já abre** no meio da campanha (botão do mapa na parede, `pode_abrir_arvore()`), e já gasta só
  `permanent.legacy_total` (o guardado). O que comprava ali ia para `skill_nodes`, mas **só valia na próxima campanha**: a campanha
  usa a foto `career.active_nodes` (`nos_ativos_ids`), tirada em `_reiniciar_campanha`. A tela mostrava "VALE NA PRÓXIMA CAMPANHA".
- **P1c muda só isto:** comprado com a campanha viva, o nó entra também em `nos_ativos_ids` e o efeito é aplicado na hora.
- O Legado em jogo (`legado_em_jogo()`, o "pote") **nunca** entra em `legacy_total` antes do fim: nada muda em `carreira.gd`.

### 0.2 "Campanha viva"
`campanha_viva = GameState.fim.is_empty()`.
- Tela de fim pendente (aposentou / perdeu / passou o posto, antes de RECEBER): a campanha **acabou**. O nó vai só para
  `skill_nodes` e vale no próximo discípulo (como hoje). É aqui que o Legado recém-ganho já está guardado e o jogador compra mais.
- Sucessão em andamento (`sucessao != "none"`, já depois de RECEBER): a campanha nova **já começou** (`_reiniciar_campanha` já zerou e
  tirou a foto). Comprar aqui vale na hora, o que dá exatamente o mesmo que ter comprado antes (os "começa com…" completam).

---

## 1. Regra nó a nó (árvore de hoje: 43 nós + 3 do centro + 3 do Gato Preto)

Legenda: **AGORA** = vale na hora (selo "VALE AGORA"); **PRÓXIMO** = selo "VALE NO PRÓXIMO DISCÍPULO". A "linha" é a frase curta que
a tela mostra junto do selo (chaves novas na §5.3; o texto é provisório, o Roteirista pode trocar). Linha "—" = sem linha extra
(o cartão já mostra o `effect_text`).

### 1.1 Por tipo de efeito
| Tipo (`effect.type`) | Nós (ids) | Na campanha viva | Por quê | Selo / linha |
|---|---|---|---|---|
| `click_bonus` | body_jab, body_heavy_hands, gar_tape, gar_shoes, gym_mirror, box_footwork, link_mirror, mt_rope, ctr_door | **AGORA** (soma no bônus; `por_clique()` já lê ao vivo) | é o número que o jogador sente no próximo clique | VALE AGORA / — |
| `passive_bonus` | body_crew, body_crew_2, gar_radio, gym_partner, bjj_breath, link_mat, cat_thanks | **AGORA** (equipe/s já lê ao vivo) | idem, sobe o "+N/S" na hora | VALE AGORA / — |
| `money_bonus` | career_purse, career_purse_2, camp_poster, gym_membership, link_ring | **AGORA** (próxima vitória) | o prêmio é calculado na vitória | VALE AGORA / — |
| `fame_bonus` | career_crowd, camp_sponsor, gym_league | **AGORA** (próxima vitória) | idem | VALE AGORA / — |
| `defeat_share_bonus` | career_good_loser | **AGORA** | `parte_derrota()` lê ao vivo; a prévia de risco já mostra | VALE AGORA / — |
| `legacy_bonus` | camp_diary | **AGORA**: o Legado **desta** campanha já sai com +15% no fim | `_com_bonus_legado` lê ao vivo. Não fura a regra do dono: o Legado continua entrando só no fim; o nó só muda quanto entra | VALE AGORA / `tree_line_legacy` "ESTA CAMPANHA JÁ RENDE +{pct}%" |
| `preview_percent` | career_scouting | **AGORA** (a prévia passa a mostrar %) | lê ao vivo | VALE AGORA / — |
| `gym_training_bonus` | gym_fan, ctr_floor | **AGORA** (o multiplicador da academia/centro lê ao vivo) | na garagem ele já está ativo e entra ao mudar | VALE AGORA / na garagem: `tree_line_outside_garage` "VALE FORA DA GARAGEM" |
| `crew_click_bonus` | link_shout | **AGORA** | sem o Grito comprado não aparece; o Grito é comprável nesta campanha | VALE AGORA / sem o Grito: `tree_line_needs_shout` "PRECISA DO GRITO DA EQUIPE" |
| `art_rule_bonus` (com `requires_art`) | style_boxing, style_bjj, style_muay_thai, box_wraps, box_bell, bjj_knot, bjj_patience, mt_oil | **AGORA** se a arte jogada é a do nó; senão **PRÓXIMO** | `_estilo` é recalculado; regra da arte lê ao vivo | AGORA / — ; outra arte (ou sem arte): PRÓXIMO / `tree_style_art_only` "SÓ VALE JOGANDO DE {nome}" (já existe) |
| `art_fight_bonus` (com `requires_art`) | box_counter, bjj_guard, mt_shin | idem; precisa refazer a passiva do motor (`_atualizar_passiva`) | `motor.extra_passiva` é copiado na escolha da arte, não é lido ao vivo | idem |
| `metronome_start` | body_muscle_memory (1), gar_metro (2) | **AGORA se sobe**: `nivel = max(nivel, min(valor, níveis))`. Já está igual ou acima: **PRÓXIMO** | "começa com…" vira "completa até": dá o mesmo que ter o nó no começo, nunca tira o que o jogador comprou na loja | sobe: VALE AGORA / `tree_line_metronome` "METRÔNOMO NO NÍVEL {n}"; não sobe: PRÓXIMO / `tree_line_have` "VOCÊ JÁ TEM ISSO AGORA" |
| `start_generator` | gar_crew_start (5 Vizinhos), cat_rooftop (2 Tios) | **AGORA se sobe**: `qtd = max(qtd, valor)`. Já tem igual ou mais: **PRÓXIMO** | igual ao começo da campanha (o jogo já usa `maxi` lá). O preço do próximo segue a quantidade (`base × 1,25^qtd`), como no começo | sobe: VALE AGORA / `tree_line_crew` "AGORA: {n} {nome} NA EQUIPE"; não sobe: PRÓXIMO / `tree_line_have` |
| `rope_installed` | gar_rope | **AGORA se a corda não está montada nem na caixa**: monta sem caixa e sem mudar o foco (igual ao começo). Montada ou na caixa: **PRÓXIMO** | na caixa o jogador já pagou e vai abrir; trocar por reembolso está fora do escopo ("sem reembolso") | monta: VALE AGORA / `tree_line_rope` "A CORDA CHEGA AGORA"; caixa: PRÓXIMO / `tree_line_rope_box` "A CORDA JÁ ESTÁ NA CAIXA"; montada: PRÓXIMO / `tree_line_have` |
| `prep_days_bonus` | camp_extra_day (+1), ctr_schedule (+1) | **AGORA**: se há luta marcada (`fight_day > 0` e `estado_escada() == "fight"`), `fight_day += valor`. Na espera de mudar ("move"): nada a fazer agora, a data nova já sai com o bônus. Escada completa: **PRÓXIMO** | o preparo é contado ao marcar a data; somar na data marcada é o "na hora" honesto | marcada / "move": VALE AGORA / `tree_line_prep` "PRÓXIMA LUTA: +{n} DIA"; completa: PRÓXIMO / `tree_line_no_fights` "NÃO HÁ MAIS LUTAS NESTA CAMPANHA" |
| `league_prep_days_bonus` | cat_watch (+2 só na liga) | **AGORA**: se a próxima luta é da liga e está marcada, `fight_day += valor`; se ainda há luta da liga à frente, ela já sai com o bônus. Nenhuma luta da liga à frente: **PRÓXIMO** | mesma conta de `_prep_do_indice` | AGORA / `tree_line_league` "VALE NAS LUTAS DA LIGA"; nenhuma: PRÓXIMO / `tree_line_no_fights` |

Com a **tela de fim pendente**, qualquer nó: PRÓXIMO, sem linha (a campanha acabou; o nó entra na foto da próxima, como hoje).

### 1.2 Os "começa com…" (decisão pedida pelo escopo)
São 5 nós: `body_muscle_memory`, `gar_metro`, `gar_crew_start`, `cat_rooftop`, `gar_rope`. **Valem na hora, completando até o
número do nó.** Motivos:
- É o que o dono pediu ("o nó vale na hora") e é o que o jogador espera ao gastar.
- "Completar até" é **exatamente** o que acontece no começo da campanha (`maxi` nos geradores, corda sem caixa, Metrônomo no nível do
  nó). Ninguém ganha mais por comprar no meio do que ganharia comprando antes de começar.
- Nunca tira nada: quem já comprou o Metrônomo 3 na loja continua com o 3; quem tem 7 Vizinhos continua com 7.
- Quando não muda nada agora, a tela diz **"VALE NO PRÓXIMO DISCÍPULO"** com "VOCÊ JÁ TEM ISSO AGORA" (critério 3). O nó continua
  ativo (está em `nos_ativos_ids`): o "próximo" é verdade porque ele age no começo da próxima campanha.

### 1.3 A prévia antes de comprar
O jogador decide melhor sabendo antes. O cartão do nó **à vista** (ainda não comprado) mostra o mesmo selo que a compra vai dar
(`buy_now` + `buy_tag` + `buy_line` no `arvore_mapa`, §2.3). Assim ninguém paga 600 de Legado pelos 5 Vizinhos achando que ganha 5
quando já tem 9.

---

## 2. Como aplicar "na hora" sem quebrar nada

### 2.1 Ordem dentro de `comprar_no(id)` (um `salvar()` só, como hoje)
1. Recusa como hoje (`pode_comprar_no`). Mais duas travas em `pode_abrir_arvore()` (§2.4).
2. Desconta `legacy_total`, grava `skill_nodes`, `tree_last_node` (igual a hoje).
3. **Novo:** `efeito = _aplicar_no_agora(n)` só se `gs.fim.is_empty()`:
   a. `nos_ativos_ids.append(id)` (se ainda não estiver);
   b. `_recalcular_bonus()` (refaz `_bonus` e `_estilo` a partir de `nos_ativos_ids`, com a arte atual);
   c. `gs._academia._atualizar_passiva()` (o motor copia `art_fight_bonus`; sem isso Contragolpe/Base firme/Chute na coxa só valeriam
      na próxima escolha de arte);
   d. o efeito do tipo, pela tabela da §1.1 (Metrônomo, gerador, corda, dias de preparo), usando os mesmos passos das compras da
      loja: Metrônomo = `nivel_metronomo = alvo`, `_acc_metronomo = 0`, `metronomo_mudou.emit`, `_aparelhos._atualizar_estado_assist()`;
      gerador = `geradores[g] = alvo`, `gerador_mudou.emit(g, alvo)`; corda = `aparelhos_montados_ids.append("jump_rope")`,
      `aparelho_comprado.emit("jump_rope")` (a UI faz a chegada; **sem** mexer no foco); dias = `fight_day += n` (os avisos de data
      se reajustam sozinhos: `_verificar_calendario` compara `fight_day` com `_aviso_data_chave`);
   e. `_chave_melhor = ""` (a "melhor tática" da prévia é recalculada: prêmio, prévia em % e passiva podem ter mudado);
   f. `economia_mudou.emit()` e `carreira_mudou.emit()`.
4. Com o `fim` pendente: `efeito = {now: false, tag_key: "tree_tag_next", line_key: ""}` (nada mais muda; `fim.legacy_total` segue
   atualizado como hoje).
5. Guarda `_ultimo_efeito = efeito` (não vai para o save), `salvar()`, emite `arvore_mudou`, `permanente_mudou`, `no_revelado` (hoje)
   e o novo `no_aplicado(id, efeito)`.

### 2.2 Por que nada quebra
- **Bônus:** todos os tipos de soma já são lidos ao vivo (`por_clique`, `multiplicador_equipe`, `premio_*`, `parte_derrota`,
  `_com_bonus_legado`, `mult_local`, `crew_share`, `_prep_do_indice`). Recalcular `_bonus` basta, menos `art_fight_bonus` (c).
- **Metrônomo:** subir o nível pula os níveis baratos da loja; o próximo da loja passa a ser o seguinte (`proximo_metronomo()` lê
  `nivel_metronomo`). Ninguém paga nada a mais; nada a devolver.
- **Equipe:** `max` nunca diminui; o custo do próximo já segue a quantidade. Os desenhos da equipe (`draw_thresholds`) ouvem
  `gerador_mudou`.
- **Aparelhos já comprados:** a corda só monta se não está montada nem na caixa. Caixa com batida já trava a árvore (regra de hoje);
  caixa fechada (0 batidas) fica como está. `niveis_melhoria` da corda já existe (zerado na campanha), então as técnicas dela
  aparecem normalmente. O trunfo do P1b não muda (o foco não muda).
- **Repetir a compra** é impossível (`tem_no`), então nada se aplica duas vezes. Carregar o save **não** reaplica nada: o estado
  (`geradores`, `metronome_level`, `fight_day`, montados) já foi salvo junto com o nó.
- **Ordem do aleatório:** nenhuma das contas usa `rng`, `_rng_evento`, `_rng_fala`, `_rng_sucessao`, `_rng_treino`, `_rng_ronda`.

### 2.3 O que a tela lê (contrato para o UI/UX)
- `ultimo_efeito_no() -> Dictionary` `{id, now: bool, tag_key, tag, line_key, line}` (textos já preenchidos).
- Sinal novo `no_aplicado(id: String, efeito: Dictionary)` (o mesmo dicionário), emitido no fim de `comprar_no`.
- `efeito_se_comprar(id) -> Dictionary` (mesma forma, **sem mudar nada**): a mesma função de 2.1-3d em modo "só calcula".
- `arvore_mapa()` ganha por nó: `buy_now`, `buy_tag`, `buy_line` (só para `state == "visible"`; vazio nos outros).
  `next_campaign` continua (`owned` e fora de `nos_ativos_ids`) e passa a mostrar **"VALE NO PRÓXIMO DISCÍPULO"**
  (troca o valor de `map_next_campaign`). Na campanha viva, `next_campaign` só fica `true` para nó comprado com a tela de fim
  pendente (ou save antigo, §4).
- `arvore_mapa_info()` ganha `campaign_live` (bool) e mantém `legacy` = `legado_disponivel()` (o guardado).

### 2.4 Quando comprar fica bloqueado
| Momento | Hoje | P1c | Por quê |
|---|---|---|---|
| Luta (resultado decidido, animando) | bloqueado | bloqueado | o resultado já foi sorteado com os bônus de antes |
| Dia da luta (relógio travado) | bloqueado | bloqueado | a prévia do dia já mostrou a chance |
| Escolha da arte pendente | bloqueado | bloqueado | nós de arte dependem dela |
| Caixa com batida (abrindo) | bloqueado | bloqueado | regra de hoje |
| **Minigame** (`treino_fora != ""`) e **Ronda / briga / chefe** (`ronda_ativa != ""`) | livre (na prática a tela cobre o botão) | **bloqueado** (novo em `pode_abrir_arvore`) | o prêmio do minigame e a briga usam o estado do começo; o jogo fica congelado. Trava defensiva, sem custo para o jogador |
| Cena da sala (`cena_sala != ""`) | livre | livre | relógio parado, nada é sorteado; o efeito só aparece depois |
| Tela de fim pendente | livre | livre, vale no próximo | é a hora clássica de comprar |
| Sucessão em andamento | livre | livre, vale na hora | a campanha nova já começou (§0.2) |

---

## 3. Simulador (critério 4)

### 3.1 O que foi modelado
`tools/sim/polimento1c_sim.py` roda em cima de `polimento1_sim.py` (trunfos do P1b) + `ronda2a_sim.py` (o jogo de hoje: centro,
Ronda 1, brigas, Apagão), robô médio na Ronda, mesmas sementes em 4 modos:
- **fim** (o de hoje): compra tudo o que cabe no fim de cada campanha (o mais barato primeiro). É o jogador ótimo.
- **fim_meio** (P1c, jogador ótimo): o mesmo + compra no meio da campanha **toda vez que uma trava abre** (academia e artes na 1ª
  mudança, CENTRO, nível da lenda subindo noite a noite), só com o Legado que sobrou; o nó vale na hora (regra da §1).
- **sala_hoje**: o jogador que **não** compra na tela de fim; abre a árvore na sala aos 2 min de cada campanha (e quando uma trava
  abre) e compra tudo o que cabe, na **regra de hoje** (vale só na próxima campanha).
- **sala_p1c**: o mesmo jogador, na **regra do P1c** (vale na hora).
- Modo `fim` = `ronda2a_sim chefe` byte a byte (seção `ident`: 3 de 3 linhagens idênticas).

### 3.2 Resultado
Comando: `SIM_COMBOS=boxing:1,bjj:1,muay_thai:2 SIM_NC1=11 SIM_KC1=14 polimento1c_sim.py curva` (11 jogadores × 14 campanhas,
3 combinações: a mais rápida do P1b, Boxe Mão rápida, e as duas mais lentas, Jiu-jitsu Finalização e Muay Thai Clinch; 3/s e 4/s;
os 4 modos nas mesmas sementes; 264 linhagens). `ident`: modo `fim` = `ronda2a_sim` + trunfos, 3 de 3 idênticas.

**Por combinação** (mediana; "James" = 1º cinturão regional; minutos = tempo de jogo acumulado):
| Combinação | cps | fim (hoje) | fim_meio (P1c ótimo) | sala_hoje | sala_p1c |
|---|---|---|---|---|---|
| Boxe Mão rápida | 4/s | Kid 2 (39 min) · James 5 (139) · Apagão 6/7 | **igual** | Kid 3 (64) · James 8 (221) · 8/9 | Kid 2 (39) · James 5 (142) · 6/7 |
| Boxe Mão rápida | 3/s | 2 (44) · 8 (231) · 8/8 | **igual** | 3 (70) · 11 (268) · 11/12 | 2 (46) · 6 (189) · 6/7 |
| Jiu-jitsu Finalização | 4/s | 2 (40) · 8 (192) · 8/8 | **igual** | 3 (65) · 9 (253) · 9/10 | 2 (41) · 8 (210) · 8/8 |
| Jiu-jitsu Finalização | 3/s | 2 (45) · 10 (249) · 10/10 | **igual** | 3 (71) · 11 (288) · 11/12 | 3 (55) · 10 (240) · 10/11 |
| Muay Thai Clinch | 4/s | 2 (39) · 7 (176) · 7/8 | **igual** | 3 (65) · 8 (212) · 8/9 | 2 (40) · 5 (146) · 6/7 |
| Muay Thai Clinch | 3/s | 2 (45) · 9 (250) · 9/10 | **igual** | 3 (71) · 10 (278) · 10/12 | 2 (45) · 8 (221) · 8/9 |
("Apagão a/b" = campanha em que abre / 1ª vitória.)

**Aceleração por arte** (mesmo jogador, mediana do ganho de tempo; positivo = mais rápido):
| Arte | P1c para o jogador ótimo (fim → fim_meio) | P1c para quem compra na sala (sala_hoje → sala_p1c) | Quem compra na sala no P1c × jogador ótimo de hoje (fim → sala_p1c) |
|---|---|---|---|
| Boxe | **0%** (Kid e James) | Kid **+37%**, James **+34%** (3,3 campanhas a menos) | Kid −1%, James −1% |
| Jiu-jitsu | **0%** | Kid **+37%**, James **+15%** (2,2 a menos) | Kid −1%, James +3% |
| Muay Thai | **0%** | Kid **+37%**, James **+26%** (2,2 a menos) | Kid −1%, James +8% |

**Limites:**
| Medida | fim (hoje) | fim_meio | sala_hoje | sala_p1c | Limite |
|---|---|---|---|---|---|
| Tempo morto, p90 por campanha | 8,0 min (máx 10,3) | 8,0 (10,3) | 8,0 (10,0) | **8,0 (10,1)** | p90 ≤ 10 min |
| Maior intervalo sem compra, p90 | 11,7 min | 11,7 | 11,2 | 11,8 | (referência) |
| Apagão abre: mediana (p25–p75; mais cedo) | 8 (6–10; 4) | 8 (6–10; 4) | 9 (8–11; 6) | **7 (6–8; 5)** | 8–11 (P1b); P1d: mediana ≥ 8, nada antes da 6 |
| Apagão 1ª vitória: mediana (p25–p75) | 8 (7–10) | 8 (7–10) | 10 (8–12) | **7 (6–9)** | 8–11 |
| Teto dos minigames | 8,0% (P1b) | não muda | não muda | não muda | ≤ 10% |

### 3.3 O que isso quer dizer
- **Para quem já compra tudo na tela de fim (o jogador ótimo), o P1c não acelera nada:** 1 compra no meio em 66 linhagens
  (`ctr_door`, uma vez). O motivo é a regra do dono: o Legado só chega no fim, então tudo o que ele pode pagar no meio ele já podia
  pagar antes de começar. Só sobra o que **abre** no meio (academia, centro, lenda), e nessa hora sobram poucas dezenas de Legado.
  **O teto da curva não sobe.**
- **Para quem compra na sala (o jogador comum), o P1c tira um castigo:** hoje o nó comprado aos 2 min só vale na campanha seguinte, e
  esse jogador anda sempre uma campanha atrás (Kid +25 min, James +1 a +3 campanhas). Com o P1c ele fica **igual ao jogador ótimo**
  (diferenças de −1% a +8%, dentro do ruído do robô: as linhagens se separam depois de 2–4 campanhas por sorte de luta; ver a semente 2
  e a 3 do Muay Thai, uma para cada lado). É o efeito que o dono pediu, sem passar do que o jogo já permitia.
- **Tempo morto:** p90 8,0 min em todos os modos (≤ 10). Comprar no meio não cria espera nova.
- **Teto de 10%:** a medida (`ronda2a_sim teto`) usa a árvore **inteira** comprada; o P1c muda **quando** um nó começa a valer, não o
  que ele dá nem o que dá para comprar. Fica o 8,0% do P1b (`polimento1c_sim.py teto` repete a conta, se o QA quiser conferir).
- **Apagão:** o jogador ótimo abre e vence nas mesmas campanhas de hoje (8 e 8). Quem compra na sala com o P1c fica na mesma faixa do
  ótimo (mediana 7, p25–p75 6–8, mais cedo 5; o ótimo tem o mais cedo em 4). Nada novo abre antes da 6 por causa do P1c. A condição
  do P1d (mediana ≥ 8) continua sendo do P1d, com as alavancas já escritas na revisão (ritmo da pera 0,5 → 0,4; limiar de abertura).
- **Ajuste em dados: nenhum.** O P1c não fura teto, tempo morto nem Apagão.
- Limitação: medido em 3 das 6 combinações (as pontas do P1b). O jogador ótimo não muda por construção nas outras 3.

---

## 4. Save
- **Nada novo no save.** Continua v13. `career.active_nodes` já existe (Fase 5.4) e agora pode trazer um nó comprado no meio da
  campanha; o validador de hoje (`_validar_ativos`: só ids conhecidos, comprados e sem repetição) já aceita.
- Os efeitos "começa com…" aplicados no meio ficam nos campos de sempre (`generators`, `metronome_level`, `apparatus_owned`,
  `fight_day`), gravados no mesmo `salvar()` da compra. Carregar não reaplica nada.
- `fight_day` com +1/+2: o validador aceita até `dia + 999` (folga de sobra).
- **Save antigo abre igual:** um nó comprado no meio da campanha **antes** do P1c está em `skill_nodes` e fora de `active_nodes`; ele
  **continua** fora (não é ativado ao carregar) e o cartão diz "VALE NO PRÓXIMO DISCÍPULO". Entra na próxima campanha, como o jogo
  prometeu quando ele comprou. Nada se perde, nada muda de número.
- `_ultimo_efeito` vive só em memória.

---

## 5. Listas de trabalho

### 5.1 Programador
**`scripts/estado/arvore.gd`**
- `comprar_no(id)`: passos da §2.1 (efeito na hora só com `gs.fim.is_empty()`), um `salvar()` só.
- `_aplicar_no_agora(n: Dictionary, so_calcula: bool) -> Dictionary` (a tabela da §1.1; com `so_calcula` não muda nada).
- `efeito_se_comprar(id)`, `ultimo_efeito_no()`; `arvore_mapa()` com `buy_now`, `buy_tag`, `buy_line`; `arvore_mapa_info()` com
  `campaign_live`.
- `pode_abrir_arvore()`: `false` também com `gs.treino_fora != ""` ou `gs.ronda_ativa != ""`.
- Comentário de `comprar_no` ("Os bônus valem a partir da PRÓXIMA campanha") atualizado.

**`scripts/game_state.gd`**: sinal `no_aplicado(id: String, efeito: Dictionary)`; repasses de 1 linha `efeito_se_comprar`,
`ultimo_efeito_no`; variável `_ultimo_efeito` (fora do save).
**`data/ui_texts.json`**: `map_next_campaign` → "VALE NO PRÓXIMO DISCÍPULO"; chaves novas da §5.3.
**`docs/codigo/mapa.md`**: linha do `arvore.gd` com as funções novas; nota "P1c: nó comprado com a campanha viva vale na hora".

**Testes** (`tests/test_polimento1c.gd`, lendo `tests/data/polimento1c_casos.json`; save em pasta de teste, nunca o real):
- os 16 `casos` (cada um: preparo → `comprar_no` → todos os campos de `espera`), incluindo `next_campaign`, `ultimo_efeito_no()`,
  sinais (`metronomo_mudou`, `aparelho_comprado`, `no_aplicado`) e `efeito_se_comprar` dando o mesmo que a compra deu (chamar antes);
- os 6 `bloqueios`: `comprar_no("body_jab")` devolve `false` e nada muda (Legado, `skill_nodes`, `nos_ativos`, arquivo do save);
- save/carga: comprar `body_jab`, `gar_crew_start` e `camp_extra_day` no meio, salvar, carregar em instância nova → mesmos
  `nos_ativos`, `por_clique`, `geradores`, `fight_day`, `metronome_level`; e carregar de novo não muda nada (idempotente);
- save antigo: v13 com `skill_nodes = ["body_jab","gar_tape"]` e `active_nodes = ["body_jab"]` → carrega igual, `gar_tape` fora dos
  ativos, `next_campaign` true, `por_clique` igual ao de antes do P1c; depois da NOVA CAMPANHA, ativo;
- Legado em jogo nunca gastável: com fama alta e `legacy_total` 0, `nos_compraveis() == 0`, `ha_no_compravel() == false`,
  `arvore_mapa_info().legacy == 0` (caso `legado_em_jogo_nao_e_gastavel`).

**Testes que mudam de propósito** (o Programador troca o esperado):
| Teste | Hoje espera | Com o P1c |
|---|---|---|
| `test_fase54.gd` `_teste_vale_na_proxima` (~linhas 113–130) | comprado no meio "não ativo", `por_clique` igual, `next_campaign` true | **ativo na hora**, `por_clique` ×2, `next_campaign` false; a parte "depois da NOVA CAMPANHA vale" continua |
| `qa_f54_play.gd` ~675 (`next_campaign` de nó comprado na sala) | nó da sala com etiqueta | só nós comprados na tela de fim têm a etiqueta |
| `test_ronda.gd` ~444, `test_fase8a2.gd` ~304 (compram no meio da campanha) | só olham Legado e texto | continuam passando; conferir se algo depois da compra lê `bonus_ativos()` ou `geradores` (agora `cat_rooftop` põe 2 Tios na hora) |
Os testes de sucessão (`test_fase6b*`, `test_fase6c*`) e de fim de carreira **não mudam** (critério 7): o caminho "tela de fim →
comprar → RECEBER" é o mesmo de hoje.

**`foto.gd` nova** (critério 7 e pedido da revisão): ver §6. Tirar a foto da main antes (só para registro) e a nova depois; a nova
vira a referência do P1d.

### 5.2 UI/UX
- **Botão de abrir a árvore na campanha** (critério 1, achar e comprar em < 30 s): o botão do mapa já existe na parede (22×22).
  Precisa ser achado por quem nunca usou: quando `ha_no_compravel()` está verdadeiro, além do brilho de hoje, um selo pequeno com o
  número (`nos_compraveis()`) no canto do botão; dica ao passar o mouse "ÁRVORE / {n} NÓS PARA COMPRAR AGORA". Nada de botão novo
  no HUD (placar de `ignore`).
- **Saldo:** a janela mostra **só** `arvore_mapa_info().legacy` com o rótulo **"LEGADO GUARDADO"** (troca `tree_legacy`). Na
  campanha viva, uma linha pequena embaixo: `tree_live_note` "O LEGADO EM JOGO ENTRA QUANDO VOCÊ PASSAR O POSTO". O número do
  "LEGADO EM JOGO" do HUD **nunca** aparece dentro da árvore nem perto do preço (critério 2).
- **Selos no cartão:** nó à vista: selo da prévia (`buy_tag`: "VALE AGORA" em verde de ganho ou "VALE NO PRÓXIMO DISCÍPULO" com o
  ícone do calendário que já existe) + `buy_line` se houver. Nó comprado fora dos ativos: a faixa de hoje com o texto novo.
- **Na compra:** ao receber `no_aplicado`, o cartão mostra o selo + a linha por ~2 s; com `now` true, o número do HUD que mudou
  (clique, /S, Metrônomo, equipe) pisca 1 vez. Sem som novo.
- Textos mudam largura: `ui_audit` (zoom mínimo e máximo, arrastado até as bordas) com 0 problemas, inclusive com o selo mais longo
  ("VALE NO PRÓXIMO DISCÍPULO" + "NÃO HÁ MAIS LUTAS NESTA CAMPANHA").

### 5.3 Textos novos (provisórios; o Roteirista pode trocar)
| Chave | Texto |
|---|---|
| `tree_tag_now` | VALE AGORA |
| `tree_tag_next` (= novo `map_next_campaign`) | VALE NO PRÓXIMO DISCÍPULO |
| `tree_line_metronome` | METRÔNOMO NO NÍVEL {n} |
| `tree_line_crew` | AGORA: {n} {nome} NA EQUIPE |
| `tree_line_rope` | A CORDA CHEGA AGORA |
| `tree_line_rope_box` | A CORDA JÁ ESTÁ NA CAIXA |
| `tree_line_have` | VOCÊ JÁ TEM ISSO AGORA |
| `tree_line_prep` | PRÓXIMA LUTA: +{n} DIA |
| `tree_line_league` | VALE NAS LUTAS DA LIGA |
| `tree_line_no_fights` | NÃO HÁ MAIS LUTAS NESTA CAMPANHA |
| `tree_line_legacy` | ESTA CAMPANHA JÁ RENDE +{pct}% |
| `tree_line_outside_garage` | VALE FORA DA GARAGEM |
| `tree_line_needs_shout` | PRECISA DO GRITO DA EQUIPE |
| `tree_legacy` (troca) | LEGADO GUARDADO: {n} |
| `tree_live_note` | O LEGADO EM JOGO ENTRA QUANDO VOCÊ PASSAR O POSTO |
`{nome}` em `tree_line_crew` = nome plural do gerador em maiúsculas ("VIZINHOS", "TIOS").

---

## 6. `foto.gd` nova com o aparelho da arte (pedido da revisão do P1b)
Hoje a foto nunca chega a uma arte (o robô não muda de local) e só percorre `gs.dados.aparelhos` (os comuns): o trunfo não é
exercitado. A foto nova acrescenta, sem tirar nada:
1. **`_robo()`**: no começo de cada episódio, `gs.permanente["arts_unlocked"] = ["boxing", "bjj", "muay_thai"]` (assim a escolha da
   arte abre em toda campanha) e a escolha sorteia entre as **3** artes (`_rng`). Compras e foco passam a usar
   `gs.aparelhos_da_carreira()` (comuns + o da arte) em vez de `gs.dados.aparelhos`. Novo ramo (dentro da faixa 0,60–0,70, como um
   8º `match`): `for c in gs.caixas(): gs.bater_caixa(c.item)` (abre a caixa do aparelho da arte). No ramo do foco (0,90–0,93):
   se o aparelho da arte está montado, 50% das vezes o foco vai **nele** (o resto como hoje). As rajadas de clique (0–0,35) e os
   `tick` já alimentam Ritmo, Pegada e Canela. O ramo 6 passa a tentar, nesta ordem, `body_jab`, `gar_tape`, `body_muscle_memory`,
   `gar_rope`, `gar_radio`, `gar_crew_start` e compra o 1º que der (em vez de só `body_jab`), para cobrir os "começa com…" no meio
   da campanha.
2. **`_trunfo()`** (parte nova, depois do `_roteiro`): para cada arte (boxing, bjj, muay_thai), jogo novo, artes liberadas,
   `escolher_arte(arte)`, `gs.treino = 1e6`, `comprar_aparelho("treadmill")` + 3 `bater_caixa`, `comprar_aparelho(<aparelho da arte>)`
   + 3 `bater_caixa`, `definir_foco(<aparelho da arte>)`, `gs.dados.crit_chance = 0.25` com `gs.rng.seed = 4321`; 300 passos de
   `clicar()` + `tick(0.1)`; a cada 50 passos grava `trunfo_do_foco()`, `mult_trunfo()`, `por_clique()`, `treino`. No fim,
   `definir_foco("punching_bag")` e grava de novo (o trunfo zera). Depois `_ler(gs, "trunfo " + arte)`.
3. **LEITURAS** ganha `trunfo_do_foco`, `mult_trunfo`, `ultimo_efeito_no` e `arvore_mapa_info`.
4. A foto da main e a do P1c **diferem de propósito** (critério 7): o ramo 6 do robô ativa o nó na hora. A foto nova é a referência
   a partir daqui (P1d compara contra ela).

---

## 7. Resumo
- **Regra:** na campanha, a árvore gasta só o Legado guardado e o nó vale **na hora**. Os 5 "começa com…" (Metrônomo 1 e 2, 5 Vizinhos,
  2 Tios, corda) **completam até o número do nó** (nunca tiram); se já tem igual ou mais, a tela diz "VALE NO PRÓXIMO DISCÍPULO".
  Dias de preparo somam na luta já marcada; Caderno do velho já conta no Legado desta campanha; nó de outra arte vale no próximo.
  Com a tela de fim pendente, tudo vale no próximo discípulo (como hoje).
- **Aplicação:** `comprar_no` põe o nó em `nos_ativos_ids`, recalcula bônus e a passiva do motor, aplica o efeito do tipo, zera a
  melhor tática e salva uma vez. Nova trava: minigame e Ronda/briga. Prévia do selo antes de comprar (`efeito_se_comprar`).
- **Medida:** jogador ótimo **0%** mais rápido (o Legado só chega no fim). Quem compra na sala ganha **+34% / +15% / +26%** no tempo até o
  James (Boxe / Jiu-jitsu / Muay Thai) e fica igual ao ótimo. Tempo morto p90 **8,0 min**; teto **8,0%** (não muda); Apagão do ótimo
  igual (8 / 8). **Nenhum ajuste em dados.**
- **Save:** nada novo (v13); save antigo abre igual (nó comprado antes do P1c continua valendo só na próxima).
- **Entregas:** `tools/sim/polimento1c_sim.py`, `tests/data/polimento1c_casos.json` (16 casos + 6 bloqueios), listas para Programador
  (§5.1), UI/UX (§5.2), textos (§5.3) e a `foto.gd` nova com o trunfo (§6).
