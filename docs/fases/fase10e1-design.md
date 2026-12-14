# Fase 10e1 — Torneio secreto: O MESTRE E A SOMBRA, "O Vigia" (design)

Designer de Jogo, 2026-12-14. Worktree `fase-10e`. Base: `fase10e-escopo.md` (§3.1, E2/E6 aprovadas, D1–D4 do dono; critérios 1–15),
`fase10e1-medicao.md` (espaço do mestre), `fase10d2-design.md` (molde do documento e do formato `passive.bear`), registro da folha
`tools/art/fase10e1_mestre_sprites.json` (quadro 220x156, pivô (100,146), virado para a esquerda; a sombra é camada própria, mesmo pivô).
Simulador: **`tools/sim/fase10e1_sim.py`** (em cima do `fase10e_medicao.py` → `fase10d2_sim.py`; só acrescenta).
Casos exatos: **`tests/data/fase10e1_casos.json`** (100). Dados: o 3º adversário de **`data/league_secret.json`** (valores fechados no
§10.1; **não gravado por mim**: `data/` é do Programador).
**Arte aprovada pelo dono: O VIGIA** (vigia noturno de galpão, quepe azul, jaqueta cáqui, lanterna no cinto; sombra lilás pontilhada).

---

## 0. Em uma frase
O 3º inscrito é **O VIGIA**: 40 anos de ronda noturna treinando contra a própria sombra, até ela aprender. Ele luta em **forte, jab, forte,
jab**. Todo **golpe forte** vem duas vezes: **a lanterna do cinto acende e a sombra se levanta do chão atrás dele; ele bate; 0,5 s depois a
sombra repete o mesmo golpe** (o **ECO**). Quando a sombra volta a deitar, ele fecha os olhos por meio segundo: **é a hora de bater** (seus
números em dourado, ×2,5). O jab não acende nada e não tem eco. Não se monta nem se agarra em dois: ele trava **Por cima** e **Clinch**.

## 1. Decisões
| # | Decisão | Fica assim |
|---|---|---|
| E2, E6 | escopo | aprovadas: O Mestre e a Sombra; trava Por cima + Clinch |
| D4 | o eco | **só no golpe forte**, o mesmo tempo em todo estado: lanterna em 0; golpe em 0,3 s; eco em 0,8 s; janela de 0,8 a 1,3 s. O jab não tem eco nem lanterna |
| D1, D2 | ritmo | o mestre deve custar **0 idas a mais** que a PRENSA na mediana: o título da 10e2 tem de caber em ≤ 4 idas e ≤ 6 campanhas (contando a da 1ª chegada) |
| **M1** | Formato | **o mesmo `passive.bear`** da 10d1/10d2, com `heavy: "echo"` e 5 campos novos (`lead_s`, `echo_s`, `echo_mult`, `echo_crit`, `echo_dodge_add`). O motor ganha o modo "echo" no `RoteiroUrso` (~40 linhas); **nenhum laço da luta muda** |
| **M2** | O eco é golpe de verdade | com os 4 sorteios de sempre (esquiva, crítico, variação, arte), dano e esquiva. **Sempre sai** depois de um forte: forte esquivado ou não, em pé, no chão ou no clinch. A sombra só repete: nunca golpe diferente, nunca sem forte, nunca anda sozinha |
| **M3** | Tempo fixo | `lead_s` 0,3 e `echo_s` 0,5 **não andam** com a lentidão da Canela (a perna marcada atrasa **ele**, não a sombra). Só o pano pode empurrar o eco (coberto, ninguém ataca): aí a sombra espera de pé e o aviso fica **mais longo**, nunca mais curto |
| **M4** | Ordem curta | `order = [paw, scratch]`: **forte, jab, forte, jab**. Uma regra e um ritmo: a lanterna acende a cada 2,5 s |
| **M5** | Nunca sob o letreiro | a **lanterna** não acende se a sequência inteira (lanterna → fim da janela, 1,3 s) encostaria no letreiro do round, nem antes de 0,35 s; e o forte só sai se o eco couber no tempo. Senão: **um jab a mais** (a ordem não anda) e tenta de novo |
| **M6** | Ele não contragolpeia | como o urso e a PRENSA: nada sai de surpresa |
| **M7** | Ele quase não esquiva | agilidade baixa (3T, menos que a PRENSA): **quem trabalha é a sombra**. A força dele é o eco, não a esquiva |
| **M8** | A tática do mestre | **Contra-ataque** é a melhor em 11 de 12 pontos: esquivar o eco e o contragolpe cai **dentro** da janela (0,5 s depois). Cada chefe do torneio ensina uma tática: urso = Defensivo (aguenta a patada), PRENSA = Agressivo (bate na trava), mestre = Contra-ataque (esquiva a sombra e responde) |

## 2. Onde e quando: o 3º degrau
| Peça | Regra |
|---|---|
| **Escada** | o mestre é o **índice 20** (3º da liga `secret`, `location temple`, arena `arena_hangar`); **21 = escada completa** (CAMPANHA COMPLETA). Zera com `indice_escada`, como os outros |
| **Data** | vencer a PRENSA → `fight_day` = hoje + **`prep_days` 6** (3 min de templo). HUD de sempre (`secret_next`) |
| **Perder** | derrota de liga (fim de carreira, Legado com `defeat_share`, motivo §4). APOSENTAR antes da data vale |
| **Como chega** | pela **janela de vitória da PRENSA** (a linha `secret_mestre_next_line`, no molde de `secret_cib_next_line`: "PRÓXIMO INSCRITO… DIA {n}") e pelo calendário. Sem objeto novo, sem envelope |
| **Nome anônimo** | até a 1ª vitória da linhagem: `secret_mestre_anon` (`NomeAdv`, como os outros) |
| **Fecho da escada** | regra geral nova: a `close_line` só aparece se o adversário vencido é o **último da liga**. A PRENSA deixa de mostrar o fecho da 10d (não é mais a última); o mestre ganha `close_line: "secret_10e1_close_line"`. Na 10e2 a mesma regra cala a do mestre. Nada anuncia o dono do torneio |
| **Save antigo** | save no templo com a escada da 10d2 completa (`indice_escada = 20`, `fight_day = -1`): com o 3º no arquivo, o índice 20 vira o mestre e a regra da 5.3 põe a data em hoje + 6. Antes da PRENSA vencida: nada muda |
| **Nada muda antes** | o mestre é o último da escada e só existe depois da PRENSA: `foto.gd` de campanha sem templo idêntica à main (critério 1) |

**Código que supõe 2 adversários** (o Programador generaliza; nenhuma regra nova): `torneio_secreto.gd` `e_ciborgue` (= `heavy "jam"`) → acrescentar
`e_mestre` (= `heavy "echo"`); `ficha`, `trofeus` (devolve os 3), `ao_vencer` (marco `secret_master_won`), `desafio_cumprido` (`no_heavy`),
`extras_luta` (`mestre` para a tela), `info_luta`; `luta.gd nota_adversario` (ramo `echo` → `_nota_mestre`, §4); `ajustar_previa` (bloco `bear`
com `heavy "echo"`); fecho pela regra do "último da liga".

## 3. O VIGIA: A SOMBRA REPETE (nome provisório da passiva; Roteirista)

### 3.1 Ficha
| Campo | Valor | Nota |
|---|---|---|
| `id` | `opp_sec_mestre` | liga `secret`, arena `arena_hangar` (ele entra **andando**, fazendo a ronda com a lanterna) |
| Textos | `secret_mestre_name`, `_nick`, `_anon`, `_ficha`, `_entrance`, `_entrance_anon` | Roteirista (§11) |
| `profile` | `EQUILIBRADO` | |
| Força / Agilidade / Resistência | **16T / 3T / 20T** | PRENSA 12T/4T/13T; soma ×1,34. Calibrado pela prévia no dia (§8.1), não pelo multiplicador: com o eco, ×1,8 da PRENSA era imbatível (medido) |
| `prep_days` | **6** | 3 min depois da PRENSA (medição §4.3) |
| `prize_money` / `prize_fame` | **1.250.000 / 1.800** | um degrau acima da PRENSA (1M / 1.500) |
| `belt` | não | prêmio = ficha, troféu, marco e o fecho da escada (§6) |
| `style` | `vigia` | folha `opp_sec_mestre_*` + camada `opp_sec_mestre_sombra_*` |

### 3.2 O roteiro (dados: `passive.bear` com `heavy: "echo"`)
O laço da luta é o de cada arte (os 7 de hoje), com os **4 sorteios por ataque de sempre** em cada golpe dele, **inclusive o eco**. O roteiro
só decide **quando** ele ataca e **quanto** vale cada golpe.

| Regra | Detalhe |
|---|---|
| **Ordem** | `order = [paw, scratch]`, com `heavy: "echo"`: `paw` = **GOLPE FORTE** (com lanterna e eco), `scratch` = **JAB** |
| **1º ataque** | no horário de sempre (0,9 s ou 1,8 s). **Sem subida.** O 1º da ordem é o forte. Com a agilidade dele (3T) quase todo jogador ataca antes: **1º forte aos 1,8 s, lanterna aos 1,5 s** (medido: 100% das lutas no vetor mediano) |
| **Lanterna** | só tela: acende em `L = T − lead_s` (**0,3 s antes do forte**), junto com a sombra se levantando. É o sinal |
| **GOLPE FORTE** (`paw`) | em `T`: golpe dele, dano × `paw_mult` **0,8**, crítico e esquiva de sempre |
| **ECO** | em `E = T + echo_s` (**0,5 s**, fixo): golpe da sombra, **sorteios próprios**, dano × `echo_mult` **1,0**, **crítico garantido** (`echo_crit`; a Defensiva segura pelo `crit_guard`), sua esquiva + `echo_dodge_add` **0,15** × `dodge_mult` da sua tática (Contra-ataque: +0,30), teto `dodge_cap` |
| **Janela (olhos fechados)** | `t ∈ (E, E + open_s]`, `open_s` **0,5 s**: seus golpes (normais e contragolpes) × `open_mult` **2,5**. Esquivou o eco → o contragolpe sai em `E + 0,5` = **dentro** da janela |
| **JAB** (`scratch`) | dano × `scratch_mult` **0,4**, crítico e esquiva de sempre. **Sem lanterna, sem eco** |
| **Intervalos** | depois do eco → jab em `E + recover_s` **0,9** (0,4 s depois da janela); jab → forte em `on4_s` **1,1** (a lanterna acende 0,8 s depois do jab); `scratch_gap_s` **1,0** (só se a ordem tiver 2 jabs seguidos; hoje não usado). Os 3 × o fator de lentidão do laço; **`lead_s` e `echo_s` nunca** |
| **Letreiro do round e fim** | `quiet` do mestre: a lanterna não acende em `(R − 1,3, R + 1,1)` (R = 5,33 e 10,67) nem antes de 0,35 s; e o forte só sai se `T + 0,5 ≤ 16`. Se cairia: **um jab no lugar** (a ordem não anda) e o forte tenta no próximo |
| **Estados** | forte e eco saem **em pé, no chão e no clinch** (`jam_free_only: false`, mesma regra da PRENSA). Coberto pelo pano ele não ataca; a vez dele sai quando o pano sai |
| **Contragolpe dele** | não existe (M6) |
| **Guarda de round, `life0`, travas** | as de sempre |

**Linha do tempo** (jogador ataca primeiro; ele ataca aos 1,8; sem Canela nem pano):
`1,5 lanterna · 1,8 FORTE · 2,3 ECO (janela 2,3–2,8) · 3,2 jab · 4,0 lanterna · 4,3 FORTE · 4,8 ECO (janela até 5,3; o 2º ROUND entra 5,33) · 5,7 jab ·
6,5 lanterna · 6,8 FORTE · 7,3 ECO · 8,2 jab · 9,0 lanterna · 9,3 FORTE · 9,8 ECO · 10,7 jab · 11,8 jab (a lanterna cairia no 3º ROUND) ·
12,6 lanterna · 12,9 FORTE · 13,4 ECO · 14,3 jab · 15,1 lanterna · 15,4 FORTE · 15,9 ECO`.
Com ele atacando aos 0,9 (jogador mais lento que ele): `0,6 lanterna · 0,9 FORTE · 1,4 ECO · 2,3 jab · 3,4 FORTE · 3,9 ECO · 4,8 jab · 5,9 jab (letreiro) ·
7,0 FORTE · 7,5 ECO · 8,4 jab · 9,5 FORTE · 10,0 ECO · 10,9 jab · 12,0 jab (letreiro) · 13,1 FORTE · 13,6 ECO · 14,5 jab · 15,6 jab (o eco não caberia)`.
**Uma lanterna a cada 2,5 s**, o 1º eco sempre até 2,3 s; entre elas, um jab. Duas leituras e nada mais.

### 3.3 Fórmulas
```
lanterna      = T − lead_s                                    (só tela)
forte         = dano_dele × paw_mult × (crítico de sempre) × taken_sua × variação          (esquiva de sempre)
eco (em T+echo_s) = dano_dele × echo_mult × (crítico garantido se echo_crit; crit_guard da sua tática) × taken_sua × variação
                esquiva = min(dodge_cap, esquiva_de_sempre + echo_dodge_add × dodge_mult_da_sua_tática)
jab           = dano_dele × scratch_mult × (crítico de sempre) × taken_sua × variação       (esquiva de sempre)
seu_golpe     = de sempre × (open_mult se t ∈ (E, E + open_s] | 1)
próximo_dele  = T + echo_s                       se acabou de dar o forte    (sem lentidão)
              = E + recover_s × f                se acabou de dar o eco
              = t + (on4_s se o próximo é o forte | scratch_gap_s) × f      se acabou de dar o jab
forte sai     ⇔ é a vez do forte ∧ (T − lead_s) fora das faixas ∧ T + echo_s ≤ time_limit   (senão: jab, a ordem não anda)
```
`f` = fator de lentidão que o laço já aplica (Canela: 1 + `slow_per_mark` × marcas). Faixas: as de sempre, `(−∞, fight_sign_end_s + after_s)` e
`(R − text_s, R + sign_s + after_s)` para cada letreiro de round R, com `text_s` 1,3, `sign_s` 0,9, `after_s` 0,2 (o `text_s` aqui é o comprimento
da sequência lanterna → fim da janela).

### 3.4 Travas (não se monta nem se agarra em dois)
| Seu jeito | Trava | Leitura |
|---|---|---|
| Por cima (`top_control`) | `td_base` 0,5, `td_cap` 0,5 | **a sombra segura as costas**: a queda entra pela metade |
| Clinch (`thai_clinch`) | `clinch_base` 0,5, `clinch_cap` 0,5 | **não dá para agarrar dois**: o clinch entra pela metade |
| Mão rápida, Contragolpista, Finalização, Canela | livres | o urso trava Mão rápida e Canela; a PRENSA, Finalização e Contragolpista |
- **Critério 20:** urso (Mão rápida, Canela) + PRENSA (Finalização, Contragolpista) + mestre (Por cima, Clinch): **cada um dos 6 jeitos travado por
  exatamente 1 lutador do torneio**.
- Plano B (9a, sem mudança): Por cima e Clinch abrem plano B contra ele se a 2ª arte for melhor. Sinal da trava: `opp_block` de sempre, com textos
  próprios (`block_texts`, §11). **Ressalva B1 da 10d2** (o aviso da trava quase não aparecia porque o EMPERROU! reservava a régua): aqui os avisos
  do mestre são só 3 por luta (§3.6), e sobra espaço para o aviso da trava.

### 3.5 A lição é a tática
| Tática | Contra o forte e o eco | Na janela |
|---|---|---|
| **Contra-ataque** | esquiva mais (×2) e o eco é mais esquivável (+0,30); **esquivou o eco → o contragolpe cai na janela ×2,5**. **A melhor em 11 de 12 pontos** | contragolpe + golpe normal |
| **Defensivo** | **aguenta**: o crítico garantido do eco não entra (`crit_guard`), leva ×0,85 | bate pouco (0,85) × 2,5. A 2ª na maioria; a melhor no JJ Finalização ×0,85 |
| **Agressivo** | leva o eco cheio e crítico (×1,25 × 2): **a pior** na maioria | bate forte (1,35) × 2,5, mas a janela é curta (0,5 s) |
Leitura para o jogador (prévia, Roteirista): **"LANTERNA ACESA: O GOLPE VEM DUAS VEZES. ESQUIVE A SOMBRA E RESPONDA."** É a escada das 3
táticas: o urso pedia aguentar; a PRENSA, bater na hora certa; o mestre, **esquivar e responder**.

### 3.6 Luta clara (régua do dono): como o jogador entende na 1ª luta
**Antes da 1ª luta (3 vezes a mesma imagem):**
1. **Prévia** (cartão da passiva): nome + linha (§3.5) + **tirinha de 3 quadros** feita com os sprites que já existem: (1) lanterna acesa e a
   sombra de pé atrás dele; (2) a sombra batendo (o eco); (3) a sombra deitada, ele de olhos fechados, com o rótulo **BATA** em dourado. Mais
   as travas ("ELE TRAVA: POR CIMA / CLINCH") e o plano B, como sempre.
2. **Vinheta completa** (só na 1ª luta, §7): a sombra cumprimenta antes dele e, antes do sino, ele **demonstra a regra**: lanterna, direto no
   ar, a sombra repete 0,5 s depois, deita, ele fecha os olhos. O jogador vê o eco **antes** de levar um.
3. **Luta**: aos 1,5 s a 1ª lanterna, com o 1º aviso de texto.

**Na luta:**
| Momento | O que o jogador vê e ouve |
|---|---|
| **Guarda** | `idle` (lanterna **apagada** = nada vem); a sombra deitada no chão (`sombra_idle`), lilás pontilhada |
| **Lanterna (L = T − 0,3)** | `heavy` quadro 0: a **lanterna do cinto acende** (som `mestre_lantern_on`, clique + zumbido); ao mesmo tempo a **sombra descola do chão** (`sombra_rise`, 0,4 s, som `mestre_shadow_rise`). Na **1ª lanterna de cada luta**: aviso `fight_mestre_shadow` (ex.: "A SOMBRA VAI REPETIR!") |
| **Forte (T)** | `heavy` quadro 3 (contato). Número de dano normal. A sombra fica de pé atrás dele (`sombra_hold`); ele volta à guarda com a lanterna acesa (`echo_wait`) |
| **Eco (E = T + 0,5)** | `sombra_echo` começa em E − 0,1; contato no quadro 1 em E, no **mesmo ponto** do golpe dele (`hit_point` da faixa). Som `mestre_echo_hit` (o mesmo golpe, abafado, com eco curto). Número do eco **em lilás** (a cor da sombra), crítico como sempre. Esquivou: o ESQUIVOU! de sempre |
| **Janela (E a E + 0,5)** | a sombra **deita** (`sombra_sink`, 0,5 s; som `mestre_shadow_land`, um "tum" baixo quando toca o chão); ele em `window`: **olhos fechados, lanterna apagada, guarda aberta**. **Seus números saem em dourado** (o mesmo dourado do urso aberto e da PRENSA). Aviso `fight_mestre_open` (ex.: "AGORA!") em **2 janelas por luta**: as 2 primeiras a partir da 2ª em que o aviso **termina antes do letreiro do round** (na 1ª janela o aviso da lanterna ainda está a menos de 1,2 s; com ele atacando aos 1,8, a 2ª janela, 4,8–5,3, encosta no 2º ROUND: o aviso vai para a 3ª e a 4ª, 7,3 e 9,8) |
| **Fecha (E + 0,5)** | volta ao `idle`, sombra deitada. 0,4 s depois, o jab |
| **Jab** | `jab` **com a lanterna apagada** e a sombra **parada no chão**. Nada sobe. É a prova de que só a lanterna avisa |
| **No chão (de costas)** | forte = `ground_punch` (lanterna acesa), eco = `sombra_echo_ground` (a sombra do corpo deitado se ergue e repete o soco para cima), **mesmos tempos** (o Artista acerta o eco para 0,8 s). Jab = `ground_jab` (lanterna apagada, pedido à Arte). Janela = `window_ground` (olhos fechados; pedido). Leva golpe: `ground_hit`. Desiste: `tap_out` |
| **Preso no clinch** | forte = `clinch_punch` + `sombra_echo_clinch`, mesmos tempos. Jab = `clinch_jab` (pedido). Janela = `window_clinch` (pedido). Leva golpe: `hit_clinch` |
| **Debaixo do pano** | se a lanterna cai com o pano em cima, **a luz da lanterna aparece através do pano** e a sombra sobe atrás dele normalmente: o sinal nunca some. Se o pano empurra o eco, a sombra **espera de pé** (`sombra_hold` em loop) e bate quando o pano sai |
| **Mudança de estado no meio** | forte em pé e eco no chão (ou o contrário): a sombra pula para o quadro "de pé" da faixa do estado novo e bate no tempo certo. O eco nunca some |
| **K.O. / derrota** | `ko` com o quepe voando e a lanterna apagando (`mestre_lantern_off`); a sombra **deita junto** e fica deitada. Derrota do jogador: o K.O. de sempre, a sombra deitada atrás dele (ele não comemora em cima de ninguém: `victory` aponta a lanterna para a sombra) |
| **Dá para dizer o que ele faz 1 s antes?** | **Sim**: lanterna apagada = jab ou nada; lanterna acesa = forte em 0,3 s **e** eco em 0,8 s; a sombra de pé = o eco ainda vem; a sombra deitada = bata |

**Régua de avisos** (a de sempre, `fase10d1-storyboard.md` §4: um aviso por vez; ≥ 1,2 s entre o fim de um e o começo do outro; nunca com letreiro):
- prioridade: `fight_mestre_shadow` (1ª lanterna) > `fight_mestre_open` (2 janelas) > trava (`opp_block`) > PLANO B!;
- `PLANO B!` sai na entrada e termina antes de 0,3 s (a 1ª lanterna é aos 1,5 s: cabe);
- **nada reserva a régua** além disso: fora desses 3 avisos (≈ 1,5 s, 7,3 s e 9,8 s) os avisos de trava saem livres (a ressalva B1 da 10d2 não
  se repete).

### 3.7 Casos de borda
| Caso | Regra |
|---|---|
| K.O. dele entre o forte e o eco | cai normal; o eco não sai (a luta acabou). K.O. sempre à vista |
| K.O. do jogador pelo forte | idem; a sombra deita junto |
| K.O. antes do 1º eco | só se o jogador derruba aos 2,05 s (Mão rápida muito mais forte). No vetor mediano: **0%** (§8.3). A **lanterna** (1,5 s) aparece em 100% |
| Seu golpe no mesmo instante do eco | sai antes e **não** está na janela (a janela é `(E, …]`); o contragolpe de um **forte** esquivado cai exatamente em E: fora |
| Seu contragolpe do eco esquivado | cai em E + 0,5 = **o último instante da janela**: dentro (×2,5) |
| Canela | atrasa o jab e o forte seguinte; **a lanterna, o forte e o eco mantêm 0,3 / 0,5 s** |
| Pano | o pano empurra o ataque dele (regra de sempre); se o eco for empurrado, o aviso fica maior que 0,8 s (nunca menor) |
| Clinch | o eco pode soltar o clinch (a regra de escape de sempre vale para todo ataque dele) |
| Fim do tempo | o forte nunca sai se o eco não cabe (`T + 0,5 > 16`): a lanterna nunca acende "à toa" |

## 4. Prévia e motivo da derrota
- **Prévia:** a chance de sempre (200 sementes, com o roteiro e as travas). Linha da passiva `opp_passive_adv_mestre_*` e a tirinha (§3.6). Com
  Por cima/Clinch: "ELE TRAVA: {jeito}" e, se entra, "PLANO B: {nome}". Bloco `bear` da prévia ganha `heavy "echo"`, `lead_s`, `echo_s`,
  `open_s`, `open_mult` para a UI.
- **Motivo da derrota** (`nota_adversario` → `_nota_mestre`, a 1ª que valer; textos `reason_opp_adv_mestre_*`, dica `tip_opp_adv_mestre`):
  1. `lock`: seu jeito é travado e a luta foi **sem** plano B (motor com trava ativa, como o `metal`);
  2. `window`: houve ≥ 1 eco e **nenhum** golpe seu caiu numa janela (`open_hits == 0`): "a sombra deitou e você não bateu";
  3. `echo`: os ecos fizeram **≥ 50% do dano** que ele te deu (`echo_damage ≥ 0,5 × (heavy + echo + jab)`): "a sombra bateu mais que ele";
  4. `shadow`: o resto.

## 5. Desafio raro (opcional): "NEM ELE NEM A SOMBRA"
`challenge {type "no_heavy", text "secret_mestre_ch"}`: **vencer com ≥ 1 eco na luta e sem que nenhum golpe forte te acerte: nem o dele nem o da
sombra** (esquivado não conta; defendido na guarda conta; o jab pode). Lido no resultado (`res.bear.echoes`, `heavy_hits`, `echo_hits`). Prêmio:
só o troféu raro. A prévia mostra a chance nas mesmas 200 sementes. Resultado no §8.4.
Medidos e descartados: "sem levar eco" (`no_echo`: Boxe e MT 63–66%, não é raro), "sem eco com ≥ 2 ecos" (instável: cai quando o jogador fica
mais forte, porque a luta acaba antes do 2º eco), "golpe final na janela" (`ko_open`, o da PRENSA: até 70% no JJ, porque o contragolpe do eco
cai na janela).

## 6. Prêmios e fecho (só visual e lore)
| Item | Regra |
|---|---|
| Dinheiro / fama | **$ 1.250.000 + 1.800** |
| Ficha no Dossiê | `permanent.secret.opp_sec_mestre {won, lost, first_win_campaign, challenge}` (formato dos outros); textos `secret_mestre_rap/headline/witness`, recorte `secret_mestre_clipping` |
| Troféu | `mestre_lantern` (comum: a lanterna do vigia; raro `trophy_mestre_rare` com o desafio), **7º lugar** na prateleira (`tela_esconderijo`) |
| Marco | `secret_master_won` (escola/menu: `secret_mestre_menu_mark`); título da imprensa `press_title_mestre` |
| **Fecho da escada** | na **1ª vitória da linhagem**: a linha `secret_10e1_close_line` (Roteirista) na janela de vitória, depois do prêmio, pela regra "último da liga" (§2). **Sem** dono do torneio, chapéu, cartaz, silhueta, cadeado ou "em breve" (escopo §2). Depois: CAMPANHA COMPLETA como hoje |
| No templo | **nada** (só o urso fica no templo; escopo §4) |
| Números | nenhum bônus: `foto.gd` igual com e sem a vitória |

## 7. Vinheta (só apresentação)
`moment` `shadow_bow_entrance`. **Completa 4,8 s** só na 1ª luta da linhagem contra ele (`won + lost == 0`); depois **curta 1,3 s** ("entra
andando; a sombra leva dois dedos ao quepe e deita; sino"). Pulável depois de 0,3 s. Marcos da completa:
| t (s) | `step` | O que se vê |
|---|---|---|
| 0,0 | `lights_low` | as luzes do hangar baixam; só o facho da lanterna na lona. Som: chaveiro |
| 0,3 | `rounds` | `entrance` em loop: ele faz a ronda, devagar, lanterna apontando a lona, a outra mão nas costas; a sombra comprida segue no chão |
| 1,5 | `land` | `land` quadro 0: para e guarda a lanterna **apagada** no cinto |
| 1,9 | `shadow_bow` | **a sombra se levanta primeiro** (`sombra_rise`) e cumprimenta: dois dedos na aba do quepe (`sombra_bow`, pedido à Arte). Fala da juíza `secret_mestre_judge_line` (humor da ficha: ela conta dois e a ficha diz um) |
| 2,6 | `cap_tip` | ele cumprimenta, de olhos fechados (`land` quadros 0–1) |
| 3,0 | `demo_lantern` | **a regra antes do sino**: lanterna acende (`heavy` quadro 0), a sombra já está de pé |
| 3,3 | `demo_heavy` | direto no ar (`heavy` quadro 3; sem número, sem alvo) |
| 3,8 | `demo_echo` | a sombra repete o direto no ar (`sombra_echo`), som do eco |
| 3,9 | `demo_sink` | a sombra deita (`sombra_sink`); ele fecha os olhos (`window`) |
| 4,3 | `name` | nome (+ `secret_mestre_entrance` / `_anon`) |
Não muda evento, sorteio, dano, chance nem prévia (critério 7). A demonstração tem os **mesmos tempos da luta** (0,3 / 0,8 / 1,3 s).

## 8. Medições (Python do Blender, `-I`; mestre 16T/3T/20T, roteiro §3.2; urso e PRENSA da 10d2 final; tudo com O LENÇOL)
Comandos no §8.7. Carreiras: **20 jogadores × 24 campanhas × 6 combinações**, 4/s (2 corridas de 10 juntadas), mesmo robô da medição: luta antes
da data só no VERDE, no dia no AMARELO, passa o posto no VERMELHO. Contagem de idas e campanhas igual à da medição (inclusiva, D2).

### 8.1 Ritmo (critérios 4, 6, 13, 14)
**Calibração:** primeiro contra a âncora (vetor do robô na vitória sobre a PRENSA + 3 min, da corrida C da medição), procurando a força em que a
combinação mais fraca contra ele (Boxe Mão rápida, JJ Por cima) chega ao dia com ~90% na melhor tática; depois conferido na carreira. Com o eco,
a força ×1,8 da PRENSA (20T/10T/22T) dava 0–61% no dia: imbatível para Boxe e Por cima. Agilidade alta derrubava a Mão rápida (a sequência não
entra); resistência alta derrubava o Boxe (cansa). Ficou **16T/3T/20T**.

| Combinação | PRENSA: idas | **Mestre: idas** | PRENSA: campanhas | **Mestre: campanhas** | idas do mestre = idas da PRENSA | prévia na 1ª luta (med; p25) | lutas / vitórias | passou | min da PRENSA ao mestre (med; máx) |
|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 2; 3 | **2; 3** | 2; 9 | **2; 9** | 20 de 20 | 91%; 93% | 130 / 115 | 0 | 1,8; 4,1 |
| Boxe Contragolpista | 2; 6 | **2; 6** | 3; 11 | **4; 11** | 19 de 20 | 90%; 94% | 99 / 93 | 0 | 1,5; 4,1 |
| JJ Finalização | 2; nunca (1) | **2; nunca (1)** | 3; nunca | **3; nunca** | 18 de 19 | 90%; 94% | 101 / 93 | 0 | 1,2; 2,8 |
| JJ Por cima | 1; 3 | **1; 3** | 1; 5 | **1; 5** | 19 de 20 | 91%; 97% | 146 / 137 | 0 | 1,5; 3,7 |
| MT Canela | 1; 3 | **2; 3** | 1; 9 | **2; 9** | 15 de 19 | 92%; 98% | 119 / 103 | 0 | 1,3; 3,2 |
| MT Clinch | 2; 3 | **2; nunca (1)** | 2; 16 | **3; nunca** | 18 de 19 | 92%; 95% | 130 / 125 | 0 | 1,4; 3,2 |
(célula: mediana; p90; "nunca" = chegou ao templo e não venceu nas 24)
- **Critério 13:** a medição (§3.0) foi entregue antes destes números (`fase10e1-medicao.md`).
- **Critério 14 (≤ 1 ida a mais na mediana):** **ok** em todas. **Meta mais dura do D1/D2 (0 idas a mais):** ok em 5 de 6 em idas; a **Canela** sobe
  1 → 2 idas (4 de 19 jogadores perderam a 1ª luta com ele) e o **Contragolpista** sobe 3 → 4 campanhas (idas iguais). "Nunca" do mestre: JJ
  Finalização 1 e MT Clinch 1 (este chegou ao templo na campanha 21): **não passa** da 10d2 (Contragolpista 2, JJ Finalização 1, MT Clinch 1).
- **Por que ainda há quem precise de mais 1 ida:** o robô luta no **1º VERDE** (~90%) e a vitória real fica em 87–96% (Canela 87%: a prévia de
  200 sementes "cruza" 90% um pouco cedo). É o mesmo custo de qualquer degrau com chance: a PRENSA no mesmo robô vence 87–95%. **Nunca
  "passou" no dia: 0** (a data de 6 dias sobra: ele luta 1,2–1,8 min depois da PRENSA, antes do dia).
- **Tempo até a 1ª vitória sobre o mestre** (mesma janela da 10d2, 18 campanhas): 376–468 min → **24%** (meta ≤ 28%, critério 6; a PRENSA no
  mesmo robô dá 25%). Com 24 campanhas: mestre 33%, PRENSA 31%: o que abre a diferença é a chegada irregular do Contragolpista ao templo (D3,
  Polimento), não o mestre.
- **Templo** (urso + PRENSA + mestre): estadia 15 min (máx 19,1); maior intervalo sem compra p90 3:35–4:11 (≤ 10 min, critério 4); 1 clique =
  91–299% da renda sem a mão (≥ 25%).
- **Orçamento da 10e2** (projeção, D1/D2): se o dono do torneio cair **na mesma ida** da 1ª vitória sobre o mestre, o título fica em **1–2 idas** e
  **1–4 campanhas** na mediana (Contragolpista 4; p90 até 11 pela chegada irregular). Se pedir **1 ida útil a mais**: 3–4 idas e até **7 campanhas**
  (Contragolpista e JJ Finalização): **estoura** a guarda de 6. A conclusão da medição continua: o dono tem de ser vencível no VERDE antes do dia
  dele, na mesma ida.

### 8.2 Táticas (vetor mediano das lutas com o mestre, 300 sementes) — critério 5
| Combinação | ×0,85: Agr / Def / Con (melhor − pior) | ×1,00: Agr / Def / Con (melhor − pior) | motivo da derrota (melhor tática, ×1,0) |
|---|---|---|---|
| Boxe Mão rápida | 11 / 3 / **67** (64) | 30 / 33 / **88** (58) | window 53%, shadow 28%, echo 19% |
| Boxe Contragolpista | 49 / 51 / **77** (28) | 76 / 87 / **92** (16) | echo 75%, shadow 25% |
| JJ Finalização | 4 / **47** / 40 (43) | 25 / 84 / **85** (60) | echo 91% |
| JJ Por cima | 20 / 30 / **52** (31) | 46 / 69 / **86** (40) | lock 100% |
| MT Canela | 16 / 4 / **56** (51) | 42 / 19 / **84** (66) | echo 55%, shadow 43% |
| MT Clinch | 10 / 14 / **63** (53) | 39 / 47 / **92** (52) | lock 100% |
- **Uma tática ≥ 50% em toda combinação** no vetor mediano (×1,0: 84–92%). **Melhor − pior ≥ 15 em 12 de 12 pontos** (16–66).
- **A lição lê:** Contra-ataque é a melhor em 11 de 12; Defensivo é a 2ª (aguenta o eco) e ganha no JJ Finalização ×0,85; Agressivo é a pior na
  maioria (leva o eco crítico cheio). A janela pesa: com `open_mult` 1,0 a melhor tática cai 4–16 pontos e o Agressivo 20–30 (medido).
- Vetores (F/A/R, mediana das lutas da carreira): JJ 9,6–9,8T / 5,9T / 23,2–23,6T; Boxe 12,6–13,7T / 14,2–15,4T / 9,6–10,7T; MT 15,2–15,9T /
  10,7–11,1T / 9,3–11,5T (`tools/sim/fase10e1_vetores.json`).

### 8.3 Luta clara (critérios 3, 4 e 15)
| Medida | Resultado |
|---|---|
| Sinal (eco antes do fim) | **100%** das lutas, todas as combinações e forças (critério 3: ≥ 95%) |
| Lanterna → eco | **≥ 0,80 s em 100% dos ecos** (mínimo medido 0,800; com o pano, mais) — critério 15 |
| O eco é sempre o golpe dele | por construção: só existe eco depois de um forte, na mesma folha do estado e no mesmo `hit_point` |
| 1ª lanterna | **1,5 s** (forte 1,8; eco 2,3; janela até 2,8) em 100% das lutas no vetor mediano |
| Fortes / ecos por luta | 1,4–3,7 / 1,3–3,5 (strikers ~2; JJ ~3,4) |
| Janelas com golpe seu (melhor tática) | 40–99% (JJ 40–65%: bate a cada 2,25 s) |
| Lanterna sob o letreiro do round | 0 (regra M5; T2 confere nos casos) |
| Tela | 8,0–19,0 s (mediana 8,3–12,8): dentro de 8–20 s (critério 4) |

### 8.4 Desafio raro (`no_heavy`, 400 sementes, melhor tática para o desafio)
| Combinação | ×0,85 | ×1,00 | ×1,15 |
|---|---|---|---|
| Boxe Mão rápida | 12,5% | 21,0% | 30,0% |
| Boxe Contragolpista | 15,2% | 26,8% | 40,2% |
| JJ Finalização | **0,0%** | **0,2%** | 1,2% |
| JJ Por cima | 0,2% | **1,0%** | 3,5% |
| MT Canela | 11,2% | 24,0% | 31,8% |
| MT Clinch | 6,5% | 14,5% | 25,0% |
- Raro no ponto da luta (×1,0): 14–27% para Boxe e MT (um pouco acima da régua ≤ 20% no Contragolpista e na Canela: aceitável, só troféu).
- **JJ ≈ 0%**: com agilidade baixa o JJ quase não esquiva; é o mesmo caso do Contragolpista contra a PRENSA (C3). Decisão para o dono (D5, §14).

### 8.5 2ª arte, plano B e O LENÇOL (critério 6)
Só Por cima e Clinch abrem plano B. Escolha da 2ª arte (melhor tática, ×0,6):
| Combinação | sem 2ª arte | 2ª arte (×0,85 / ×1,0) |
|---|---|---|
| JJ Por cima | 51,7% / 85,7% | **O LENÇOL 52,0% / 100%**; MT 49,0% / 90,0%; Boxe = sem 2ª arte |
| MT Clinch | 63,0% / 91,7% | **O LENÇOL 66,7% / 96,3%**; Boxe 61,7% / 91,7%; JJ 63,0% / 88,7% |
| as 4 não travadas | — | plano B não entra (empate entre as 3) |
- **Fatia na escolha do robô: O LENÇOL 56%**, JJ 17%, MT 17%, Boxe 11% (meta ≤ 50%, critério 6): **passa da meta**, pela mesma conta da PRENSA (C7):
  com 2 jeitos travados, quem ganha os 4 pontos com plano B fica em 56%. Aqui O LENÇOL ganha por 0,3–10 pontos (coberto, ele não ataca e o eco
  espera). Decisão para o dono (D6, §14).

### 8.6 Prévia honesta (critério 5)
180 pontos (6 combinações × 5 forças × 3 táticas × sem/com O LENÇOL), prévia 200 × real 1.000: **média 1,5 pontos; pior 7,9** (JJ Por cima
×0,85 Contra-ataque: 45,5% × 53,4%). O pior é o ruído de 200 sementes (10d1 8,5; 10d2 8,0); o motor da prévia é o da luta.

### 8.7 Comandos e o que falta medir
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_10E1_VET=ancora SIM_10E1_ON=0 $PY -I tools/sim/fase10e1_sim.py ancora calib      (calibração antes da carreira)
SIM_10E1_OUT=$TEMP/f10e1_v1  $PY -I tools/sim/fase10e1_sim.py carreira               (10 jogadores x 24, ~25 min)
SIM_10E1_OUT=$TEMP/f10e1_v1b SIM_10E1_S0=10 $PY -I tools/sim/fase10e1_sim.py carreira
SIM_10E1_OUT=$TEMP/f10e1_v20 SIM_10E1_JUNTA="$TEMP/f10e1_v1;$TEMP/f10e1_v1b" $PY -I tools/sim/fase10e1_sim.py juntar ritmo projecao
$PY -I tools/sim/fase10e1_sim.py luta desafio honesta exportar
```
| Item | Quem | Como |
|---|---|---|
| Casos exatos no motor do jogo | Programador | `tests/data/fase10e1_casos.json` (100 casos: 62 vitórias; fins dano 86, K.O. 3, finalização 3, pano 3, chute rodado 2, pontos 2, chão 1; **todos com eco**; 7 com o eco empurrado pelo pano; 52 jabs no lugar do forte pela faixa; 7 com o desafio; motivos lock 13, window 9, shadow 9, echo 7) |
| `foto.gd` antes da PRENSA idêntica (critério 1) | QA | por construção não muda; conferir no jogo |
| Clareza em movimento (critérios 3 e 15) | QA + dono | "dá para dizer o que ele faz 1 s antes?" e "deu para entender a sombra na 1ª luta?" |
| Save do dono no ponto certo e no errado | QA | cópia isolada do save |
| Teto (critério 10) | QA, se o Diretor quiser | o teto de sempre não chega ao templo (como na 10d2): não muda |

## 9. Save (continua v13; só opcionais)
| Campo | O que é |
|---|---|
| `permanent.secret.opp_sec_mestre` | `{won, lost, first_win_campaign, challenge}` (só depois da 1ª luta) |
| marco | `secret_master_won` (1ª vitória; escola/menu e o fecho da escada) |
| `career.fight.result.bear` | o mesmo bloco opcional; no mestre grava `{lanterns, heavies, echoes, echo_hits, heavy_hits, open_hits}` |
- `validar_permanente`: ficha do mestre com `won ≥ 1` sem a PRENSA vencida (`opp_sec_ciborgue.won ≥ 1`): descartada com aviso.
- `foto.gd` já tira `permanent.secret`; acrescentar o marco novo.

## 10. Contrato de dados e motor (Programador)

### 10.1 `data/league_secret.json`: 3º item de `opponents` (valores fechados do Designer; o Programador grava)
```json
{
  "id": "opp_sec_mestre", "location": "temple", "league": "secret",
  "name": "secret_mestre_name", "description": "secret_mestre_ficha", "nick": "secret_mestre_nick", "anon_name": "secret_mestre_anon",
  "entry": "secret_mestre_entrance", "entry_anon": "secret_mestre_entrance_anon",
  "profile": "EQUILIBRADO", "style": "vigia",
  "strength": 16000000000000, "agility": 3000000000000, "endurance": 20000000000000,
  "prize_money": 1250000, "prize_fame": 1800, "prep_days": 6, "belt": false,
  "passive": {
    "id": "adv_mestre",
    "locks": { "top_control": { "td_base": 0.5, "td_cap": 0.5 }, "thai_clinch": { "clinch_base": 0.5, "clinch_cap": 0.5 } },
    "bear": {
      "heavy": "echo", "order": ["paw", "scratch"],
      "stand_s": 0.0, "lead_s": 0.3, "echo_s": 0.5, "on4_s": 1.1, "recover_s": 0.9, "scratch_gap_s": 1.0,
      "paw_mult": 0.8, "paw_crit": false, "paw_dodge_add": 0.0, "scratch_mult": 0.4,
      "echo_mult": 1.0, "echo_crit": true, "echo_dodge_add": 0.15,
      "open_s": 0.5, "open_mult": 2.5, "jam_free_only": false,
      "quiet": { "fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.3, "after_s": 0.2, "fill": "scratch" }
    }
  },
  "moment": { "id": "shadow_bow_entrance", "full": [
      {"t": 0.0, "step": "lights_low"}, {"t": 0.3, "step": "rounds"}, {"t": 1.5, "step": "land"},
      {"t": 1.9, "step": "shadow_bow", "judge_line": "secret_mestre_judge_line"}, {"t": 2.6, "step": "cap_tip"},
      {"t": 3.0, "step": "demo_lantern"}, {"t": 3.3, "step": "demo_heavy"}, {"t": 3.8, "step": "demo_echo"},
      {"t": 3.9, "step": "demo_sink"}, {"t": 4.3, "step": "name"} ],
    "full_s": 4.8, "short_s": 1.3, "skip_after_s": 0.3, "skippable": true, "debris_stack_max": 0 },
  "mestre_screen": {
    "heavy_sheets": { "stand": "heavy", "ground": "ground_punch", "clinch": "clinch_punch" },
    "jab_sheets": { "stand": "jab", "ground": "ground_jab", "clinch": "clinch_jab" },
    "echo_sheets": { "stand": "sombra_echo", "ground": "sombra_echo_ground", "clinch": "sombra_echo_clinch" },
    "window_sheets": { "stand": "window", "ground": "window_ground", "clinch": "window_clinch" },
    "wait_sheet": "echo_wait", "rise_sheet": "sombra_rise", "hold_sheet": "sombra_hold", "sink_sheet": "sombra_sink",
    "echo_start_before_s": 0.1, "sink_s": 0.5, "echo_color": "lilac", "open_color": "Y2",
    "lantern_through_sheet": true, "first_lantern_text": "fight_mestre_shadow", "window_text": "fight_mestre_open", "window_text_count": 2, "window_text_from": 2
  },
  "block_texts": { "top_control": "opp_block_mestre_td", "thai_clinch": "opp_block_mestre_clinch" },
  "fight_line": "opp_mestre_fight_line", "next_line": "secret_mestre_next_line", "close_line": "secret_10e1_close_line",
  "dossier": { "rap_sheet": "secret_mestre_rap", "headline": "secret_mestre_headline", "witness": "secret_mestre_witness" },
  "clipping": "secret_mestre_clipping",
  "challenge": { "type": "no_heavy", "text": "secret_mestre_ch" },
  "trophy": { "id": "mestre_lantern", "sprite": "trophy_mestre", "sprite_rare": "trophy_mestre_rare",
              "name": "trophy_mestre_name", "name_rare": "trophy_mestre_rare_name" },
  "prize_title": "secret_mestre_prize_title", "prize_line": "secret_mestre_prize_line",
  "press_title": "press_title_mestre", "menu_mark": "secret_mestre_menu_mark"
}
```
- Na **PRENSA** nada muda nos números. O campo `close_line` dela pode ficar: a regra "só no último da liga" (§2) o cala.
- `mestre_screen` é só apresentação (como `cyborg_screen`): não muda evento, sorteio, dano, chance nem prévia.

### 10.2 Validação (`FightData._validar_bear`)
| Campo | Com `heavy: "echo"` |
|---|---|
| `heavy` | `"echo"` (outro valor desconhecido = inválido, como hoje) |
| `stand_s` | **deve ser 0** |
| `lead_s`, `echo_s` | 0,1–0,6 e 0,3–1,0, com **`lead_s + echo_s ≥ 0,8`** (critério 15: sinal ≥ 0,8 s antes do eco) |
| `open_s` | 0,3–1,0; `recover_s ≥ open_s` |
| `order` | ≥ 1 `paw`, sem 2 `paw` seguidos (em ciclo) |
| `echo_mult` | 0–3; `echo_crit` bool; `echo_dodge_add` 0–0,5; `echo_dodge_cap` opcional (padrão `dodge_cap`) |
| `paw_crit`, `paw_dodge_add` | aceitos (aqui false e 0: o forte é golpe comum) |
| o resto | como hoje |
Inválido = sem roteiro + aviso (como hoje).

### 10.3 Motor (`scripts/roteiro_urso.gd`; porta do `Roteiro` de `fase10e1_sim.py`)
Só o `RoteiroUrso` muda; os 4 pontos de cada laço do `luta.gd` ficam iguais.
- `_init`: `eco = B.get("heavy", "") == "echo"`; com `eco`, `primeiro = false` (sem subida); `pend = -1` (forte cujo eco ainda vem).
- `ataque()` com `eco` (substitui o corpo inteiro; **sempre devolve false**: todos são golpes):
  1. se `pend ≥ 0`: `cur = echo`, `pend = -1`, `paws.append(t)` (a janela abre aqui), `prox[1] = t + recover_s × f`;
  2. senão `tipo = order[k % n]`; se `tipo == paw` e (`t − lead_s` numa faixa do letreiro **ou** `t + echo_s > time_limit`): `cur = scratch`,
     **k não anda** (`extras += 1`); se `tipo == paw` e livre disso: `cur = paw`, k anda, `pend = t`, `heavies.append(t)`,
     `lanterns.append(t − lead_s)`, `prox[1] = t + echo_s` (**sem f**); se `tipo == scratch`: `cur = scratch`, k anda;
  3. com `cur == scratch`: `prox[1] = t + (on4_s se order[k % n] == paw senão scratch_gap_s) × f`;
  4. `log.append([t, cur])`. `f = (prox[1] − t) / base` como hoje (calculado **antes** de mexer em `prox[1]`).
- `em_pe()` com `eco`: sempre false. Postura do jogador: `open` na janela `(paws[-1], paws[-1] + open_s]` (× `open_mult`), `guard` livre fora
  dela, `held` preso (× 1).
- `numeros()` quem 1: `echo` → `dano × echo_mult`, `crit = 1` se `echo_crit`, `esq = min(echo_dodge_cap|dodge_cap, esq + echo_dodge_add ×
  dodge_mult_do_jogador)`; `paw` → `dano × paw_mult`; `scratch` → `dano × scratch_mult` (crítico e esquiva de sempre).
- `acerto()`: conta `echo_hits` (cur echo), `heavy_hits` (cur paw), `open_hits` / janelas com golpe (quem 0 em postura `open`), e o dano por
  tipo (`echo_damage`, `heavy_damage`, `scratch_damage`) para o motivo.
- `resultado()` → `res.bear`: `moves` (`[t, paw|echo|scratch]`), `lanterns`, `heavies`, `echoes` (= `paws`), `echo_hits`, `heavy_hits`,
  `open_hits`, `windows_hit`, `echo_damage`, `heavy_damage`, `scratch_damage`, `dropped_counters`. Eventos de golpe dele ganham
  `bear_move` (`heavy|echo|jab`) para a tela escolher a folha e a cor do número.
- `nota_adversario` → `_nota_mestre` (§4). `Luta.desafio_sem_forte(res)` (§5).
- **Sem `heavy` ou com `heavy "jam"`: nada muda** (os 100 casos do urso e os 100 da PRENSA batem idênticos).

### 10.4 Estado e tela
- `torneio_secreto.gd`: `e_mestre`; ficha, troféus (3), `ao_vencer` (marco `secret_master_won`, fecho pela regra do último), `desafio_cumprido`
  por `challenge.type` (`no_paw` | `ko_open` | `no_heavy`), `extras_luta` (`mestre` para a tela), `info_luta`.
- `luta_atual().mestre` {lanterns, heavies, echoes, open_s, open_mult, lead_s, echo_s, screen (`mestre_screen`), challenge_done,
  defeat_reason}; prévia ganha `mestre` (+ a tirinha) e `mestre_challenge`; resumo da vitória ganha `secret_close_line` (1ª vez, último da liga).

## 11. Textos para o Roteirista (ids e o que cada um diz; sem texto final)
| id | O que é |
|---|---|
| `secret_mestre_name` | nome do mestre (nome de trabalho: O VIGIA). Sem nome de herói, vilão ou personagem conhecido |
| `secret_mestre_nick` | apelido curto (ex.: o que a sombra faz) |
| `secret_mestre_anon` | nome antes da 1ª vitória, no molde de "O INSCRITO Nº 13" (humor: a ficha diz um inscrito, mas são dois) |
| `secret_mestre_ficha` | ficha da escada: vigia noturno, 40 anos de ronda, treinou contra a sombra até ela aprender |
| `secret_mestre_entrance` / `_entrance_anon` | anúncio da entrada (com e sem o nome) |
| `secret_mestre_next_line` | linha na vitória sobre a PRENSA: próximo inscrito + dia (`{n}`), no molde de `secret_cib_next_line` |
| `secret_mestre_judge_line` | fala da juíza na vinheta, quando a sombra cumprimenta: ela confere a ficha (humor seco: consta um) |
| `opp_mestre_fight_line` | linha curta da luta (cartão do adversário) |
| `opp_passive_adv_mestre_name` | nome da passiva (provisório: A SOMBRA REPETE) |
| `opp_passive_adv_mestre_line` | linha da prévia: lanterna acesa = o golpe vem 2 vezes; esquive a sombra e responda; trava Por cima e Clinch |
| `opp_passive_adv_mestre_jeito` | "POR CIMA E CLINCH" (no molde do `_cib_jeito`) |
| `previa_mestre_strip_1/2/3` | rótulos da tirinha da prévia: 1 a lanterna, 2 o eco, 3 a janela (o 3º diz BATA ou equivalente) |
| `fight_mestre_shadow` | aviso na 1ª lanterna de cada luta (a sombra vai repetir) — até 18 caracteres |
| `fight_mestre_open` | aviso em 2 janelas por luta (bata agora) — até 10 caracteres |
| `opp_block_mestre_td` / `opp_block_mestre_clinch` | aviso da trava (Por cima / Clinch): não se monta / agarra em dois |
| `reason_opp_adv_mestre_lock` / `_window` / `_echo` / `_shadow` | motivos da derrota (§4) |
| `tip_opp_adv_mestre` | dica da derrota (Contra-ataque: esquive a sombra e responda; ou o Defensivo aguenta o eco) |
| `secret_mestre_ch` / `secret_mestre_ch_tip` | o desafio raro (vencer sem levar golpe forte, nem dele nem da sombra) e a dica |
| `secret_mestre_rap` / `_headline` / `_witness` | ficha do Dossiê (depois da 1ª vitória) |
| `secret_mestre_clipping` | recorte |
| `trophy_mestre_name` / `trophy_mestre_rare_name` | troféu (a lanterna) e o raro |
| `secret_mestre_prize_title` / `secret_mestre_prize_line` | janela de prêmio |
| `secret_10e1_close_line` | fecho da escada na 1ª vitória; **não anuncia** dono, final, chapéu ou "em breve" (pode retomar o "NÃO CONSTA") |
| `press_title_mestre` | título da imprensa |
| `secret_mestre_menu_mark` | marco na escola/menu |

## 12. Sons, UI e Arte

### 12.1 Sons
| id | Quando | Como |
|---|---|---|
| `mestre_lantern_on` | lanterna acende (L) | clique de lanterna + zumbido baixo curto. **É o som do sinal** |
| `mestre_shadow_rise` | junto com a lanterna (L) | sopro grave, pano se erguendo (frio, nunca brilho) |
| `mestre_echo_hit` | contato do eco (E) | o mesmo golpe do forte, abafado, com eco curto (reverb seco) |
| `mestre_shadow_land` | a sombra toca o chão (E + 0,5) | "tum" baixo: a janela fechou. (A janela **abre** com o contato do eco) |
| `mestre_lantern_off` | K.O. dele | clique de lanterna apagando |
| `mestre_keys` | vinheta (`lights_low`, `rounds`) | chaveiro de vigia tilintando nos passos |
| `mestre_tap` | `tap_out` | a mão na lona 3 vezes (o de sempre) |
- O forte e o jab usam os sons de golpe de sempre. **Nada de som no jab que lembre a lanterna.** Teste em mudo: `--audio-driver Dummy`.

### 12.2 UI/UX (com a skill `alinhamento-ui`)
| Tela | O quê |
|---|---|
| Vitória da PRENSA | a linha `secret_mestre_next_line` no lugar do fecho da 10d |
| HUD / calendário | `secret_next` de sempre, nome anônimo até a 1ª vitória |
| Prévia | cartão da passiva + **tirinha de 3 quadros** (§3.6) + travas + plano B; linha do desafio |
| Luta | camada da sombra **atrás** dele (mesmo pivô e flip), trocada pela tela: `sombra_idle` → (L) `sombra_rise` → `sombra_hold` → (E − 0,1) `sombra_echo` → (E) contato → `sombra_sink` 0,5 s → `sombra_idle`. Ele: (L) `heavy` → `echo_wait` → (E) `window` até E + 0,5 → `idle`. Jab: `jab` com a sombra parada. Número do eco em **lilás**, números do jogador na janela em **dourado**. No chão e no clinch, as faixas de `mestre_screen`. Luz da lanterna por cima do pano quando coberto |
| Avisos | `fight_mestre_shadow` (1ª lanterna), `fight_mestre_open` (2 janelas, a partir da 2ª, só onde termina antes do letreiro), trava, PLANO B!, pela régua (§3.6) |
| Vinheta | §7 (completa / curta, pulável) |
| Vitória do mestre | prêmio, troféu, marco e, na 1ª vez, a linha de fecho |
| Prateleira | 7º lugar (troféu `mestre_lantern`) |
| `ui_audit` | estados próprios: prévia (com e sem plano B, com a tirinha); luta: lanterna em pé, eco em pé, janela em pé, jab (sombra parada), eco no chão, eco no clinch, janela no chão e no clinch, desistência; **sinal da passiva** e **sinal da trava** (critério 12); vitória com fecho |

### 12.3 Pedidos à Arte (folha aprovada; só o que falta para a regra ler)
| Pedido | Por quê |
|---|---|
| `jab` com a **lanterna apagada** em todos os quadros e `shadow_layer` = `sombra_idle` | D4: o jab não tem lanterna nem eco (hoje o registro diz que a lanterna acende e a sombra sobe no jab) |
| `ground_jab` e `clinch_jab` (cópias de `ground_punch` / `clinch_punch` com a lanterna apagada) | o jab no chão e no clinch, sem sinal |
| `window_ground` e `window_clinch` (2 quadros: olhos fechados, lanterna apagada) | a janela precisa ler em todo estado |
| `sombra_bow` (2 quadros: a sombra de pé leva dois dedos à aba do quepe) | vinheta: "a sombra cumprimenta antes dele" (escopo §3.1) |
| eco do chão e do clinch em **0,8 s** da lanterna | já em andamento com o Artista; o design supõe certo |
| `sombra_echo_jab` | fica **sem uso** (reserva), como o `jab` da PRENSA |
| troféus `trophy_mestre` (a lanterna do vigia) e `trophy_mestre_rare` (a lanterna acesa, com a sombra lilás pintada) | prateleira |

## 13. Critérios de aceite verificáveis (10e1)
Os do escopo (1–15) continuam valendo; estes são os testes que provam cada um. `tests/test_fase10e1.gd`, headless, save de teste próprio.
| # | Teste | Passa quando |
|---|---|---|
| T1 | casos exatos | os 100 casos de `fase10e1_casos.json` batem (eventos, `bear_moves`, `lanterns`, `heavies`, `echoes`, `echo_hits`, fim, `challenge`, `defeat_reason`) com tolerância 1e-6; as travas do dado dão a passiva efetiva dos casos |
| T2 | o sinal não mente (crit. 15) | em todo caso: cada `echo` tem um `paw` exatamente antes dele na lista de golpes; `echo − heavy ≥ 0,5` e `echo − lantern ≥ 0,8` (−1e-9); nenhum `scratch` tem lanterna; nenhuma lanterna numa faixa do letreiro (`_faixas` com o `quiet` do mestre); nenhum forte com `T + echo_s > 16`; todo caso tem ≥ 1 eco antes do fim |
| T3 | nada muda no urso e na PRENSA | os 100 casos de `fase10d1_casos.json` e os 100 de `fase10d2_casos.json` continuam idênticos |
| T4 | escada e data (crit. 2) | PRENSA vencida → próximo = mestre (índice 20), `fight_day` = hoje + 6, a vitória mostra `secret_mestre_next_line` e **não** o fecho da 10d; vencer o mestre → índice 21 (CAMPANHA COMPLETA) e o fecho `secret_10e1_close_line` na 1ª vez |
| T5 | save antigo | save com a escada da 10d2 completa (índice 20, `fight_day -1`) → mestre com data nova; save antes da PRENSA → nada novo; cópia do save do dono abre sem erro |
| T6 | derrota | perder para o mestre → fim de campanha com o motivo do §4 (`lock` com Por cima/Clinch sem plano B; `window`; `echo`; `shadow`) |
| T7 | desafio `no_heavy` | `challenge` = venceu ∧ ≥ 1 eco ∧ `echo_hits == 0` ∧ `heavy_hits == 0` (os 7 casos marcados e os 93 não) |
| T8 | vinheta (crit. 7) | mesma semente com e sem vinheta → mesmo resultado; completa (4,8 s) só com `won + lost == 0`, curta 1,3 s depois, pulável depois de 0,3 s |
| T9 | roteiro inválido | `heavy "echo"` com `stand_s ≠ 0`, ou `lead_s + echo_s < 0,8`, ou 2 `paw` seguidos → aviso e sem roteiro |
| T10 | nada sai da luta | `foto.gd` igual com vitória e com derrota no mestre, menos os campos do torneio; sem a PRENSA vencida, nada novo (crit. 1) |
| T11 | travas (crit. 20, parcial) | urso {fast_hands, shin}, PRENSA {submission, counter_punch}, mestre {top_control, thai_clinch}: cada jeito em exatamente 1 |
| T12 | ritmo da tela | nos 100 casos, a tela (intro + luta + saída) fica em 8–20 s |
| UI | `ui_audit --estados todos --estrito` = 0 problemas; estados próprios do sinal (lanterna/eco/janela em pé, no chão e no clinch) e da trava (crit. 12) |
| QA em movimento | na 1ª luta, com a vinheta: o QA diz, 1 s antes, quando vem o eco e quando bater; o jab nunca acende a lanterna nem levanta a sombra (crit. 3) |

## 14. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| **D5** | Desafio raro "NEM ELE NEM A SOMBRA" (`no_heavy`) dá ~0–1% para os dois JJ (esquivam pouco); Boxe e MT 14–27% | **Aceitar**, como o Contragolpista 0% na PRENSA (C3): o troféu raro é só visual | (b) "sem levar eco" (`no_echo`): JJ 16–20%, mas Boxe e MT 63–66% (não é raro); (c) "golpe final na janela" (o da PRENSA): até 70% no JJ |
| **D6** | O LENÇOL em 56% da escolha de 2ª arte (meta ≤ 50%) | **Aceitar**, pelo mesmo motivo do C7: só 2 jeitos travados, e quem vence os 4 pontos com plano B fica em 56%. Aqui a vantagem é maior (até 10 pontos no Por cima): coberto, ele não ataca | Enfraquecer O LENÇOL só contra ele (regra nova; não recomendo) |
| **D7** | "0 idas a mais" do mestre falha por pouco na Canela (1 → 2 idas na mediana; 4 de 19 perderam a 1ª luta) | **Aceitar**: o critério 14 (≤ 1 ida) passa em todas, nunca "passou" no dia, e é o custo de qualquer luta com 90% de chance (a PRENSA no mesmo robô tem o mesmo). O título da 10e2 ainda cabe em ≤ 4 idas e ≤ 6 campanhas **se o dono cair na mesma ida do mestre** | Deixar o mestre mais fraco para o robô lutar com ~97%: tira as idas extras, mas o mestre "impossível" vira 1 minuto de espera e quase sem risco |

## 15. Resumo
- **O VIGIA** é o 3º degrau do Torneio do Não Consta: índice 20, **6 dias (3 min) depois da PRENSA**, $ 1.250.000 + 1.800 de fama,
  **16T/3T/20T**, trava **Por cima e Clinch** (0,5). Chega pela vitória da PRENSA; o fecho da escada passa para ele (regra do "último da liga").
- Mesmo `passive.bear` com `heavy: "echo"`, ordem **forte, jab**. **Lanterna** acende 0,3 s antes do forte (×0,8); a sombra repete o forte **0,5 s
  depois** (o **eco**: ×1,0, crítico garantido, +0,15 × esquiva da tática); **janela de 0,5 s** depois do eco com seus golpes **×2,5**. Tempo fixo
  em todo estado (em pé, chão, clinch) e com a Canela; nunca sob o letreiro; o jab nunca acende nada.
- **Luta clara:** prévia com tirinha de 3 quadros, vinheta que **demonstra a regra antes do sino**, 1ª lanterna aos **1,5 s** com aviso, "AGORA!"
  em 2 janelas, número do eco em lilás e os seus em dourado. Sinal em **100%** das lutas; lanterna → eco **≥ 0,8 s em 100%**.
- **Números:** prévia na 1ª luta 90–92%; vence na mesma ida da PRENSA em 15–20 de 20 por combinação (mediana +0 idas, só a Canela +1);
  passou 0; tempo até ele 24% de diferença; tela 8–19 s; Contra-ataque é a lição (melhor em 11 de 12; melhor − pior ≥ 15 em 12 de 12);
  prévia ±1,5 pontos (pior 7,9).
- **Para o dono:** D5 (desafio raro ~0% no JJ), D6 (O LENÇOL 56%), D7 (Canela +1 ida na mediana). **Para a 10e2:** o dono do torneio tem de
  cair **na mesma ida** do mestre (senão o JJ Finalização e o Contragolpista passam de 6 campanhas).
- Pedidos à Arte: `jab` sem lanterna, `ground_jab`/`clinch_jab`, `window_ground`/`window_clinch`, `sombra_bow`, troféus.
