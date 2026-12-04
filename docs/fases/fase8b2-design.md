# Fase 8b2 — Complexo de elite (local 4): design

Designer de Jogo, 2026-12-03. Base: `fase8b-escopo.md` (§3.2, critérios 7–10, 19, 20), `fase8b1-design.md` (remedido com o P1d),
`fase8b1-revisao.md` ("Fica para a 8b2"), padrão do centro (`fase8a2-design.md`, `data/center.json`). Textos e nomes: `fase8b2-textos.md`
(Roteirista). Arte: `assets/sprites/elite/` e `tools/art/manifest_8b2.py` (local `elite`, sufixo `_elite`, sprite `elite_staff`,
nós `elt_*`, ponto `elite_james_poster_spot`).
Simulador: `tools/sim/fase8b2_sim.py` (roda em cima do `fase8b1_sim.py`, base `p1d`; **só acrescenta**). Dados gravados: `data/elite.json`
(novo). Casos exatos: `tests/data/fase8b2_casos.json`.

## 0. A ideia em uma frase
Quem ganha o **cinturão nacional** pode **MUDAR** para o **Complexo Pico Azul**: treino ×8, a **Comissão técnica** (gerador que só existe
lá, com 5 reforços), a **6ª melhoria** de cada aparelho e a região **ELITE** da árvore, que dá destino ao Legado. No complexo não há luta
(a liga mundial é da 9): ele é a volta da vitória, como o centro foi na 8a2. Na campanha seguinte em diante, a **1ª vitória sobre o James
preparado** fecha o Arco 4: ele reconhece a escola numa caixa de diálogo pulável, e as falas dele passam a ser de respeito.

| Peça | Quando aparece | O que faz |
|---|---|---|
| MUDAR para o complexo | na campanha em que o campeão nacional foi vencido | $100.000 → local `elite`, treino ×8 |
| Comissão técnica (`elite_staff`) | só no complexo | gerador de Treino (500M, ×1,25, 5.000/s) + 5 reforços ×2 |
| 6ª melhoria dos aparelhos | só no complexo | ×3 em cada aparelho (2B nos básicos, 4B no da arte) |
| Chegada | toda mudança | 1 balão do Osmar, sem cena |
| Região ELITE | depois da 1ª mudança da linhagem | 4 nós, 60.000 de Legado |
| Respeito do James | 1ª vitória sobre o James preparado numa campanha que começou com o complexo já alcançado | 5 balões, pulável, ≤ 20 s; falas novas depois; cartaz assinado no complexo |

**Nada disso existe antes do 1º cinturão nacional da linhagem**, e o complexo só abre **depois da última luta da campanha**. Por isso
tudo o que vem antes (o 1º Vale, o 1º nacional, o D1 da 8b1) é idêntico ao da 8b1 por construção (§8).

## 1. A mudança para o complexo
### 1.1 Regra (mesmo caminho do centro)
- Local novo `elite` (dados em `elite.json → location_data`; o Programador pode copiá-lo para `locations.json` como 4º local quando a
  regra `requires: "national_belt"` existir; com o arquivo ausente o jogo é o da 8b1):
  `{"id": "elite", "training_mult": 8.0, "apparatus_suffix": "_elite", "move": {"id": "move_elite", "cost": 100000, "currency": "money",
  "requires": "national_belt"}}`.
- **Destino do MUDAR** = o próximo local da lista: garagem → academia → centro → **complexo**. Do complexo não há destino.
- **Requisito `national_belt`** = `cinturao_nacional()` (a escada passou do campeão **nesta** campanha, 8b1 §5). Sem ele o estado é
  `"locked"` e o botão **não aparece** (critério 7). Com o requisito e sem o dinheiro: `"missing"`. Com os dois: `"ready"`.
- **Reserva da LOJA** (`reserva_mudanca`) só com o requisito do destino cumprido (regra da 8a2): no centro antes do campeão = **0**, então
  nada muda antes do cinturão nacional.
- **Preço $100.000** < prêmio base do campeão ($120.000): vencer o campeão sempre paga a mudança. Medido: menor saldo ao vencer o campeão
  **$435.995** (§7.1); nenhuma estadia ficou sem mudar.
- **Multiplicador ×8,0** (cada local dobra o anterior: 1, 2, 4, 8). `mult_local = training_mult × (1 + Σ gym_training_bonus)` (o Ventilador,
  o Piso e os 2 nós de treino da ELITE valem lá). Com a árvore cheia: ×8 × (1 + 0,25 + 0,25 + 0,25 + 0,5) = **×18**.
- **Mudar nunca tira nada** (regra de sempre). Os aparelhos trocam para o sprite `_elite` na hora, sem caixa. Os Alunos da Raízes e a
  5ª melhoria continuam valendo (o gerador do centro usa `min_location`: no complexo ele segue na aba EQUIPE).
- **Depois de mudar:** "CAMPANHA COMPLETA", como no centro depois do campeão. Não há luta, prévia nem data. Passar o posto é a jogada natural.
- **Todo discípulo começa na garagem** (`_zerar_carreira`). O complexo é por campanha, como o centro.
- O texto `belt_national_soon` ("A MUDANÇA CHEGA NA PRÓXIMA VERSÃO") troca para **"A VAGA NO COMPLEXO ESPERA VOCÊ"** (Roteirista) e o HUD
  pede a mudança (`hud_next_move_elite`), como o centro faz depois do James.

### 1.2 Chegada (sem cena)
- `mudar()` para o complexo grava o marco `elite_arrival` no mesmo `salvar()` e dispara o gatilho `elite_arrival` (o Osmar fala, 1 balão).
  1ª chegada: `cl_primeiro_complexo` ("isso aqui tem elevador.\neu moro no térreo mesmo.", `repeat: once`); depois, grupo `complexo_volta`
  (2–3 frases curtas [ROT], `repeat: rest`).
- `permanent.elite_reached = true` na 1ª mudança (abre a região ELITE, §4, e arma o respeito do James, §5).
- O cartaz assinado do James (`wall_poster_james_signed_elite`, ponto `elite_james_poster_spot`) só aparece **depois** do respeito (§5).

## 2. Comissão técnica (gerador novo, só no complexo)
| id | Nome | Custo base | Crescimento | Produção (Treino/s por unidade, antes dos bônus) | Desenho |
|---|---|---|---|---|---|
| `elite_staff` | Comissão técnica (COMISSÃO) | 500.000.000 | ×1,25 | 5.000 | 1, 5, 12, 25 unidades (sprite `elite_staff`) |
- `custo(n) = teto3(500.000.000 × 1,25^n)` (a mesma `Economia.custo_gerador`). Produção como os outros geradores de Treino:
  `5.000 × qtd × mult_reforços × (1 + passive_bonus) × mult_local × Honra × bônus da arte`.
- **Id:** `elite_staff` (igual ao do sprite no manifest; o `GEN_DATA_ID = "staff"` provisório do manifest passa a ser `elite_staff`).
  `location: "elite"` (só no complexo; vive em `gs.elite.geradores`, como os Alunos vivem em `gs.centro.geradores`).
- **Por que 500M e 5.000:** ao chegar o robô tem **0,24–1,2B** de Treino guardado e ganha **~2–4 ×10⁷ Treino/s**. A 1ª unidade sai no 1º
  minuto (às vezes no 1º segundo); cada unidade soma ~+10% da renda da chegada. O preço sobe 1,25× por unidade e a Comissão chega a
  ~21–28 unidades aos 15 min, quando os 5 reforços já saíram.

### 2.1 Os 5 reforços (mesma regra dos reforços do P1d: `generators.json → crew_upgrades`; aqui em `elite.json → crew_upgrades`)
| id | Nome | Precisa | Custo (Treino) | Efeito |
|---|---|---|---|---|
| `staff_up_1` | Prancheta de aço | 1 | 1B | COMISSÃO ×2 |
| `staff_up_2` | Fisio de plantão | 3 | 3B | ×2 (×4 no total) |
| `staff_up_3` | Replay em câmera lenta | 6 | 8B | ×2 (×8) |
| `staff_up_4` | Nutri de bolso | 10 | 20B | ×2 (×16) |
| `staff_up_5` | Sala de vídeo com café | 15 | 50B | ×2 (×32) |
São os degraus que espalham as compras pelos 15 minutos (o "vazio" do centro na 8a2 era a falta deles). Só existem no complexo.

## 3. Aparelhos no complexo
### 3.1 Versão nova (visual)
`apparatus_suffix: "_elite"`: os 6 aparelhos têm sprite próprio no complexo (arte pronta).

### 3.2 A 6ª melhoria
Cada aparelho ganha **uma** melhoria a mais, que só aparece e só pode ser comprada no complexo, depois da 5ª (regra igual à da 5ª no
centro: `location: "elite"`, `gs.elite.melhorias[aparelho]`, nível 6 fora do complexo volta a 5 com aviso).
| Aparelho | id | Nome | Custo (Treino) | Efeito |
|---|---|---|---|---|
| Saco | `bag_elite` | Saco de laboratório | 2B | ×3 |
| Esteira | `treadmill_elite` | Esteira com telemetria | 2B | ×3 |
| Corda | `rope_elite` | Corda cronometrada | 2B | ×3 |
| Pera (Boxe) | `tech_boxing_elite` | Pera com sensor | 4B | ×3 |
| Boneco (Jiu-jitsu) | `tech_bjj_elite` | Boneco articulado de elite | 4B | ×3 |
| Saco de chute (Muay Thai) | `tech_mt_elite` | Saco de lona tripla | 4B | ×3 |
**Por que:** ×3 é o salto de sempre; 2B/4B = ~1–2 min da renda da chegada: a 1ª sai em ~1 min, a última em ~2–6 min (no JJ até ~13 min, p90).

## 4. Região ELITE (destino do Legado)
Trava nova `"elite"` = `permanent.elite_reached` (1ª mudança da linhagem). **Nenhum nó antigo muda** (os vizinhos antigos não são editados:
a ligação com `ctr_metro_8` é completada pelo `FightData`, como o centro fez com `gym_league`). Só tipos de efeito que já existem.
| id | Tipo | Pos | Custo | Efeito (tipo que já existe) | Texto |
|---|---|---|---|---|---|
| `elt_catraca` (raiz) | pequeno | [20, −2] | **8.000** | `gym_training_bonus` +0,25 | TREINO FORA DA GARAGEM +25% |
| `elt_laudo` | pequeno | [22, −4] | **14.000** | `click_bonus` +0,5 | +50% TREINO POR CLIQUE |
| `elt_vestiario` | pequeno | [22, 0] | **14.000** | `passive_bonus` +0,5 | +50% TREINO/S DA EQUIPE |
| `elt_pico` | marco | [24, −2] | **24.000** | `gym_training_bonus` +0,5 | TREINO FORA DA GARAGEM +50% |
| **Total** | | | **60.000** | | |
- **Justo com as 6 combinações (D1):** dois nós multiplicam **todo** o treino fora da garagem (vale igual para clique, equipe e Metrônomo
  de qualquer arte); o clique (+0,5) e a equipe (+0,5) entram em par, um puxa o Boxe/Muay Thai e o outro o Jiu-jitsu. Nada mexe em luta.
- **O que valem:** a academia vai de ×3,0 a ×4,5 e o centro de ×6 a ×9 (+50% em toda a fase de academia e centro); +0,5 de clique
  sobre ~+3,5 de hoje dá ~+11%; +0,5 na equipe dá ~+10–15%. Nenhum é "+1%".
- **Por que 60.000** (§7.3): depois do 1º cinturão nacional o Legado vem em ondas: **~37 mil** nas campanhas em que o discípulo leva o
  cinturão nacional e **2–15 mil** nas outras. O robô compra a raiz já na campanha da 1ª mudança e fecha a região **4–7 campanhas
  depois** (mediana por linha). Com 90.000 ela fechava 7–9 campanhas depois e 2–4 de 8 jogadores por linha não fechavam em 20: lento
  demais. Com 150.000 (1ª proposta) quase ninguém passava do 1º nó.

## 5. Fim do Arco 4: o respeito do James
### 5.1 Gatilho
- **Quando:** na **vitória** da escola sobre o **James preparado** (`opp_james_nac`) numa campanha em que `permanent.elite_reached` já era
  verdadeiro **no começo da campanha** (o complexo "já no jogo"; como o complexo vem depois do campeão, na prática é sempre uma campanha
  seguinte). Só se o marco `rival_respect` ainda não existe. **Uma vez na linhagem.**
- **No lugar de:** a fala de depois da luta (`rival_jn_after_lose_*`) daquela luta. Não soma com ela (regra "1 antes e 1 depois" da 8b1).
- **O quê:** caixa de diálogo do James com os 5 balões `rival_jn_respect_1..5` (gatilho novo `james_respect`, prioridade 10, sem adiar),
  **sem cena nova**. Pulável: clique avança 1 balão; o botão PULAR fecha tudo. Avanço sozinho a **3,5 s por balão** = **17,5 s** (≤ 20 s);
  o tempo de letra do `balao.gd` deve caber nos 3,5 s (≤ 50 caracteres por balão; os 5 do Roteirista têm 41–49).
- **Grava:** marco `rival_respect` e `escola.rival.respect_campaign` (int) no mesmo `salvar()` da luta. Fechar o jogo no meio dos balões não
  repete (o marco já foi gravado); a tela só não mostra de novo.
- **Medido** (§7.4): acontece **1–3 campanhas depois da 1ª mudança** (mediana por linha; p90 3–9); ninguém fica sem em 20 campanhas.

### 5.2 Depois do respeito
- As falas de antes e de depois do James (nacional **e** regional, gatilhos `james_nac_intro`/`james_nac_after` e os do regional) passam a
  usar os grupos `rival_jr_*` do Roteirista (`jr_intro` / `jr_intro_studied` / `jr_after_win(_many)` / `jr_after_lose(_many)`), com a
  condição `milestone_present: ["rival_respect"]`; os grupos antigos ganham `milestone_absent: ["rival_respect"]`. [ROT: confirmar que as
  4 linhas de intro servem também para o regional; senão, 2 linhas `rival_jr_reg_*`.]
- **O James não muda em número:** passiva, estudo, prévia e força iguais (é respeito, não parceria). A prévia continua honesta.
- **Cartaz assinado** no complexo (ponto `elite_james_poster_spot`, hover `CARTAZ ASSINADO: O BLINDADO RECONHECE A RAÍZES`) com o marco.

## 6. Save (continua **v13**; só campos opcionais)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `location` (já existe) | aceita `"elite"` | `elite` sem `cinturao_nacional()` volta para `center` (aviso), como `corrigir_local_sem_cinturao` |
| `career.generators` | `elite_staff` | int ≥ 0 | só gravado depois da 1ª compra; fora do complexo é ignorado |
| `career` | `elite_upgrades` | lista de ids `staff_up_*` | id desconhecido, repetido ou sem o `need` = descartado |
| `career.upgrade_levels` | aparelho | aceita 6 | 6 fora do complexo volta a 5 (aviso) |
| `permanent` | `elite_reached` | bool | só gravado quando verdadeiro |
| `escola.rival` | `respect_campaign` | int ≥ 0 | ausente = 0 (campo plano; a foto já apaga `rival`) |
| marcos | `elite_arrival`, `rival_respect` | marcos novos | falas saem 1 vez |
- A foto (`tools/refatoracao/foto.gd`) apaga `elite_reached`, `elite_upgrades` e `generators.elite_staff`; as linhas de `arvore_mapa` mudam só
  pelos 4 nós escondidos e pela vizinhança de `ctr_metro_8` (como na 8a2).
- A cópia do save do dono abre sem erro (ele não tem o cinturão nacional: nada aparece).

## 7. Medidas (`tools/sim/fase8b2_sim.py`)
Robô do P1d com a liga nacional (`fase8b1_sim`, modo `fim_meio`), 8 jogadores × 20 campanhas por linha, 6 combinações × 4 e 3/s.
Depois de vencer o campeão ele paga a mudança e fica **15 min** no complexo comprando (Comissão, reforços, 6ª melhoria, LOJA) e passa o
posto. Na árvore compra o nó mais barato que cabe (no meio e no fim, regra do P1c). Rodar:
`SIM_PROC=1 SIM_N8B=8 SIM_K8B=20 SIM_CPS=4 SIM_COMBOS=boxing:1 python -I tools/sim/fase8b2_sim.py estadia` (um processo por linha).

### 7.1 Estadia no complexo (critério 7: tempo morto ≤ 10 min)
Todas as estadias (8 jogadores × 20 campanhas por linha; 42–68 estadias por linha, 7–8 delas a 1ª mudança da linhagem):
| Combinação | cps | Treino guardado / Treino/s na chegada | 1ª compra (med; p90) | Maior intervalo sem compra nos 10 min (med; p90; máx) | Idem só com aparelho/reforço/loja (p90; máx) | Idem nos 15 min (p90) | 6ª melhoria: compradas (med) / última (med; p90) | Comissão aos 5 / 10 / 15 min | Reforços aos 5 / 10 / 15 min | 1 clique ÷ renda sem a mão: chegada → 15 min (mín.) |
|---|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 4 | 0,53B / 4,2×10⁷ | 0:35; 1:36 | 1:33; 2:22; 3:48 | 3:19; 3:48 | 2:44 | 2 / 2:14; 4:16 | 11 / 21 / 25 | 2 / 5 / 5 | 153% → 198% (185%) |
| Boxe Mão rápida | 3 | 0,52B / 3,2×10⁷ | 0:56; 1:56 | 1:52; 2:57; 4:30 | 3:37; 4:30 | 2:57 | 2 / 2:34; 4:19 | 9 / 17 / 21 | 2 / 4 / 5 | 153% → 198% (172%) |
| Boxe Contragolpista | 4 | 1,2B / 4,1×10⁷ | 0:31; 1:24 | 1:33; 2:26; 3:22 | 3:17; 4:04 | 2:46 | 2 / 1:50; 3:51 | 11 / 21 / 25 | 2 / 5 / 5 | 153% → 198% (186%) |
| Boxe Contragolpista | 3 | 1,2B / 2,5×10⁷ | 1:06; 2:36 | 1:51; 3:17; 3:40 | 3:38; 4:02 | 3:17 | 2 / 2:10; 4:07 | 9 / 16 / 21 | 1 / 3 / 5 | 153% → 198% (176%) |
| JJ Finalização | 4 | 0,70B / 3,0×10⁷ | 1:03; 1:59 | 1:25; 1:59; 2:32 | 4:16; 4:56 | 2:44 | 2 / 5:38; 11:29 | 12 / 21 / 25 | 2 / 5 / 5 | 68% → 90% (88%) |
| JJ Finalização | 3 | 0,72B / 2,8×10⁷ | 1:23; 2:19 | 1:36; 2:19; 3:04 | 3:16; 4:49 | 2:44 | 2 / 5:11; 11:14 | 10 / 17 / 21 | 2 / 4 / 5 | 68% → 90% (85%) |
| JJ Por cima | 4 | 0,83B / 3,4×10⁷ | 1:04; 1:51 | 1:23; 1:53; 2:26 | 3:59; 5:26 | 2:35 | 2 / 5:03; 13:23 | 13 / 21 / 25 | 2 / 5 / 5 | 68% → 90% (88%) |
| JJ Por cima | 3 | 0,82B / 2,5×10⁷ | 1:16; 2:18 | 1:27; 2:18; 2:54 | 3:42; 4:39 | 2:50 | 2 / 6:31; 11:53 | 10 / 17 / 22 | 2 / 4 / 5 | 68% → 90% (85%) |
| MT Canela | 4 | 0,32B / 3,8×10⁷ | 0:04; 0:13 | 1:11; 1:42; 2:10 | 4:54; 5:35 | 2:28 | 2 / 2:43; 5:12 | 15 / 23 / 27 | 3 / 5 / 5 | 196% → 295% (266%) |
| MT Canela | 3 | 0,25B / 2,7×10⁷ | 0:07; 0:14 | 1:11; 1:45; 2:01 | 3:44; 4:49 | 2:31 | 2 / 3:17; 6:00 | 12 / 21 / 24 | 2 / 5 / 5 | 196% → 295% (247%) |
| MT Clinch | 4 | 0,71B / 3,9×10⁷ | 0:00; 0:00 | 1:09; 1:34; 1:58 | 4:54; 5:00 | 2:17 | 2 / 2:48; 4:31 | 14 / 23 / 28 | 3 / 5 / 5 | 196% → 296% (261%) |
| MT Clinch | 3 | 0,67B / 2,7×10⁷ | 0:00; 0:00 | 1:11; 1:51; 2:03 | 4:07; 4:53 | 2:38 | 2 / 3:02; 5:37 | 13 / 21 / 24 | 2 / 4 / 5 | 196% → 295% (248%) |
- **Tempo morto no complexo (critério 7): p90 ≤ 3:17 nos 10 min, máximo 4:30**; nos 15 min, p90 ≤ 3:17. Mesmo sem contar a Comissão
  (só aparelho, reforço e loja), p90 ≤ 4:54 e máximo 5:35. Meta ≤ 10 min: folga larga.
- **Dinheiro:** menor saldo ao vencer o campeão **$435.995**; nenhuma estadia ficou sem mudar ($100.000).
- **6ª melhoria:** o robô compra a dos aparelhos que usa (2 na mediana: o da arte e 1 básico); a última sai em ~2–6 min (JJ até ~11 min, p90).
- **Comissão e reforços:** ~10–15 unidades aos 5 min, 21–23 aos 10 min; os 5 reforços saem até os 10 min a 4/s e até os 15 min a 3/s.
- **Curva:** o Treino/s dos 10 min fica **×16–93** o da chegada (a Comissão com os 5 reforços ×32 é a maior equipe do jogo; o JJ e o MT ganham
  mais porque a equipe pesa mais neles). Não há luta depois, então isso é só a "volta da vitória" (ver D3).
- **Clique:** 1 clique vale **68–296%** da renda/s sem a mão no fim (mínimo 85%; meta ≥ 25%).

### 7.2 O que a 8b2 não toca (D1 e critério 1)
- O complexo só abre **depois** do campeão, e a ELITE só depois da 1ª mudança. O 1º Vale, o 1º cinturão nacional e a diferença entre as 6
  combinações nele (D1 da 8b1: 28% / 17% `fim_meio`, 16% / 14% `sala_p1c`) **não mudam** por construção: nenhuma conta da 8b2 é lida antes.
- **D1 vigiado depois:** tempo até vencer o campeão dentro da campanha, antes da ELITE e com a ELITE cheia (4/s, mediana por linha):
  | | Boxe Mão rápida | Boxe Contragolpista | JJ Finalização | JJ Por cima | MT Canela | MT Clinch | Diferença entre as 6 |
|---|---|---|---|---|---|---|---|
| 4/s, até a 1ª mudança | 38:01 | 37:26 | 40:13 | 43:08 | 37:12 | 37:09 | **16%** |
| 4/s, ELITE cheia | 18:05 | 19:12 | 19:04 | 18:47 | 17:46 | 18:16 | **8%** |
| 3/s, até a 1ª mudança | 43:14 | 44:42 | 43:10 | 43:53 | 46:32 | 46:56 | **9%** |
| 3/s, ELITE cheia | 21:26 | 22:16 | 21:57 | 21:56 | 21:05 | 21:24 | **6%** |
- **D1 não sobe com o complexo: cai.** A ELITE é justa por desenho (§4) e o Jiu-jitsu, que era o mais lento até o campeão, deixa de ser.
- O tempo até o campeão **cai pela metade** do 1º cinturão nacional para as campanhas com a ELITE cheia. Não é só a ELITE: no meio
  tempo o robô fecha o resto da árvore, a Honra e o hall (o simulador não separa). Fica registrado para a 9 (D4).

### 7.3 Legado (critério 8)
Legado que a campanha rende depois do 1º cinturão nacional (mediana por linha, 4 e 3/s): **~36–37 mil** nas campanhas em que o discípulo
leva o cinturão nacional (40–70% delas) e **2–15 mil** nas outras. O Legado guardado na 1ª mudança é pequeno (**2,6–5,9 mil**, mediana): o
robô de hoje ainda vinha gastando nos nós do P1d e do GATO PRETO; o que "sobrava" é o que vem **depois** do cinturão nacional.
| Combinação | cps | 1ª mudança (campanha med) | Legado guardado na 1ª mudança (med) | 1º nó ELITE (campanhas depois, med) | ELITE fecha (campanhas depois: med; p90; nunca em 20) |
|---|---|---|---|---|---|
| Boxe Mão rápida | 4 / 3 | 8 / 9 | 2.597 / 5.101 | 0 / 0 | 4; 6; 0 / 5; 9; 0 |
| Boxe Contragolpista | 4 / 3 | 8 / 10 | 5.917 / 5.524 | 0 / 0 | 7; 10; 0 / 4; 7; 0 |
| JJ Finalização | 4 / 3 | 8 / 7 | 3.202 / 4.057 | 1 / 0 | 7; nunca; 1 / 6; 8; 0 |
| JJ Por cima | 4 / 3 | 9 / 10 | 4.743 / 5.242 | 1 / 0 | 6; 8; 0 / 6; nunca; 1 |
| MT Canela | 4 / 3 | 7 / 10 | 5.563 / 4.758 | 0 / 1 | 7; 8; 0 / 7; nunca; 1 |
| MT Clinch | 4 / 3 | 7 / 10 | 4.517 / 5.363 | 0 / 0 | 7; 11; 0 / 4; 9; 0 |
- **O Legado passa a ter destino sem a árvore acabar de uma vez:** a raiz sai na campanha da 1ª mudança (8.000), os 2 do meio nas 2–4
  seguintes e o Pico da forma fecha **4–7 campanhas depois** (mediana; 3 de 96 jogadores não fecham em 20). Nós ELITE comprados por campanha
  (média de 4/s, todas as linhas): +0: 0,7 · +2: 1,2 · +4: 2,5 · +6: 3,4 · +8: 3,8.
- **Como cheguei aos 60.000** (4/s, 8 × 20): 150.000 (20/35/35/60 mil) → quase ninguém passou do 1º nó em 16 campanhas; 90.000 (12/20/20/38
  mil) → fecha 6–9 campanhas depois, com 2–4 de 8 por linha sem fechar em 20; **60.000 (8/14/14/24 mil) → 4–7**, escolhido.
- **Depois da ELITE o Legado volta a sobrar** (~37 mil nas campanhas de cinturão). Isso é o recado para a 8b3/9 (D2), como a 8a2 deixou para a 8b.

### 7.4 Respeito do James (critério 9)
Campanhas da 1ª mudança até o respeito (mediana; p90; nunca em 20), por linha 4/s e 3/s:
Boxe Mão rápida 1; 3; 0 / 1; 3; 0 · Boxe Contragolpista 2; 3; 0 / 1; 4; 0 · JJ Finalização 3; 7; 0 / 2; 4; 0 · JJ Por cima 2; 3; 0 / 3; 5; 0 ·
MT Canela 2; 3; 0 / 3; 9; 0 · MT Clinch 2; 4; 0 / 1; 3; 0.
- Vem **1–3 campanhas depois** (o robô nunca muda de jeito, então enfrenta sempre o James que estudou o jeito dele: o pior caso). Ninguém fica
  sem. Quem troca de jeito chega antes (passa só pela guarda, 8b1 §9.4).

### 7.5 Teto (critério 10)
`SIM_NF=24 SIM_STUDY=own fase8b2_sim.py teto` = o `teto` da 2a/8b1 (força: campanha sem calendário até o campeão nacional, árvore e hall
cheios, CENTRO cheio e vazio, 5 variantes da Ronda) com a **região ELITE cheia** no mapa. **24 jogadores** (pendência O1 da 8b1).
| Combinação | 4/s pior trecho (variante, CENTRO) | 3/s pior trecho |
|---|---|---|
| Boxe Mão rápida | 5,2% (tudo_max, 0) | 6,3% (tudo_max, 1) |
| Boxe Contragolpista | 4,3% (tudo_max, 0) | 5,6% (tudo_max, 0) |
| JJ Finalização | 7,8% (tudo_max, 0) | 6,6% (tudo_max, 1) |
| JJ Por cima | 8,0% (tudo_max, 0) | 7,9% (tudo_max, 0) |
| MT Canela | **8,1%** (tudo_max, 1; 3º regional) | 5,4% (tudo_max, 0) |
| MT Clinch | 6,5% (tudo_max, 1) | 7,2% (tudo_max, 1) |
- **Pior trecho de todos: 8,1% ≤ 10%** (era 9,9% na 8b1 com 12 jogadores). O Muralha do MT Canela, que deu 14,4% no QA com 8 jogadores e
  9,7% com 24 na 8b1, fica abaixo de 8,1%: era ruído de amostra (O1 fechado).
- A ELITE **abre margem** em vez de fechar: ela multiplica o treino da "base" e das variantes da Ronda por igual, e o ganho relativo da
  noite encolhe. A Comissão não entra no teto **por construção** (só existe depois da última luta da campanha).

### 7.6 Pendências da 8b1 remedidas
| Pendência (revisão da 8b1) | Como | Resultado |
|---|---|---|
| `teto` com 24 jogadores, com ELITE e gerador novo | §7.5 | **8,1% ≤ 10%** (pior trecho); O1 (Muralha 14,4% com 8) era ruído |
| `saida` com a amostra do design (critério 4 da 8b1) | `fase8b1_sim.py saida` com o cache do `campanha` de 12-03 (`fim_meio`, 16 × 14) | melhor tática **≥ 74%** nas 24 células (Clinch × Nac 2); igual à medida de 12-03 |
| `honesta` com a amostra do design | `SIM_NH=1000 fase8b1_sim.py honesta`, mesmo cache | prévia × real **≤ 0,6 ponto por adversário**, pior combinação **2,6** (Contragolpista × Nac 2); tela 8,0–19,0 s |
| D1 vigiado | §7.2 | não sobe: a 8b2 não toca o 1º nacional; depois dela a diferença cai (4/s 16% → 8%; 3/s 9% → 6%) |
| Tempo morto no complexo ≤ 10 min | §7.1 | p90 ≤ 3:17, máximo 4:30 |
| Texto "PRÓXIMA VERSÃO" | §1.1 | troca por "A VAGA NO COMPLEXO ESPERA VOCÊ" (Roteirista) |
| O2 do QA (`qa_f8a1_ident.gd` sem `--out=`) | — | é do Programador (1 linha); continua na lista dele |
A amostra da `saida`/`honesta` é a mesma do design da 8b1 (o `league_national.json` não mudou depois dela), e os números batem com os de
12-03 casa por casa: o critério 4 da 8b1 está remedido com a amostra do design.

## 8. Nada muda antes (prova)
- Por construção: tudo da 8b2 depende de `cinturao_nacional()` (mudança), de `permanent.elite_reached` (árvore, respeito, falas) ou do local
  `elite` (Comissão, reforços, 6ª melhoria). Antes do 1º cinturão nacional nenhuma é verdadeira. Os arquivos antigos (`generators.json`,
  `training.json`, `skill_tree.json`, `center.json`, `league_*.json`) não mudam; o conteúdo novo mora em `data/elite.json`.
- No simulador, com `SIM_ELITE=0` o robô é o da 8b1 byte a byte; todas as campanhas até a do 1º cinturão nacional (inclusive, até o campeão)
  são iguais com e sem o arquivo.
- No jogo: `foto.gd` igual à main até o campeão nacional (cada combinação); `qa_f8a1_ident.gd` passa com o `elite.json`.

## 9. Contrato de dados
### 9.1 `data/elite.json` (gravado)
| Campo | O que é |
|---|---|
| `location` / `location_data` | o local `elite` (mult, sufixo, mudança com `requires: "national_belt"`, nomes) |
| `generators[]` | `elite_staff` (mesmos campos do `center_students`, + `short_name`) |
| `crew_upgrades[]` | os 5 reforços (mesmos campos dos `crew_upgrades` do P1d) |
| `apparatus_upgrades[]` | a 6ª melhoria (mesmos campos da 5ª do `center.json`, `location: "elite"`) |
| `rival_respect` | `opponent`, `requires`, `milestone`, `lines[]`, `max_seconds` 20, `poster {spot, text_key, hover_key}` |
| `skill_tree.region` / `nodes[]` | região `elite` (trava `elite`, ícone `region_elite`) e os 4 nós `elt_*` |
Lido por um `ElitData`/`CentroData` generalizado (Programador escolhe); arquivo ausente = jogo da 8b1.

### 9.2 Código (Programador; ver `docs/codigo/mapa.md`)
- `academia_artes.gd`: `requires: "national_belt"`; `mudar()` para o complexo (marco, `elite_reached`, gatilho, sem cena).
- Módulo novo `scripts/estado/complexo.gd` (repasses em `GameState`, mapa atualizado): Comissão e reforços (reaproveitar `reforcos_escola`),
  6ª melhoria (`melhorias_do_aparelho` 4/5/6), trava `elite` em `arvore.trava_aberta`, respeito do James (§5) e escolha dos grupos de fala.
- `FightData._arvore_com_centro` junta também a região `elite` e liga `ctr_metro_8` ↔ `elt_catraca` no dado.
- Testes (save de teste, APPDATA temporário): (a) sem cinturão nacional o MUDAR não aparece no centro; (b) com ele, `"ready"` e a mudança;
  (c) casos `fase8b2_casos.json` (preços, reforços, 6ª melhoria, mult); (d) respeito: 3 saves (sem `elite_reached`, com e vitória, com e
  derrota) e 1 com o marco já gravado; (e) save com `elite` sem o cinturão volta ao centro; (f) foto igual até o campeão.

### 9.3 Textos (todos no `fase8b2-textos.md`)
Local e mudança (`move_title_elite`, `move_effect_elite` "TREINO x{mult} / COMISSÃO TÉCNICA", `move_arrived_elite`, `hud_next_move_elite`),
`belt_national_soon`, Comissão e reforços, aparelhos, nós, Osmar `cl_primeiro_complexo` + `complexo_volta_*`, respeito
`rival_jn_respect_1..5`, `rival_jr_*`, cartaz.

## 10. Critérios de aceite da 8b2
1. **MUDAR** (crit. 7): com o cinturão nacional e $100.000 o botão leva ao complexo (×8, Comissão, 6ª melhoria e aparelhos `_elite` visíveis);
   sem o cinturão o botão não existe; tempo morto no complexo p90 ≤ 10 min (§7.1).
2. **Legado** (crit. 8): a região ELITE só aparece com `elite_reached`; nenhum nó antigo muda (diff do `skill_tree.json` e `center.json`
   vazio); a região fecha em 4–7 campanhas (§7.3), sem acabar de uma vez.
3. **Respeito** (crit. 9): 1 vez, na 1ª vitória sobre o James preparado com o complexo já alcançado; pulável; ≤ 20 s; depois, grupos
   `rival_jr_*` e cartaz assinado.
4. **Teto** (crit. 10): ≤ 10% com a ELITE cheia (§7.5).
5. **Nada muda antes:** foto igual até o campeão nacional.
6. `run_tests.ps1` verde; `ui_audit --estrito` com 0 problemas nos estados novos (complexo, MUDAR do centro, Comissão e reforços, 6ª
   melhoria, mapa com a ELITE, respeito, cartaz).

## Decisões do Designer (revisar com o dono)
| # | Decisão | Por quê | Alternativa |
|---|---|---|---|
| D1 | Região ELITE com **60.000** (8/14/14/24 mil), 4 nós de economia (2× treino fora da garagem, clique, equipe) | fecha 4–7 campanhas depois da 1ª mudança; justa com as 6 (a diferença até o campeão cai de 16% para 8%) | 90.000 (fecha 6–9, alguns nunca em 20); um nó de luta (mexeria em prévia e teto) |
| D2 | **Depois da ELITE o Legado volta a sobrar** (~37 mil nas campanhas de cinturão nacional) | é o mesmo recado que a 8a2 deixou para a 8b; não adianto a 9 | um 5º nó caro (ex.: 60 mil) já agora |
| D3 | Comissão com **5 reforços ×2** (×32 no total): o Treino/s do complexo vai a ×16–93 o da chegada em 10 min | os reforços são as compras que acabam com o tempo morto (p90 ≤ 3:17); depois do campeão não há luta, então não mexe em nada | reforços ×1,5 (×7,6 no total), menos espetáculo |
| D4 | **Risco para a 8b3:** o Ringue usa atributos crus; quem fica muito tempo no complexo chega à noite muito mais forte | a 8b2 não tem noite nova; a 8b3 mede o Ringue já com estadias no complexo (ou o capuz não aparece no complexo) | decidir agora que o capuz some no complexo |
| D5 | O respeito só conta numa campanha que **começou** com o complexo já alcançado | o complexo vem depois do campeão; é a mesma lógica do "estudou numa campanha anterior" | contar a vitória da mesma campanha (impossível na prática) |
| D6 | Depois do respeito, o James **regional também** usa as falas `rival_jr_*` | "as falas seguintes dele são de respeito"; o Roteirista confirma se servem ao regional | só o nacional muda |
| D7 | O local `elite` fica em `elite.json → location_data` (não editei `locations.json`) | um 4º local com `requires: "national_belt"` desconhecido podia aparecer no jogo de hoje antes do código; o Programador copia ao implementar | gravar já em `locations.json` |
| D8 | Gerador com id **`elite_staff`** (o manifest marcava `staff` como provisório) | igual ao sprite `elite_staff` e ao padrão `center_students` | `staff` (aí o manifest precisa de `GEN_ID` ≠ id) |
| D9 | O tempo até o campeão cai à metade nas campanhas com a ELITE cheia (≈ 18–22 min) | é o prêmio do fim do Arco 4 e a liga mundial (9) é o próximo degrau; nada é murado | encolher o Pico da forma (+0,5 → +0,25) |

## Resumo
- **Complexo Pico Azul** (local `elite`): MUDAR com o cinturão nacional e **$100.000**, treino **×8**, sem luta nova. **Comissão técnica**
  (`elite_staff`: 500M, ×1,25, 5.000/s) com **5 reforços ×2** (1B/3B/8B/20B/50B; precisa 1/3/6/10/15) e a **6ª melhoria ×3** (2B/4B).
- **Tempo morto no complexo p90 ≤ 3:17** (máx. 4:30; meta 10 min); menor saldo ao vencer o campeão $435.995; clique 68–296% da renda.
- **Região ELITE** (4 nós, **60.000**): raiz na campanha da 1ª mudança, fecha **4–7 campanhas depois**. Nenhum nó antigo muda.
- **Respeito do James:** 5 balões, pulável, 17,5 s, na 1ª vitória sobre o James preparado numa campanha que começou com o complexo; vem
  **1–3 campanhas depois** da 1ª mudança. Falas `rival_jr_*` e cartaz assinado depois.
- **Pendências da 8b1:** `teto` com 24 jogadores e a ELITE **8,1% ≤ 10%**; `saida` ≥ 74% e `honesta` ≤ 2,6 pontos com a amostra do design;
  D1 não sobe (cai de 16% para 8% depois da ELITE).
- Dados: `data/elite.json`; casos: `tests/data/fase8b2_casos.json`; simulador: `tools/sim/fase8b2_sim.py`.
