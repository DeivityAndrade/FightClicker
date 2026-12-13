# Fase 10d1 — Torneio secreto: o convite e o urso (design)

Designer de Jogo, 2026-12-13. Base: `fase10d-escopo.md` (critérios 1–15, E1–E9 aprovados pelo dono em 2026-12-12), `fase10-escopo.md` §4.4 e
critérios 11–14, `fase9b-design.md` (liga como degrau), `fase9c1-design.md` (templo), `fase10c2-design.md` (O LENÇOL), `cenas-curtas.md` §3b
(vinheta do banco). Textos: `fase10d1-textos.md` (Roteirista, em paralelo; os ids daqui seguem os dele).
Simulador: **`tools/sim/fase10d1_sim.py`** (roda em cima do `fase10c2_sim.py`, pilha inteira; só acrescenta). Dados: **`data/league_secret.json`**
(novo). Casos exatos: **`tests/data/fase10d1_casos.json`**.

---

## 0. Em uma frase
Quem vence o Bento e sobe ao templo acha um **envelope na mala do Osmar**: inscrição no **Torneio do Não Consta**, com data no calendário. A luta
é contra **o urso**, que anda de 4 com a guarda baixa, **levanta (1 s de aviso) e dá a PATADA**, arranha rápido e, quando desce, fica **aberto**.
O pelo grosso segura **Mão rápida e Canela**. Vencido, ele passa a treinar num canto do templo, só visual, para sempre.

## 1. Decisões
| # | Decisão | Fica assim |
|---|---|---|
| E1–E9 | escopo | aprovadas (ciborgue na 10d2; urso de 4/em pé/patada/arranhão; travas Mão rápida + Canela; convite = objeto + 1 fala; degrau da escada; urso no templo) |
| **N1** | Onde o urso entra no código | **5ª liga da escada** (`league_secret.json`, `after: opp_mun_champ`, `location: temple`), lida como a mundial. Índice 18 = o urso; 19 = escada completa (a 10d2 acrescenta o 2º no mesmo arquivo) |
| **N2** | O que o urso faz na luta | **Um roteiro sem sorteio novo** (§3): ataques numa ordem fixa (PATADA, arranhão, arranhão…). Nenhum número de sorte muda: é o mesmo laço, com o horário e o tamanho dos golpes dele escritos no dado |
| **N3** | A patada nunca mente | Só sai se ele ficou **livre e em pé o aviso inteiro** (1 s). Se for derrubado, preso no clinch ou coberto pelo pano no meio do aviso, **vira arranhão**. Assim o "EM PÉ" vem antes de 100% das patadas e nenhuma patada sai de 4 |
| **N4** | De 4 não é guarda | Medido: uma guarda de 4 (seus golpes ×0,8) não muda a lição (as táticas ficam igualmente separadas) e põe mais uma regra na tela. Fica **sem guarda** (D1) |
| **N5** | Ele não contragolpeia | O urso não tem contragolpe (o Agressivo do Boxe/Muay Thai não abre contra-ataque dele). Ou arranha, ou levanta e bate: nada sai de surpresa |

## 2. Onde e quando: a escada e o convite

### 2.1 Como a escada continua depois do campeão mundial (conferido no código)
- `carreira.gd`: `escada_completa()` = `indice_escada >= adversarios.size()`; `proximo_adversario()` devolve `adversarios[indice_escada]` se
  `_local_permite(opp)`; `estado_escada()` = `"fight" | "move" | "end"`.
- `liga_mundial.gd`: `cinturao_mundial()` = `indice_escada > índice do Bento` (não muda com uma liga depois). `FightData._ler_liga` aceita uma liga
  nova com `after` existente e a põe no fim de `adversarios`.
- **Hoje**, depois do Bento: `indice_escada == 18 == size()` → `"end"` (CAMPANHA COMPLETA) e o cartão MUDAR leva ao templo.
- **Com a 10d1**: `size()` = 19. Depois do Bento o próximo é o urso (`location: temple`); no complexo `_local_permite` é falso → `estado_escada()
  = "move"` (o HUD pede **SUBA PARA O TEMPLO**, `hud_next_move_temple`, que já existe; o relógio anda como hoje: regra B3). No `mudar()` para o
  templo (`estava_parado` = true) `fight_day = _data_da_proxima_luta()` = hoje + 14 dias. **A data aparece no mesmo instante da chegada**
  (critério 2: ≤ 1 dia).
- Vencer o urso: `indice_escada = 19` → `"end"`, CAMPANHA COMPLETA, como hoje depois do Bento. **Nada anuncia o 2º lutador** (escopo §2).
- **Degrau da escada (E8):** zera no `_zerar_carreira` (`indice_escada = 0`), como as ligas. Perder para o urso = derrota de liga (fim de
  carreira, Legado com `defeat_share`, motivo da derrota). APOSENTAR antes da data continua valendo, como em toda luta da escada.
- **Save antigo** parado no templo com a escada completa (`indice_escada = 18`, `fight_day = -1`): ao carregar com a liga nova, o índice 18 passa
  a ser o urso e a regra da 5.3 que já existe (`fight_day -1` com luta pela frente = data nova) põe a luta em hoje + 14. Testar com a cópia do
  save do dono **no ponto certo** (templo, Bento vencido) e **no errado** (complexo antes do Bento; templo de campanha passada: escada zerada).
- **Nada muda antes (critério 1):** antes do Bento a escada é a mesma (o urso é o último). O Programador confere com `foto.gd` que nenhum texto
  usa `adversarios.size()` antes do Bento (ex.: "x de N vitórias"); se usar, conta só até o Bento.

### 2.2 O convite
| Peça | Regra |
|---|---|
| **Objeto** | o envelope na mala do Osmar (Roteirista §2; a mala já existe, `temple_obj_suitcase`). Visível quando `local == temple` **e** o próximo da escada é da liga `secret` (o urso pela frente nesta campanha). Some quando o urso é vencido (D2) |
| **Hover / papel** | `secret_invite_hover`; clique abre o papel (`secret_invite_p1..p6`, `{n}` = `fight_day`) |
| **Data** | a de sempre (`fight_day`), no calendário, com `secret_next` ("PRÓXIMA LUTA SECRETA: {d} DIAS") no lugar de `league_world_next` |
| **Fala do Osmar** | `cl_torneio_secreto`, 1 balão, pulável, **1 vez na linhagem**. Marco **`secret_invite_seen`** gravado no `mudar()` para o templo com o urso pela frente (mesmo `salvar()`), ou ao carregar um save nessa situação; o gatilho de mesmo nome dispara a fala na próxima vaga livre (desenho do `world_league_opened`: `_secret.ao_mudar_para` / `ao_carregar` / `tick_fala`) |
| **Quem não vê nada** | quem não chegou ao templo nesta campanha; quem está no templo sem o Bento vencido nesta campanha (impossível pela regra de mudança, mas o teste cobre) |

## 3. O urso: PATA E PELO

### 3.1 Ficha
| Campo | Valor | Nota |
|---|---|---|
| `id` | `opp_sec_urso` | liga `secret`, arena `arena_secreta` (o dono escolhe entre as propostas da Arte; nome em `secret_arena_name`) |
| Nome / apelido | `secret_urso_name` (ARMANDO PARDO), `secret_urso_ficha` | Roteirista |
| Força / Agilidade / Resistência | **3,7T / 1,4T / 3,7T** | perfil FORTE: muita força e resistência, pouca agilidade (anda de 4) |
| `prep_days` | **14** | ~7 min de templo até a data (§5) |
| `prize_money` / `prize_fame` | **800.000 / 1.300** | o Bento dá 600.000 / 1.200; o dinheiro só compra templo e LOJA |
| `belt` | não | o prêmio é ficha, troféu e o urso no templo (§7) |

### 3.2 O roteiro (dados: `passive.bear`)
O laço da luta continua o de cada arte (os 7 de hoje), com **4 sorteios por ataque de sempre**. O urso só muda **quando** ataca e **quanto** cada
golpe vale. Nenhum sorteio novo.

| Regra | Detalhe |
|---|---|
| **Ordem** | ataques normais dele em ciclo: `order = [paw, scratch, scratch]` (PATADA, arranhão, arranhão, PATADA…) |
| **1º ataque** | sai `stand_s` (1,0 s) depois do horário de sempre do 1º ataque dele (0,9 s ou 1,8 s): **ele levanta no horário de sempre** e a patada vem 1 s depois (1,9 s ou 2,8 s). Implementação: `prox[1] += stand_s` no começo |
| **EM PÉ (aviso)** | de `T − stand_s` até `T` (T = hora da patada), se ele estiver livre nesse tempo todo. É o sinal da passiva |
| **PATADA** (`paw`) | só se ele está **livre agora e livre desde `T − stand_s`**. Dano dele × `paw_mult` (1,5), **crítico garantido** (`r_crit` é sorteado e ignorado: a Defensiva segura o crítico com `crit_guard`, como sempre), sua esquiva + `paw_dodge_add` × `dodge_mult` da sua tática (teto `dodge_cap`) |
| **Patada perdida** (`lost`) | se não estava livre (no chão do Por cima, preso no Clinch, coberto pelo pano, ou no chão da Finalização depois da queda) em algum momento do aviso: **sai um arranhão** no lugar. A ordem segue |
| **Arranhão** (`scratch`) | dano dele × `scratch_mult` (0,5); crítico e esquiva de sempre |
| **Intervalo** | depois de cada ataque normal dele, o próximo vem em: próximo é PATADA → `on4_s + stand_s` (0,6 + 1,0); próximo é arranhão → `recover_s` (1,6) se o atual foi patada, senão `scratch_gap_s` (1,2). **Vezes o fator de lentidão que o laço já aplica** (Canela: `1 + slow_per_mark × marcas`); o pano empurra o ataque dele como sempre |
| **Desceu (janela)** | `t` em `(T, T + open_s]` (1,0 s depois de cada patada, acertando ou não): **seus golpes** (normais e contragolpes) saem × `open_mult` (1,5) |
| **De 4** | fora do aviso e da janela: seus golpes normais (×1). "GUARDA BAIXA" (`fight_urso_guard`) é só rótulo de postura, não reduz dano (D1) |
| **Contragolpe dele** | não existe (N5): quando ele esquiva, não agenda contra-ataque |
| **Guarda de round, `life0`, travas** | as de sempre |

**Linha do tempo de uma luta** (ele ataca primeiro, sem controle):
`0,9 levanta · 1,9 PATADA · 1,9–2,9 aberto · 3,5 arranhão · 4,7 arranhão · 5,3 levanta · 6,3 PATADA · 7,9 · 9,1 · 9,7 levanta · 10,7 PATADA · 12,3 ·
13,5 · 14,1 levanta · 15,1 PATADA`. Ciclo de 4,4 s: 3 ataques (0,68 por s, contra 0,56 de um adversário comum); **4 patadas avisadas** em 16 s.

### 3.3 Fórmulas
```
dano_patada   = dano_dele × paw_mult × (1 + (crit_mult − 1) × (1 − crit_guard_sua_tática)) × taken_sua × variação
esquiva_patada = min(dodge_cap, esquiva_sua_de_sempre + paw_dodge_add × dodge_mult_sua_tática)
dano_arranhão = dano_dele × scratch_mult × (crítico de sempre)
seu_golpe     = de sempre × (open_mult na janela | 1 fora dela)
próximo_dele  = t + (on4_s + stand_s | recover_s | scratch_gap_s) × fator_de_lentidão_do_laço
patada vale   ⇔ livre(T) ∧ livre_desde ≤ T − stand_s
```
`livre` por laço: Mão rápida, Contragolpista, Canela = sempre; Finalização = antes do 1º acerto seu com a pegada ≥ `ground_at_grip` (a queda
visual da 7a1; depois disso a luta é no chão até o fim); Por cima = `not chao` (`livre_desde` = hora em que ele levantou); Clinch = `not preso`
(`livre_desde` = `preso_ate`); O LENÇOL = `not coberto` (`livre_desde` = fim da cobertura).

### 3.4 Travas (o pelo grosso)
| Seu jeito | Trava | Leitura |
|---|---|---|
| Mão rápida (`fast_hands`) | `ko_per_streak` 0,3, `ko_cap` 0,3 | o embalo não derruba: o golpe leve não passa do pelo |
| Canela (`shin`) | `mark_per_kick` 0,5, `mark_cap` 0,5 | a canela não marca: a perna enche na metade do ritmo |
| Contragolpista, Finalização, Por cima, Clinch | livres | Por cima e Clinch livres (o Visitante já trava os dois); Finalização fica para o ciborgue (10d2) |
Regra do plano B (9a, sem mudança): Mão rápida e Canela abrem plano B contra ele **se** a 2ª arte não for travada e for melhor (Boxe ↔ Canela
são travados os dois: entre si não há plano B). Sinal da trava: `opp_block` de sempre (texto do Roteirista).

### 3.5 A lição é a tática (por que cada uma)
| Tática | Contra a patada | Na janela |
|---|---|---|
| **Defensivo** | **aguenta**: `crit_guard 1` tira o crítico da patada (×1,5 em vez de ×3) e `taken 0,85` | bate pouco (0,85) |
| **Contra-ataque** | **esquiva**: `dodge_mult 2` dobra o bônus da patada (+0,30) e a esquiva vira contragolpe 0,5 s depois, **dentro da janela** (×1,5) | o contragolpe cai aberto |
| **Agressivo** | **troca**: leva a patada cheia (×3 × 1,25) | bate forte (1,35), e na janela ×1,5 |
Sem finta: o aviso nunca mente (N3). A prévia mostra a melhor tática pelo número de sempre.

### 3.6 Luta clara (régua do dono)
| Pergunta do QA | Resposta do design |
|---|---|
| Dá para dizer o que ele vai fazer 1 s antes? | **Sim, sempre**: só existe 1 golpe pesado e ele vem 1,0 s depois de ele levantar. De 4 ele só arranha. Em pé ele só dá a patada |
| O sinal aparece em quase toda luta? | ele **abre a luta levantando** (0,9 s ou 1,8 s): ver §8.3 |
| A patada vem sem aviso? | nunca (N3, testado em 100% das patadas dos casos) |
| Quando ele está fraco? | 1 s depois de cada patada (desce aberto). Números grandes |
| O que muda para cada arte | só o tamanho dos números e as travas; a coreografia é a mesma |

### 3.7 Casos de borda
| Caso | Regra |
|---|---|
| Derrubado no meio do aviso (Por cima) | a patada vira arranhão de baixo (`bottom_damage_mult` vale); a tentativa de levantar dele acontece nesse ataque, como sempre |
| Preso no clinch no meio do aviso | arranhão preso (`clinch_taken_mult` vale) |
| Coberto pelo pano no meio do aviso | ele não ataca coberto; o ataque sai no fim da cobertura como arranhão. Visual: o pano cai em cima dele em pé |
| Finalização | depois do 1º acerto seu com a pegada na metade, a luta é no chão: ele só arranha por baixo até o fim |
| Canela (perna marcada) | o intervalo dele fica mais longo (o "de 4" estica); o aviso é sempre 1,0 s |
| K.O. dele no meio do aviso | ele cai; a patada não sai. K.O. e derrota à vista, como sempre |
| Golpe seu e patada no mesmo instante | o seu sai antes (regra de empate de sempre) e **não** está na janela (a janela começa depois da patada) |

## 4. Prévia e motivo da derrota
- **Prévia:** a chance é a de sempre (200 sementes, já com o roteiro e as travas). Linha da passiva: `opp_passive_adv_urso_*` (Roteirista). Com
  Mão rápida/Canela: "ELE TRAVA: {jeito}" e, se o plano B entra, "PLANO B: {nome}" (já existe).
- **Motivo da derrota** (`nota_adversario` para `adv_urso`, a 1ª que valer):
  1. `fur`: seu jeito principal é travado por ele e a luta foi **sem** plano B → `reason_opp_adv_urso_fur`;
  2. `paw`: as patadas fizeram **≥ 50%** do dano que você levou → `reason_opp_adv_urso_paw`;
  3. `down`: houve ≥ 1 patada e **nenhum** golpe seu entrou na janela → `reason_opp_adv_urso_down`;
  4. `claws`: o resto → `reason_opp_adv_urso_claws`.
  Dicas: `tip_opp_adv_urso` (lista de 2).

## 5. Ritmo, prêmio e templo
| Item | Valor | Por quê |
|---|---|---|
| Data | chegada ao templo + **14 dias** (7 min) | o robô chega com ~0,5T e vai a ~3T no templo (×16 da 9c1); em 7 min fica perto do urso |
| Força do urso | 3,7T / 1,4T / 3,7T | 1ª data no templo: chance mediana 54–78% (§8.1). Abaixo de 3,4T vira passeio (82–98%); 4,0T fica 36–65% |
| Prêmio | **$ 800.000 + 1.300 de fama** | um degrau acima do Bento (600k/1.200). O dinheiro só serve à LOJA e à próxima campanha: não acelera nada antes do urso |
| Troféu | `urso_claw` (comum na vitória; raro com o desafio) | só visual; derivado do save |
| Marco | `secret_bear_won` (menu/escola: `secret_urso_menu_mark`) | 1ª vitória da linhagem |
| Templo depois da luta | igual à 9c1 (geradores SUBIDORES, compras); o urso não muda nada nisso | medido: 1º gerador 0:10–0:20 (mediana), maior intervalo sem compra p90 3:18–4:06 |

### 5.1 Desafio raro (`secret_urso_ch`, "VENÇA O URSO SEM SAIR DA GUARDA")
`challenge {type "tactic_win", tactic "defensive"}`: vencer com a tática Defensiva escolhida na prévia. A prévia mostra a chance do desafio = chance da
Defensiva. Medido no vetor mediano: Defensiva 28–38% em ×0,85 e 80–91% em ×1,0. É a lição do urso (aguentar a patada sem crítico), mas fica fácil
para quem chega forte (D3).

## 6. Vinheta do banco (só apresentação)
`moment` do urso (`bench_break`), storyboard `cenas-curtas.md` §3b: **completa ≤ 5 s** (4,5 s) só na 1ª luta da linhagem contra ele; depois
**curta ≤ 1,5 s** (1,2 s: já sentado nos destroços, levanta no sino). Pulável. "1ª vez" = a ficha do urso sem nenhuma luta
(`permanent.secret.opp_sec_urso.won + lost == 0`). Não muda evento, sorteio, dano, chance nem prévia (critério 7; o teste roda a mesma semente com
e sem a vinheta). Os destroços ficam no chão durante a luta (Arte). Letreiro: `secret_urso_entrance_anon` (1ª vez) / `secret_urso_entrance`.

## 7. O urso no templo (só visual)
| Regra | Detalhe |
|---|---|
| Quando | **depois da 1ª vitória da linhagem** sobre o urso: aparece na volta à sala depois da luta e em toda chegada ao templo das campanhas seguintes (critério 14; D3) |
| Onde | ponto `temple_bear_partner_spot` do manifest, num canto **longe** do saco, dos botões, do HUD, do caixote e do Osmar; não pega clique (só hover `temple_obj_urso_hover`) |
| O que faz | treina em loop (segurando o tronco, E9) e **reage ao crítico** do clique (1 gesto curto). Nada mais |
| Números | **nenhum**: não muda produção, clique, luta nem save além do registro de vitória que já existe. `foto.gd` com e sem ele idêntica |
| Dado | `opponents[0].temple_partner` (spot, idle, reação, hover) |

## 8. Medições (Python do Blender, `-I`; urso final; tudo com O LENÇOL)
Comandos: `fase10d1_sim.py carreira ritmo` (10 jogadores × 18 campanhas × 6 combinações, 4/s), `luta honesta exportar`, `teto`; calibração da
1ª data por `scratchpad/calib.py` (não faz parte do repositório: repete `luta` no vetor de cada estadia).

### 8.1 Chegada e 1ª data (critérios 2, 16)
| Combinação | 1ª chegada ao templo (campanha, med) | chance na 1ª data (med; p25) | visitas ao templo até vencer (med; máx) | campanhas da 1ª chegada à vitória (med) | tempo total até o urso (med) | min no templo até a luta |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 11 | 57%; 41% | 1; 2 | 0 | 398:48 | 5,6 |
| Boxe Contragolpista | 12 | 78%; 34% | 1; 3 | 0 | 397:14 | 7,9 |
| JJ Finalização | 13 | 66%; 63% | 1; 2 | 0 | 418:28 | 6,8 |
| JJ Por cima | 11 | 78%; 62% | 1; 2 | 0 | 360:55 | 5,9 |
| MT Canela | 12 | 62%; 4% | 1; 2 | 0 | 364:41 | 5,6 |
| MT Clinch | 10 | 54%; 44% | 1; 3 | 1 | 338:07 | 5,0 |
- Data aparece na chegada: 0 dias (no `mudar()`). Vitória real nas lutas do urso: 87–91%; "passou" (VERMELHO no dia): 0–3 por combinação.
- Tempo total até o urso: 338–418 min → **diferença 24%** (meta ≤ 28%).
- Três jogadores (Fin, Canela, Clinch, 1 cada) chegaram ao templo só na última campanha simulada e não tiveram 2ª visita: não é "nunca".
- **Nenhuma combinação passa de 3 visitas**; mediana 1 (a maioria vence na 1ª data).

### 8.2 Táticas (vetor mediano das lutas do urso, 200 sementes)
| Combinação | ×0,85: Agr / Def / Con (melhor − pior) | ×1,00: Agr / Def / Con (melhor − pior) |
|---|---|---|
| Boxe Mão rápida | 22 / 28 / **46** (24) | 66 / **91** / 82 (25) |
| Boxe Contragolpista | 26 / 54 / **63** (38) | 60 / 89 / **90** (31) |
| JJ Finalização | 5 / 36 / **46** (42) | 80 / **89** / 76 (14) |
| JJ Por cima | **50** / 38 / 43 (12) | 74 / **80** / 64 (16) |
| MT Canela | 10 / 28 / **49** (40) | 42 / **88** / 84 (46) |
| MT Clinch | 12 / **32** / 28 (20) | 22 / **82** / 68 (59) |
- **Uma tática ≥ 50% em toda combinação** no vetor mediano (×1,0: 80–91%). Em ×0,85 (o jogador da 1ª data fraca) a melhor fica 32–63%.
- **Melhor − pior ≥ 15:** sim em 10 de 12 pontos; **Por cima ×0,85 (12) e Finalização ×1,0 (14) ficam perto**. Por cima: ele passa a luta no chão
  e 1,6 patada por luta vira arranhão, então a tática pesa menos. Testei "em pé ninguém derruba" (Por cima 2 pontos de diferença e −24 de
  chance): pior, descartado (a alavanca fica no simulador, `SIM_10D_FIRME=1`). Ver D4.
- A melhor tática muda com a força: Contra-ataque vence fraco (a esquiva da patada vira contragolpe na janela); Defensiva vence forte (aguenta).
- Guarda de 4 (×0,8, D1): mesmas separações (Mão 19–26, Por cima 10–11, Clinch 26–62); descartada.

### 8.3 Luta clara (critério 15)
| Medida | Resultado |
|---|---|
| Sinal (EM PÉ aparece antes do fim) | **100%** das lutas, todas as combinações (ele levanta aos 0,9/1,8 s) |
| EM PÉ ≥ 0,8 s antes da patada | **100% das patadas** (é sempre 1,0 s, por construção; conferido nos 100 casos) |
| Patada de 4 | **0** (patada sem aviso vira arranhão: 30 dos 100 casos têm patada perdida) |
| Patadas por luta | 1,0–2,1; perdidas 0 (Mão, Contra, Canela), 0,4–0,7 (Clinch), 1,2–1,6 (Por cima), 1,8–2,5 (Finalização) |
| Tela | 8,0–19,0 s (mediana 9,1–18,3) |

### 8.4 2ª arte e plano B (critério 18)
Só Mão rápida e Canela abrem plano B. Canela → JJ (×0,6) chega a 70–99,5% e o LENÇOL a 100% (×1,0): o plano B é o caminho natural do Muay Thai
contra o pelo. Fatia de cada 2ª arte na escolha do robô: JJ 23%, Boxe 17%, **O LENÇOL 37%**, Muay Thai 23% (meta: nenhuma > 50%).

### 8.5 Prévia honesta (critério 8)
180 pontos (6 combinações × 5 forças × 3 táticas × sem/com LENÇOL), prévia 200 × real 1.000 com sementes novas: **média 1,6 pontos; pior 6,6**
(JJ Finalização ×0,85 Defensiva: 33,5% × 40,1%). O pior é o ruído de 200 sementes (±3,5 de desvio), o mesmo caso da 10b/10c2; o motor da prévia
é o mesmo da luta. A guarda de round e as travas entram nas duas.

### 8.6 Teto (critério 17)
Teto de sempre (força, sem calendário, árvore/hall/CENTRO cheios; 8 jogadores; Boxe Mão rápida, JJ Por cima, MT Clinch; com O LENÇOL):
**pior trecho 9,5%** (MT Clinch, CENTRO vazio, tudo no máximo + LENÇOL, Estaca) — meta ≤ 10%. A tabela vai até o campeão nacional (15 trechos):
o teto não chega à liga mundial nem ao urso. O urso tem data fixa, e nada desta fase dá bônus antes dele, então ele não muda o teto. Medir o
urso no teto pediria levar o robô de força até o templo: fica para o QA, se o Diretor quiser.

### 8.7 Nada muda antes
Por construção: o urso é o último da escada e só existe depois do Bento; a vinheta e o urso no templo não têm número. Não medido em
carreira (`SIM_10D_ON=0` contra `=1` fica para o QA conferir com `foto.gd`).

## 9. Save (continua v13; só opcionais)
| Campo | O que é |
|---|---|
| `permanent.secret` | `{opp_sec_urso: {won, lost, first_win_campaign}}` (só gravado depois da 1ª luta). "Urso no templo" = `won ≥ 1` (derivado) |
| marcos | `secret_invite_seen` (fala do convite), `secret_bear_won` (1ª vitória; marco da escola/menu) |
| `career.fight` | a luta do urso é luta da escada: grava como sempre; o resultado ganha `bear` (opcional, §10) |
- O degrau **não** é salvo (é `indice_escada`). Save com `won ≥ 1` sem `world_belts ≥ 1`: descartado com aviso (como o `temple_reached`).
- `foto.gd` apaga `permanent.secret` e os marcos novos.

## 10. Contrato de dados e API (Programador)
### 10.1 `data/league_secret.json` (gravado; valores do Designer)
`{id "secret", after "opp_mun_champ", location "temple", fight_arena "arena_secreta", invite {...}, opponents [urso]}`. O urso tem os campos de
sempre de adversário de liga + `passive {id "adv_urso", locks {...}, bear {...}}`, `moment`, `temple_partner`, ids de texto. Os textos do JSON
são **ids provisórios** do Roteirista; o Programador liga ao `ui_texts.json`.

### 10.2 `passive.bear` (todos obrigatórios; inválido = urso sem roteiro, com aviso)
| Campo | Valor | Faixa aceita |
|---|---|---|
| `order` | `["paw", "scratch", "scratch"]` | lista de `paw`/`scratch`, 1–6, com ≥ 1 `paw` |
| `stand_s` | 1,0 | 0,8–2,0 (critério 15: ≥ 0,8) |
| `on4_s` | 0,6 | 0–3 |
| `recover_s` | 1,6 | ≥ `open_s` |
| `scratch_gap_s` | 1,2 | 0,5–3 |
| `paw_mult` | 1,5 | 0–5 |
| `paw_crit` | true | bool |
| `paw_dodge_add` | 0,15 | 0–1 |
| `scratch_mult` | 0,5 | 0–2 |
| `open_s` | 1,0 | 0–3 |
| `open_mult` | 1,5 | 1–3 |

### 10.3 Motor (`scripts/luta.gd`)
- `preparar()`: com `pv.bear`, `cen.bear = pv.bear`.
- **Nos 7 laços** (base, arte, shin, contra, cima, clinch, sheet), o mesmo gancho em 4 pontos (o simulador faz exatamente isso por texto, ver
  `_remendo_urso`): (1) início: `prox[1] += stand_s`; estado `{k, cur, paws[], livre_desde, chao_jj}`; (2) depois de agendar o próximo ataque
  normal dele: decide `cur` (paw/lost/scratch) e reagenda `prox[1] = t + intervalo × (prox_novo − t) / attack_interval`; (3) ao ler os números
  do golpe: patada/arranhão (dele) ou janela/em pé/guarda (seu); (4) acerto seu que entra: na Finalização, marca o chão (`_pegada(t, t_cheia) >=
  ground_at_grip`). Contragolpe dele: não agenda.
- Sem `bear`: nada muda (lutas idênticas; o teste confere com 3 adversários).
- **Resultado** (só contra o urso): `bear {moves [[t, "paw"|"scratch"|"lost"]], paws [t], stands [[t_ini, t_patada]], open_hits,
  paw_damage, scratch_damage}`; evento ganha `bear_move` (dele) ou `posture` (`open|stand|on4|held`, seu: só visual, para a UI). `nota_adversario` com a regra do §4.
- **Prévia/HUD** (`liga_*`): `opp_passive` com `id adv_urso`, `stand_s`, `open_s` (para a UI), textos do Roteirista.

### 10.4 Estado (módulo novo `scripts/estado/torneio_secreto.gd`, `gs._secreto`)
`existe()`, `aberto()` (liga `secret` aberta = Bento vencido nesta campanha), `convite_visivel()`, `ao_mudar_para(local)`, `ao_carregar()`,
`tick_fala()`, `ao_vencer(opp)` (ficha, marco, troféu), `urso_no_templo()` (`{spot, idle, react, hover}` ou `{}`), `validar_permanente`.
Repasses de 1 linha no `game_state.gd` e seção nova no `docs/codigo/mapa.md`.

## 11. Casos de teste (`tests/data/fase10d1_casos.json`)
100 lutas exatas (as 6 combinações × as 3 táticas × forças ×0,7–1,3, + plano B/LENÇOL), cada uma com `player`, `opponent`, `tactic`, `passive`,
`bear`, `life0`, os `draws` (os 4 sorteios por ataque de sempre, gravados), e o esperado: `win`, `ko`, `t_ko`, `t_end`, `pct_player`,
`pct_opponent`, `vmax`, `finish`, **`bear_moves`** (`[t, paw|scratch|lost]`), **`paws`**, `events`. Fins: dano 82, K.O. 1, contragolpe K.O. 1,
pontos 7, finalização 2, chão 4, joelhada 3; **30 com patada perdida**. O cabeçalho traz `bear`, `locks` e `combat` usados.
| Teste | O que confere |
|---|---|
| T1 | os 100 casos batem (eventos, `bear_moves`, fim) com tolerância 1e-6 |
| T2 | em todos: cada `paw` tem o urso livre e em pé desde `t − 1,0`; nenhum `paw` dentro de chão/clinch/pano |
| T3 | sem `bear` (3 adversários antigos, mesmas sementes): luta idêntica à de antes |
| T4 | escada: depois do Bento, no complexo = "move"; `mudar()` → `fight_day` = hoje + 14; vencer → "end" (índice 19) |
| T5 | save antigo no templo com `fight_day −1` → data nova; save no complexo antes do Bento → nada muda |
| T6 | perder para o urso → fim de campanha (`defeat`), motivo do §4 |
| T7 | convite: visível só no templo com o urso pela frente; fala 1 vez na linhagem (`secret_invite_seen`) |
| T8 | urso no templo: só com `won ≥ 1`; `foto.gd` igual com e sem ele |
| T9 | vinheta: mesma semente com e sem → mesmo resultado; completa só na 1ª luta |
| T10 | `passive.bear` inválido (sem `paw`, `stand_s` < 0,8) → aviso e urso sem roteiro |

## 12. UI/UX (com a skill `alinhamento-ui`)
| Tela | O quê |
|---|---|
| Templo | envelope na mala (hover + papel de 6 linhas); urso no canto depois da 1ª vitória (não cobre botão, saco nem texto) |
| HUD | "PRÓXIMA LUTA SECRETA: {d} DIAS" |
| Prévia | cartão da passiva dele (PATA E PELO) + travas; plano B se entrar |
| Luta | urso de 4 (idle baixo), **levanta** (`stand_s`), PATADA (golpe pesado + número de crítico), desce (janela: números grandes), arranhão (rápido). Avisos `fight_urso_stand`/`paw`/`claw` seguem a régua de avisos (nunca 2 a menos de 1,2 s; EM PÉ! sempre ganha) |
| Vinheta | banco quebra (completa/curta, pulável) |
| Arte (amostra `tools/art/make_amostra_fase10d_urso.gd`) | quadro 176×144, pivô (95,138); de 4 = 62 px, **em pé = 126 px** (o dobro: o aviso lê na hora), patada 106 px, arranhão 68 px. O "em pé" dura exatamente `stand_s` (1,0 s) antes do quadro da patada; a patada perdida mostra o urso voltando para baixo e arranhando |
| Arena | id `arena_secreta`, ainda à escolha do dono; o design não depende dela |
| `ui_audit` | templo com/sem envelope e com/sem urso; prévia do urso com e sem plano B; luta: de 4, em pé, patada, janela, arranhão |

## 13. Para o dono decidir
| # | Pergunta | Recomendação |
|---|---|---|
| D1 | De 4 ele se guarda (seus golpes ×0,8)? | **Não**: medido, não melhora a lição e põe mais uma regra. "GUARDA BAIXA" fica só como rótulo de postura (o Roteirista já marcou como opcional) |
| D2 | O envelope some depois da vitória? | Sim: some com o urso vencido nesta campanha e volta na próxima chegada ao templo (o urso fica na escada de toda campanha) |
| D3 | Desafio raro = vencer na Defensiva | É a lição do urso, mas a Defensiva é a melhor tática em 4 de 6 no vetor forte (80–91%). Alternativa mais difícil: "vença sem levar nenhuma patada" (pedia mais uma medição) |
| D4 | Por cima/Finalização com táticas menos separadas (12 e 14 pontos) | Aceitar: no chão a patada some, então a tática pesa menos. É coerente com a regra (derrubou = sem patada) |
| D5 | Finalização: depois da queda, só arranhão até o fim | Sim (é a queda visual da 7a1); a JJ ganha a resposta "leve para o chão" |
| D6 | O roteiro (`order`, aviso, janela) serve para a 10d2? | Sim: o ciborgue pode usar o mesmo formato com outra ordem e outros números, sem código novo |
| D7 | Urso no templo aparece já na volta da vitória | Sim (a recompensa vista na hora) |

## 14. Resumo
- O torneio secreto é a 5ª liga da escada (`data/league_secret.json`): depois do Bento o jogo pede SUBA PARA O TEMPLO, e lá o envelope na mala do
  Osmar dá a data (14 dias, 7 min).
- ARMANDO PARDO (3,7T/1,4T/3,7T, $800k + 1.300 de fama) segue um roteiro fixo: levanta 1 s, PATADA (×1,5, crítico, fácil de esquivar), arranha
  2× (×0,5), desce aberto 1 s (seus golpes ×1,5). Patada nunca sem aviso.
- PATA E PELO trava Mão rápida (0,3) e Canela (0,5); Defensiva aguenta, Contra-ataque esquiva e pune, Agressivo troca.
- Medido: chance na 1ª data 54–78%; vence na 1ª visita (mediana), no máximo 3; tempo até o urso 338–418 min (24%); sinal 100%; tela 8–19 s;
  prévia média 1,6 (pior 6,6); 2ª arte mais escolhida 37%.
