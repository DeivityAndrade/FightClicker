# Fase 9c2 — Região TEMPLO e começar mais à frente: design

Designer de Jogo, 2026-12-09. Base: `fase9c-escopo.md` (§3.2, critérios 9–16, §5, §7; **decisão do dono 2026-12-08: começar mais à frente, em
degraus**), `fase9c1-revisao.md` ("fica para a 9c2"), `fase9c1-design.md`, `fase9b-design.md` §8.4, `docs/codigo/mapa.md`.
Simulador: **`tools/sim/fase9c2_sim.py`** (roda em cima do `fase9c1_sim.py`, **só acrescenta**). Dados: **`data/temple.json`** → `start_ahead` e
`skill_tree` (novos). Nomes e textos dos nós são **provisórios** (o Roteirista refina).

## 0. A ideia em uma frase
Depois da 1ª subida ao templo, a árvore ganha a região **TEMPLO** (3 nós com efeitos que já existem). E a árvore ganha uma **escada de degraus**
que faz a campanha nova **começar mais à frente**: na academia, depois no centro. Cada degrau é mais caro que o anterior, só aparece depois que a
linhagem já chegou ao local **seguinte** e fica no **fim** da região desse local (depois dos nós que dão força). As lutas não mudam: mesma escada, mesma ordem. O que muda é o lugar
(treino maior desde o 1º segundo), alguns aparelhos já montados e **uma parte da força** do último discípulo.

| Degrau | A campanha começa em | Aparece quando | Fica na região | Custo (Legado) |
|---|---|---|---|---|
| 1 | Academia (×2) | a linhagem já chegou ao **centro**; vizinho do `ctr_metro_8` (fim do CENTRO) | CENTRO | **40.000** |
| 2 | Centro (×4) | a linhagem já chegou ao **complexo**; vizinho do `elt_pico` (fim da ELITE) | ELITE | **75.000** |
| — | Complexo | **limite desta fase** (D3): medido, vira armadilha | — | — |

## 1. Começar mais à frente (efeito novo `start_location`)
### 1.1 Regra
- Efeito de nó **`start_location`**, `value` = 1 nos dois degraus: **cada degrau comprado adianta um local** (`bonus_de`: **soma**, como
  `click_bonus`), limitado por `start_ahead.max_level` (= 2). 1 degrau = academia; 2 degraus = centro. É literalmente "cada compra adianta um
  passo", e a ordem de compra não importa (não precisa de regra de pré-requisito no código).
- Vale **sempre** (P6 do escopo): comprado, toda campanha nova começa no local do maior degrau.
- Comprado com a campanha viva: vale **na campanha seguinte** (não muda o local no meio; o texto do nó diz "A CAMPANHA COMEÇA…").
- **As lutas não mudam**: a escada é a mesma, do Dudu ao Bento, na mesma ordem (P5). Quem começa no centro ainda luta com o Dudu, o Muralha, o
  Kid e o James, só que mais forte. Nada de pular luta ou cinturão.
- **Onde ficam:** o degrau 1 é vizinho do `ctr_metro_8` (o último nó do CENTRO) e o degrau 2 do `elt_pico` (o último da ELITE); cada um tem a
  trava da sua região (`center` / `elite`). Assim ele só aparece com a região quase cheia: quem poupa para o degrau já comprou antes os nós que
  dão força. **Medido (§4.3):** com o degrau 1 vizinho da raiz do CENTRO, o jogador que poupa para ele atrasava o 1º cinturão mundial em até 4
  campanhas (o Legado saía da ELITE e da LINHAGEM na hora em que elas mais ajudam).

### 1.2 O que a campanha recebe ao começar no degrau
`data/temple.json → start_ahead.locations[nível]`:

| Nível | Local | Atributos que vêm (F, A, R) | Âncora (vitória que grava a força) | Aparelhos básicos montados | Aparelho da arte |
|---|---|---|---|---|---|
| 1 | Academia | **50%** | James (cinturão do Vale) | saco, esteira e corda no **nível 1** | não (compra normal) |
| 2 | Centro | **25%** | Soberano (cinturão nacional) | **nível 2** | **montado** (nível 0) |

- **Atributos:** `atributo_inicial[i] = attr_share × start_attrs[local][i]`, onde `start_attrs[local]` = os atributos (força, agilidade,
  resistência) que o **último discípulo da linhagem** tinha **na hora em que venceu a âncora**: o cinturão que se ganha morando naquele local
  (na academia, o Vale; no centro, o nacional). **Sem registro** (save antigo que chegou lá antes da 9c2): usa os atributos do **próprio
  adversário âncora** (James / Soberano) × `attr_share`.
- O registro é **sobrescrito** a cada vitória sobre a âncora (inclusive de quem começou adiantado). Como só uma parte passa, o valor não dispara
  (ponto fixo ≤ `1 / (1 − share)` do que a campanha treina sozinha: 2× no degrau 1, 1,33× no 2).
- **Por que 50% na academia e 25% no centro:** a academia só multiplica o treino por 2; com 25% o James saiu no mesmo tempo de quem começa na
  garagem (102%, §4.2). No centro o ×4 já faz metade do trabalho.
- **Local:** mudança já paga (`location` = o local), `mult_local` do local, e tudo que o local abre ao chegar: Parceiros (academia), Alunos e a 5ª
  melhoria (centro). O nó `gym_sparring_crew` ("chega na academia com 5 Parceiros") vale no começo.
- **Aparelhos montados** = sem compra e sem caixa (como o nó `gar_rope`), já com as melhorias até o nível da tabela (de graça; nível 1 = ×3,
  nível 2 = ×15, custos de $300 e $5.000 hoje: é conforto, não é força).
- **Dinheiro:** começa com o de sempre ($0 + nó `camp_bank`). Não herda dinheiro.
- **Arte:** quem começa na academia ou no centro escolhe a arte (e a 2ª arte) **no começo**, na mesma janela da chegada à academia.
- **Cenas e falas:** a cena da 1ª chegada à academia e a fala de 1ª chegada ao centro **não repetem** (já foram vistas: a trava exige que a
  linhagem tenha chegado). Nenhuma fala nova obrigatória; o Roteirista pode pôr 1 balão curto do Osmar na 1ª campanha com cada degrau
  (grupo opcional `start_ahead_first_<local>`).
- **MUDAR:** o próximo MUDAR continua pedindo o cinturão de sempre (começou na academia → centro depois do James; no centro → complexo depois do
  Soberano).
- A **garagem** continua sendo o começo do 1º discípulo e de quem não compra nada.

### 1.3 Por que a âncora é o cinturão do local (e não a chegada)
A 1ª versão (P4 do escopo: 25% dos atributos **com que o discípulo chegou** à academia, isto é, ao vencer o Muralha) foi medida e **não recompensa**:
o James saiu em **95%** do tempo de quem começa na garagem (meta ≤ 75%). A força do Muralha é pequena demais para a liga regional; o que demora
até o Vale é a liga, não a garagem. Com a âncora no cinturão **do local** (o que o discípulo fez morando lá), o degrau 1 cai para 55–62% (§4.2).

### 1.4 O limite: o centro (D3)
Medi o degrau 3 (**começar no complexo**, 20%, 35% e 50% da força do Bento): o discípulo atropela a escada até o Soberano em ~3 min, vence os 3
mundiais e chega ao **Bento cedo demais**, com a data marcada (calendário mundial) e sem tempo de treinar o que falta. Resultado: **passa o
posto** no Bento em quase todas as campanhas (venceu 2 de 16, contra 5 de 16 sem o degrau). Para não passar, precisaria de ~75% da força do Bento,
e aí o mundial sai em ~1/3 do tempo (atalho, abaixo do piso de 50%). Por isso o **último degrau desta fase é o centro**.
- O templo também não vira degrau: pela regra do dono, só abriria depois do 6º local (Fase 10), e é a "volta da vitória" depois do Bento.
- Se o dono quiser o complexo depois, o caminho é o calendário mundial dar mais dias ao Bento para quem começou adiantado (regra nova, outra fase).
  O formato dos dados já aceita (`start_ahead.locations` + `max_level`).

## 2. Região TEMPLO (3 nós)
Trava `temple` = `permanent.temple_reached` (gravado na 1ª mudança, 9c1). Raiz `tpl_gate`, vizinha do `elt_pico` (fim da ELITE). Só efeitos que já existem.

| id | Nome (provisório) | Tipo | Custo | Efeito | Vizinhos |
|---|---|---|---|---|---|
| `tpl_gate` | Portão destrancado | pequeno, raiz | 25.000 | `passive_bonus` +0,5 (+50% TREINO/S DA EQUIPE) | `elt_pico`, `tpl_steps`, `tpl_bell` |
| `tpl_steps` | Degrau por degrau | pequeno | 30.000 | `click_bonus` +0,5 (+50% TREINO POR CLIQUE) | `tpl_gate` |
| `tpl_bell` | Sino velho | marco | 40.000 | `gym_training_bonus` +0,5 (TREINO FORA DA GARAGEM +50%) | `tpl_gate` |

- Os 3 valem a campanha inteira (não só no templo, que é curto): equipe, clique e o multiplicador de local. Com a árvore cheia o `mult_local`
  vai de ×2,25 para **×2,75** do `training_mult`.
- Degraus nas outras regiões: `ctr_start_gym` (CENTRO, 40.000, vizinho `ctr_metro_8`, pos [18, −4]) e `elt_start_center` (ELITE, 75.000,
  vizinho `elt_pico`, pos [26, −4]). Posições sugeridas no `temple.json` (o UI/UX acerta o desenho do mapa).

## 3. Para onde vai o Legado
LINHAGEM (33 mil) e ELITE (60 mil) fecham por volta do 1º cinturão mundial; depois sobra Legado (9b: ~27–32 mil por campanha, média; nas
corridas desta fase, 41–48 mil de média depois do 1º mundial). Agora: degraus 115 mil + TEMPLO 95 mil = **210 mil** novos.
O robô do simulador **poupa** para o degrau quando ele já aparece (é o que faz um jogador que quer começar mais à frente) e o compra assim que cabe;
fora isso, o mais barato primeiro, como sempre.

## 4. Números (simulador)
Robô da 9c1 (P1d + ligas + complexo + ELITE + LINHAGEM + liga mundial + 15 min no templo), sem 2ª arte, **6 jogadores × 22 campanhas** por
linha (poucas sementes, como pedido: dá para decidir, não para cravar décimos). O jogador **poupa para o degrau** assim que ele aparece (o pior caso
para o Legado). Python do Blender, `-I`:
`SIM_9C2_LADO=com|sem [SIM_9C2_DEG=0] SIM_N9=6 SIM_K9=22 SIM_CPS=4 fase9c2_sim.py rodar`, depois `legado ganho vigia`; ganho limpo:
`SIM_FORCE_LV=N SIM_9C2_DEG=0 SIM_9C2_LADO=forcaN … rodar` e `par`; `SIM_NF=8 SIM_CTR_F=1 SIM_CPS=4 fase9c2_sim.py teto`.

### 4.1 Legado (critérios 10 e 11)
| Combinação | cps | Degrau 1: abre / comprado (camp. med) | custo ÷ Legado médio/campanha ao abrir | Degrau 2: abre / comprado | custo ÷ Legado ao abrir | 1º mundial (camp.) | TEMPLO + degraus fecham (campanhas depois do 1º mundial: med; p25–p75) |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 4 | 6 / 12 | 1,4 | 8 / 15 | 1,8 | 11 | 6; 5–8 |
| Boxe Contragolpista | 4 | 5 / 14 | 2,1 | 8 / 18 | 3,5 | 11 | 8; 4–9 |
| Boxe Contragolpista | 3 | 7 / 15 | 1,9 | 9 / 17 | 2,3 | 15 | 4; 4–6 |
| JJ Finalização | 3 | 7 / 16 | 2,8 | 12 / 18 | 3,1 | 14 | 7; 4–9 |
- **Degraus: 1,4–2,8 e 1,8–3,5 campanhas de Legado do momento em que abrem** (média das 3 campanhas depois; o Legado oscila muito entre
  campanha boa e ruim). Meta 2–3: dentro, na média. Como ficam no fim da região, o jogador os compra ~7–9 campanhas depois de abrirem: é
  o "um pouco difícil de conseguir".
- **TEMPLO + degraus: fecham 4–8 campanhas depois do 1º mundial (mediana 4–8; todas juntas 7 a 4/s e 4 a 3/s).** Meta 4–7: dentro na mediana.
  Depois disso o Legado volta a sobrar (~40 mil por campanha, média), como antes da 9c2; o destino seguinte é de uma fase futura.
- Medidas antes da escolha final (mesma régua, 6 combinações a 4/s): com o degrau ao lado da raiz do CENTRO e o jogador poupando, a escada
  fechava em 4–7, mas atrasava o 1º mundial (§4.3). Sem poupar (o robô de sempre compra o mais barato primeiro), os degraus saíam só no fim e
  fechavam em 7 (p75 9).

### 4.2 O degrau recompensa (critério 12)
**Par limpo** (o mesmo jogador, mesma árvore, a mesma campanha, com e sem o degrau, na 2ª campanha em que ele estaria aberto):
| Combinação | Degrau | James (Vale): com / sem | Soberano: com / sem | Bento: com / sem | Tempo morto p90 com / sem |
|---|---|---|---|---|---|
| Boxe Mão rápida | 1 (academia, 50%) | 9:21 / 15:11 (**62%**) | 87% | 101% | 8:30 / 8:45 |
| JJ Finalização | 1 | 9:24 / 17:10 (**55%**) | 79% | 107% | 8:05 / 8:04 |
| MT Clinch | 1 | 10:09 / 17:17 (**59%**) | 80% | — | 7:30 / 7:14 |
| Boxe Mão rápida | 2 (centro, 25%) | 18% | 13:48 / 24:11 (**57%**) | 79% | 8:45 / 8:57 |
| Boxe Contragolpista | 2 | 18% | 15:04 / 25:29 (**59%**) | 78% | 7:53 / 7:03 |

**Na linhagem** (campanhas que começaram no degrau × as mesmas campanhas de quem não comprou; inclui o Legado gasto no degrau):
| Combinação | cps | Degrau 1: James com / sem | Degrau 2: Soberano com / sem | Bento com degrau 2 | Tempo morto (p90; máx) com / sem |
|---|---|---|---|---|---|
| Boxe Mão rápida | 4 | 5:23 / 7:34 (**71%**) | 8:31 / 13:24 (**64%**) | 79% | 4:51; 5:57 / 3:24; 5:16 |
| Boxe Contragolpista | 4 | 5:34 / 8:00 (**70%**) | 8:47 / 14:13 (**62%**) | 82% | |
| Boxe Contragolpista | 3 | 6:01 / 9:04 (**66%**) | 10:31 / 17:07 (**61%**) | 84% | 4:51; 6:38 / 3:39; 5:37 |
| JJ Finalização | 3 | 6:09 / 9:05 (**68%**) | 10:25 / 16:29 (**63%**) | 84% | |
- **Degrau 1: o Vale sai em 55–71% do tempo** (meta ≤ 75% e ≥ 50%). **Degrau 2: o nacional em 57–64%.** O Bento fica em 78–84%: o mundial
  continua sendo a parte difícil.
- **Tempo morto: p90 ≤ 8:30, máximo 8:57** (o mesmo de quem não compra; meta ≤ 10 min).
- O que **não** funcionou (e por isso os números são estes): academia com 25% da força do Muralha → James a 95%; academia com 25% da força do
  James → 102% (o ×2 da academia não basta; com 50% fica em 55–62%); complexo como degrau 3 → passa o posto no Bento (§1.4).

### 4.3 Vigia a 3 cliques/s (critério 13)
Campanhas do 1º nacional ao 1º cinturão mundial (mediana; p75) e tempo de jogo até o 1º mundial:
| Combinação | cps | Sem os degraus | Com os degraus (jogador que poupa) |
|---|---|---|---|
| Boxe Contragolpista | 3 | 5; **7**; 500 min | 5; **7**; 500 min |
| JJ Finalização | 3 | 6; 7; 425 min | 6; 6; 425 min |
| Boxe Contragolpista | 4 | 4; 7; 352 min | 4; 7; 352 min |
| Boxe Mão rápida | 4 | 3; 3; 339 min | 3; 3; 339 min |
- **Não pioram** (p75 do Contragolpista 7 ≤ 10). A região TEMPLO só abre depois do 1º mundial, então não mexe nisso por construção.
- **Por que os degraus ficam no fim da região:** na versão com o degrau 1 ao lado da raiz do CENTRO, quem poupava para ele atrasava o 1º mundial
  (Boxe Mão 3 → 7 campanhas, Contragolpista 4 → 7, 352 → 464 min; a 3/s, JJ Finalização 6 → 8). No fim da região, zero de diferença.

### 4.4 Teto (critério 14)
`teto` da 9c1 (força: campanha sem calendário, árvore e hall cheios, prêmios mundiais) com **tudo junto**: região TEMPLO + os 2 degraus (a "base" e
as 4 variantes começam **no centro**) + templo. 8 jogadores, 4/s, CENTRO cheio:
| Combinação | Pior trecho |
|---|---|
| Boxe Mão rápida | 7,7% |
| Boxe Contragolpista | 6,0% |
| JJ Finalização | **8,4%** (tudo_max, Soberano) |
| JJ Por cima | 5,4% |
| MT Canela | 5,0% |
| MT Clinch | 8,1% |
- **Pior trecho 8,4% ≤ 10%** (9c1: 9,3%, no 3º regional do MT Clinch, que agora o degrau atravessa em segundos). Com o começo no centro, os
  trechos da garagem e da liga regional ficam iguais em todas as variantes (+0%).
- Não medi (tempo): 3/s e CENTRO vazio no teto. Fica para o QA (`SIM_CPS=3`, `SIM_CTR_F=0`), como na 9c1.

## 5. Save (continua **v13**; só campos opcionais)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `permanent` | `start_attrs` | `{gym|center: [F, A, R]}` (floats ≥ 0) | gravado na vitória sobre James (`gym`) / Soberano (`center`) (mesmo `salvar()` da vitória); entrada inválida = removida com aviso; sem entrada = usa o adversário |
| `permanent.skill_nodes` | os 5 ids novos | | nó desconhecido segue a regra de sempre |
| `career` | `location` | já aceita os 5 locais | **regra nova:** local ≤ `start_location` comprado é válido **sem** o cinturão (hoje `corrigir_local_sem_cinturao` devolveria para trás) |
| `career` | `start_level` | int 0..2 | opcional; o nível com que a campanha começou (para a tela de fim e para o QA); ausente = 0 |
- `start_attrs` aparece em saves de quem nunca compra nada (é gravado em toda vitória sobre a âncora): **`tools/refatoracao/foto.gd` apaga
  `start_attrs`** (como faz com `temple_reached`). Com isso, sem os nós novos a foto é idêntica à da 9c1, menos as linhas de `arvore_mapa` dos nós
  escondidos (como na 8a2/8b2).
- A cópia do save do dono abre sem erro e sem nada novo até ele comprar o degrau 1.

## 6. Contrato para o Programador
### 6.1 Dados (gravados)
`data/temple.json`: `start_ahead` {`max_level`, `locations[{level, location, anchor_opponent, attr_share, apparatus_level, art_apparatus}]`} e
`skill_tree` {`region` TEMPLO, `nodes[5]`}. Arquivo (ou bloco) ausente = jogo da 9c1. Casos: **`tests/data/fase9c2_casos.json`** (gerado por
`fase9c2_sim.py exportar`): nós, custos, `start_ahead`, exemplos de atributos iniciais com e sem registro.
### 6.2 Código (ver `docs/codigo/mapa.md`; lógica no módulo do assunto, repasse de 1 linha no `game_state.gd`)
| Onde | O quê |
|---|---|
| `FightData` | `TIPOS_EFEITO` += `start_location`; junta a região `temple` e os 5 nós do `temple.json` (como `_arvore_com_centro`), completando a vizinhança de `ctr_metro_8` e `elt_pico` (2 vizinhos novos) no dado |
| `arvore.bonus_de` | `start_location` = **soma** (como os outros; o nível usado é `mini(soma, max_level)`) |
| `arvore.trava_aberta("temple")` | `permanent.temple_reached` |
| `carreira._zerar_carreira` / nova campanha | com `start_location` = N: `local_id` = local N, aparelhos básicos montados no nível da tabela, aparelho da arte montado (N ≥ 2), atributos = `attr_share × start_attrs` (ou o adversário), o que o local abre na chegada (Parceiros; no centro, Alunos e 5ª melhoria), **sem** cena e sem marco de 1ª chegada; `career.start_level` |
| vitória sobre a âncora (`luta.concluir_luta`) | `permanent.start_attrs[local] = atributos atuais` no mesmo `salvar()` |
| `save_validacao` / `centro.corrigir_local_sem_cinturao` (e as do complexo/templo) | aceitar local ≤ degrau comprado sem o cinturão |
| `cartao_inicio()` | linha nova "COMEÇA NA {LOCAL}" quando N ≥ 1 [TXT] |
| `foto.gd` | apaga `start_attrs` e `start_level` |

## 7. Critérios de aceite da 9c2 → como provar
| # | Critério | Prova |
|---|---|---|
| 9 | Sem os nós novos, `foto.gd` idêntica à da 9c1 | `foto.gd` (QA), com `start_attrs` apagado |
| 10 | TEMPLO só depois da 1ª mudança; LINHAGEM + ELITE + TEMPLO dão destino ao Legado por 4–7 campanhas; nenhum nó antigo muda | §4.1 + QA (save sem `temple_reached`: região escondida) |
| 11 | Degrau 1 só com a linhagem no centro; custa 2–3 campanhas de Legado do momento; campanha seguinte abre na academia; lutas iguais; cena não repete | §4.1 + teste (`start_location` 1..3, escada igual, sem marco novo) |
| 12 | Com o degrau, mediana do tempo até o cinturão do Vale entre 50% e 75%; tempo morto ≤ 10 min | §4.2 |
| 13 | Boxe Contragolpista e JJ Finalização a 3/s não pioram (p75 ≤ 10 campanhas) | §4.3 |
| 14 | `teto` com tudo junto ≤ 10% | §4.4 |
| 15–16 | `run_tests` verde; `ui_audit` 0 problemas, `ignore` ≤ 15 | QA |

## 8. Quem faz o quê
- **Roteirista:** nomes e descrições dos 5 nós; `map_region_temple`; linha do cartão de início "COMEÇA NA ACADEMIA / NO CENTRO";
  (opcional) 1 balão do Osmar na 1ª campanha com cada degrau. Tom: lugar antigo, nada de mestre (Fase 10).
- **Programador:** §5, §6; `tests/test_fase9c2.gd` com os casos; API em `docs/fases/fase9c2-api.md`; mapa do código atualizado.
- **UI/UX:** região TEMPLO no mapa da árvore (ícone `region_temple`, ícone `skill_start_ahead`), degraus nas regiões CENTRO/ELITE com a linha
  da escada visível, cartão de início com o local; skill `alinhamento-ui` até 0 problemas.
- **QA:** critérios §7 com save de teste; save com o degrau 2 comprado e `location: "center"` sem o cinturão (não pode voltar para trás); save antigo
  sem `start_attrs` (usa o adversário).

## 9. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Onde ficam os degraus | **Cada um no fim da região do local que o abre:** academia no fim do CENTRO, centro no fim da ELITE | perto da raiz da região (aparece antes, mas quem poupa para ele atrasa o 1º mundial em até 4 campanhas, §4.3) |
| D2 | O que fica | **Academia: 50%** da força com que o último discípulo venceu o James + saco, esteira e corda no nível 1. **Centro: 25%** da força do Soberano + aparelhos no nível 2 + aparelho da arte montado | 25% nos dois, como a ideia original (a academia não recompensa: James a 102%) |
| D3 | Limite | **O centro.** Começar no complexo leva o discípulo ao Bento cedo demais e ele passa o posto; o templo só viraria degrau com o 6º local (Fase 10) | degrau 3 no complexo com ~75% da força do Bento (vira atalho: o mundial em ~1/3 do tempo) |
| D4 | Custos | **40.000 e 75.000** (≈ 2–3 campanhas de Legado quando abrem) | 25.000 e 50.000 (sai mais cedo; fecha o Legado ~1 campanha antes) |
| D5 | Região TEMPLO | **3 nós de efeitos que já existem:** equipe +50% (25 mil), clique +50% (30 mil), treino fora da garagem +50% (40 mil) | 4 nós (mais um +25% no treino fora da garagem) |
| D6 | Cada degrau soma | **Sim: cada compra adianta um local** (a ordem não importa) | o degrau 2 exige o 1 (precisa de regra nova no código) |
| D7 | Vale sempre ou o jogador escolhe | **Vale sempre** (P6 já decidido) | escolher no início da campanha (garagem/academia/centro), tela nova |

## Resumo
- **Região TEMPLO** (abre na 1ª subida ao templo): 3 nós com efeitos que já existem: equipe +50% (25 mil), clique +50% (30 mil) e treino fora da
  garagem +50% (40 mil).
- **Começar mais à frente, em 2 degraus**, cada compra adianta um local: **academia** (40 mil, fim do CENTRO) e **centro** (75 mil, fim da ELITE).
  A campanha nova já começa lá, com a mudança paga, aparelhos montados e uma parte da força do último discípulo: **50%** da força com que ele
  venceu o James (academia) e **25%** da com que venceu o Soberano (centro). As lutas são as mesmas, na mesma ordem.
- **Recompensa:** com o degrau 1 o cinturão do Vale sai em **55–71%** do tempo; com o 2, o nacional em **57–64%**. O Bento continua difícil (78–84%).
  Tempo morto igual ao de quem não compra (p90 ≤ 8:30).
- **Limite: o centro.** O complexo como degrau foi medido e vira armadilha (o discípulo chega ao Bento cedo demais e passa o posto).
- **Legado:** degraus custam ~2–3 campanhas do momento; TEMPLO + degraus dão destino ao Legado por **4–8 campanhas** depois do 1º mundial.
- **Vigia 3/s:** Boxe Contragolpista e JJ Finalização iguais (p75 7). **Teto com tudo junto: 8,4%** (≤ 10%).
- Save continua v13 (`permanent.start_attrs`, `career.start_level`, opcionais). Dados em `data/temple.json`; casos em `tests/data/fase9c2_casos.json`.
