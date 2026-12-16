# Fase 10f2 — Região DOJO e o fim da Fase 10: design

Designer de Jogo, 2026-12-16. Worktree `fase-10f` (igual à main depois do PR #97). Base: `fase10f-escopo.md` (§3.2, critérios 10–16; decisões
do dono 2026-12-15: F1, F3, F4, F5, F6 como o Diretor recomendou; D1–D7 da 10f1 aprovadas), `fase10f1-design.md`, `fase10f1-revisao.md`
(A1, A2, A4 e o lembrete "o dojo já rende ~15% mais Legado"), molde da região `fase9c2-design.md` (TEMPLO e `teto`), `docs/codigo/mapa.md`.
Simulador: **`tools/sim/fase10f2_sim.py`** (em cima do `fase10f1_sim.py`; **só acrescenta**). Casos: **`tests/data/fase10f2_casos.json`**.
Dados: bloco **`skill_tree`** novo em `data/dojo.json` (valores no §2.3; **não gravado por mim**: `data/` é do Programador).
**[TXT]** = Roteirista. **[ART]** = Diretor de Arte. **[UI]** = Designer UI/UX.

## 0. Em uma frase
Depois da 1ª chegada ao dojo, a árvore ganha a região **DOJO**: **4 nós** com efeitos que já existem (equipe +50%, clique +50%, treino fora da
garagem +50%, +1 dia de preparo em toda luta), **370 mil** de Legado no total, que fecham em **~6 campanhas** depois de abrir. No dojo, o botão
grande deixa de ser um LUTAR! apagado e vira **PASSAR O POSTO** (calmo antes dos 10 min, em destaque depois). Um teste no **motor do jogo**
confere a renda da chegada contra o simulador. O rasgo do crítico sai de cima do "R" da parede.

| Peça | Quando aparece | O que faz |
|---|---|---|
| Região DOJO (4 nós) | árvore, depois da 1ª chegada da linhagem ao dojo (`permanent.dojo_reached`) | 60k / 80k / 100k / 130k de Legado; efeitos de sempre, valem a campanha inteira |
| PASSAR O POSTO no lugar do LUTAR! | só no dojo | abre a confirmação de sempre; destaque a partir dos 10 min (o aviso da volta) |
| Teste no motor | `run_tests` | estado real do robô na chegada ao dojo montado num save de teste; renda, 1º COMPASSO e clique ÷ renda dentro de 2× |
| Rasgo do crítico | todo crítico do clique no dojo | 6 pontos novos, longe do "R" (regra medida) |
| Medições | só documento | F5 (campanha inteira por degrau), `teto` final da Fase 10, rótulo do p90 nos simuladores antigos |

**Nada disso muda quem não compra os nós:** a região só aparece depois da 1ª chegada ao dojo; sem os nós, o jogo é o da 10f1 (o botão do dojo
é só tela). Medido: **60 de 60 jogadores idênticos** à corrida sem a região até a campanha da 1ª compra de nó do DOJO, inclusive (§3.3).

## 1. Decisões que já valem
| # | Decisão | Fica assim |
|---|---|---|
| F1 | Divisão | 10f1 (feita, PR #97) → **10f2 (este)** |
| F3 | Para que serve ficar no dojo | volta da vitória: teto 75%, meia-vida 5 min, aviso aos 10 min (D3 da 10f1) |
| F5 | Começar mais à frente | **só medir** aqui (§6); decisão no Polimento (13) |
| D1–D7 (10f1) | ×32, MUDAR $1M, volta, COMPASSO, aparelhos só visuais, relógio só com o jogo aberto, sem som novo | aprovadas; nada muda |

## 2. Região DOJO
### 2.1 Regra
- Trava **`dojo`** = `permanent.dojo_reached` (gravado na 1ª mudança para o dojo, 10f1). Antes disso a região não aparece no mapa.
- Raiz **`doj_margin`**, vizinha do **`tpl_bell`** (o fim do TEMPLO), como o TEMPLO nasceu do `elt_pico`. O vizinho novo do nó antigo entra
  **no dado** (`_arvore_com_centro` já completa a vizinhança; o `temple.json` não é editado). **Nenhum nó antigo muda** de custo ou efeito.
- **Só efeitos que já existem** (`passive_bonus`, `click_bonus`, `gym_training_bonus`, `prep_days_bonus`): nenhum tipo novo, nenhum código novo
  de efeito. Todos **valem a campanha inteira** (o dojo dura ~10 min; um nó só do dojo não mudaria nada: a volta da vitória depende do tempo,
  não da renda).
- **Nenhum nó dá Legado** (nada de `legacy_bonus` ou `fame_bonus`): a região é destino do Legado, não fonte. A volta da vitória continua com o
  mesmo teto (critério 12: nenhum Legado sem limite).
- Comprado com a campanha viva: vale **na hora** (regra P1c de sempre, `_aplicar_no_agora`).
- **Nada aponta para quem treina na esteirinha** (revisão da 10f1): nomes, ícones e efeitos sem luva, faixa, nome, rosto ou gesto; nada de
  "primeiro", "mestre", "antes de você".

### 2.2 Os 4 nós
| id | Nome (provisório) [TXT] | Tipo | Custo (Legado) | Efeito | Texto do efeito | Vizinhos | pos |
|---|---|---|---|---|---|---|---|
| `doj_margin` | Margem larga | pequeno, raiz | **60.000** | `passive_bonus` +0,5 | +50% TREINO/S DA EQUIPE | `tpl_bell`, `doj_pencil`, `doj_ring` | [30, 0] |
| `doj_pencil` | Lápis apontado | pequeno | **80.000** | `click_bonus` +0,5 | +50% TREINO POR CLIQUE | `doj_margin`, `doj_day` | [32, −1] |
| `doj_ring` | Roda fechada | marco | **100.000** | `gym_training_bonus` +0,5 | TREINO FORA DA GARAGEM +50% | `doj_margin`, `doj_day` | [32, 1] |
| `doj_day` | Página seguinte | marco | **130.000** | `prep_days_bonus` +1 | +1 DIA DE PREPARO EM TODA LUTA | `doj_pencil`, `doj_ring` | [34, 0] |
Total **370.000**. Forma de losango: a raiz abre os dois do meio; o último pede **um** dos dois (qualquer um).

**O que cada um vale com a árvore de antes cheia** (sem nós de arte; com o GATO PRETO): equipe `passive_bonus` 3,2 → 3,7 (**+12%** na equipe);
clique 4,25 → 4,75 (**+10%** no clique); local 2,0 → 2,5: `mult_local` do dojo **×96 → ×112** (+17%; também vale do 2º local em diante);
dias de preparo 2 → 3 (**+1 dia** em cada luta, como o `camp_extra_day` e o `ctr_schedule`). Juntos,
a equipe rende ~30% a mais e o clique ~28% a mais (fora da garagem), e cada luta ganha um dia.
Por que estes: são os que o fim do jogo sente (mais da metade das campanhas que começam no centro ainda perde no caminho, §6); um nó de dinheiro
ou fama não mudaria nada (dinheiro sobra: $7,2 mi na vitória sobre o dono) ou viraria fonte de Legado.

### 2.3 Dados: `data/dojo.json → skill_tree` (valores fechados; o Programador grava; textos são chaves do `ui_texts.json`)
```json
"skill_tree": {
  "_doc": "Fase 10f2. Regiao DOJO (trava 'dojo' = permanent.dojo_reached), 4 nos com efeitos que ja existem. Raiz vizinha do tpl_bell (o vizinho de volta entra no dado). Bloco ausente = arvore da 10f1.",
  "region": { "id": "dojo", "name": "map_region_dojo", "lock": "dojo", "icon": "region_dojo" },
  "nodes": [
    { "id": "doj_margin", "region": "dojo", "kind": "small", "pos": [30, 0], "root": true, "lock": "dojo",
      "neighbors": ["tpl_bell", "doj_pencil", "doj_ring"], "cost": 60000, "effect": { "type": "passive_bonus", "value": 0.5 },
      "name": "doj_margin_name", "description": "doj_margin_description", "effect_text": "+{pct}% TREINO/S DA EQUIPE", "icon": "skill_body_crew" },
    { "id": "doj_pencil", "region": "dojo", "kind": "small", "pos": [32, -1], "root": false, "lock": "dojo",
      "neighbors": ["doj_margin", "doj_day"], "cost": 80000, "effect": { "type": "click_bonus", "value": 0.5 },
      "name": "doj_pencil_name", "description": "doj_pencil_description", "effect_text": "+{pct}% TREINO POR CLIQUE", "icon": "skill_body_jab" },
    { "id": "doj_ring", "region": "dojo", "kind": "milestone", "pos": [32, 1], "root": false, "lock": "dojo",
      "neighbors": ["doj_margin", "doj_day"], "cost": 100000, "effect": { "type": "gym_training_bonus", "value": 0.5 },
      "name": "doj_ring_name", "description": "doj_ring_description", "effect_text": "TREINO FORA DA GARAGEM +{pct}%", "icon": "skill_standing_fan" },
    { "id": "doj_day", "region": "dojo", "kind": "milestone", "pos": [34, 0], "root": false, "lock": "dojo",
      "neighbors": ["doj_pencil", "doj_ring"], "cost": 130000, "effect": { "type": "prep_days_bonus", "value": 1 },
      "name": "doj_day_name", "description": "doj_day_description", "effect_text": "+1 DIA DE PREPARO EM TODA LUTA", "icon": "[ícone do camp_extra_day]" }
  ]
}
```
- O ícone do `doj_day` é o mesmo do `camp_extra_day` (o Programador copia o id do `skill_tree.json`). Ícone da região `region_dojo`: [ART] (§11).
- `effect_text` segue o padrão dos nós do `temple.json` (texto direto com `{pct}`), ou chave, como o Roteirista preferir.

### 2.4 Por que 60k / 80k / 100k / 130k (medido, §3)
O Legado do fim do jogo vem em degraus: campanha que **vence o dono e fica 10 min no dojo** rende **~175 mil**; campanha que perde no caminho
rende 15–40 mil. Média depois da abertura: **~87–102 mil por campanha** (a mediana é 36–47 mil, porque metade das campanhas perde no caminho) (com a volta da vitória; os ~15% a mais do dojo já estão aí). Na
campanha em que a região abre, o Legado que sobra vai antes para os **degraus** que ainda faltam (o robô poupa para eles, regra da 9c2): a região
DOJO começa praticamente do zero. Grade medida (conta sobre as corridas sem a região; campanhas da abertura ao fechamento, mediana das 60
linhagens):
| Custos (total) | fecha (med; p25–p75) | por combinação (med) | 1º nó (med) |
|---|---|---|---|
| 50k / 70k / 90k / 120k (330k) | 5; 4–7 | 4,0–5,5 | 1 |
| **60k / 80k / 100k / 130k (370k)** | **6; 4–7** | **4,5–6,0** | **2** |
| 65k / 85k / 110k / 140k (400k) | 6; 4–8 | 5,0–7,0 | 2 |
| 70k / 90k / 110k / 140k (410k) | 6; 4–8 | 5,0–7,5 | 2 |
| 100k / 120k / 150k / 200k (570k) | 8; 6–9 | 7,0–8,0 | 2 |
| 120k / 150k / 200k / 250k (720k) | 9; 8–11 | — | 2,5 |
Escolhi **370k**: a mediana fica no meio da meta (4–7) em **todas** as combinações (a de 410k já passa de 7 no JJ Finalização), e o 1º nó sai
1–4 campanhas depois de abrir (logo depois dos degraus que ainda faltam): tem destino cedo, sem ser de graça.

## 3. Números da região (simulador)
Robô da 10f1 (pilha inteira, 4 cliques/s, luta no VERDE, passa o posto no VERMELHO) com uma diferença: **fica 10 min no dojo** (passa o posto
quando o HUD avisa; a 10f1 media 30 min). **10 jogadores × 30 campanhas × 6 combinações**, sementes 0–9. Corridas `com` (região ligada) e `sem`
(`SIM_10F2_ON=0`, igual à 10f1 com estadia de 10 min). Comandos no §12.

### 3.1 Quanto dura (critério 11)
| Combinação | Abre na campanha (med) | Legado na mão no fim da campanha que abre (med; máx) | Legado/campanha depois (med; média) | Custo ÷ Legado médio por campanha | Margem / Lápis / Roda / Página: campanhas até comprar (med) | **Região fecha: campanhas depois de abrir (med; p25–p75; máx)** |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 12 | 186k; 194k | 47k; 97k | 3,8 | 1 / 3 / 4 / 6 | **6**; 4–7; 8 |
| Boxe Contragolpista | 16 | 182k; 199k | 41k; 89k | 4,2 | 1 / 3 / 4 / 5 | **5**; 4–6; 15 |
| JJ Finalização | 15 | 184k; 211k | 41k; 87k | 4,3 | 2 / 3 / 5 / 6 | **6**; 5–7; 8 (1 não fechou em 30 campanhas) |
| JJ Por cima | 11 | 182k; 211k | 47k; 94k | 4,0 | 2 / 3 / 4 / 6 | **6**; 4–8; 13 |
| MT Canela | 13 | 183k; 234k | 41k; 96k | 3,9 | 2 / 4 / 4 / 6 | **6**; 5–8; 10 |
| MT Clinch | 12 | 186k; 225k | 36k; 87k | 4,3 | 4 / 4 / 5 / 7 | **7**; 5–8; 10 |
- **A região DOJO fecha 6 campanhas depois de abrir (mediana das 60 linhagens; p25 5, p75 7; por combinação 5–7).** Meta 4–7: dentro em todas.
  Com LINHAGEM, ELITE e TEMPLO (que fecham 4–8 campanhas depois do 1º mundial, 9c2) o Legado tem destino até ~6 campanhas depois da 1ª chegada
  ao dojo. Depois disso volta a sobrar (o destino seguinte é da Fase 11/12).
- O "Legado na mão" da campanha que abre (~185 mil) **não** vai para o DOJO: 2–3 nós de outras regiões (os degraus) ainda faltam e o robô poupa
  para eles (regra da 9c2). Por isso o 1º nó sai 1–4 campanhas depois, e não na hora.
- Custo total ÷ Legado médio por campanha = 3,8–4,3 (o resto do prazo são as campanhas que perdem cedo e rendem pouco).

### 3.2 O que a região dá (depois de fechar)
Mesmo jogador, mesmas campanhas, depois de a região fechar (com) × sem a região:
| Combinação | Campanhas | Chegam ao dojo: sem → com | Tempo até o dojo (med): sem → com | Legado/campanha (média): sem → com | **Legado por minuto de sala: sem → com** |
|---|---|---|---|---|---|
| Boxe Mão rápida | 118 | 49 → 56 | 29:24 → 24:22 | 87k → 95k | 3.179 → 3.875 (**+22%**) |
| Boxe Contragolpista | 85 | 37 → 40 | 30:46 → 25:09 | 89k → 96k | 3.192 → 3.746 (**+17%**) |
| JJ Finalização | 85 | 38 → 35 | 27:26 → 23:11 | 91k → 86k | 3.487 → 3.827 (**+10%**) |
| JJ Por cima | 115 | 62 → 57 | 27:36 → 22:49 | 105k → 98k | 3.721 → 4.122 (**+11%**) |
| MT Canela | 90 | 39 → 47 | 24:34 → 20:09 | 87k → 102k | 3.793 → 4.577 (**+21%**) |
| MT Clinch | 105 | 46 → 49 | 24:38 → 20:16 | 89k → 92k | 3.790 → 4.466 (**+18%**) |
- Com a região cheia **a campanha chega ao dojo ~17% mais rápido** (4–5 min a menos) e o Legado por minuto sobe **10–22%**. O número de
  campanhas que chegam ao dojo varia pouco (ruído: as sementes divergem depois da 1ª compra). É uma recompensa visível sem mexer no "difícil"
  do fim (o torneio secreto continua derrubando campanhas).

### 3.3 Quem não compra = igual (critério 10)
`fase10f2_sim.py ident`: o mesmo jogador (mesma semente) com a região × sem, comparando fim, tempo, Legado e vitórias de cada campanha até a
campanha da 1ª compra de nó do DOJO, inclusive.
| Combinação | Jogadores iguais | Campanhas comparadas |
|---|---|---|
| Boxe Mão rápida | 10 de 10 | 144 |
| Boxe Contragolpista | 10 de 10 | 176 |
| JJ Finalização | 10 de 10 | 188 |
| JJ Por cima | 10 de 10 | 144 |
| MT Canela | 10 de 10 | 177 |
| MT Clinch | 10 de 10 | 162 |
- **60 de 60 jogadores iguais** (991 campanhas). E a corrida `sem` é a da 10f1 com a estadia de 10 min (a região desligada não toca em nada).
- **No jogo:** sem os nós, `foto.gd` idêntica à da 10f1, **menos as linhas de `arvore_mapa` dos 4 nós escondidos** (como na 8a2, 8b2 e 9c2). O
  botão PASSAR O POSTO do dojo é só tela (a foto não chega ao dojo).

## 4. PASSAR O POSTO no lugar do LUTAR! (A1 do Diretor)
### 4.1 Regra
No dojo não existe luta: o botão grande da faixa de baixo (o lugar do LUTAR!) vira **PASSAR O POSTO**, a ação do lugar ("luta clara": botão morto
confunde). É o que a amostra aprovada já mostrava.
| Estado | Quando | Botão grande | Ícone pequeno do canto (PASSAR O POSTO de hoje) |
|---|---|---|---|
| Fora do dojo | sempre | **LUTAR!** como hoje (nada muda) | como hoje |
| Dojo, calmo | `s < hint_s` (antes dos **10 min** de sala) | **PASSAR O POSTO**, habilitado, estilo **neutro** (o do botão comum, sem pulsar) | **escondido** (uma ação, um botão) |
| Dojo, aviso | `hint_s ≤ s < end_s` (10 a 40 min) | **PASSAR O POSTO** em **destaque**: o estilo "pronto" do LUTAR! (vermelho) e **respira** como a `dica_aposentar()` de hoje | escondido |
| Dojo, volta completa | `s ≥ end_s` (40 min) | igual ao aviso (destaque); nada novo | escondido |
| Dojo, janela aberta ou fala | qualquer `s` | desabilitado (como o LUTAR! com janela) | escondido |
- **Clique:** o mesmo caminho do ícone de hoje (`aposentar_pedido` → `Fluxo.abrir_aposentar()` → **janela de confirmação** com a prévia do Legado,
  já com a volta). **Nunca passa o posto num clique só.** O Espaço continua sendo da sala (não aciona o botão).
- **Hover:** o balão de hoje do ícone (`_texto_posto()`: "PASSAR O POSTO" + a linha da dica quando há).
- **Por que calmo antes dos 10 min:** a volta da vitória ainda rende bem (ritmo ≥ 25% do inicial); o botão não pode empurrar o jogador para fora
  antes da hora. **Por que destaque aos 10 min:** é o S\* medido (mediana 9:00, p90 10:45; 10f1 §7.2) e o momento em que o bloco VOLTA DA VITÓRIA
  já troca a linha pelo aviso: as duas peças falam a mesma coisa ao mesmo tempo.
- O texto é a chave que já existe (`retire_button` "PASSAR O POSTO"): **nenhum texto novo obrigatório**.

### 4.2 API (lógica no `dojo.gd`, repasse de 1 linha no `game_state.gd`; a tela só lê)
`GameState.acao_principal() -> Dictionary` = `{mode: "fight" | "retire", highlight: bool, done: bool}`:
- fora do dojo: `{mode: "fight", highlight: false, done: false}` (a barra segue a regra de hoje do LUTAR!);
- no dojo: `{mode: "retire", highlight: volta_info().hint, done: volta_info().done}`.
Habilitado = `pode_aposentar()` e nenhuma janela aberta (a regra de hoje do ícone). Casos: `tests/data/fase10f2_casos.json → main_button`.

## 5. Teste do balanço no motor (A4 do Diretor)
### 5.1 O que prova
Que **o jogo de verdade** dá, na chegada ao dojo, a renda que o simulador diz: os estados do verificador da 10f1 foram montados à mão (14 bi/s,
+43/clique) e não provam nada. O teste usa o **estado real do robô** (uma campanha inteira simulada até vencer o dono do torneio), monta esse
estado num **save de teste**, faz o **MUDAR no motor** e mede no motor.

### 5.2 Como (para o Programador): `tests/test_fase10f2_motor.gd` (headless, no `run_tests`)
1. Lê `tests/data/fase10f2_casos.json → engine_states.combos` (6 combinações, 1 jogador cada: o estado do robô **logo depois do MUDAR**, na 1ª
   campanha em que venceu o dono; gerado por `fase10f2_sim.py sonda` + `exportar`).
2. Para cada combinação, num `GameState` novo em `user://test/f10f2_motor/` (nunca o save do dono):
   - monta o estado **pelas funções do jogo**, não por números soltos: árvore = `skill_nodes` (os ids do robô); hall cheio (`hall_full`) com
     `portraits_counted` retratos; arte (`art`) e o aparelho da arte; geradores (`generators`, `paid_generators`), aparelhos (`apparatus_owned`,
     `apparatus_levels`), reforços (`crew_upgrades`), Megafone (`megaphone`), Apito (`whistle`), Metrônomo (`metronome_level`), luva
     (`glove_level`), Grito (`crew_click`), escolinha (`school_lessons`, `school_material`), atributos, campanha no templo com a escada no índice
     22 (dono vencido nesta campanha) e dinheiro = `money_after_move` + 1.000.000;
   - chama **`mudar()`** de verdade (o motor cobra o $1M, troca o local, grava a chegada) e fecha a fala da chegada (`fala_terminada`);
   - põe o treino em `training` (o saldo do robô depois da mudança).
3. **Conferência da montagem** (tolerância 1e-6, senão o teste acusa "montagem", não "balanço"): `mult_local` do motor = `check.mult_local`;
   `bonus_de(click_bonus|passive_bonus|gym_training_bonus|crew_click_bonus)` = `check.*`; multiplicador do hall = `check.hall_mult`.
4. **Medida** (tolerância **2×** para cima e para baixo do `expected` da mesma combinação):
   | Medida no motor | Fórmula | Compara com |
   |---|---|---|
   | renda sem a mão (`R`) | `producao_total() + socos_por_segundo_metronomo() × por_auto_soco()` (equipe + Metrônomo, sem crítico) | `expected.passive_per_s` |
   | 1 clique | `por_clique()` (sem crítico e sem FRENESI) | `expected.click` |
   | renda total a 4 cliques/s | `R + 4 × por_clique() × 1,2` (1,2 = média do crítico do robô) | `expected.total_per_s_4cps` |
   | 1º COMPASSO "na conta" | `max(0, custo_gerador(dojo_compass, 0) − treino) ÷ renda total` | `expected.first_compass_s` |
   | 1º COMPASSO "jogado" | `tick(0,1)` + 4 `clicar()` por segundo até poder comprar o COMPASSO (teto 300 s) | `expected.first_compass_s` (2×, ou os dois ≤ 60 s) |
   | clique ÷ renda | `por_clique() ÷ R` | `expected.click_over_passive` (e ≥ 25%, critério 4 da 10f1) |
5. Imprime a tabela (combinação, motor, simulador, razão) para o QA colar no relatório.
- Se a razão sair de 2× com a montagem certa, **o balanço do motor diverge do simulador**: o teste falha e o caso volta para o Designer.
- O teste não grava save real, não abre janela e roda em segundos (sem campanha inteira no motor; ver D5).

### 5.3 Referência (simulador, estadias **sem** nós do DOJO; corridas `sem`, 10 jogadores × 30 campanhas)
| Combinação | Estadias | Renda total/s a 4/s (med; p10–p90) | Renda sem a mão (med) | 1 clique (med) | 1º COMPASSO na conta (med; p90; máx) | Clique ÷ renda |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 86 | 4,2×10¹¹; 2,3–4,4×10¹¹ | 4,0×10¹⁰ | 7,9×10¹⁰ | 0:10; 0:23; 0:39 | 200% |
| Boxe Contragolpista | 71 | 4,3×10¹¹; 3,0–4,4×10¹¹ | 4,0×10¹⁰ | 8,1×10¹⁰ | 0:22; 0:23; 0:44 | 200% |
| JJ Finalização | 70 | 5,1×10¹¹; 2,9–5,2×10¹¹ | 9,6×10¹⁰ | 8,7×10¹⁰ | 0:19; 0:23; 0:45 | 91% |
| JJ Por cima | 102 | 5,0×10¹¹; 3,9–5,0×10¹¹ | 9,3×10¹⁰ | 8,4×10¹⁰ | 0:06; 0:14; 0:39 | 91% |
| MT Canela | 74 | 6,2×10¹¹; 3,0–6,4×10¹¹ | 4,1×10¹⁰ | 1,2×10¹¹ | 0:10; 0:22; 0:42 | 299% |
| MT Clinch | 81 | 6,3×10¹¹; 4,3–6,4×10¹¹ | 4,1×10¹⁰ | 1,2×10¹¹ | 0:14; 0:19; 0:41 | 299% |
O "1º COMPASSO na conta" bate com o do robô (que compra o que aparece): mediana 0:05–0:20, p90 0:13–0:23. **Os estados do teste (`engine_states`):**
| Combinação | Semente / campanha | Nós da árvore | `mult_local` | Renda total/s a 4/s | Renda sem a mão | 1 clique | 1º COMPASSO na conta | Clique ÷ renda |
|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 0 / 12 | 53 | ×64 | 1,99×10¹¹ | 1,88×10¹⁰ | 3,76×10¹⁰ | 0:23 | 200% |
| Boxe Contragolpista | 2 / 12 | 55 | ×64 | 1,99×10¹¹ | 1,88×10¹⁰ | 3,76×10¹⁰ | 0:00 | 200% |
| JJ Finalização | 1 / 16 | 57 | ×64 | 2,87×10¹¹ | 5,37×10¹⁰ | 4,87×10¹⁰ | 0:34 | 91% |
| JJ Por cima | 0 / 10 | 55 | ×64 | 2,56×10¹¹ | 4,78×10¹⁰ | 4,34×10¹⁰ | 0:33 | 91% |
| MT Canela | 0 / 10 | 53 | ×64 | 3,05×10¹¹ | 1,99×10¹⁰ | 5,93×10¹⁰ | 0:27 | 299% |
| MT Clinch | 2 / 12 | 54 | ×64 | 3,05×10¹¹ | 1,99×10¹⁰ | 5,93×10¹⁰ | 0:32 | 299% |
- São as **primeiras** chegadas (a árvore ainda sem o `elt_pico` e o `tpl_bell`: `mult_local` ×64, e não ×96), por isso a renda é ~metade da mediana de todas as
  estadias. Cada estado é comparado com o **seu** `expected` (o simulador no mesmo estado), não com a mediana.
- Lição para o verificador de telas (não é desta fase mudar): os estados `f10f1_*` usam 14 bi/s; o real na chegada é **2–6×10¹¹/s** e o clique
  é **0,9–3×** a renda sem a mão. O QA confere as capturas com esses números se reabrir os estados.

## 6. Medição F5: a campanha inteira com o dojo (critério 13; só medir)
Tempo de **sala** da campanha que chega ao dojo, do começo à chegada (e com os 10 min de estadia), por degrau de início (0 = garagem, 1 = academia,
2 = centro), corridas `sem` (10 jogadores × 30 campanhas × 6 combinações):
| Combinação | Degrau 0: até o dojo (med; p90) | Degrau 1 | **Degrau 2 (centro → dojo)** | Degrau 2 com a estadia (med; p90) | Campanhas do degrau 2 que chegam ao dojo |
|---|---|---|---|---|---|
| Boxe Mão rápida | 64:08; 67:15 | 38:01; 52:06 | **29:42; 31:29** | 39:42; 41:29 | 66 de 154 |
| Boxe Contragolpista | 63:27; 66:39 | 42:41; 56:23 | **31:00; 32:27** | 41:00; 42:27 | 58 de 137 |
| JJ Finalização | 59:38; 63:51 | 36:17; 52:33 | **28:06; 29:19** | 38:06; 39:19 | 54 de 122 |
| JJ Por cima | 58:42; 65:59 | 31:14; 37:56 | **27:39; 29:11** | 37:39; 39:11 | 84 de 159 |
| MT Canela | 55:25; 65:44 | 32:50; 38:02 | **24:48; 26:16** | 34:48; 36:16 | 57 de 128 |
| MT Clinch | 52:58; 67:17 | 36:03; 38:04 | **24:44; 26:26** | 34:44; 36:26 | 66 de 154 |
| **Todas** | 59:38; 66:39 (49 camp.) | 36:32; 49:32 (50) | **27:39; 31:11 (385)** | ~38; ~41 | **385 de 854 (45%)** |
- **Campanha inteira com o degrau 2: mediana 27:39, p90 31:11 até o dojo; ~38 min com a estadia.** É o número que o Polimento usa para decidir o
  degrau 3 (e a regra de calendário do Bento). **Nada muda agora.**
- **Achado para o Polimento:** **55% das campanhas que começam no centro não chegam ao dojo**; acabam em derrota cedo (mediana ~11 min de sala,
  p90 ~28 min). Onde acabam (corrida `com`, 375 campanhas do degrau 2 que não chegam, depois da 1ª chegada da linhagem): **41% na liga nacional** (o centro
  começa direto nela, com 25% da força), **32% na mundial** e **27% no torneio secreto**. Elas rendem pouco Legado (15–40 mil) e são rápidas, então o ritmo da linhagem não cai muito, mas é o maior "buraco" do
  fim do jogo. A região DOJO não resolve isso (com ela a campanha chega ~17% mais rápido, mas o número das que chegam varia pouco, §3.2). Não mexo nisso aqui (é balanço de várias carreiras, Polimento).

## 7. Teto (critério 14)
`teto` de sempre (força: campanha sem calendário, só luta no VERDE, sem derrota, árvore/hall cheios; agora até a Lenda, com o urso e os
mundiais como trechos) com **tudo junto**: a árvore cheia **inclui a região DOJO** (os 4 nós valem a campanha inteira; o dojo e a volta da vitória
vêm depois da última luta e não entram em trecho nenhum), os degraus (começo no centro), O LENÇOL de 2ª arte (`tudo_max_b:sheet`). **24 jogadores**,
`SIM_10C2_TETO=1` (`fase10f2_sim.py teto` → `fase10d1_sim.sec_teto`). Pior trecho por combinação (ganho da variante contra a `base`):
| Combinação | CENTRO cheio, 4/s: so_7a2 / so_regiao / tudo_max / tudo_piso / + O LENÇOL | Pior | 10c2 (sem DOJO): tudo_max / + O LENÇOL |
|---|---|---|---|
| Boxe Mão rápida | 2,4 / 2,8 / 4,5 / 3,5 / 5,0% | **5,0%** (3/s: 7,1%) | 7,4 / 7,5% |
| Boxe Contragolpista | 3,7 / 4,6 / 5,3 / 3,7 / 4,8% | **5,3%** | 8,2 / 6,1% |
| JJ Finalização | 2,8 / 2,6 / 5,7 / 5,5 / 5,1% | **5,7%** | 6,8 / 6,8% |
| JJ Por cima | 3,6 / 2,3 / 5,4 / 3,6 / 4,8% | **5,4%** | 4,9 / 6,0% |
| MT Canela | 2,4 / 2,9 / 3,7 / 2,8 / 3,5% | **3,7%** | 3,8 / 3,8% |
| MT Clinch | 4,1 / 5,0 / 5,9 / 6,1 / 5,3% | **6,1%** (tudo_piso, Nac2) | 5,5 / 7,3% |
- **Critério 14: pior trecho 6,1% (≤ 10%)** com tudo junto. A região DOJO deixa a `base` mais forte (equipe, clique e local), e os prêmios das
  variantes pesam menos sobre ela: o teto **caiu** em 5 das 6 combinações (era 7,5% na 10c2).
- **R1 (só informado, como pede o escopo):** CENTRO **vazio** (árvore cheia sem o CENTRO, estado raro), medido no Boxe Mão rápida: **10,5%** a 4/s
  (tudo_max) e **10,4%** a 3/s (tudo_piso), os dois no trecho da **Sabão regional** (`opp_reg_3`), o mesmo R1 de sempre (9c1 10,7%, 9c2 10,8%,
  10c2 10,4–11,6%). Não é desta fase; continua no Polimento (balanço).
- Não medi (tempo: ~12 min por bloco de 24 jogadores): 3/s com CENTRO cheio nas outras 5 combinações e CENTRO vazio nelas. Fica para o QA se o
  Diretor quiser: `SIM_10C2_TETO=1 SIM_NF=24 SIM_CPS=3 SIM_CTR_F=1,0 SIM_COMBOS=... fase10f2_sim.py teto`.
- **É o `teto` final da Fase 10:** depois da última luta não há trecho novo (dojo, volta da vitória e região DOJO estão todos aqui).

## 8. Rasgo do crítico: pontos novos (A2 do Diretor)
### 8.1 Regra para escolher (e para o verificador)
A linha visível do rasgo é um retângulo de **62×92** dentro do quadro de 120×120: começa em (+14, +14) do ponto, ou (+45, +14) com o ponto
espelhado (é o `retangulo_do_rasgo()` da `cenario_dojo.gd`). Medido no `dojo_bg.png`: o "R" azul ocupa **x 222–253, y 118–149**. Cada ponto:
1. o retângulo **não cruza** o "R" com **8 px** de folga (caixa proibida **[214, 110, 48×48]**);
2. não cruza o alvo (273, 150, 98×142), os números do clique nem o HUD (o `ui_audit` confere);
3. fica sobre a parede de madeira ou sobre o papel em volta da sala (como na amostra aprovada); nunca no chão.
**Medida dos 6 pontos de hoje:** 1 (196, 44), 2 (176, 90) e 3 (150, 36) **cruzam o "R"**; 6 (110, 90, espelhado) fica a 5 px dele. Os pontos 4 e 5
passam. O ponto **2** não estava na nota B8 do QA, mas o retângulo dele cobre o "R" (o raio passa rente à perna da letra): troco também.

### 8.2 Os 6 pontos (manifest `dojo_tear_spot_N = [x, y, espelhado]`; em rodízio, um lado por vez)
| Ponto | Hoje | **Novo** | Retângulo da linha | Onde |
|---|---|---|---|---|
| 1 | [196, 44, 0] | **[136, 20, 0]** | 150–212 × 34–126 | parede, à esquerda e acima do "R" |
| 2 | [176, 90, 0] | **[430, 36, 0]** | 444–506 × 50–142 | parede, canto direito (era o 4) |
| 3 | [150, 36, 0] | **[40, 40, 0]** | 54–116 × 54–146 | papel à esquerda da sala |
| 4 | [430, 36, 0] | **[410, 100, 1]** | 455–517 × 114–206 | borda direita da parede (era o 5) |
| 5 | [410, 100, 1] | **[100, 110, 1]** | 145–207 × 124–216 | borda esquerda da parede, embaixo |
| 6 | [110, 90, 1] | **[251, 0, 0]** | 265–327 × 14–106 | topo da parede, entre o "R" e os números (o Diretor de Arte vetou [480, 40, 0]: ficava atrás da loja) |
- Conferido por conta no `fase10f2_sim.py exportar` (nenhum retângulo cruza a caixa do "R" nem o alvo; `tear_spots` e `tear_forbidden` no
  casos). Os números do clique saem em cima do alvo (x ~330–425, y ~85–165 na amostra): nenhum ponto novo passa por lá.
- Só posição: a arte do rasgo, os 4 quadros e os 0,8 s não mudam (regra "aprovado não mexe"). O antes e depois do desenho e o som de papel
  continuam no Polimento (A6). Quem grava: o Programador, no `tools/art/manifest_10f1.py` (idempotente) ou num `manifest_10f2.py`.
- Teste: o da 10f1 (rodízio `dojo_tear_spot_1..6`) continua valendo; o `ui_audit` ganha 6 estados (um por ponto, quadro 2 aberto) e a regra
  1 vira verificação automática (retângulo × caixa do "R").

## 9. O `pct(v, 90)` dos simuladores antigos (corrigido; nenhuma decisão muda)
`pct(v, q)` (do `fase4_sim.py`) recebe **fração** (0,9). `pct(v, 90)` devolve sempre o **máximo**. Estava em 18 chamadas de 5 simuladores; troquei
todas por `pct(v, .9)` (só impressão; nenhuma regra, nenhum dado e nenhum caso exportado depende delas):
| Simulador | Seção | O que a tabela chamava de "p90" e era o máximo |
|---|---|---|
| `fase10d1_sim.py` | `ritmo`, `honesta` | campanhas até o urso (p90); 1º gerador, tempo morto e maior intervalo de 10 min (p90); prévia × real (p90 de pontos) |
| `fase10d2_sim.py` | `ritmo`, `honesta` | campanhas até a PRENSA (p90); tempo morto (p90); prévia × real |
| `fase10e1_sim.py` | `ritmo`, `projecao`, `honesta` | tempo morto (p90); campanhas até o mestre por intervalo e por campanha (p90); prévia × real |
| `fase10e2_sim.py` | `ritmo`, `honesta`, células de campanhas | tempo morto (p90); campanhas até o dono (p90); prévia × real |
| `fase10e_medicao.py` | tabelas de degraus, `projecao` | campanhas até cada degrau do torneio (p90) |
- **Rótulo certo** dos números já publicados nos designs 10d1, 10d2, 10e1 e 10e2 nessas colunas: **"máximo"**, não "p90".
- **Nenhuma decisão muda:** toda meta era "p90 ≤ X"; como p90 ≤ máximo, quem cumpria com o máximo cumpre com o p90. Não reescrevo os designs
  antigos (são registro do que foi aprovado); fica esta tabela como errata.

## 10. Save (continua **v13**; nada novo além dos ids)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `permanent.skill_nodes` | os 4 ids novos | | nó desconhecido segue a regra de sempre; nó do DOJO sem `dojo_reached`: a mesma regra das outras travas de região (a do TEMPLO sem `temple_reached`) |
- O botão e os pontos do rasgo não gravam nada. A cópia do save do dono abre sem erro e sem nada novo (ele não chegou ao dojo).

## 11. Quem faz o quê
### Roteirista
| id | O que é |
|---|---|
| `map_region_dojo` | nome da região no mapa ("DOJO") |
| `doj_margin_name` / `_description` | nó 1 (equipe): "Margem larga"? Tom: papel, lápis, régua, borracha; calmo, humor só no detalhe |
| `doj_pencil_name` / `_description` | nó 2 (clique): "Lápis apontado"? |
| `doj_ring_name` / `_description` | nó 3 (treino fora da garagem): "Roda fechada"? (o COMPASSO fecha a roda) |
| `doj_day_name` / `_description` | nó 4 (+1 dia de preparo): "Página seguinte"? |
**Proibido:** nome do 1º lutador, bala, tiro, "primeiro", "o mestre do mestre", "antes de você", luva, faixa; nada de alma, brasa, sombra, eco,
feixe, verde. Descrições de 1 linha (≤ 44 letras), como as do TEMPLO.
### Diretor de Arte
- Ícone da região **`region_dojo`** (e a versão de 9 px, como `icon_region_temple_9`): papel com uma roda a lápis; sem nada do sinal.
- Rasgo: **nenhuma arte nova**; só conferir na tela os 6 pontos do §8.2 (e vetar se algum brigar com a parede).
- Os ícones dos 4 nós reaproveitam os de sempre (§2.3).
### UI/UX (skill `alinhamento-ui`, até 0 problemas)
- Região DOJO no mapa da árvore (posições do §2.3, ajuste fino livre), com a linha do `tpl_bell`.
- **Botão PASSAR O POSTO no dojo** (§4): no lugar e no tamanho do LUTAR!, texto centralizado; estilo neutro antes dos 10 min, "pronto" e respirando
  depois; ícone do canto escondido no dojo; hover do ícone de hoje.
- Estados novos em `tools/ui/audit/estados_10f2.gd` (prefixo `f10f2_`): `arvore_dojo` (região aberta, 0 e 4 nós), `posto_calmo` (dojo, 1 min),
  `posto_aviso` (dojo, 10 min), `posto_completo` (40 min), `posto_janela` (confirmação aberta), `rasgo_1`…`rasgo_6` (quadro 2 em cada ponto novo).
  **Os estados com renda usam os números reais do §5.3** (ex.: Boxe Mão rápida 4,2×10¹¹/s, clique 7,9×10¹⁰), não os 14 bi/s da 10f1.
- A3 (linha VOLTA DA VITÓRIA a ~6 px da HONRA na tela de fim): **fica para a 13** (esta fase não mexe na tela de fim).
### Programador
§2.3 (dados + trava `dojo` em `arvore.trava_aberta` + `CAMINHO_DOJO` na junção da árvore), §4.2 (`acao_principal`), §8.2 (manifest), §10, testes
`tests/test_fase10f2.gd` (casos: nós, custos, vizinhança, trava, bônus com a região, `main_button`, pontos do rasgo × caixa do "R") e
**`tests/test_fase10f2_motor.gd`** (§5); mapa do código atualizado. Rodar o `fase10f2_sim.py` só se mudar número.
### QA
Critérios do §13 com save de teste; save com nó do DOJO e sem `dojo_reached` (mesma regra da trava do TEMPLO); o botão nos 4 estados; o
`test_fase10f2_motor` com a tabela impressa; `foto.gd` contra a 10f1.

## 12. Comandos
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_10F2_ON=0 SIM_N10D=10 SIM_K10F2=30 SIM_10F2_OUT=$TEMP/f10f2_sem $PY -I tools/sim/fase10f2_sim.py carreira      (~40 min, 6 combinações)
              SIM_N10D=10 SIM_K10F2=30 SIM_10F2_OUT=$TEMP/f10f2_com $PY -I tools/sim/fase10f2_sim.py carreira      (~40 min)
SIM_10F2_OUT=$TEMP/f10f2_com $PY -I tools/sim/fase10f2_sim.py legado ident ganho                                  (ident/ganho contra $TEMP/f10f2_sem)
SIM_10F2_ON=0 SIM_10F2_OUT=$TEMP/f10f2_sem $PY -I tools/sim/fase10f2_sim.py f5 chegada ref
SIM_10F2_ON=0 SIM_K10F2=16 $PY -I tools/sim/fase10f2_sim.py sonda                                                  (estados do teste no motor)
SIM_10C2_TETO=1 SIM_NF=24 SIM_CPS=4 SIM_CTR_F=1 $PY -I tools/sim/fase10f2_sim.py teto        (~12 min por combinação; SIM_COMBOS filtra)
$PY -I tools/sim/fase10f2_sim.py exportar                                                                          (tests/data/fase10f2_casos.json)
```
`SIM_10F2_CUSTO="c1,c2,c3,c4"` troca os custos; `SIM_10F1_STINT` a estadia (padrão aqui 600 s).

## 13. Critérios de aceite da 10f2 → como provar
| # | Critério | Prova |
|---|---|---|
| 10 | Sem os nós novos, `foto.gd` idêntica à da 10f1 (menos `arvore_mapa` dos nós escondidos) | `foto.gd` (QA) + §3.3 |
| 11 | DOJO só depois da 1ª mudança; LINHAGEM + ELITE + TEMPLO + DOJO dão destino ao Legado por 4–7 campanhas (mediana); nenhum nó antigo muda | §3.1 + teste (trava, custos e efeitos dos nós antigos iguais) + QA (save sem `dojo_reached`: região escondida) |
| 12 | Volta da vitória com fim (ponto de passar o posto ≤ 30 min; nenhum Legado sem limite) | 10f1 §7.2 (S\* mediana 9:00) + §2.1 (nenhum nó dá Legado) + o botão em destaque aos 10 min (§4) |
| 13 | Medição F5 entregue (degrau 2, mediana e p90 por combinação) | §6 |
| 14 | `teto` com 24 jogadores e tudo junto ≤ 10%; informar o R1 | §7 |
| 15 | `run_tests` verde (com `test_fase10f2` e `test_fase10f2_motor`), save de teste próprio, `--headless` | QA |
| 16 | `ui_audit --estados todos --estrito` 0 problemas, `ignore` ≤ 15, estados `f10f2_*` | QA |
| A1 | No dojo o botão grande é PASSAR O POSTO, abre a confirmação, destaque aos 10 min; fora do dojo LUTAR! igual | teste do `acao_principal()` (casos `main_button`) + `ui_audit` (`posto_*`) |
| A2 | Nenhum ponto do rasgo cruza o "R" (+8 px), o alvo, os números ou o HUD | casos `tear_spots` + `ui_audit` (`rasgo_1..6`) |
| A4 | Renda, 1º COMPASSO e clique ÷ renda no motor dentro de 2× do simulador, nas 6 combinações | `test_fase10f2_motor` (§5) |

## 14. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | O que a região DOJO dá | **4 nós com efeitos que já existem:** equipe +50%, clique +50%, treino fora da garagem +50%, **+1 dia de preparo em toda luta** | 3 nós (sem o dia de preparo; fecha ~1 campanha antes) |
| D2 | Preço | **60k / 80k / 100k / 130k (370k):** fecha em ~6 campanhas, dentro de 4–7 em todas as combinações | 400k–410k (fecha em 6–7; o JJ Finalização passa de 7) |
| D3 | Botão do dojo | **PASSAR O POSTO no lugar do LUTAR!, calmo antes dos 10 min e em destaque depois**; ícone do canto some no dojo | em destaque desde a chegada (empurra a saída antes da volta render) |
| D4 | Pontos do rasgo | **Trocar 1, 2, 3 e 6** (o 2 também cobre o "R" na medida) por pontos longe da letra (§8.2) | trocar só 1, 3 e 6, como a nota do QA (o 2 continua rente ao "R") |
| D5 | Teste no motor | **Estado real do robô na vitória sobre o dono, montado num save de teste; MUDAR e medida no motor** (segundos, 6 combinações) | um robô em GDScript jogando a campanha inteira no motor (prova mais completa, mas é um sistema novo do tamanho de uma fase) |

## Resumo
- **Região DOJO** (abre na 1ª chegada da linhagem ao dojo; raiz ao lado do `tpl_bell`): 4 nós com efeitos que já existem: equipe +50% (60 mil),
  clique +50% (80 mil), treino fora da garagem +50% (100 mil) e +1 dia de preparo em toda luta (130 mil). **Total 370 mil.** Nenhum nó dá Legado;
  nenhum nó antigo muda.
- **Dura 6 campanhas** depois de abrir (mediana; p25 5, p75 7; 5–7 em todas as combinações), já contando os ~15% a mais de Legado do dojo.
  Com a região cheia a campanha chega ao dojo ~17% mais rápido e o Legado por minuto sobe 10–22%. Quem não compra: 60 de 60 jogadores iguais.
- **PASSAR O POSTO** no lugar do LUTAR! apagado, só no dojo: calmo antes dos 10 min, em destaque (e respirando) depois; abre a confirmação de
  sempre; o ícone pequeno some no dojo. API `acao_principal()`.
- **Teste no motor** (`test_fase10f2_motor.gd`): o estado real do robô na 1ª vitória sobre o dono (6 combinações) vira um save de teste; o motor
  faz o MUDAR e mede renda, 1º COMPASSO e clique ÷ renda, com tolerância de 2× (e confere antes a montagem).
- **Rasgo:** 6 pontos novos, nenhum a menos de 8 px do "R" (os de hoje 1, 2 e 3 cruzam a letra; o 6 fica a 5 px).
- **F5:** campanha inteira centro → dojo: **mediana 27:39, p90 31:11** (~38 min com a estadia). Achado: 55% das campanhas que começam no centro
  não chegam ao dojo (41% caem na liga nacional). Só medido; decisão no Polimento.
- **Teto:** `teto` final da Fase 10 com tudo junto (região DOJO na árvore cheia, 24 jogadores): **pior trecho 6,1%** (≤ 10%; era 7,5%
  na 10c2). R1 (CENTRO vazio, Sabão regional): 10,5%, o mesmo de sempre, só informado.
- **`pct(v, 90)`:** 18 chamadas em 5 simuladores corrigidas para `pct(v, .9)`; onde os designs 10d1–10e2 dizem "p90" nessas colunas, era o máximo.
  Nenhuma decisão muda (p90 ≤ máximo).
- Save continua v13 (só os 4 ids novos em `permanent.skill_nodes`). Dados no bloco `skill_tree` do `data/dojo.json` (§2.3); casos em
  `tests/data/fase10f2_casos.json`. **5 decisões para o dono (D1–D5)**, todas com recomendação.

## Aprovação do dono (2026-12-16)
O dono aprovou D1–D5 como recomendado ("sim aprovo"): 4 nós (equipe, clique, treino fora da garagem, +1 dia de preparo);
60k / 80k / 100k / 130k; PASSAR O POSTO calmo antes dos 10 min e em destaque depois, ícone do canto some; trocar os pontos 1, 2, 3 e 6
do rasgo; teste no motor com o estado real do robô montado num save de teste.
