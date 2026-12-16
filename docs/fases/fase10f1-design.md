# Fase 10f1 — Chegar ao dojo no fim da realidade: design

Designer de Jogo, 2026-12-15. Worktree `fase-10e`. Base: `fase10f-escopo.md` (§3.1, critérios 1–9 e 14–16; **decisões do dono 2026-12-15**:
F1, F3, F4, F5 e F6 como o Diretor recomendou, F2 = conceito **A "Página em branco"**, **amostra aprovada** sem redesenho), `fase10e2-design.md`
(§6: depois do dono = índice 22, CAMPANHA COMPLETA, aviso "DOJO NO FIM DA REALIDADE LIBERADO"), molde de local novo `fase9c1-design.md`
(templo), `fase8b2-design.md` (complexo), `fase8a2-design.md` (centro). Amostra aprovada: `docs/arte/mockups/fase10f_dojo_amostra.png`,
`fase10f_dojo_gerador.png` (O COMPASSO), `fase10f_dojo_rasgo_critico.png`, `fase10f_dojo_menu.png`.
Simulador: **`tools/sim/fase10f1_sim.py`** (em cima do `fase10e2_sim.py`; **só acrescenta**). Casos exatos: **`tests/data/fase10f1_casos.json`**
(já gerado). Dados: **`data/dojo.json`** (novo; valores no §10.1; **não gravado por mim**: `data/` é do Programador).
**[TXT]** = texto do Roteirista. **[ART]** = Diretor de Arte / Artista. **[UI]** = Designer UI/UX.

## 0. Em uma frase
Quem vence o **dono do torneio** vê "DOJO NO FIM DA REALIDADE LIBERADO" (10e2). Com o título nesta campanha e **$1.000.000** aparece **MUDAR** no
templo: a escola vai para a **sala de madeira de pé numa página em branco**. Lá o treino vale **×32**, chega **O COMPASSO** (gerador absurdo, só no
dojo, com 4 reforços), os aparelhos mostram remendo e reforço, o **crítico rasga o papel** atrás da sala (fecha em menos de 1 s), o Osmar fecha o
Arco 5 e **uma esteirinha gasta num canto** diz que alguém treina ali antes de você. E o dojo tem função: é a **volta da vitória**, um bônus de
Legado que **cai pela metade a cada 5 minutos** e tem **teto**: por volta dos 10 minutos o HUD avisa que passar o posto rende mais.

| Peça | Quando aparece | O que faz |
|---|---|---|
| MUDAR para o dojo | no templo, na campanha em que o dono do torneio foi vencido | **$1.000.000** → local `dojo`, treino **×32** |
| Volta da vitória | toda estadia no dojo | pote do fim + `B × 75% × (1 − 0,5^(min/5))`, teto 75% do pote da chegada; aviso aos 10 min |
| Gerador `dojo_compass` (O COMPASSO) | só no dojo | **10T**, ×1,25, **5.000.000/s** + 4 reforços ×2 |
| Aparelhos `_dojo` | no dojo | só visual: mesmos 6 aparelhos, remendados e reforçados |
| Rasgo do crítico | todo crítico do clique, só no dojo | o papel atrás da sala rasga e fecha em ≤ 0,8 s (só tela) |
| Sinal do último desafio | no cenário desde a chegada | esteirinha gasta + poste lascado; hover de 1 linha; nunca muda |
| Chegada | toda mudança | 1 fala do Osmar (1ª vez: fecha o Arco 5), sem cena; respiro da vista ~1,5 s |
| Menu principal | depois da 1ª chegada da linhagem | vista do dojo |

**Nada disso existe antes da 1ª vitória sobre o dono do torneio** na campanha. O dojo só abre depois da **última luta** da campanha (índice 22).
Medido: **60 de 60 jogadores idênticos** à 10e2 até a vitória sobre o dono (§7.3).

## 1. Decisões que já valem
| # | Decisão | Fica assim |
|---|---|---|
| F1 | Divisão | 10f1 (este) → 10f2 (região DOJO, medição F5, `teto` final) |
| F2 | Cara do dojo | "Página em branco"; amostra aprovada (só acabamento) |
| F3 | Para que serve ficar | **volta da vitória** com ganho que cai e teto (§3) |
| F4 | Sinal | um lugar de treino vazio, gasto, com marcas recentes; 1 linha; nada muda (§6) |
| F5 | Começar mais à frente | fora; só medição na 10f2 |
| F6 | Rasgo | só no crítico, fecha em ≤ 1 s, só no dojo (§5) |

## 2. A mudança para o dojo
### 2.1 Regra (mesmo caminho do templo)
- Local novo `dojo` em `dojo.json → location_data` (o Programador copia para `locations.json` como **6º local**; com o `dojo.json` ausente o jogo
  é o da 10e2): `{"id": "dojo", "training_mult": 32.0, "apparatus_suffix": "_dojo", "fight_arena": "", "move": {"id": "move_dojo",
  "cost": 1000000, "currency": "money", "requires": "secret_owner"}}`.
- **Destino do MUDAR** = o próximo local: garagem → academia → centro → complexo → templo → **dojo**. Do dojo não há destino.
- **Requisito novo `secret_owner`** (`GymData.REQUISITOS`) = **o dono do torneio foi vencido nesta campanha** (a escada da liga secreta
  passou do índice do dono: `indice_escada > índice do dono`; hoje 22 > 21). É a regra do cinturão de cada local ("nesta campanha"). Sem ele o
  estado é `"locked"` e **o botão não existe**; com ele e sem dinheiro `"missing"`; com os dois `"ready"`. Reserva da LOJA só com o requisito
  (regra da 8a2): antes do dono = 0, nada muda.
- **Preço $1.000.000** < prêmio do dono ($2.000.000): vencer o dono **sempre** paga a mudança (a reserva da LOJA protege o valor). Medido: o robô
  tem **≥ $7,24 milhões** na vitória; nenhuma estadia sem mudar (§7.1). Segue a escada de preços (1k, 25k, 100k, 500k, **1M**).
- **Multiplicador ×32** (cada local dobra o anterior: 1, 2, 4, 8, 16, **32**). `mult_local = training_mult × (1 + Σ gym_training_bonus)`, a
  fórmula de sempre (Ventilador, Piso, Catraca e Pico da forma valem lá). Árvore cheia: ×32 × 2,25 = **×72**.
- **HUD:** depois do dono, no templo, com o dojo disponível, o HUD pede a mudança [TXT:`hud_next_move_dojo`] **na hora** em que a janela de prêmio
  fecha (o dinheiro já está lá): critério 2 ("≤ 1 min") por construção.
- **Save no ponto certo** (templo, índice 22, dono vencido nesta campanha): ao abrir a versão nova o MUDAR já está lá, **sem aviso extra**
  (o aviso "DOJO LIBERADO" já saiu na 10e2). Save no ponto errado (dono não vencido nesta campanha): nada aparece.
- **Mudar nunca tira nada** (`location` = local **mínimo**, regra da 8b2): Alunos, Comissão, SUBIDORES, 5ª/6ª/**7ª** melhorias, reforços e
  escolinha continuam valendo no dojo. Os aparelhos trocam para o sprite `_dojo` na hora, sem caixa. **Tudo que pergunta "do templo em
  diante" passa a incluir o dojo** (`local_alcanca`; `no_complexo()` "do complexo em diante"; nível 7 não volta a 6 no dojo).
- **O que fica no templo:** o envelope e o urso parceiro (só visual, `urso_no_templo()` segue só no templo; morar no dojo é da 13, escopo §4).
- **Todo discípulo começa onde a árvore manda** (garagem ou degrau da 9c2): o dojo é por campanha, como o templo.
- **Lutas:** nenhuma. A escada está completa e o relógio está parado (índice 22), como hoje.

### 2.2 Chegada (sem cena)
- `mudar()` para o dojo grava, no mesmo `salvar()`: marco `dojo_arrival`; `permanent.dojo_reached = true` + `permanent.dojo_campaign` (só na 1ª
  vez); `career.dojo = {base: B, s: 0.0}` (§3); e dispara o gatilho `dojo_arrival`.
- **1ª chegada da linhagem:** a vista inteira por **~1,5 s** antes do HUD voltar (o mesmo respiro do templo), depois [TXT:`cl_primeiro_dojo`]
  (Osmar, caixa de diálogo, **pulável, ≤ 15 s, até 3 balões**). Fecha o Arco 5: ele chegou aonde as histórias dele paravam. Rascunho:
  "minhas histórias\nacabavam na porta daqui." / "daqui pra frente\neu também nunca vi." / "vai. eu fico olhando." Tom: calmo, sem mestre, sem
  despedida, **sem falar de ninguém que treina ali** (isso é do sinal).
- **Voltas** (campanhas seguintes): grupo `dojo_volta`, 2–3 frases de 1 balão (`repeat: rest`) [TXT].
- Enquanto a fala está aberta, o relógio da volta da vitória **não anda** (§3.2: só anda com `sala_ativa()`).

### 2.3 Menu principal
Com `permanent.dojo_reached`, o menu usa a **vista do dojo** (`fase10f_dojo_menu.png` aprovado; o dojo vazio, com o sinal). Antes, o menu de
sempre (ou o do templo, como hoje). Só visual.

## 3. A volta da vitória (F3)
### 3.1 Regra
Depois do dono não há luta: o que sobra é o Legado. No dojo, **o pote do fim cresce sozinho** enquanto você está na sala, **cada vez mais devagar**,
até um teto. Passar o posto leva tudo o que já entrou.
```
B       = legado_em_jogo() na hora da chegada (fama x 2 + cinturão + escolinha), CONGELADO em career.dojo.base
s       = segundos de sala no dojo (career.dojo.s): só anda com sala_ativa() e local == dojo; teto end_s
volta(s)= 0                                             se s <= 0
        = floor(B x cap_share x (1 - 0,5^(s / half_life_s)) + 1e-9)    se 0 < s < end_s
        = floor(B x cap_share + 1e-9)                   se s >= end_s     (VOLTA COMPLETA: o teto exato)
legado_em_jogo() no dojo = o de sempre + volta(s)
ritmo(s)= B x cap_share x ln2 / half_life_s x 0,5^(s / half_life_s) x 60     (pote por minuto; só para o HUD)
```
**Valores:** `cap_share` **0,75**, `half_life_s` **300** (5 min), `end_s` **2400** (40 min), `hint_s` **600** (10 min).
| Tempo no dojo | 1 min | 5 min | **10 min** | 15 min | 20 min | 30 min | 40 min |
|---|---|---|---|---|---|---|---|
| Volta (% do pote da chegada) | 9,7% | 37,5% | **56,3%** | 65,6% | 70,3% | 74,4% | **75% (teto)** |
| Ritmo (% do ritmo inicial) | 87% | 50% | **25%** | 12,5% | 6,3% | 1,6% | 0 |

- **Por que vale ir:** no começo o dojo rende **~4× o ritmo de Legado da linhagem** (medido: 6.735 de pote/min = ~11.600 de Legado/min depois
  do APOSENTAR, contra 2.500–3.000 de Legado/min das campanhas; §7.2).
- **Por que não é fazenda:** B é congelado na chegada (a escolinha comprada no dojo soma por fora, como sempre, mas não mexe no B), o relógio só
  anda com o jogo aberto na sala, e o teto é **75% do pote da chegada**, uma vez por campanha. **Nenhuma forma de Legado sem limite** (critério 12).
- **Passa pelo cálculo de sempre:** a volta entra no pote; o APOSENTAR aplica `retire_share` (1,0) + `retire_belt_bonus_share` (0,5, com o
  cinturão) e o "Caderno do velho" (`legacy_bonus`) por cima. Exemplo (`tests/data/fase10f1_casos.json → retire_examples`): pote 64.780, 10 min
  de dojo → volta 36.438 → APOSENTAR leva (101.218 + 50.609) × 1,15 = **174.601** (sem o dojo: 111.745).
- **Sem derrota no dojo** (não há luta): a regra da derrota não precisa saber da volta.

### 3.2 O que o jogador vê [UI]
- **No dojo, o bloco PRÓXIMA LUTA** (hoje "CAMPANHA COMPLETA") vira **VOLTA DA VITÓRIA**: [TXT:`dojo_lap_title`] + [TXT:`dojo_lap_line`]
  "+{n} DE LEGADO · +{r}/MIN" (`n` e `r` já com o APOSENTAR: o que passar o posto **agora** leva a mais; `r` cai à vista) + uma barrinha que enche
  até o teto.
- **Aos 10 min** (`hint_s`): a linha vira [TXT:`dojo_lap_hint`] (ex.: "A VOLTA ESTÁ NO FIM. PASSAR O POSTO LEVA {n} DE LEGADO") e o botão
  APOSENTAR ganha o mesmo destaque da `dica_aposentar()` de hoje. **Não obriga nada**: quem quiser fica (o ganho continua, cada vez menor).
- **Aos 40 min** (`end_s`): [TXT:`dojo_lap_done`] "VOLTA COMPLETA" (barra cheia, `r` some).
- **Hover/ajuda** do bloco: [TXT:`dojo_lap_help`] (ex.: "NO DOJO O LEGADO CRESCE SOZINHO. O GANHO CAI PELA METADE A CADA 5 MIN.").
- **Tela de fim** (aposentar no dojo): na conta do Legado, a linha [TXT:`dojo_lap_end_line`] "VOLTA DA VITÓRIA: +{n}".
- O relógio da volta **não anda** com fala, janela, minigame, árvore aberta ou jogo fechado (é o `sala_ativa()`); o número na tela fica parado.

### 3.3 Por que 75% e 5 minutos (grade medida, §7.2)
O ponto de passar o posto (S*) é o tempo de dojo que dá **o maior Legado por minuto da linhagem inteira** (todas as campanhas a partir da 1ª vitória
sobre o dono, contando as que não chegam ao dojo). Grade cap × meia-vida (S* mediana / ganho de ritmo da linhagem / volta em S*):
| cap \ meia-vida | 3 min | 4 min | **5 min** | 6 min | 8 min |
|---|---|---|---|---|---|
| 30% | 4:15 / +6% / 19% | 4:15 / +4% / 16% | 3:45 / +3% / 12% | 3:00 / +1% / 9% | 1:00 / +0% / 2% |
| 45% | 5:45 / +14% / 33% | 6:15 / +11% / 30% | 6:15 / +8% / 26% | 6:15 / +6% / 23% | 5:15 / +3% / 16% |
| 60% | 6:45 / +23% / 47% | 7:30 / +19% / 44% | 8:00 / +15% / 40% | 8:15 / +12% / 37% | 8:00 / +8% / 30% |
| **75%** | 7:15 / +32% / 61% | 8:30 / +27% / 58% | **9:00 / +23% / 53%** | 9:30 / +19% / 50% | 10:00 / +13% / 43% |
| 90% | 8:00 / +41% / 76% | 9:00 / +35% / 71% | 10:00 / +30% / 68% | 10:45 / +26% / 64% | 11:30 / +20% / 57% |
(58 jogadores da rodada final que chegaram ao dojo; `fase10f1_sim.py grade`.) As campanhas do fim são muito eficientes (vencer tudo leva
~30 min e rende ~112 mil de Legado), então **um bônus pequeno não segura ninguém** (30%: vale ficar só 4 min, ganho +3%: "sala morta"). Com
**75% e 5 min** a volta vale **~10 min** (o tempo de comprar O COMPASSO e os 4 reforços, §7.1), rende **+23%** de Legado/min à linhagem e a
regra cabe numa frase ("cai pela metade a cada 5 minutos"). O aviso fica em **10 min** = o S* medido, arredondado.

## 4. Gerador novo: O COMPASSO
| id | Nome (provisório) | Custo base | Crescimento | Produção (Treino/s por unidade, antes dos bônus) | Desenho |
|---|---|---|---|---|---|
| `dojo_compass` | O Compasso (COMPASSO) | **10.000.000.000.000** (10T) | ×1,25 | **5.000.000** | rodas no chão aos 1, 5, 12, 25 unidades |
- `custo(n) = teto3(10T × 1,25^n)` (`Economia.custo_gerador`). Produção como os outros: `5.000.000 × qtd × mult_reforços × (1 + passive_bonus) ×
  mult_local × Honra × bônus da arte`. Vive no `gs.centro` como os SUBIDORES (`location: "dojo"`).
- **Quem é (amostra aprovada):** um **compasso de desenhista gigante** que anda sozinho na agulha e **traça a roda de treino no chão** a lápis azul;
  cada unidade é mais uma roda. Fora da lista proibida (não é sombra, eco, cópia, alienígena, feixe, verde, gente, alma nem brasa). Nome e textos:
  Roteirista.
- **Por que 10T e 5M:** a renda total na chegada é ~**4,2–5×10¹¹/s** (a do templo ×2). A 1ª unidade custa ~20–25 s dessa renda: sai no 1º minuto,
  como os SUBIDORES no templo (p90 0:27). Com os reforços a renda fica **×11–12 em 15 min** e **×24 em 30 min** (§7.1).
- 1ª tentativa: **20T / 10M** → 1º gerador p90 **6:34** (o robô juntava para outras compras antes): caro demais. **4T** → p90 0:09 (some o
  "juntar para o compasso"). Ficou **10T**.

### 4.1 Os 4 reforços (mesma regra dos reforços do P1d; `dojo.json → crew_upgrades`)
| id | Nome (provisório) | Precisa | Custo (Treino) | Efeito |
|---|---|---|---|---|
| `compass_up_1` | Grafite novo | 1 | 25T | COMPASSO ×2 |
| `compass_up_2` | Ponta afiada | 3 | 75T | ×2 (×4) |
| `compass_up_3` | Haste de extensão | 6 | 200T | ×2 (×8) |
| `compass_up_4` | Estojo de veludo | 10 | 600T | ×2 (×16) |
Mesma proporção do templo (2,5 / 7,5 / 20 / 60 × o custo base). Medido: 1 / 2 / 3 / 4 reforços aos 5 / 10 / 15 / 30 min (mediana).

### 4.2 Na 1ª tela da aba EQUIPE (lição R1 da 9c1)
Enquanto `quantidade_gerador("dojo_compass") == 0`, o cartão do COMPASSO fica **na 1ª tela da aba EQUIPE, sem rolar** (o mesmo
`painel_loja` que já faz isso com `temple_climbers`), com a etiqueta NOVO da amostra. Depois volta à ordem de sempre.

## 5. Rasgo do crítico (F6) — só tela
| Regra | Valor |
|---|---|
| Quando | **todo** golpe crítico **do clique** (`_socar` devolve crítico), **só no dojo**. Auto-soco, equipe, RODADO sem crítico e cliques normais: nunca |
| O que | o papel do vazio atrás da sala **rasga** (a página de baixo aparece pelo rasgo) e **fecha sozinho**: 4 quadros (abre, aberto, fechando, linha), **0,8 s** no total (`tear_s`; validação ≤ 1,0) |
| Onde | num de **6 pontos fixos** do vazio (`dojo_tear_spot_1..6`, no manifest), em rodízio; nunca dentro do retângulo do alvo, dos números do clique nem do HUD (`ui_audit`) |
| Vários críticos seguidos | 1 rasgo por vez: um crítico novo com rasgo aberto **reinicia** no próximo ponto (100% dos críticos mostram rasgo) |
| Som | nenhum novo (o crítico já tem `punch_crit`; sons do dojo são da 13, escopo §4) |
| Fundo | parado; o rasgo é o **único** movimento do cenário (lição do Naufrágio) |
Dados: `dojo.json → crit_tear {only_crit true, frames 4, tear_s 0.8, spots 6, sprite "fx_dojo_tear"}`.

## 6. Sinal do último desafio (F4)
- **O que é (amostra aprovada):** no canto esquerdo da sala (ponto `dojo_sign_spot`, 44×36), uma **esteirinha de palha gasta com dois pés
  marcados** e um **poste de madeira com a amarração desfiada na altura do punho**, lasca nova no topo e farpas frescas no chão. Nada da escola
  nem de alguém: sem cor da escola, sem luva, faixa, nome, rosto ou gesto.
- **Hover de 1 linha** (≤ 44 letras, sem corte) [TXT:`dojo_sign_hover`], rascunho: "ALGUÉM TREINA AQUI. CHEGA SEMPRE ANTES."
- **Sem clique, sem prêmio, sem marco** (o hover não grava nada), **igual em toda campanha** (nada muda com o tempo nem com as vitórias), **sem
  segundo hover**, nada no Dossiê. Está no cenário **desde a chegada** e na vista do menu.
- **Busca proibida (critério 8):** nos textos novos, 0 ocorrências do nome do 1º lutador, de bala, tiro, "primeiro", "o mestre do mestre" e
  nomes conhecidos. O Diretor confere a arte final do sinal contra a folha do 1º lutador **antes** da arte final.

## 7. Números (simulador)
Robô da 10e2 (pilha inteira, 4 cliques/s, a mesma política: luta no VERDE, passa o posto no VERMELHO), **10 jogadores × 24 campanhas × 6
combinações** (as mesmas sementes 0–9 da rodada final da 10e2). Na vitória sobre o dono ele paga a mudança, fica **30 min** no dojo comprando e passa
o posto. Comandos no §7.4.

### 7.1 Estadia no dojo (critérios 3 e 4)
Todas as estadias (10 jogadores × 24 campanhas por linha; 44–69 estadias por linha, 9–10 delas a 1ª mudança da linhagem; 327 no total):
| Combinação | Dinheiro na vitória sobre o dono (mín.; med) | Renda total: templo → dojo (med) | 1º COMPASSO (med; p90; máx) | Maior intervalo sem compra nos 10 min (med; p90; máx) | Idem 15 min (p90; máx) | Idem 30 min (p90; máx) | COMPASSO aos 5 / 10 / 15 / 30 min | Reforços aos 5 / 10 / 15 / 30 | Renda 15 min ÷ chegada; 30 min ÷ chegada | 1 clique ÷ renda sem a mão: chegada → 15 min (mín.) |
|---|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | $7,24 mi; $7,27 mi | 2,1 → 4,2 ×10¹¹ | 0:10; 0:23; 0:38 | 0:55; 1:02; 1:16 | 1:24; 1:34 | 8:33; 9:16 | 8 / 13 / 17 / 20 | 1 / 2 / 3 / 4 | ×11,7; ×23,7 | 200% → 200% (200%) |
| Boxe Contragolpista | $7,24 mi; $7,27 mi | 2,1 → 4,3 ×10¹¹ | 0:20; 0:23; 0:44 | 0:58; 1:04; 1:09 | 1:30; 1:34 | 8:19; 9:08 | 8 / 13 / 17 / 20 | 1 / 2 / 3 / 4 | ×11,2; ×23,7 | 200% → 200% (200%) |
| JJ Finalização | $7,24 mi; $7,27 mi | 2,5 → 5,0 ×10¹¹ | 0:19; 0:20; 0:38 | 0:59; 1:02; 1:08 | 1:32; 1:47 | 7:40; 8:42 | 9 / 14 / 18 / 22 | 1 / 2 / 3 / 4 | ×11,8; ×24,7 | 91% → 91% (91%) |
| JJ Por cima | $7,24 mi; $7,27 mi | 2,4 → 4,9 ×10¹¹ | 0:05; 0:14; 0:22 | 0:59; 1:01; 1:05 | 1:24; 1:31 | 7:50; 8:18 | 9 / 14 / 18 / 22 | 1 / 2 / 3 / 4 | ×12,4; ×26,0 | 91% → 91% (91%) |
| MT Canela | $7,24 mi; $7,27 mi | 3,1 → 6,1 ×10¹¹ | 0:10; 0:27; 1:15 | 0:53; 1:05; 1:07 | 2:36; 3:29 | 6:42; 8:07 | 10 / 16 / 19 / 23 | 1 / 3 / 4 / 4 | ×21,7; ×25,7 | 299% → 300% (299%) |
| MT Clinch | $7,24 mi; $7,27 mi | 3,2 → 6,3 ×10¹¹ | 0:14; 0:25; 0:41 | 0:52; 1:01; 1:06 | 3:21; 4:19 | 6:10; 8:08 | 10 / 17 / 19 / 23 | 1 / 3 / 4 / 4 | ×21,7; ×26,9 | 299% → 300% (299%) |
- **1º COMPASSO: p90 0:23, máximo 1:15** (meta ≤ 5 min).
- **Tempo morto: p90 1:02 nos 10 min, 2:02 nos 15 min, máximo 4:19** (meta ≤ 10 min). Contando só aparelho, reforço e LOJA (sem unidade do
  COMPASSO), p90 ≤ 6:27 nos 10 min. Nos 30 min o maior intervalo chega a 6–9 min: é o fim natural da volta (§3), quando o HUD já pede o posto.
- **Clique: 1 clique = 91–300% da renda/s sem a mão aos 15 min** (mínimo 91%; meta ≥ 25%): o "Grito da equipe" (P1d) leva parte da equipe ao clique.
- **Curva:** aos **1 min** o jogador já tem 1–3 COMPASSOS e a renda dobrou em relação ao templo (×2 da mudança); aos **5 min**, 8–10 COMPASSOS e
  o 1º reforço; aos **15 min**, 17–19 COMPASSOS, 3–4 reforços e renda **×11–22** a da chegada (~5–13 ×10¹²/s). Aos 30 min, ×24–27.
- **Dinheiro:** menor saldo na vitória sobre o dono **$7,24 milhões**; nenhuma estadia sem mudar ($1.000.000).

### 7.2 A volta da vitória (F3, critério 12)
Pote na chegada **B = 64.780 em todas as 327 estadias** (fama de uma escada completa × 2 + cinturão + escolinha: no fim da campanha todo mundo
chega com o mesmo pote). Volta aos 5 / 10 / 15 / 20 / 30 min = **37,5% / 56% / 66% / 70% / 74%** do B; ritmo do pote 6.735 → 1.684 → 842 por
minuto aos 0 / 10 / 15 min (cai à vista). Ritmo da própria campanha até a vitória: 2.050–2.550 de pote/min.

**Quando passar o posto** (ritmo de Legado da linhagem, por minuto, com toda estadia no dojo = S; todas as campanhas a partir da 1ª vitória sobre o
dono, inclusive as que não chegam ao dojo: ~2 campanhas por estadia):
| Combinação | S = 0 (passa na hora) | 2 min | 5 min | 7 min | **10 min** | 15 min | 20 min | 30 min | **S\* (med; p10; p90)** | ganho em S\* |
|---|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 2.622 | 2.910 | 3.144 | 3.211 | **3.231** | 3.144 | 2.994 | 2.670 | **9:30**; 8:45; 10:45 | +23% |
| Boxe Contragolpista | 2.516 | 2.792 | 3.019 | 3.087 | **3.112** | 3.037 | 2.902 | 2.600 | **9:30**; 8:45; 14:30 | +23% |
| JJ Finalização | 2.560 | 2.847 | 3.071 | 3.138 | **3.160** | 3.082 | 2.943 | 2.631 | **9:30**; 8:00; 10:45 | +23% |
| JJ Por cima | 2.834 | 3.142 | 3.383 | 3.447 | **3.456** | 3.343 | 3.168 | 2.800 | **9:00**; 8:30; 11:00 | +22% |
| MT Canela | 2.760 | 3.077 | 3.326 | 3.394 | **3.405** | 3.296 | 3.122 | 2.756 | **9:00**; 8:45; 11:00 | +22% |
| MT Clinch | 3.012 | 3.331 | 3.575 | 3.635 | **3.633** | 3.500 | 3.304 | 2.904 | **8:15**; 7:00; 9:30 | +20% |
- **S\* (o ponto em que passar o posto vira a melhor escolha): mediana 9:00, p90 10:45, máximo 14:30** (meta ≤ 30 min). O aviso do HUD aos
  **10 min** cai em cima dele (entre 9 e 10 min a diferença de ritmo é < 0,1%).
- **Vale ir:** passar o posto na hora (S = 0) rende 20–23% menos Legado por minuto que ficar ~10 min.
- **Não vira fazenda:** ficar 30 min rende **17–20% menos** por minuto que sair em S\* (o ritmo cai à vista), e o total da volta para em 75% do B.
- **Conta:** o Legado de cada campanha sem a volta e o tempo sem a estadia vêm da carreira; a volta é recalculada para cada S (o multiplicador do
  APOSENTAR de cada estadia, 1,5 × 1,15, é o medido). A escolinha comprada no dojo fica igual em todo S (é pequena: ~65 aulas = ~+1.000 no pote em 30 min).

### 7.3 Nada muda antes (critério 1)
`fase10f1_sim.py ident`: o mesmo jogador (mesma semente) com o dojo **ligado** e a rodada final da 10e2 (`f10e2_fin`, **sem** dojo), comparando fim,
tempo, Legado e vitórias de cada campanha e todas as lutas do torneio secreto **até a campanha da 1ª vitória sobre o dono, inclusive** (nela,
até a vitória).
| Combinação | Jogadores iguais | Campanhas comparadas | Lutas do torneio secreto comparadas | Legado/campanha depois da 1ª vitória (med): 10e2 → com dojo |
|---|---|---|---|---|
| Boxe Mão rápida | 10 de 10 | 128 | 52 | 41 mil → 47 mil |
| Boxe Contragolpista | 10 de 10 | 153 | 56 | 36 mil → 36 mil |
| JJ Finalização | 10 de 10 | 158 | 47 | 27 mil → 41 mil |
| JJ Por cima | 10 de 10 | 120 | 54 | 41 mil → 47 mil |
| MT Canela | 10 de 10 | 149 | 55 | 31 mil → 36 mil |
| MT Clinch | 10 de 10 | 126 | 50 | 36 mil → 47 mil |
- **60 de 60 jogadores iguais** até a 1ª vitória sobre o dono (834 campanhas). Critério 1 no simulador: cumprido.
- **Depois:** a mediana por campanha (todas, inclusive as derrotas) sobe ~15% (as campanhas que vencem o dono passam de 112 mil para ~175 mil
  com 10 min de dojo). Esse Legado a mais é o que a região DOJO da 10f2 recebe; LINHAGEM, ELITE e TEMPLO já estavam cheios.

### 7.4 Comandos
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_COMBOS=boxing:1,boxing:2 SIM_N10D=10 SIM_10F1_OUT=$TEMP/f10f1_fin $PY -I tools/sim/fase10f1_sim.py carreira     (~7 min)
SIM_COMBOS=bjj:1,bjj:2,muay_thai:1,muay_thai:2 SIM_N10D=10 SIM_10F1_OUT=$TEMP/f10f1_fin $PY -I tools/sim/fase10f1_sim.py carreira
SIM_10F1_OUT=$TEMP/f10f1_fin $PY -I tools/sim/fase10f1_sim.py dojo volta grade ident     (ident contra $TEMP/f10e2_fin, a rodada da 10e2)
$PY -I tools/sim/fase10f1_sim.py exportar                                                 (tests/data/fase10f1_casos.json)
```
`SIM_10F1_CAP` / `SIM_10F1_HL` trocam a volta **só na conta** (sem rodar as carreiras de novo); `SIM_10F1_GEN`, `SIM_10F1_UP`, `SIM_10F1_MOVE`
trocam o gerador, os reforços e a mudança.

### 7.5 Teto (critério 14)
O dojo só existe **depois da última luta** da campanha: o `teto` de sempre não chega lá e **não muda** (mesmo argumento do templo na 9c1 §7.3). A
volta da vitória dá Legado, mas LINHAGEM, ELITE e TEMPLO já estão cheios quando o dono cai (9c2: fecham 4–8 campanhas depois do 1º mundial); o
Legado novo só tem destino na região DOJO, e o `teto` com tudo junto é medido na **10f2**.

## 8. Save (continua **v13**; só campos opcionais, sem migração)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `career` | `location` (já existe) | aceita `"dojo"` | `dojo` sem o dono vencido nesta campanha volta ao templo **com aviso** (COMPASSO e reforços zerados, `career.dojo` removido), no padrão de `templo.corrigir_local_sem_cinturao` |
| `career` | `dojo` | `{base: int ≥ 0, s: float 0..end_s}` | só no dojo; `base` > pote atual sem a volta → `base` = pote atual (aviso); `s` fora de 0..`end_s` → preso na faixa (aviso) |
| `career.generators` | `dojo_compass` | int ≥ 0 | fora do dojo é ignorado e zerado com aviso |
| `career.crew_upgrades` | `compass_up_1..4` | ids | reforço sem o gerador no dojo = removido com aviso |
| `permanent` | `dojo_reached` (bool), `dojo_campaign` (int ≥ 1) | | só na 1ª mudança; `dojo_reached` sem a ficha do dono com `won ≥ 1` = removido com aviso |
| marcos | `dojo_arrival` | marco | a fala da 1ª chegada sai 1 vez |
- O sinal e o rasgo não gravam nada. Quem nunca vence o dono não ganha campo nenhum: a cópia do save do dono abre sem erro e sem nada novo.
- `tools/refatoracao/foto.gd` apaga `dojo_reached` e `dojo_campaign` (como faz com `temple_reached`).

## 9. Nada muda antes do dono (critério 1)
- **Por construção:** tudo da 10f1 depende do requisito `secret_owner` (MUDAR, HUD), do local `dojo` (gerador, reforços, volta, rasgo, sinal,
  aparelhos `_dojo`) ou de `permanent.dojo_reached` (menu). A árvore não ganha nó (região DOJO é da 10f2). O conteúdo mora em `data/dojo.json`.
- **Simulador:** `ident` (§7.3). **No jogo:** `foto.gd` de uma campanha que não vence o dono **idêntica à main**.

## 10. Contrato para o Programador
### 10.1 `data/dojo.json` (valores fechados do Designer; o Programador grava; textos são rascunho do Roteirista)
```json
{
  "_doc": "Fase 10f1 (docs/fases/fase10f1-design.md). Dojo no fim da realidade (local 6, 'dojo'). Arquivo ausente = jogo da 10e2.",
  "location": "dojo",
  "location_data": {
    "id": "dojo", "training_mult": 32.0, "apparatus_suffix": "_dojo", "fight_arena": "",
    "move": { "id": "move_dojo", "cost": 1000000, "currency": "money", "requires": "secret_owner" },
    "name": "dojo_name", "short_name": "dojo_short_name", "ambience": "dojo_ambience", "move_button": "MUDAR",
    "move_description": "dojo_move_description"
  },
  "generators": [
    { "id": "dojo_compass", "location": "dojo", "base_cost": 10000000000000, "growth": 1.25, "production": 5000000,
      "draw_thresholds": [1, 5, 12, 25], "first_screen_until": 1,
      "name": "O Compasso", "short_name": "COMPASSO", "description": "[TXT]", "appears_as": "Compasso de desenhista gigante que anda na agulha e traça rodas de treino a lápis azul no chão" }
  ],
  "crew_upgrades": [
    { "id": "compass_up_1", "generator": "dojo_compass", "need": 1,  "cost": 25000000000000,  "mult": 2, "icon": "icon_crew_upgrade", "name": "Grafite novo",      "description": "[TXT]", "effect_text": "COMPASSO RENDE x2" },
    { "id": "compass_up_2", "generator": "dojo_compass", "need": 3,  "cost": 75000000000000,  "mult": 2, "icon": "icon_crew_upgrade", "name": "Ponta afiada",      "description": "[TXT]", "effect_text": "COMPASSO RENDE x2" },
    { "id": "compass_up_3", "generator": "dojo_compass", "need": 6,  "cost": 200000000000000, "mult": 2, "icon": "icon_crew_upgrade", "name": "Haste de extensão", "description": "[TXT]", "effect_text": "COMPASSO RENDE x2" },
    { "id": "compass_up_4", "generator": "dojo_compass", "need": 10, "cost": 600000000000000, "mult": 2, "icon": "icon_crew_upgrade", "name": "Estojo de veludo",  "description": "[TXT]", "effect_text": "COMPASSO RENDE x2" }
  ],
  "victory_lap": { "cap_share": 0.75, "half_life_s": 300.0, "end_s": 2400.0, "hint_s": 600.0,
                   "title": "dojo_lap_title", "line": "dojo_lap_line", "hint": "dojo_lap_hint", "done": "dojo_lap_done",
                   "help": "dojo_lap_help", "end_line": "dojo_lap_end_line" },
  "crit_tear": { "only_crit": true, "frames": 4, "tear_s": 0.8, "spots": ["dojo_tear_spot_1", "dojo_tear_spot_2", "dojo_tear_spot_3",
                 "dojo_tear_spot_4", "dojo_tear_spot_5", "dojo_tear_spot_6"], "sprite": "fx_dojo_tear" },
  "sign": { "id": "dojo_sign", "spot": "dojo_sign_spot", "sprite": "dojo_sign", "hover": "dojo_sign_hover" },
  "arrival": { "first": "cl_primeiro_dojo", "again_group": "dojo_volta", "view_hold_s": 1.5 },
  "menu_view": { "requires": "dojo_reached", "sprite": "menu_dojo_view" }
}
```
**Validação** (`DojoData`, no molde do `TemploData`): `training_mult > 0`; custos > 0; `half_life_s > 0`; `0 < cap_share ≤ 1`; `hint_s < end_s`;
`0 < tear_s ≤ 1,0`; `frames ≥ 2`. Inválido = aviso + valor padrão (o do design). **Arquivo ausente = jogo da 10e2.** Templo ausente = sem dojo.

### 10.2 Código (ver `docs/codigo/mapa.md`; módulo novo `scripts/estado/dojo.gd`, `_dojo`, com repasses de 1 linha)
| Onde | O quê |
|---|---|
| `GymData` | `REQUISITOS` += `"secret_owner"`; `destino_mudanca("temple")` = `dojo` |
| `academia_artes._requisito_cumprido` | `secret_owner` → `_secreto.dono_vencido_na_campanha()` (= `indice_escada` passou do índice do dono) |
| `DojoData` (estende `TemploData`) | lê o `dojo.json`; `absorver()` põe o COMPASSO nas listas do `gs.centro` (`location "dojo"`) e os reforços em `gs.dados.reforcos` |
| `academia_artes.mudar()` | para o dojo: `_dojo.ao_mudar_para` (marco, `permanent.dojo_reached|dojo_campaign`, `career.dojo = {base: legado_em_jogo(), s: 0}`, gatilho `dojo_arrival`) |
| `tick` | com `sala_ativa()` e `local_id == "dojo"`: `career.dojo.s = min(end_s, s + delta)` (nada em minigame, fala, janela, árvore aberta, jogo fechado) |
| `carreira.legado_em_jogo()` | `+ _dojo.volta()` (0 fora do dojo) |
| `_dojo.volta() -> int` / `_dojo.volta_info() -> Dictionary` | a fórmula do §3.1; `volta_info()` = `{show, seconds, pot_bonus, legacy_now, rate_per_min, share, hint, done, text, help}` (`legacy_now` e `rate_per_min` já com o APOSENTAR: `previa_aposentar().total` com e sem a volta; `share` = volta ÷ teto) |
| `dica_aposentar()` | no dojo com `s ≥ hint_s`: `show = true`, texto `dojo_lap_hint` |
| `textos_fim()` / resumo do fim | linha `dojo_lap_end_line` com o que a volta somou |
| `_dojo.sinal() -> Dictionary` | `{id, spot, sprite, hover}` só no dojo |
| `_dojo.rasgo() -> Dictionary` | `{frames, tear_s, spots, sprite}` só no dojo (a tela chama a cada crítico do clique) |
| `mudanca()` | chaves `move_*_dojo` de `ui_texts.json`; `hud_next_move_dojo` |
| Locais "do templo em diante" | `local_alcanca`, `no_complexo()`, nível 7, SUBIDORES: o dojo conta como ≥ templo |
| Save | §8 + validação; `foto.gd` |
| Testes | `tests/test_fase10f1.gd` com `tests/data/fase10f1_casos.json` (já gerado): preços do COMPASSO (0..40, `teto3`), produção com 0–4 reforços, reforços, mudança, `mult_local` com 0 / 0,5 / 1,25, **96 pontos da curva da volta** (B = 0, 1, 999, 40.000, 112.573, 250.000 × 16 tempos, com `hint`/`done`), **5 exemplos de APOSENTAR** com a volta |

## 11. Critérios de aceite da 10f1 → como provar
| # | Critério (escopo) | Prova |
|---|---|---|
| 1 | Campanha que não vence o dono: `foto.gd` idêntica à main | `foto.gd` (QA) + `ident` §7.3 |
| 2 | Dono vencido nesta campanha + $1M: MUDAR → dojo em ≤ 3 cliques; sem isso o botão não existe; MUDAR em ≤ 1 min depois de fechar o prêmio | teste com save no ponto certo e no errado (templo, índice 22 com e sem o dono vencido nesta campanha); HUD na hora |
| 3 | Na 1ª tela do dojo: multiplicador, aparelhos `_dojo` e o cartão do COMPASSO sem rolar | QA + `ui_audit` (estados `f10f1_chegada`, `f10f1_compasso_zero`) |
| 4 | 1º COMPASSO em ≤ 5 min; renda cresce nos 15 min; 1 clique ≥ 25% da renda/s; tempo morto ≤ 10 min (p90) | §7.1 |
| 5 | Minigames, escolinha, parceiros, árvore, aposentar funcionam no dojo | teste por item (`local_alcanca` com o dojo) |
| 6 | Rasgo em 100% dos críticos do clique e 0% dos normais; fecha em ≤ 1 s; não cobre alvo nem número | teste da regra (`rasgo()` só no dojo; chamada só com crítico) + `ui_audit` (`f10f1_rasgo`, quadro 2 aberto) |
| 7 | Fala do Osmar 1 vez na 1ª chegada (≤ 15 s, pulável); sinal desde a chegada, hover de 1 linha sem corte | teste do marco + `ui_audit` (`f10f1_fala_osmar`, `f10f1_sinal_hover`) |
| 8 | Nada do 1º lutador | busca nos textos novos (lista do §6) = 0; Diretor confere a arte do sinal |
| 9 | Arte: amostra aprovada (feito) → cenário completo; aparelhos com folha própria | Produtor + Diretor de Arte |
| 12 (F3) | A volta rende mais, o ganho cai à vista, ponto de passar o posto ≤ 30 min na mediana, nenhum Legado sem limite | §3 + §7.2 + teste da curva (teto exato em `end_s`; `s` não anda fora da sala) |
| 14 | `teto` ≤ 10% | §7.5 (não muda; o de tudo junto é da 10f2) |
| 15–16 | `run_tests` verde; `ui_audit --estados todos --estrito` 0 problemas, `ignore` ≤ 15; estados da chegada, COMPASSO com 0, rasgo, hover do sinal, fala, MUDAR (`f10f1_mudar`), volta (`f10f1_volta`, `f10f1_volta_aviso`) | QA |

## 12. Quem faz o quê
### Roteirista (`docs/fases/fase10f1-textos.md`)
| id | O que é |
|---|---|
| `dojo_name` / `dojo_short_name` / `dojo_ambience` / `dojo_move_description` | nome do local ("Dojo no fim da realidade"?), nome curto (DOJO), linha de ambiente, descrição do MUDAR |
| `move_title_dojo` / `move_effect_dojo` / `move_no_fights_dojo` / `move_arrived_dojo` / `hud_next_move_dojo` | janela do MUDAR ("TREINO x{mult} / O COMPASSO"), "sem lutas aqui", chegada, pedido no HUD |
| `dojo_compass` (name, short_name, description, appears_as) | o gerador (O COMPASSO; amostra: "TRAÇA A RODA") |
| `compass_up_1..4` (name, description, effect_text) | os 4 reforços (provisórios: grafite, ponta, haste, estojo) |
| `cl_primeiro_dojo` (≤ 3 balões, ≤ 15 s) / grupo `dojo_volta` (2–3, 1 balão) | Osmar: fecha o Arco 5 (chegou aonde as histórias paravam); nada sobre quem treina ali |
| `dojo_sign_hover` (≤ 44 letras, 1 linha) | o sinal ("ALGUÉM TREINA AQUI. CHEGA SEMPRE ANTES."); o Diretor confere |
| `dojo_lap_title` / `dojo_lap_line` (`{n}`, `{r}`) / `dojo_lap_hint` (`{n}`) / `dojo_lap_done` / `dojo_lap_help` / `dojo_lap_end_line` (`{n}`) | a volta da vitória (§3.2) |
**Proibido em qualquer texto novo:** o nome do 1º lutador, bala, tiro, "primeiro", "o mestre do mestre", nomes conhecidos; nada de alma, brasa,
sombra, eco, feixe, verde. Tom: calmo, quase poético, humor só no detalhe (remendo, fita adesiva na realidade).

### Programador
§2, §3, §8, §10 inteiros; `tests/test_fase10f1.gd` com os casos e os critérios 1, 2, 5, 6 (regra), 7 (marco), 12 (curva e teto); API para a tela em
`docs/fases/fase10f1-api.md`; mapa atualizado. Rodar o `fase10f1_sim.py` só se mudar número (o Designer é dono dos valores).

### Diretor de Arte / Artista
Da amostra aprovada (só acabamento, regra "aprovado não mexe"):
- Cenário do dojo (`dojo_bg` e camadas, parado), ícone do local no mapa, caixote no ponto do local, vista do menu (`menu_dojo_view`).
- 6 aparelhos `_dojo` com **folha própria** (remendo, reforço, rachadura: "a escola reage à escala"); animação de uso como nos outros locais.
- O COMPASSO: parado, traçando (1 volta em 8 quadros), andando (pula na agulha); as rodas a lápis no chão aos 1/5/12/25 (camada do cenário); ícone.
- Rasgo `fx_dojo_tear` (4 quadros, máscara sobre a página de baixo, sem modulate) e os 6 pontos `dojo_tear_spot_*` no manifest, longe do alvo,
  dos números e do HUD.
- Sinal `dojo_sign` (44×36) no `dojo_sign_spot`; conferência do Diretor contra a folha do 1º lutador antes da arte final.
- (Opcional, cortável) marca visual de cada reforço do COMPASSO na sala, como os do templo.

### UI/UX (skill `alinhamento-ui`)
MUDAR/HUD no templo; chegada (vista ~1,5 s + fala pulável); cartão do COMPASSO na 1ª tela da aba EQUIPE com 0 unidades; bloco **VOLTA DA VITÓRIA**
no lugar do PRÓXIMA LUTA (linha, barrinha, aviso aos 10 min com o destaque do APOSENTAR, "VOLTA COMPLETA", ajuda no hover); linha na tela de fim;
rasgo a cada crítico do clique; hover do sinal; menu com a vista. Estados em `tools/ui/audit/estados_10f1.gd` (prefixo `f10f1_`): `chegada`,
`compasso_zero`, `mudar`, `rasgo`, `sinal_hover`, `fala_osmar`, `volta`, `volta_aviso`, `volta_completa`, `menu`.

### Sons
**Nenhum som novo obrigatório** (música e sons do dojo são da 13, escopo §4): o crítico mantém `punch_crit`, a mudança e a chegada usam os de
sempre. Pedido para a 13 (anotado, não agora): `dojo_tear` (papel rasgando, curto) e um traço de lápis para o COMPASSO.

### QA
Critérios §11 com save de teste (nunca o do dono): save no templo com o dono vencido nesta campanha e sem; save com `location: "dojo"` sem o dono
vencido (volta ao templo com aviso); `career.dojo` com `base` alto demais e `s` fora da faixa; a volta parada com fala/minigame/jogo fechado;
`foto.gd` contra a main.

## 13. Decisões do Designer (para o dono)
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Força do dojo | **×32** (dobra, como todos os locais) | ×24 (menos salto; sem luta depois, não muda o ritmo de nada) |
| D2 | Preço do MUDAR | **$1.000.000** (metade do prêmio do dono; o robô tem ≥ $7,2 mi) | $2.000.000 (= o prêmio; ainda paga, mas sem folga) |
| D3 | Volta da vitória | **teto 75% do pote da chegada, cai pela metade a cada 5 min, aviso aos 10 min**: vale ~10 min de dojo, +23% de Legado/min na linhagem | (a) 60% / 5 min: vale ~8 min, +15% (mais contido); (b) 90% / 5 min: ~10 min, +30% (mais generoso; a 10f2 teria de cobrar mais caro) |
| D4 | Gerador | **O COMPASSO** (da amostra aprovada), 10T, ×1,25, 5M/s, **4 reforços ×2** | 5 reforços (estadia mais longa que ~10 min não é o objetivo) |
| D5 | Aparelhos | **só visuais** (o escopo pede "mesmo papel, outra cara"; sem 8ª melhoria) | 8ª melhoria ×3 no dojo (mais compra, mais arte e mais um multiplicador no fim) |
| D6 | Relógio da volta | **só anda com o jogo aberto na sala** (`sala_ativa()`; para em fala, minigame, janela e com o jogo fechado) | contar o tempo fechado (vira "feche o jogo e volte": o contrário de incremental ativo) |
| D7 | Som do rasgo | **nenhum som novo agora** (o crítico já tem som; sons do dojo são da 13) | som de papel rasgando já na 10f1 |

## Resumo
- **Dojo no fim da realidade** (local `dojo`, o 6º e último): MUDAR no templo com o **dono do torneio vencido nesta campanha** e **$1.000.000**
  (o robô tem ≥ $7,2 mi), treino **×32**, sem luta. Gerador **O COMPASSO** (10T, ×1,25, 5M/s) com **4 reforços ×2** (25T / 75T / 200T / 600T).
  Aparelhos `_dojo` só visuais (remendo e reforço).
- **Volta da vitória (F3):** o pote ganha `B × 75% × (1 − 0,5^(min/5))`, B = pote da chegada (congelado; 64.780 em todas as estadias medidas); o
  relógio só anda com o jogo aberto na sala; teto exato aos 40 min. Aos 10 min o HUD avisa que passar o posto rende mais. Medido: **S\* mediana
  9:00 (p90 10:45)**, +20–23% de Legado/min na linhagem; ficar 30 min rende 17–20% menos por minuto. **Nenhum Legado sem limite.**
- **Estadia (327 estadias, 4/s):** 1º COMPASSO p90 **0:23** (máx 1:15); tempo morto p90 **1:02** em 10 min e **2:02** em 15 min; renda ×11–22 em
  15 min; 1 clique = **91–300%** da renda/s.
- **Rasgo do crítico:** todo crítico do clique, só no dojo, 4 quadros, **0,8 s**, 6 pontos fixos fora do alvo e dos números. **Sinal:** esteirinha
  gasta + poste lascado, hover de 1 linha ("ALGUÉM TREINA AQUI. CHEGA SEMPRE ANTES."), nunca muda, sem marco.
- **Osmar** fecha o Arco 5 na 1ª chegada (≤ 3 balões, ≤ 15 s, pulável); menu com a vista do dojo depois da 1ª chegada.
- **Nada muda antes:** 60/60 jogadores idênticos à 10e2 até a vitória sobre o dono. Save v13 só com opcionais. Dados em `data/dojo.json` (§10.1),
  casos em `tests/data/fase10f1_casos.json` (41 preços, 96 pontos da curva, 5 exemplos de APOSENTAR).
