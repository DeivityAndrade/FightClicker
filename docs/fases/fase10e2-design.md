# Fase 10e2 — Torneio secreto: o DONO DO TORNEIO, "O Sobretudo" (design)

Designer de Jogo, 2026-12-15. Worktree `fase-10e`. Base: `fase10e-escopo.md` (§3.2–3.6, E3/E4/E5/E7/E8/E9 e D1–D7 do dono; critérios 1–12
e 16–20), `fase10e1-design.md` (molde do documento, formato `passive.bear`, escada), `fase10e1-medicao.md` (orçamento: o dono tem de cair **na
mesma ida** do Vigia), `fase10b-design.md` (a luta de 2 fases que o jogo já tem: `luta_inteira`, `life0`, sorteio que continua), registro da
folha aprovada `tools/art/fase10e2_dono_sprites.json` (quadro 176x152, pivô (96,146) igual nas 2 formas, virado para a esquerda).
Simulador: **`tools/sim/fase10e2_sim.py`** (em cima do `fase10e1_sim.py`; só acrescenta). Casos exatos: **`tests/data/fase10e2_casos.json`**
(100). Dados: o 4º adversário de **`data/league_secret.json`** (valores fechados no §10.1; **não gravado por mim**: `data/` é do Programador).
Memórias do dono que valem aqui: **boss com fases**, **luta clara**, **visual impactante**, **aprovado não mexe** (a folha do Sobretudo v3 fica
como está; só peço as faixas que faltam, §12.3).

---

## 0. Em uma frase
O 4º e último inscrito é o **dono do torneio**. **Fase 1, O CAÇADOR:** entrega a pistola à juíza (fica na mesa do córner, à vista, e **nunca
dispara**) e luta um **duelo de mão**: de vez em quando ele **para, abaixa a aba e deixa a mão pairando sobre o coldre vazio** (1,0 s, com a
espora tilintando); depois vem o **SAQUE**, um soco do quadril, rápido e pesado. **Quem saca primeiro ganha:** um **golpe forte** seu nesse
1 s (crítico, contragolpe ou qualquer golpe no Agressivo) **corta o duelo**: ele cambaleia e fica aberto 1,8 s (seus números em dourado, ×1,5).
Ele cai de costas, o chapéu rola, **a pistola derrete na mesa**, e quem levanta é **O DEMÔNIO**. **Fase 2:** maior, mais lento, mais pesado.
De vez em quando **a mão em brasa abre e brilha** (0,8 s): é o **AGARRÃO DA ALMA**. Se pega, **uma luz dourada sai do seu peito e entra no
relicário do cinto dele**: você perde a vida que o agarrão tirou e **a barra dele sobe**. Ele engole de olhos fechados por **1 s**: **acerte-o
nesse segundo e a alma volta para você** (a sua vida volta, a dele desce). Se não acertar, ele fica com ela. No máximo 2 por luta. Nada sai da
luta. Perder na fase 2 é perder a luta.

## 1. Decisões
| # | Decisão | Fica assim |
|---|---|---|
| E3, E4, E8, E9 | escopo | aprovadas: caçador → demônio, 2 fases, pistola na mesa que nunca dispara e derrete na troca, demônio imponente sem sangue nem susto |
| **N1** | Formato | **a luta de 2 fases que o jogo já tem** (`luta_inteira` da 10b: fase 1, depois fase 2 com `life0` = a vida que sobrou e **o mesmo sorteio continuando**) + **2 modos novos no `RoteiroUrso`**: `heavy: "draw"` (fase 1) e `heavy: "soul"` (fase 2), no mesmo `passive.bear`. **Nenhum laço da luta muda**, a não ser 1 gancho novo depois do acerto (§10.3) para a barra dele subir e a alma voltar |
| **N2** | Relógio | **o de sempre em cada fase** (16 s, 3 rounds). Medido: medianas de 5–12 s por fase; tela inteira com mediana 16,5–26,5 s (§8.3; D9). Sem relógio próprio de fase (um relógio de 2 rounds cortaria a pegada do JJ Finalização, que precisa de tempo) |
| **N3** | "Golpe forte" (escopo: "golpe forte durante a mão no coldre interrompe o duelo") | no jogo o lutador bate sozinho; **golpe forte = crítico (o número grande), contragolpe, ou qualquer golpe do Agressivo** que **acerta** no aviso. É o que dá as 2 lições do escopo: **o Agressivo corta o duelo**; **o Defensivo aguenta o saque** (o crítico garantido do saque não entra: `crit_guard`) |
| **N4** | A alma | **rouba vida e volta se você acertar na janela** (a sugestão do dono, a mais simples de ler): o agarrão é um golpe comum; se acerta, o valor que ele tirou **é** a alma (sai do seu peito), e a barra dele sobe **12% da vida dele** (fixo e pequeno). Na janela de 1 s, **o 1º golpe seu que acerta solta a alma**: os dois valores voltam. Por que esta e não "rouba força": força roubada mudaria o dano de todos os golpes seguintes, coisa que **não se vê** na tela; vida se vê nas 2 barras ao mesmo tempo, e o fio dourado vai e volta pelo mesmo caminho |
| **N5** | Nada sai da luta | a alma só existe dentro da fase 2; ao fim da luta, ganhe ou perca, nada fica (sem atributo, Legado, dinheiro ou dia). Na derrota: "ALMA DEVOLVIDA: REGULAMENTO". `foto.gd` igual com vitória e com derrota, menos os campos do torneio |
| **N6** | Sem trava (E6) | o dono **não trava nenhum jeito** (critério 20: os 6 jeitos já estão travados 1 vez cada por urso, PRENSA e mestre). Sem trava, **plano B nunca abre** contra ele |
| **N7** | Ele não contragolpeia | como os outros 3 do torneio: nada sai de surpresa |
| **N8** | A tática do dono | cada chefe ensinou uma: urso = Defensivo, PRENSA = Agressivo, mestre = Contra-ataque. O dono **cobra as 3**: o **Agressivo** corta o duelo e é **a melhor em 11 de 12** (D8); o **Defensivo** aguenta o saque (a 2ª no JJ); o **Contra-ataque** esquiva mais o agarrão (+0,30) e o contragolpe corta o duelo |

## 1a. Itens da revisão da 10e1 que entram aqui (`fase10e1-revisao.md`)
| # | Item | Como fica |
|---|---|---|
| **R1 (1º, obrigatório)** | **O sinal do chefe aparece por cima do pano de O LENÇOL** | regra geral de tela, `boss_signal_over_sheet` (§3.10): todo sinal de chefe (lanterna do Vigia, mão no coldre, mão em brasa) tem um **ponto de âncora** na folha e um **brilho próprio**; com o pano em cima, a tela desenha o brilho **por cima do pano**, no ponto da âncora, e toca o som do sinal. Meta: **sinal visível ≥ 0,8 s antes do golpe em 100% dos casos, com e sem pano**. No Vigia, lê o campo que já existe (`lantern_through_sheet`) |
| R2 | O dono cai na **mesma ida** do Vigia | medido na carreira (§8.1) |
| R3 | Sombra × alma | sombra: **preta-lilás, fria, sobe do chão**; alma: **dourada, quente, sai do peito e vai na horizontal**, curta. Nenhum lilás no demônio, nenhum dourado na sombra; o QA vê as 2 lutas seguidas |
| R4 | Nada sobre o letreiro do round (B1) desde o início | o aviso do saque e o do agarrão **nunca começam** na faixa do letreiro (`quiet` de cada fase, com `text_s` = aviso + o que vem depois); ataque empurrado pelo pano **nunca vira saque nem agarrão** (sai golpe comum, sem sinal: regra "livre desde o começo do aviso"); a **troca** nunca divide a tela com letreiro de round (§3.4) |
| R5 | Fecho do Vigia some | regra "último da liga": com o dono no arquivo, `secret_10e1_close_line` não aparece; a janela de vitória do Vigia traz o **cartaz PROCURA-SE** (§6). Teste T4 |

## 2. Onde e quando: o 4º degrau
| Peça | Regra |
|---|---|
| **Escada** | o dono é o **índice 21** (4º da liga `secret`, `location temple`, arena `arena_hangar` com a camada nova §3.9); **22 = escada completa**. Zera com `indice_escada`, como os outros |
| **Data** | vencer o mestre → `fight_day` = hoje + **`prep_days` 6** (3 min de templo). HUD de sempre (`secret_next`) |
| **Como chega** | pela **janela de vitória do mestre**: no lugar do fecho da 10e1 aparece o **cartaz de PROCURA-SE com o rosto do discípulo** (`secret_dono_next_line` + o cartaz, §6), no molde das datas: "PROCURA-SE. DIA {n}". E pelo calendário. Sem envelope |
| **Nome anônimo** | até a 1ª vitória da linhagem: `secret_dono_anon` (o cartão mostra o caçador: é assim que ele se apresenta) |
| **Fecho** | pela regra "último da liga" (10e1 §2): o mestre deixa de mostrar `secret_10e1_close_line`; o dono não tem fecho de escada: tem o **título** (§6) |
| **Perder** | derrota de liga (fim de carreira, Legado com `defeat_share`, motivo §4 com a **fase**). APOSENTAR antes da data vale |
| **Save antigo** | save no templo com a escada da 10e1 completa (`indice_escada = 21`, `fight_day = -1`): com o 4º no arquivo, o índice 21 vira o dono e a regra da 5.3 põe a data em hoje + 6. Antes do mestre vencido: nada muda |
| **Nada muda antes** | o dono é o último da escada e só existe depois do mestre: `foto.gd` de campanha sem templo idêntica à main |

**Código que supõe 3 adversários** (o Programador generaliza): `torneio_secreto.gd` → `e_dono` (= tem `phase1`), `ficha`, `trofeus` (4),
`ao_vencer` (marco `secret_owner_won` + título), `desafio_cumprido` (`ko_soul`), `extras_luta`, `info_luta`; `luta.gd nota_adversario` (ramo do
dono, §4); a prévia e a luta do dono passam por `luta_inteira` (como o chefe da 10b), não por `lutar`.

## 3. O DONO DO TORNEIO: O SAQUE e A ALMA (nomes provisórios; Roteirista)

### 3.1 Ficha
| Campo | Valor | Nota |
|---|---|---|
| `id` | `opp_sec_demonio` | liga `secret`, arena `arena_hangar` |
| `profile` | `FORTE` | |
| **Fase 1 — o caçador** (`phase1`) | **22T / 12T / 20T** | duelista: rápido e de mão pesada, pouca vida (a fase 1 é curta) |
| **Fase 2 — o demônio** (os campos de cima) | **36T / 5T / 20T** | maior, lento, pesado (mestre 16T/3T/20T) |
| `between` | `carry_life true`, `heal 0`, `turn_s 3,0` (1ª vez), `turn_s_short 1,0` | a vida do jogador passa de uma fase à outra; nenhum respiro |
| `prep_days` | **6** | 3 min depois do mestre (orçamento: mesma ida) |
| `prize_money` / `prize_fame` | **2.000.000 / 2.500** | o maior prêmio do torneio (mestre 1,25M / 1.800); só LOJA e próxima campanha |
| `belt` | não | prêmio = título secreto, ficha, troféu, marco (§6) |
| `style` | `sobretudo` | folhas `opp_sec_demonio_cacador_*` (fase 1), `opp_sec_demonio_troca_*`, `opp_sec_demonio_*` (fase 2), objeto `opp_sec_demonio_pistola` |

### 3.2 Fase 1 — O CAÇADOR: O SAQUE (`passive.bear` com `heavy: "draw"`)
| Regra | Detalhe |
|---|---|
| **Ordem** | `order = [paw, scratch, scratch]`: `paw` = **SAQUE**, `scratch` = **JAB** (`cacador_jab`) |
| **1º ataque** | no horário de sempre (0,9 s ou 1,8 s) **começa o aviso** (como a subida do urso): o 1º saque vem 1,0 s depois (**1,9 s ou 2,8 s**). O jogador vê a regra logo de cara, em 100% das lutas |
| **Aviso (a mão no coldre)** | de `S = T − stand_s` a `T`, **`stand_s` 1,0 s**: `cacador_heavy` quadros 0–7 (0,8 s) depois de 0,2 s de `cacador_draw_warn` em loop. A espora tilinta. **Só sai se ele está livre** (em pé, sem clinch, chão ou pano) desde `S` |
| **SAQUE** (T) | dano × `paw_mult` **1,8**, **crítico garantido** (`paw_crit`; a Defensiva segura pelo `crit_guard`), esquiva de sempre. `cacador_heavy` quadro 8 = contato |
| **DUELO CORTADO** | um **golpe forte seu que acerta** em `[S, T]` com ele livre desde `S`: **crítico, contragolpe, ou qualquer golpe se a sua tática é Agressivo** (`break_tactics ["aggressive"]`). No empate (seu golpe em T), **você saca primeiro** (o laço já processa o jogador antes). O saque **não sai** (nenhum sorteio), ele faz `cacador_draw_broken` (cambaleia, a mão sai do coldre, o chapéu levanta) |
| **Janela (duelo cortado)** | `t ∈ (t_b, t_b + open_s]`, `open_s` **1,8 s** (cobre o intervalo de ataque de quase todas as artes: com 1,0 s quase nenhum golpe caía nela): seus golpes × `open_mult` **1,5** (números dourados). O próximo ataque dele vem em `t_b + break_recover_s` **2,2 s** |
| **Preso no aviso** | se no meio do aviso você o derruba, agarra no clinch ou cobre com o pano, **o duelo também acaba**: em T sai um golpe comum do estado em que ele está (`lost`, dano de jab), sem janela. A mão no coldre **sempre** vira saque ou interrupção (nunca há finta) |
| **JAB** | dano × `scratch_mult` **0,5**, crítico e esquiva de sempre. Sem aviso |
| **Intervalos** | saque → jab `recover_s` **1,0**; jab → jab `scratch_gap_s` **0,9**; jab → começo do aviso `on4_s` **0,5** (aviso + 1,0 → saque). Ciclo sem corte: **3,4 s**. Tudo × o fator de lentidão (Canela); o aviso fica sempre ≥ 1,0 s |
| **Letreiro do round** | o aviso não começa em `(R − 1,0; R + 1,1)` nem antes de 0,35 s (`quiet` `text_s 1,0`, `sign_s 0,9`, `after_s 0,2`): sai **um jab a mais** e o saque tenta depois |
| **Estados** | o saque é de pé e livre (duelo). No chão e no clinch ele dá o golpe comum do estado (`cacador_ground_punch`; no clinch, pedido §12.3) |
| **Fim da fase 1** | qualquer vitória sua na fase 1 (K.O., finalização, pano, pontos) leva à **troca** (§3.4). Perder na fase 1 = perder a luta ("CAIU NA 1ª FASE") |

### 3.3 Fase 2 — O DEMÔNIO: A ALMA (`passive.bear` com `heavy: "soul"`)
| Regra | Detalhe |
|---|---|
| **Ordem** | `order = [paw, scratch, scratch]`: `paw` = **AGARRÃO**, `scratch` = **DIRETO PESADO** (folha `heavy` do demônio). O `jab` dele fica de reserva |
| **1º ataque** | como na fase 1: o aviso começa no horário do 1º ataque; **1º agarrão aos 1,7 ou 2,6 s** da fase 2 |
| **Aviso (a mão em brasa abre)** | `stand_s` **0,8 s**: `soul_grab` quadros 0–7 (ou `soul_warn` em loop, se a tela precisar segurar). Só sai livre, como o saque |
| **AGARRÃO** (T) | um golpe com os 4 sorteios de sempre: dano × `paw_mult` **1,0**, crítico de sempre, esquiva sua + `paw_dodge_add` **0,15** × `dodge_mult` da sua tática (Contra-ataque: +0,30). **Esquivou: nada acontece** (ele volta à guarda) |
| **A ALMA** | **se o agarrão acerta**: o dano dele **é a alma** (o número sai em dourado do seu peito); a vida dele **sobe** `soul_heal` **0,12** × vida máxima dele (teto: cheia). `soul_grab` quadro 9 = puxa; o fio dourado vai do seu peito à mão de brasa, **na horizontal**, e entra no relicário |
| **Janela (engolindo)** | `t ∈ (T, T + open_s]`, `open_s` **1,0 s** (`soul_swallow`, olhos fechados, relicário aceso). O **1º golpe seu que acerta** solta a alma: **você recebe de volta o que perdeu** e **ele perde os 12%** (além do dano do golpe). `open_mult` **1,0** (a janela não multiplica: o prêmio é a alma) |
| **Se ninguém acerta** | ele fica com a alma: a sua vida não volta e a dele fica mais alta. O relicário continua aceso (1 ponto de luz por alma guardada) |
| **Teto** | **`soul_max` 2** agarrões que acertam por luta; depois, só diretos (a mão em brasa não abre mais) |
| **DIRETO** | dano × `scratch_mult` **0,8**, crítico e esquiva de sempre |
| **Intervalos** | agarrão → direto `recover_s` **1,5** (a janela fecha em 1,0; 0,5 s de respiro); direto → direto `scratch_gap_s` **1,4**; direto → começo do aviso `on4_s` **0,6**. Ciclo: **4,3 s** (mais lento que o caçador). × o fator de lentidão |
| **Letreiro** | o aviso não começa em `(R − 1,8; R + 1,1)` (`text_s 1,8` = aviso + janela) |
| **Estados** | agarrão só em pé e livre; no chão `ground_punch`, no clinch o golpe do clinch (pedido §12.3) |

### 3.4 A troca de fase (≤ 3 s na 1ª vez, ≤ 1 s depois, pulável)
Só tela: não muda evento, sorteio, dano nem chance. Tempos do registro da folha:
| t (s) | O que se vê | Folha / som |
|---|---|---|
| 0,0 | **K.O. da fase 1 à vista**: ele toma o último golpe, cai de costas, o chapéu sai voando e rola para fora | `troca_cai` (8 fps); `dono_fall` |
| 0,5 | **a pistola na mesa do córner derrete em brasa** | `opp_sec_demonio_pistola` quadro 1; `dono_pistol_melt` |
| 0,5–1,5 | caído, a brasa sobe pelas costuras do sobretudo | `troca_brasa` parado; `dono_ember` |
| 1,5–2,25 | levanta já demônio: um joelho, a mão de brasa no chão, meio de pé, guarda | `troca_levanta` (4 fps); `dono_rise` |
| 2,25–3,0 | **a barra dele enche de novo**, o nome no HUD troca (`secret_dono_name_f2`, retrato `_f2`), letreiro curto `fight_dono_phase2` | — |
- Sem tela tremendo, sem cenário mexendo; a camada da arena troca de dourado para brasa junto com a pistola (§3.9).
- Fim da fase 1 que não é K.O. de golpe (finalização, pano, pontos): a tela mostra o fim de sempre (desistência, pano, sino) e **em seguida**
  `troca_cai` a partir do quadro 1 (ele tomba de costas e o chapéu rola). Na finalização ele está no chão: pedido `troca_cai_chao` (§12.3); até
  existir, `troca_cai` quadro 2 direto.
- Depois da 1ª vez (`won + lost > 0`): **1,0 s** (pistola derretendo + último quadro de `troca_levanta` + barra cheia). Pulável depois de 0,3 s.
- A barra do **jogador não muda** na troca (a vida passa como estava: `life0`).
- **Nada sobre o letreiro (R4):** a troca começa no fim da fase 1 e o relógio da fase 2 só corre depois dela; se o fim da fase 1 cair na faixa de um letreiro de round, o letreiro **não aparece** (a fase acabou) e o `fight_dono_phase2` só entra aos 2,25 s. A fase 2 começa com o LUTEM! de sempre depois do letreiro da fase.

### 3.5 Fórmulas
```
FASE 1 (draw)
aviso          = [T − stand_s, T]                                     (só tela; S = T − 1,0)
saque          = dano × paw_mult × crítico garantido(crit_guard da sua tática) × taken_sua × variação        (esquiva de sempre)
golpe_forte    = acertou ∧ (crítico ∨ contragolpe ∨ tática ∈ break_tactics)
duelo cortado  ⇔ golpe_forte em t_b ∈ [S, T] ∧ ele livre desde S       → saque não sai; janela (t_b, t_b + open_s] × open_mult
próximo_dele   = t_b + break_recover_s × f (cortado) | T + recover_s × f (saque) | t + scratch_gap_s × f (jab) | t + (on4_s + stand_s) × f (o próximo é saque)
FASE 2 (soul)
agarrão        = dano × paw_mult × (crítico de sempre) × taken_sua × variação;  esquiva = min(dodge_cap, esq + paw_dodge_add × dodge_mult_sua)
se acerta (dano d): vida_sua −= d (a alma);  cura = min(vida_max_dele − vida_dele, soul_heal × vida_max_dele);  vida_dele += cura
janela         = (T, T + open_s]; 1º golpe seu que acerta: vida_sua = min(vida_max_sua, vida_sua + d); vida_dele −= cura   (antes do dano do golpe)
agarrão sai    ⇔ é a vez do paw ∧ almas < soul_max ∧ livre desde S       (senão: direto / golpe do estado)
LUTA INTEIRA
r1 = fase1(jog, cacador, rng);  se r1.win: r2 = fase2(jog, demônio, rng, life0 = r1.pct_player + heal);  vitória = r1.win ∧ r2.win
```
`f` = o fator de lentidão do laço (Canela). Faixas do letreiro: as de sempre, com o `quiet` de cada fase.

### 3.6 A lição é a tática
| Tática | Fase 1 (o saque) | Fase 2 (a alma) |
|---|---|---|
| **Agressivo** | **corta o duelo** com qualquer golpe que acerta no aviso; bate × 1,35 × 1,5 na janela. Se não corta, leva o saque crítico cheio (× 1,25 × 2) | leva os diretos cheios; corre contra a cura |
| **Defensivo** | **aguenta o saque**: o crítico garantido não entra, leva × 0,85. Só corta com crítico | aguenta os diretos; bate pouco |
| **Contra-ataque** | o contragolpe (de um jab esquivado) corta o duelo; esquiva mais | **esquiva mais o agarrão** (+0,30): menos almas |
Leitura para o jogador (prévia, Roteirista): **"MÃO NO COLDRE: BATA FORTE PRIMEIRO. MÃO EM BRASA: ESQUIVE, OU ACERTE ELE NO SEGUNDO EM QUE
ENGOLE E A ALMA VOLTA."**

### 3.7 Luta clara (régua do dono): como o jogador entende na 1ª luta
**Antes da 1ª luta (a mesma imagem 3 vezes):**
1. **Prévia**: a chance da **luta inteira**, as **2 regras numeradas** ("1ª FASE: O SAQUE" / "2ª FASE: A ALMA") e uma **tirinha de 4 quadros**
   feita com sprites que já existem: (1) a mão no coldre (`cacador_heavy` q.3) com o rótulo **BATA PRIMEIRO**; (2) duelo cortado
   (`cacador_draw_broken` q.1); (3) a mão em brasa aberta (`soul_warn` q.0) com o rótulo **ESQUIVE**; (4) olhos fechados (`soul_swallow` q.0) com
   o fio dourado voltando e o rótulo **BATA: A ALMA VOLTA**. Sem trava, sem plano B.
2. **Vinheta completa** (só na 1ª luta, §7): ele **entrega a pistola à juíza** e, antes do sino, **mostra a mão pairando sobre o coldre**
   (o aviso) com a espora. A juíza lê o **verso da ficha** (a letra miúda da alma).
3. **Luta**: o 1º aviso aos **1,8–2,8 s**, com o aviso de texto `fight_dono_draw`.

**Na luta:**
| Momento | O que o jogador vê e ouve |
|---|---|
| **Guarda (fase 1)** | `cacador_idle`; o coldre **vazio**; a pistola **na mesa do córner, à vista** (quadro 0) a fase inteira |
| **Aviso do saque (S)** | `cacador_draw_warn` → `cacador_heavy` q.0–7: base larga, a aba tapa os olhos, a mão aberta logo acima do coldre vazio; **espora tilinta** (`dono_spur`) nos quadros pares. 1º aviso de cada luta: `fight_dono_draw` (ex.: "QUEM SACA PRIMEIRO?") |
| **Saque (T)** | `cacador_heavy` q.8: soco do quadril em arco. Número crítico de sempre (vermelho grande). Som `dono_draw_hit` (couro + estalo seco; **nada de tiro**) |
| **Duelo cortado (t_b)** | o seu golpe forte acerta → `cacador_draw_broken` (cambaleia, a mão sai do coldre). Som `dono_draw_broken` (espora arrastando + bufo). Texto `fight_dono_broken` (ex.: "SACOU PRIMEIRO!") nas 2 primeiras vezes da luta. **Seus números em dourado** por 1 s |
| **Jab** | `cacador_jab`, sem espora, a mão nunca vai ao coldre: só o aviso tem espora |
| **No chão / clinch** | golpe comum do estado; o aviso **nunca** começa preso. Se você o prende no meio do aviso: o aviso para na hora (ele sai da pose) e não há saque |
| **Troca** | §3.4 (K.O. à vista + pistola derretendo + barra cheia + nome trocado, ≤ 3 s) |
| **Guarda (fase 2)** | `idle` do demônio: chifres, sobretudo virou couro, punho em brasa; **o relicário apagado** (0 almas) |
| **Aviso do agarrão (S)** | `soul_grab` q.0–7: a mão de brasa **sobe e abre**, dedos à mostra e halo; a outra vai ao relicário. Som `dono_soul_warn` (brasa respirando, grave e quente). 1º aviso da fase 2: `fight_dono_soul` (ex.: "ELE QUER SUA ALMA!") |
| **Agarrão erra** | ESQUIVOU! de sempre; ele volta à guarda (`idle`). Nada sai do peito |
| **Agarrão acerta (T)** | `soul_grab` q.8 (contato) e q.9 (puxa): **o número do dano sai em dourado**; a **luz dourada sai do peito do discípulo** e corre na horizontal até a mão de brasa (fio dourado da tela, 2 px, cobre os ~24 px entre o contato e o peito); entra no relicário (`soul_swallow`, relicário aceso). **A barra dele sobe à vista** (a parte nova da barra em dourado por 1 s). Som `dono_soul_take` |
| **Janela (T a T+1)** | `soul_swallow`: olhos fechados, parado. Texto `fight_dono_back` (ex.: "BATA! A ALMA VOLTA") nas 2 primeiras almas da luta |
| **A alma volta** | o seu golpe acerta na janela: o **fio dourado volta** do relicário ao seu peito (o mesmo caminho, ao contrário), **a sua barra sobe** e **a dele desce** (a parte dourada some). Relicário apaga. Som `dono_soul_back` (sino claro, curto) |
| **A alma fica** | a janela fecha sem golpe seu: o relicário **fica aceso** (1 ponto de luz por alma) e ele volta à guarda. Som `dono_soul_keep` (tampa do relicário fechando) |
| **K.O. final** | `ko`: os joelhos cedem, apoia as mãos, **a brasa apaga**; as almas guardadas **voltam todas** ao discípulo (fio dourado) antes do fim. Som `dono_ko` |
| **Derrota** | fase 1: `cacador_victory`; fase 2: `victory` (braços abertos, olhos fechados). Na janela de derrota: **"CAIU NA 1ª FASE" / "CAIU NA 2ª FASE"** + o motivo (§4) + "ALMA DEVOLVIDA: REGULAMENTO" (se perdeu na fase 2) |
| **Dá para dizer o que ele faz 1 s antes?** | **Sim**: espora + mão no coldre = saque em 1 s (bata forte); mão em brasa aberta = agarrão em 0,8 s (esquive); olhos fechados = bata agora (a alma volta). Fora disso, jab ou direto |

**Régua de avisos** (a de sempre: um por vez; ≥ 1,2 s entre um e outro; nunca com letreiro): `fight_dono_draw` (1º aviso) > `fight_dono_broken`
(2 primeiros cortes) > `fight_dono_soul` (1º agarrão) > `fight_dono_back` (2 primeiras almas). Não há trava nem plano B: a régua sobra.

### 3.8 Casos de borda
| Caso | Regra |
|---|---|
| K.O. dele no aviso | cai normal (troca na fase 1; K.O. final na 2). O saque/agarrão não sai |
| Seu golpe comum (não forte) no aviso | **não** corta: o saque sai (o número branco não é "golpe forte"; a tela não mostra corte) |
| Seu golpe em T exato | você saca primeiro: corta (se for forte) |
| Dois golpes fortes no mesmo aviso | o 1º corta; o 2º já cai na janela (× 1,5) |
| Agarrão que te derruba | K.O. de sempre; a alma não chega a ir (a luta acabou) |
| Golpe na janela que o derruba | a alma volta e ele cai (a volta é aplicada antes do dano) |
| Alma volta e a cura foi menor que 12% (ele estava quase cheio) | volta só o que ele ganhou de fato (a cura gravada) |
| Canela | atrasa jab, direto e o começo do aviso; o aviso nunca fica menor que `stand_s` |
| Pano | coberto ele não ataca nem avisa (regra de sempre); o aviso só começa livre |
| Desistência na fase 1 | `cacador_tap_out` e então a troca (§3.4) |
| Fim do tempo na fase 1 | pontos como sempre; se você vence, troca; se não, "CAIU NA 1ª FASE" |

### 3.9 Arena: a camada da final
A mesma arena secreta + **1 camada nova** só para esta luta: sol baixo entrando pela porta do hangar (luz dourada na lona) e poeira **parada** no
chão. Na troca, a mesma camada troca de cor para **brasa** (uma vez, junto com a pistola). Nada se move no fundo (lição do Naufrágio).

### 3.10 Sinal do chefe por cima do pano (regra geral, R1)
Só tela; não muda evento, sorteio, dano nem chance.
| Peça | Regra |
|---|---|
| **Dado** | cada chefe com sinal ganha `signal_over_sheet {anchor, glow, sound}` na sua `*_screen`: Vigia `{anchor "lantern" (cinto), glow "fx_signal_lantern", sound "mestre_lantern_on"}` (substitui o `lantern_through_sheet: true`, que fica aceito como sinônimo); dono fase 1 `{anchor "hand_front", glow "fx_signal_holster", sound "dono_spur"}`; fase 2 `{anchor "hand_front", glow "fx_signal_ember", sound "dono_soul_warn"}` |
| **Tela** | sempre que o sinal está ativo (Vigia: de L até o fim da janela do eco; dono: de S a T) e o pano está em cima dele, desenhar o `glow` **por cima do pano**, no ponto da âncora do quadro (`hands`/registro da folha; com o pano, a âncora do último quadro visível), pulsando no ritmo do sinal, e tocar o `sound` no início. A sombra do Vigia se ergue atrás do volume do pano |
| **Regra do dono que ajuda** | o saque e o agarrão **só saem se ele estava livre (sem pano) desde o começo do aviso**. Então, no dono, o pano nunca esconde um aviso inteiro: se o pano cai no meio do aviso, o saque/agarrão **não sai** (vira golpe comum) e o brilho por cima do pano mostra o aviso até o corte |
| **Meta (critério novo 21)** | sinal **visível** (ou o sprite, ou o brilho por cima do pano) **≥ 0,8 s antes** de todo eco, saque e agarrão, em **100%** dos casos. Teste T14 nos casos exatos com pano (`sheet_on` nos eventos) |
| **`ui_audit`** | estados `f10e1_lanterna_pano`, `f10e2_coldre_pano`, `f10e2_brasa_pano` |

## 4. Prévia e motivo da derrota
- **Prévia:** a chance da **luta inteira** (200 sementes; `luta_inteira` com o mesmo sorteio continuando, como a 10b), por tática. Linhas:
  chance total, "PASSA DA 1ª FASE: N%" (informativo), as 2 regras, a tirinha (§3.7), a linha do desafio. Sem trava, sem plano B.
- **Motivo da derrota** (`_nota_dono`; textos `reason_opp_adv_dono_*`, dica `tip_opp_adv_dono`), sempre com a fase:
  1. fase 1, `draw`: os saques que acertaram fizeram **≥ 40% do dano** que ele te deu: "O SAQUE ENTROU";
  2. fase 1, `hunter`: o resto;
  3. fase 2, `soul`: ele terminou com **≥ 1 alma guardada**: "ELE FICOU COM A SUA ALMA" (+ "ALMA DEVOLVIDA: REGULAMENTO");
  4. fase 2, `demon`: o resto.

## 5. Desafio raro (opcional): "NO SEGUNDO DA ALMA"
`challenge {type "ko_soul", text "secret_dono_ch"}`: **vencer com o K.O. final dentro da janela da alma** (o golpe que derruba o demônio cai
nos 1 s em que ele engole: `souls[i].t < t_ko ≤ souls[i].t + open_s`). Lido no resultado (`res.phases[1]`). Prêmio: só o troféu raro. A prévia mostra a
chance nas mesmas 200 sementes. Resultado no §8.4.

## 6. Final do torneio secreto (o que acontece depois de vencê-lo)
| Item | Regra |
|---|---|
| **Convite** (vitória do mestre) | **cartaz de PROCURA-SE com o rosto do discípulo** na janela de vitória do mestre, no lugar do fecho da 10e1: `secret_dono_wanted_title` ("PROCURA-SE"), recompensa escrita a mão (`secret_dono_wanted_reward`: "VIVO. A ALMA SE ACERTA NO RINGUE."), `secret_dono_next_line` com o dia `{n}` |
| **Verso da ficha** | a partir da vitória do mestre, a ficha de inscrição (a da 10d1) ganha **verso** no Dossiê: `secret_ficha_verso` ("EM CASO DE DERROTA, A ALMA FICA COM A ORGANIZAÇÃO."). Nenhum texto antigo muda; a juíza o lê na vinheta |
| Dinheiro / fama | **$ 2.000.000 + 2.500** |
| **Título secreto** (1ª vitória da linhagem) | o cartaz vira **"RECOMPENSA: PAGA"** (carimbo sobre o PROCURA-SE): `secret_dono_title` (nome final com o Roteirista). Aparece **1 vez** na janela de prêmio, fica na linhagem (Dossiê, menu: `secret_dono_menu_mark`), marco `secret_owner_won` |
| **"DOJO NO FIM DA REALIDADE LIBERADO"** | na mesma janela de prêmio, **1 vez**, depois do título: `secret_dojo_unlocked`. **Só o aviso**: nada do dojo aparece (sem botão, cenário, custo, região). Tudo isso é a 10f |
| **Osmar** | 1 fala na 1ª vez (`secret_dono_osmar_line`), sem cena nova, que **não** anuncia o último desafio nem insinua o John |
| Ficha no Dossiê | `permanent.secret.opp_sec_demonio {won, lost, first_win_campaign, challenge}`; textos `secret_dono_rap/headline/witness`, recorte `secret_dono_clipping`; retrato do caçador e, depois da 1ª vitória, os dois (caçador e `_f2`) |
| Troféu | `dono_relicario` (o relicário apagado), **8º lugar** na prateleira; raro `trophy_dono_rare` (o relicário com a luz dourada dentro, intacta) |
| Depois | CAMPANHA COMPLETA como hoje (índice 22). No templo **nada** dele (escopo §4). Revencer: prêmio de sempre, sem título nem aviso de novo |
| Números | nenhum bônus: `foto.gd` igual com e sem a vitória (o título é só marco) |

## 7. Vinheta (só apresentação)
`moment` `hunter_pistol_entrance`. **Completa 4,8 s** só na 1ª luta da linhagem contra ele; depois **curta 1,3 s** ("entra, deixa a pistola
na mesa, guarda, sino"). Pulável depois de 0,3 s. Marcos da completa:
| t (s) | `step` | O que se vê |
|---|---|---|
| 0,0 | `sunset` | a luz do hangar baixa, entra o sol da porta (a camada da final). Som: vento curto |
| 0,3 | `walk_in` | `cacador_entrance` em loop: anda devagar, a pistola na mão de lá, **segura pelo cano e apontada para o chão**. Espora a cada passo |
| 1,6 | `hand_over` | `cacador_land` q.0: estende a pistola para trás, à juíza; ela a deixa **na mesa do córner** (pistola q.0 aparece na mesa). Fala `secret_dono_judge_line` (regulamento: sem armas) |
| 2,3 | `verso` | a juíza vira a ficha e lê o **verso** (`secret_dono_verso_line`, letra miúda da alma) |
| 3,0 | `guard` | `cacador_land` q.1–2: a mão volta vazia, guarda |
| 3,3 | `demo_draw` | **a regra antes do sino**: `cacador_draw_warn` (mão sobre o coldre vazio, espora) por 1,0 s, sem saque |
| 4,3 | `name` | nome (+ `secret_dono_entrance` / `_anon`) |
Não muda evento, sorteio, dano, chance nem prévia (critério 7). A fase 2 não tem vinheta: a troca é a entrada do demônio.

## 8. Medições (Python do Blender, `-I`; caçador 22T/12T/20T e demônio 36T/5T/20T, roteiros §3; urso, PRENSA e mestre da 10e1)
Comandos no §8.7. Carreiras: **20 jogadores × 24 campanhas × 6 combinações**, 4/s (2 corridas de 10 juntadas), o mesmo robô da medição: luta
antes da data só no VERDE, no dia no AMARELO, passa o posto no VERMELHO. Contagem inclusiva (D2).

### 8.1 Ritmo (critérios 4, 6 e 16; R2 da revisão)
**Calibração:** contra uma âncora provisória (vetor na vitória sobre o mestre × 1,8 ≈ +3 min), procurando a força em que a combinação mais fraca
contra ele (JJ Finalização e JJ Por cima) chega ao dia com ~90% na melhor tática; conferido na carreira. Caçador forte demais (24T/12T/28T e demônio
44T/5T/40T) dava 9–61%: imbatível; caçador "de vidro" (pouca vida, mão pesada) deixa a fase 1 curta e ameaçadora. Ficou **22T/12T/20T** e
**36T/5T/20T**.

| Combinação | Mestre: idas | Mestre: campanhas | **Dono (título): idas** | **Dono: campanhas** | dono na mesma ida do mestre | lutas / vitórias | passou | prévia na 1ª luta (med; p25) | min do mestre ao dono (med; máx) |
|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 2; 3 | 2; 9 | **2; 3** | **2; 9** | 18 de 20 | 119 / 113 | 0 | 90%; 94% | 2,1; 4,7 |
| Boxe Contragolpista | 2; 6 | 4; 11 | **2; 7** | **5; 11** | 18 de 20 | 94 / 86 | 0 | 91%; 92% | 2,3; 4,8 |
| JJ Finalização | 2; nunca (1) | 3; nunca | **2; nunca (1)** | **5; nunca** | 15 de 19 | 87 / 68 | 0 | 91%; 96% | 2,0; 4,0 |
| JJ Por cima | 1; 3 | 1; 5 | **1; 3** | **1; 5** | 18 de 20 | 136 / 125 | 0 | 91%; 94% | 1,7; 3,9 |
| MT Canela | 2; 3 | 2; 9 | **2; 4** | **2; 14** | 17 de 19 | 109 / 99 | 0 | 90%; 92% | 1,9; 4,2 |
| MT Clinch | 2; nunca (1) | 3; nunca | **2; nunca (1)** | **3; nunca** | 19 de 19 | 118 / 108 | 0 | 90%; 96% | 1,6; 4,1 |
(célula: mediana; p90; "nunca" = chegou ao templo e não venceu nas 24)
- **Rodada final (2026-12-15), com os números do §10.1** (janela do duelo cortado 1,8 s / `break_recover_s` 2,2), 20 jogadores × 24 campanhas,
  as mesmas sementes da 1ª rodada (que usava 1,0 / 1,4 s).
- **Critério 16 / D1 (título em ≤ 4 idas na mediana):** **1–2 idas**. **Guarda de 6 campanhas (D2):** **1–5** na mediana (JJ Finalização 5, Boxe
  Contragolpista 5; na 1ª rodada, 4 e 4). **Ok em todas, com 1 campanha de folga no pior.**
- **R2 (mesma ida do Vigia):** **15–19 de 19–20** jogadores por combinação vencem o dono na mesma ida em que vencem o mestre, **1,6–2,3 min**
  depois dele (mediana; máx 4,8). **Nunca "passou" no dia: 0.** A data de 6 dias sobra.
- **O que piorou na rodada final: JJ Finalização.** Vitórias nas lutas com o dono 80/86 (93%) → **68/87 (78%)**, com prévia de 91% na hora;
  mesma ida 18 → 15 de 19; campanhas 4 → 5. A janela maior não ajuda o JJ (ele quase não corta o duelo: 0–3% das janelas com golpe), e o robô
  luta no 1º VERDE, onde a prévia de 200 sementes do JJ é a mais ruidosa. É o risco a vigiar (D12).
- Os "nunca" do dono são os mesmos do mestre (chegada tardia ao templo, D3). Campanhas por jogador até o título: JJ Finalização
  1,1,1,1,3,3,3,3,4,5,5,5,6,6,6,6,8,8,12,x; Boxe Contragolpista 1,1,1,2,2,3,3,3,3,4,5,6,6,7,8,8,9,9,10,11 (a cauda é a chegada irregular, D3).
- **Tempo até a 1ª vitória sobre o dono** (24 campanhas): 390–513 min → **32%** (meta ≤ 28%). É **a diferença do mestre com 24 campanhas
  (33%)**: o que abre é a chegada irregular do Contragolpista (D3), não o dono (sem o Contragolpista: 390–463, 19%).
- **Templo** (urso + PRENSA + mestre + dono): estadia 15 min (máx 23,9); maior intervalo sem compra p90 3:34–4:10 (≤ 10 min); 1 clique = 91–299% da
  renda sem a mão (≥ 25%).
- **Fase 1 não ficou fácil demais:** passa-se da fase 1 em 95–98% no vetor mediano (era 96–98%); o que decide continua sendo a fase 2.

### 8.2 Táticas (vetor mediano das lutas com o dono, 300 sementes) — critério 5
| Combinação | ×0,85: Agr / Def / Con (melhor − pior) | ×1,00: Agr / Def / Con (melhor − pior) | passa da fase 1 (melhor, ×1,0) | fase 2 dado a fase 1 | motivo da derrota (melhor, ×1,0) |
|---|---|---|---|---|---|
| Boxe Mão rápida | **78** / 7 / 26 (71) | **95** / 51 / 57 (44) | 97% | 98% | draw 56%, soul 31%, demon 12% |
| Boxe Contragolpista | **62** / 13 / 26 (49) | **91** / 47 / 62 (44) | 97% | 94% | demon 46%, draw 38%, soul 15% |
| JJ Finalização | 15 / **17** / 1 (16) | **72** / 57 / 20 (52) | 96% | 75% | demon 65%, soul 20%, draw 14% |
| JJ Por cima | **37** / 15 / 10 (27) | **77** / 51 / 33 (43) | 95% | 81% | demon 61%, draw 21%, soul 17% |
| MT Canela | **85** / 6 / 25 (79) | **93** / 36 / 60 (58) | 96% | 97% | draw 55%, soul 25%, demon 20% |
| MT Clinch | **67** / 27 / 31 (40) | **96** / 67 / 63 (32) | 98% | 98% | draw 54%, soul 31%, demon 15% |
- **Uma tática ≥ 50%** em toda combinação no vetor mediano (×1,0: 72–96%). **Melhor − pior ≥ 15 em 12 de 12 pontos** (16–79).
- **A lição lê, mas é uma só:** o **Agressivo é a melhor em 11 de 12** (no JJ Finalização ×0,85 o Defensivo empata por cima, 17 × 15) ("quem saca primeiro ganha": ele corta o duelo com qualquer golpe). O
  Defensivo aguenta o saque e é a 2ª no JJ; o Contra-ataque esquiva o agarrão, mas bate pouco. A PRENSA também ensinava Agressivo; ver D8.
- O vetor mediano da rodada final é a mediana de todas as lutas com o dono, e o do JJ ficou mais baixo (ele luta mais vezes perto do limiar). No ×0,85 o JJ cai para 17–37%: o JJ é o que mais sente o dono (bate devagar e quase não corta o duelo). No dia, a carreira mostra que ele vence
  na mesma ida (§8.1).
- Vetores (F/A/R, mediana das lutas da carreira): JJ 15,6–16,9T / 9,5–10,2T / 37,8–40,7T; Boxe 23,2–25,9T / 26,0–29,1T / 14,2–14,6T; MT 30,1–33,9T /
  21,1–23,8T / 14,9–15,5T (`tools/sim/fase10e2_vetores.json`).

### 8.3 Luta clara (critérios 3, 4, 17, 18 e o novo 21)
| Medida | Resultado |
|---|---|
| Sinal da fase 1 (aviso do saque antes do fim da fase) | **100%** das lutas, todas as combinações (critério 3: ≥ 95%) |
| Sinal da fase 2 (aviso do agarrão), nas lutas que chegam à fase 2 | **100%** |
| Aviso → saque / aviso → agarrão | **1,00 s / 0,80 s em 100%** (critério 18: ≥ 0,8) |
| 1º aviso | fase 1: 1,8 s (strikers) e 0,9 s (JJ, ele ataca primeiro); fase 2: 1,8 s |
| Por luta (fase 1): avisos / cortados / saques / saques que acertam | strikers 1,1–1,4 / 0,4–0,7 / 0,4–0,9 / 0,3–0,7; JJ 2,6–2,9 / 0,4–0,5 / 1,0–1,3 / 0,9–1,3 |
| Golpe seu na janela do corte (1,8 s) | strikers 94–97%; JJ 0–3% (o JJ quase não corta, e quando corta é pelo contragolpe) |
| Por fase 2: agarrões / almas / almas que voltaram | 0,7–1,1 / 0,45–0,75 / 0,32–0,70 (**a alma volta em 64–91%** das vezes) |
| Duração da fase 1 (min; med; máx) | strikers 5,0; 5,5–7,2; 13,5 · JJ 5,0; 8,6–11,7; 16,0 |
| Duração da fase 2 | strikers 5,0; 5,0–6,0; 12,5 · JJ 5,0; 7,7–8,3; 16,0 |
| **Tela inteira** (intro + fase 1 + troca 3 s + fase 2 + saída) | **mediana 16,5–19,2 s (strikers), 24,5–26,5 s (JJ)**; máximo 25,2–27,5 (strikers) e **37–38 s no JJ** (fases que vão ao relógio). Ver D9 |
| Saque ou agarrão com pano em cima no aviso | **0** por construção (só saem livres desde S); o brilho por cima do pano (§3.10) cobre o aviso cortado |
| Aviso sob o letreiro do round | 0 (regra R4; T2 confere nos casos) |

### 8.4 Desafio raro (200 sementes; melhor tática para o desafio) — §5
| Combinação | `ko_soul` (escolhido) ×0,85 / ×1,0 / ×1,15 | `no_soul` (sem alma presa) ×1,0 | `no_grab` (sem ser agarrado) ×1,0 | `no_sign_hit` (nem saque nem agarrão) ×1,0 |
|---|---|---|---|---|
| Boxe Mão rápida | 12,0 / **20,5** / 29,0% | 87% | 50% | 36% |
| Boxe Contragolpista | 0,0 / **2,5** / 7,0% | 92% | 61% | 48% |
| JJ Finalização | 0,0 / **1,5** / 2,5% | 85% | 23% | 23% |
| JJ Por cima | 0,5 / **1,0** / 1,0% | 35% | 13% | 8% |
| MT Canela | 4,0 / **17,0** / 27,0% | 95% | 61% | 39% |
| MT Clinch | 1,0 / **5,0** / 15,0% | 81% | 51% | 24% |
- A sugestão do escopo ("vencer sem perder nenhuma alma") **não é rara**: a alma volta em 64–91% das vezes, então `no_soul` dá 81–95%. Escolhido
  **`ko_soul`**: "**derrube o demônio no segundo em que ele engole a alma**" (K.O. final dentro da janela): 1–20% no ponto da luta. JJ ≈ 1–2%,
  como o D5 do Vigia (decisão D10).

### 8.5 2ª arte e O LENÇOL (critério 6)
O dono não trava nenhum jeito: **plano B nunca abre**, a escolha de 2ª arte não muda por causa dele (fica a da 10e1, D6).

### 8.6 Prévia honesta (critério 5)
90 pontos (6 combinações × 5 forças × 3 táticas), prévia 200 × real 1.000 da luta inteira: **média 1,8 pontos; pior 8,8** (Boxe Mão rápida
×0,85 Agressivo: 67,5% × 76,3%; a prévia errou para baixo). O pior é o ruído de 200 sementes (10e1 7,9; 10d2 8,0).

### 8.7 Comandos e o que falta medir
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_10E2_ANC_S=0 $PY -I tools/sim/fase10e2_sim.py ancora      (âncora; × 1,8 à mão para +3 min) ; SIM_10E2_VET=ancora ... calib
SIM_10E2_OUT=$TEMP/f10e2_a $PY -I tools/sim/fase10e2_sim.py carreira          (10 jogadores × 24, ~2 h com 6 processos)
SIM_10E2_OUT=$TEMP/f10e2_b SIM_10E2_S0=10 $PY -I tools/sim/fase10e2_sim.py carreira
SIM_10E2_OUT=$TEMP/f10e2_v20 SIM_10E2_JUNTA="$TEMP/f10e2_a;$TEMP/f10e2_b" $PY -I tools/sim/fase10e2_sim.py juntar ritmo
$PY -I tools/sim/fase10e2_sim.py luta desafio honesta exportar
```
| Item | Quem | Como |
|---|---|---|
| Casos exatos no motor do jogo | Programador | `tests/data/fase10e2_casos.json` (100 casos: 63 vitórias; 73 chegam à fase 2; fins dano 89, chão 6, pontos 3, finalização 2; 55 duelos cortados; 50 saques que acertam; 37 almas, 29 voltaram; 5 com o desafio; motivos draw 21, hunter 6, soul 5, demon 5) |
| Carreira com a janela final (1,8 / 2,2 s) | Designer, se o Diretor quiser | só pode melhorar o ritmo (§8.1, nota) |
| Clareza em movimento (critérios 3, 17, 18, 21) | QA + dono | "dá para dizer, 1 s antes, o saque, o agarrão e quando bater para a alma voltar?"; a troca lê sem explicação; o Vigia e o dono seguidos (sombra × alma) |
| Teto (critério 10) | QA, se o Diretor quiser | o teto de sempre não chega ao templo: não muda |

## 9. Save (continua v13; só opcionais)
| Campo | O que é |
|---|---|
| `permanent.secret.opp_sec_demonio` | `{won, lost, first_win_campaign, challenge}` (só depois da 1ª luta) |
| marco | `secret_owner_won` (1ª vitória: título, "DOJO LIBERADO", fala do Osmar, menu) |
| título | derivado do marco (nada gravado a parte) |
| verso da ficha | derivado de `opp_sec_mestre.won ≥ 1` |
| `career.fight.result` | a luta do dono grava `phase_end` e, por fase, o bloco `bear` (§10.3) |
- **A alma nunca é salva.** `validar_permanente`: ficha do dono com `won ≥ 1` sem o mestre vencido: descartada com aviso.
- `foto.gd`: acrescentar o marco novo; o resto já sai.

## 10. Contrato de dados e motor (Programador)

### 10.1 `data/league_secret.json`: 4º item de `opponents` (valores fechados do Designer; o Programador grava)
```json
{
  "id": "opp_sec_demonio", "location": "temple", "league": "secret",
  "name": "secret_dono_name", "name_f2": "secret_dono_name_f2", "description": "secret_dono_ficha", "nick": "secret_dono_nick",
  "anon_name": "secret_dono_anon", "entry": "secret_dono_entrance", "entry_anon": "secret_dono_entrance_anon",
  "profile": "FORTE", "style": "sobretudo",
  "strength": 36000000000000, "agility": 5000000000000, "endurance": 20000000000000,
  "prize_money": 2000000, "prize_fame": 2500, "prep_days": 6, "belt": false,
  "phase1": {
    "name": "secret_dono_name", "strength": 22000000000000, "agility": 12000000000000, "endurance": 20000000000000,
    "passive": { "id": "adv_cacador",
      "bear": { "heavy": "draw", "order": ["paw", "scratch", "scratch"],
        "stand_s": 1.0, "on4_s": 0.5, "recover_s": 1.0, "scratch_gap_s": 0.9,
        "paw_mult": 1.8, "paw_crit": true, "paw_dodge_add": 0.0, "scratch_mult": 0.5,
        "open_s": 1.8, "open_mult": 1.5, "break_recover_s": 2.2, "break_tactics": ["aggressive"],
        "quiet": { "fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.0, "after_s": 0.2, "fill": "scratch" } } }
  },
  "passive": { "id": "adv_demonio",
    "bear": { "heavy": "soul", "order": ["paw", "scratch", "scratch"],
      "stand_s": 0.8, "on4_s": 0.6, "recover_s": 1.5, "scratch_gap_s": 1.4,
      "paw_mult": 1.0, "paw_crit": false, "paw_dodge_add": 0.15, "scratch_mult": 0.8,
      "open_s": 1.0, "open_mult": 1.0, "soul_heal": 0.12, "soul_max": 2,
      "quiet": { "fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 1.8, "after_s": 0.2, "fill": "scratch" } } },
  "between": { "carry_life": true, "heal": 0.0, "turn_s": 3.0, "turn_s_short": 1.0, "skip_after_s": 0.3 },
  "moment": { "id": "hunter_pistol_entrance", "full": [
      {"t": 0.0, "step": "sunset"}, {"t": 0.3, "step": "walk_in"}, {"t": 1.6, "step": "hand_over", "judge_line": "secret_dono_judge_line"},
      {"t": 2.3, "step": "verso", "judge_line": "secret_dono_verso_line"}, {"t": 3.0, "step": "guard"}, {"t": 3.3, "step": "demo_draw"},
      {"t": 4.3, "step": "name"} ],
    "full_s": 4.8, "short_s": 1.3, "skip_after_s": 0.3, "skippable": true, "debris_stack_max": 0 },
  "dono_screen": {
    "draw_sheets": { "warn_loop": "cacador_draw_warn", "draw": "cacador_heavy", "warn_frames": 8, "hit_frame": 8, "broken": "cacador_draw_broken" },
    "draw_warn_hold_s": 0.2, "jab_sheet": "cacador_jab",
    "soul_sheets": { "warn_loop": "soul_warn", "grab": "soul_grab", "hit_frame": 8, "soul_frame": 9, "swallow": "soul_swallow" },
    "punch_sheet": "heavy",
    "turn_sheets": ["troca_cai", "troca_brasa", "troca_levanta"], "turn_times": [0.0, 0.5, 1.5, 2.25, 3.0],
    "pistol_sprite": "opp_sec_demonio_pistola", "pistol_melt_at_s": 0.5,
    "soul_color": "Y2", "soul_thread_px": 2, "open_color": "Y2",
    "first_draw_text": "fight_dono_draw", "broken_text": "fight_dono_broken", "broken_text_count": 2,
    "first_soul_text": "fight_dono_soul", "back_text": "fight_dono_back", "back_text_count": 2, "phase2_banner": "fight_dono_phase2",
    "arena_layer": "arena_hangar_sunset", "arena_layer_f2": "arena_hangar_ember"
  },
  "fight_line": "opp_dono_fight_line", "next_line": "secret_dono_next_line",
  "wanted": { "title": "secret_dono_wanted_title", "reward": "secret_dono_wanted_reward", "paid": "secret_dono_title" },
  "verso": "secret_ficha_verso", "dojo_line": "secret_dojo_unlocked", "osmar_line": "secret_dono_osmar_line",
  "dossier": { "rap_sheet": "secret_dono_rap", "headline": "secret_dono_headline", "witness": "secret_dono_witness" },
  "clipping": "secret_dono_clipping",
  "challenge": { "type": "ko_soul", "text": "secret_dono_ch" },
  "trophy": { "id": "dono_relicario", "sprite": "trophy_dono", "sprite_rare": "trophy_dono_rare",
              "name": "trophy_dono_name", "name_rare": "trophy_dono_rare_name" },
  "prize_title": "secret_dono_prize_title", "prize_line": "secret_dono_prize_line",
  "press_title": "press_title_dono", "menu_mark": "secret_dono_menu_mark"
}
```
- A janela de vitória do mestre mostra a `next_line` e o `wanted` **do próximo** (o dono), no molde de `secret_mestre_next_line` na vitória da
  PRENSA. O `close_line` do mestre se cala pela regra do "último da liga". Nos números do mestre nada muda.
- `dono_screen` é só apresentação.

### 10.2 Validação (`FightData._validar_bear`)
| Campo | `heavy "draw"` | `heavy "soul"` |
|---|---|---|
| `stand_s` | **≥ 0,8** (critério 18) | **≥ 0,8** |
| `order` | ≥ 1 `paw` | ≥ 1 `paw` |
| `break_recover_s` | ≥ `open_s` e ≥ `stand_s` | — |
| `break_tactics` | lista de ids de tática válidos | — |
| `open_s` / `open_mult` | 0,3–2,0 / 1–3 | 0,3–2,0 / 1–3 |
| `soul_heal` / `soul_max` | — | 0–0,3 / 1–3 (inteiro) |
| `recover_s` | — | ≥ `open_s` |
| `phase1` (no adversário) | F/A/R > 0 e `passive.bear` válido; `between.turn_s ≤ 3,0`, `turn_s_short ≤ 1,0` | |
Inválido = sem roteiro + aviso (como hoje).

### 10.3 Motor (`scripts/roteiro_urso.gd`; porta do `Roteiro` de `fase10e2_sim.py`)
Os 2 modos usam o esqueleto do **urso** (subida = aviso, `livre`/`desde`, faixas do letreiro, `extra`), com `primeiro = true`:
- `ataque()` `draw`/`soul`: no `primeiro`, `prox[1] = fora_do_letreiro(t) + stand_s`, `saque_em = prox[1]`, devolve true. Depois:
  `tipo = scratch se extra senão order[k % n]`; no `soul`, `paw` vira `scratch` se `almas.size() ≥ soul_max`. `paw` → `broken` (draw, se
  `quebra` marcada) | `paw` (livre desde `t − stand_s`) | `lost`; grava `avisos.append([t − stand_s, t, cur])`. Agenda como o urso, com
  `t_b + break_recover_s × f` no `broken`; `saque_em = prox[1]` só se o próximo é `paw` e não é `extra`. `broken` devolve **true** (nenhum
  sorteio); o resto false.
- `numeros()` quem 1: `paw` → `dano × paw_mult`, crit 1 se `paw_crit`, esquiva + `paw_dodge_add × dodge_mult`; `scratch`/`lost` →
  `dano × scratch_mult`. Quem 0: guarda `liv0 = livre ∧ saque_em ≥ 0 ∧ desde ≤ saque_em − stand_s`; postura `open` na janela do último corte
  (draw) ou da última alma (soul), × `open_mult`.
- **Gancho novo depois do acerto** (o único que muda os 7 laços: 1 linha antes de `vida[alvo] -= d`):
  `urso.depois_acerto(quem, t, d, e_crit, contra, tatica_id, vida, vmax)`. Faz: quem 1 com `paw` no draw → conta `saque_hits`/`saque_dano`;
  no soul → `cura = min(vmax[1] − vida[1], soul_heal × vmax[1])`, `vida[1] += cura`, `almas.append({t, d, cura, back -1})`.
  Quem 0: draw → se `(e_crit ∨ contra ∨ tatica ∈ break_tactics) ∧ quebra < 0 ∧ saque_em ≥ 0 ∧ liv0 ∧ S ≤ t ≤ saque_em`: `quebra = t`,
  `quebras.append(t)`; soul → em postura `open` com a última alma sem volta: `vida[0] = min(vmax[0], vida[0] + d_alma)`, `vida[1] −= cura`,
  `back = t`. Eventos: `soul_take {heal}` no agarrão, `soul_back {player_gain, opp_loss}` na volta, `draw_broken` no corte.
- `resultado()` → `res.bear`: `moves`, `warnings` (`[S, T, paw|broken|lost]`), `breaks`, `draw_hits`, `draw_damage`, `souls` (`[t, d, heal,
  back]`), `grabs`, `windows_hit`. `bear_move` nos eventos: `draw|jab|grab|punch`.
- **Luta inteira:** reusar `luta_inteira(m1, m2, cen1, cen2, rng, carry, heal, registro)` da 10b com o motor de cada fase
  (`motor_para(phase1)` e `motor_para(dono)`); a prévia, `chance` e o `rodar` da escada passam por ela quando o adversário tem `phase1`.
  `res`: `{win, phase_end, life_start_2, pct_player, phases [r1, r2]}`. O sorteio **continua** (mesmo `rng` / mesma lista).
- **Sem `heavy` ou com `jam`/`echo`: nada muda** (os 100 casos de urso, PRENSA e mestre batem idênticos).

### 10.4 Estado e tela
- `torneio_secreto.gd`: `e_dono`; `luta_atual().dono` {phase_end, warnings, breaks, souls, screen (`dono_screen`), between, challenge_done,
  defeat_reason, defeat_phase}; prévia ganha `dono` (+ tirinha, `phase1_chance`) e `dono_challenge`; o resumo da 1ª vitória ganha `title`,
  `dojo_line`, `osmar_line`.

## 11. Textos para o Roteirista (ids e o que cada um diz; sem texto final)
| id | O que é |
|---|---|
| `secret_dono_name` / `secret_dono_name_f2` | nome do caçador (como ele se apresenta) e o do demônio (HUD na fase 2). Nada que lembre herói, vilão, skin, nem **John**/bala |
| `secret_dono_nick` / `_anon` / `_ficha` | apelido; nome antes da 1ª vitória; ficha da escada ("nunca constou em lista nenhuma") |
| `secret_dono_entrance` / `_entrance_anon` | anúncio da entrada |
| `secret_dono_next_line` | na vitória do mestre: o PROCURA-SE e o dia `{n}` |
| `secret_dono_wanted_title` / `_wanted_reward` | o cartaz: "PROCURA-SE" e a recompensa escrita a mão ("VIVO. A ALMA SE ACERTA NO RINGUE.") |
| `secret_ficha_verso` | o verso da ficha (a letra miúda: em caso de derrota, a alma fica com a organização) |
| `secret_dono_judge_line` / `secret_dono_verso_line` | a juíza na vinheta: recebe a pistola (regulamento: sem armas); lê o verso (alma só se ganha no ringue e devolve-se) |
| `opp_dono_fight_line` | linha curta do cartão |
| `opp_passive_adv_dono_name` / `_line` | nome das 2 regras (provisório: O SAQUE / A ALMA) e a linha da prévia (§3.6) |
| `previa_dono_strip_1..4` | rótulos da tirinha (BATA PRIMEIRO / CORTADO / ESQUIVE / BATA: A ALMA VOLTA) |
| `previa_dono_phase1` | "PASSA DA 1ª FASE: {n}%" |
| `fight_dono_draw` (≤ 18) / `fight_dono_broken` (≤ 14) / `fight_dono_phase2` (≤ 18) / `fight_dono_soul` (≤ 18) / `fight_dono_back` (≤ 18) | avisos da luta |
| `reason_opp_adv_dono_draw` / `_hunter` / `_soul` / `_demon`, `tip_opp_adv_dono`, `defeat_phase_1` / `defeat_phase_2`, `defeat_soul_returned` | motivos (§4), dica, a fase e "ALMA DEVOLVIDA: REGULAMENTO" |
| `secret_dono_ch` / `_ch_tip` | desafio raro (derrubar o demônio no segundo em que ele engole a alma) |
| `secret_dono_rap` / `_headline` / `_witness` / `_clipping` | Dossiê |
| `trophy_dono_name` / `trophy_dono_rare_name` | troféus |
| `secret_dono_prize_title` / `_prize_line` / `secret_dono_title` | prêmio e o título "RECOMPENSA: PAGA" |
| `secret_dojo_unlocked` | "DOJO NO FIM DA REALIDADE LIBERADO" |
| `secret_dono_osmar_line` | 1 fala do Osmar; não anuncia o último desafio nem o John |
| `press_title_dono` / `secret_dono_menu_mark` | imprensa e marco |
**Proibido em qualquer texto:** tiro, bala, cartucho, mira, munição, "o primeiro", gesto de 2 toques no chapéu, e qualquer palavra de terror
(sangue, grito). O demônio é sério e formal (cobrador de dívida antiga), a graça é a juíza e o regulamento.

## 12. Sons, UI e Arte

### 12.1 Sons
| id | Quando | Como |
|---|---|---|
| `dono_spur` | aviso do saque (quadros pares) | tilintar curto de espora. **É o som do sinal da fase 1** |
| `dono_draw_hit` | contato do saque | couro + estalo seco de soco. **Nada de tiro, estampido ou eco de bala** |
| `dono_draw_broken` | duelo cortado | espora arrastando + bufo curto |
| `dono_fall` / `dono_pistol_melt` / `dono_ember` / `dono_rise` | troca 0,0 / 0,5 / 0,5–1,5 / 1,5 s | baque nas costas; metal chiando baixo; brasa crepitando; passo pesado |
| `dono_soul_warn` | aviso do agarrão | brasa respirando, grave e quente. **É o sinal da fase 2** |
| `dono_soul_take` / `dono_soul_back` / `dono_soul_keep` | a alma sai / volta / fica | sopro dourado subindo; sino claro curto; tampa de metal fechando |
| `dono_ko` | K.O. final | brasa apagando (chiado que morre) |
| `dono_walk` | vinheta | passos com espora no concreto |
Teste em mudo: `--audio-driver Dummy`. Os golpes comuns usam os sons de sempre.

### 12.2 UI/UX (com a skill `alinhamento-ui`)
| Tela | O quê |
|---|---|
| Vitória do mestre | o **cartaz PROCURA-SE** (rosto do discípulo, recompensa a mão, dia) no lugar do fecho da 10e1 |
| Dossiê | verso da ficha (depois do mestre); ficha do dono (depois da 1ª vitória); cartaz "RECOMPENSA: PAGA" |
| Prévia | chance da luta inteira, "PASSA DA 1ª FASE", as 2 regras, tirinha de 4 quadros, desafio |
| Luta | pistola na mesa (q.0 → q.1 na troca); 2 barras do adversário na mesma posição (a da fase 2 entra cheia na troca); aviso do saque com espora; números dourados na janela; **fio dourado** da alma (2 px, Y2 em cima, Y1 embaixo, ondinha; do peito do discípulo à `soul_point`, na horizontal) indo e voltando; a parte da barra dele que subiu fica dourada até a alma voltar ou a janela fechar; relicário com 0–2 pontos de luz; letreiro da fase 2 |
| Troca | §3.4 (≤ 3 s; ≤ 1 s depois; pulável) |
| Derrota | "CAIU NA 1ª/2ª FASE" + motivo + "ALMA DEVOLVIDA: REGULAMENTO" |
| Prêmio | título (carimbo RECOMPENSA: PAGA), depois "DOJO NO FIM DA REALIDADE LIBERADO", 1 vez cada |
| Prateleira | 8º lugar (`dono_relicario`) |
| `ui_audit` | estados próprios: prévia; aviso do saque; duelo cortado; troca (3 quadros); aviso do agarrão; alma saindo; janela; alma voltando; relicário com 2; derrota fase 1 e fase 2; prêmio com título e aviso do dojo (critério 12) |

### 12.3 Pedidos à Arte (folha aprovada; só o que falta para a regra ler)
| Pedido | Por quê |
|---|---|
| `cacador_clinch_punch` e `clinch_punch` (demônio), 3 quadros | preso no clinch ele ainda bate (o laço do Clinch tem golpe dele); hoje só existe `held_clinch` |
| `troca_cai_chao` (2 quadros: do chão de costas, o chapéu rola) | fim da fase 1 por finalização (ele já está no chão) |
| relicário com **0, 1 e 2 pontos de luz** (camada pequena no cinto, nas 2 formas da fase 2) | almas guardadas visíveis |
| camadas da arena `arena_hangar_sunset` e `arena_hangar_ember` (paradas) | §3.9 |
| cartaz PROCURA-SE (com área para o retrato do discípulo) e o carimbo "RECOMPENSA: PAGA" | convite e título |
| verso da ficha (a ficha da 10d1 virada, letra miúda) | Dossiê e vinheta |
| troféus `trophy_dono` (relicário apagado) e `trophy_dono_rare` (relicário com a luz dourada) | prateleira |
| brilhos `fx_signal_lantern`, `fx_signal_holster` (mão aberta + espora, dourado-couro) e `fx_signal_ember` (mão de brasa aberta, laranja), 3 quadros cada, para desenhar por cima do pano | R1 (§3.10) |
| o `jab` do demônio | fica **sem uso** (reserva): o golpe comum da fase 2 é o `heavy` |

## 13. Critérios de aceite verificáveis (10e2)
Os do escopo (1–12, 16–20) continuam valendo; estes são os testes. `tests/test_fase10e2.gd`, headless, save de teste próprio.
| # | Teste | Passa quando |
|---|---|---|
| T1 | casos exatos | os 100 casos de `fase10e2_casos.json` batem (eventos, `bear_moves`, `warnings`, `breaks`, `souls`, `phase_end`, `life_start_2`, fim, `challenge`, `defeat_reason`) com tolerância 1e-6, com a lista de sorteios continuando da fase 1 para a 2 |
| T2 | o sinal não mente (crit. 18) | em todo caso: cada saque (`paw` da fase 1) e cada agarrão tem aviso `T − S ≥ 0,8` (−1e-9); nenhum `broken` sem golpe forte seu em `[S, T]`; nenhum aviso numa faixa do letreiro; nenhum agarrão depois de `soul_max` almas; a pistola nunca é golpe (não existe move de pistola) |
| T3 | nada muda antes | os 100 casos de urso, PRENSA e mestre continuam idênticos; `foto.gd` sem templo idêntica à main |
| T4 | escada e data (crit. 2) | mestre vencido → próximo = dono (índice 21), `fight_day` = hoje + 6, a vitória mostra o cartaz e não o fecho da 10e1; vencer o dono → índice 22, título e aviso do dojo na 1ª vez, nada na 2ª |
| T5 | troca (crit. 17) | em 100% das lutas que chegam à fase 2: a sequência da troca dura ≤ 3,0 s (1ª) / ≤ 1,0 s (depois), a pistola passa a q.1, a barra dele volta a 100%, o nome troca; a vida do jogador na fase 2 começa em `pct_player` da fase 1 |
| T6 | a alma (crit. 18) | todo `soul_take` sobe a barra dele em `min(falta, 0,12 × vmax)` e todo `soul_back` devolve exatamente o tirado e tira exatamente a cura |
| T7 | nada sai da luta | `foto.gd` igual com vitória e com derrota no dono, menos os campos do torneio; a alma não está no save |
| T8 | derrota | perder → fim de campanha com a **fase** e o motivo (§4); fase 2 → "ALMA DEVOLVIDA: REGULAMENTO" |
| T9 | desafio `ko_soul` | os casos marcados e só eles |
| T10 | vinheta e troca (crit. 7) | mesma semente com e sem vinheta/troca → mesmo resultado; completa só com `won + lost == 0` |
| T11 | roteiro inválido | `stand_s < 0,8`, `soul_max` fora de 1–3, `break_recover_s < open_s` → aviso e sem roteiro |
| T12 | travas (crit. 20) | o dono sem `locks`; urso/PRENSA/mestre cobrem os 6 jeitos 1 vez cada |
| T13 | textos proibidos (crit. 9 e 19) | busca nos textos novos por tiro/bala/cartucho/mira/munição e nomes conhecidos = 0; nenhum texto do dojo além de `secret_dojo_unlocked` |
| T14 | sinal por cima do pano (R1, crit. novo 21) | em todo caso com `sheet_on`: todo eco (Vigia), saque e agarrão tem sinal visível (sprite livre ou brilho por cima do pano) ≥ 0,8 s antes; nenhum saque/agarrão com pano em cima em algum instante de [S, T] |
| UI | `ui_audit --estados todos --estrito` = 0 problemas, com os estados do §12.2 |
| QA em movimento | na 1ª luta: o QA diz, 1 s antes, quando vem o saque, quando vem o agarrão e quando bater para a alma voltar; a troca lê sem explicação |

## 14. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| **D8** | A tática que vence o dono é sempre a **Agressiva** (melhor em 11 de 12; a PRENSA também ensinava Agressivo) | **Aceitar**: é a regra da fase 1 dita em voz alta ("quem saca primeiro ganha"), o jogador entende na hora, e a fase 2 ainda pede esquivar ou bater na janela. Melhor − pior 16–79 pontos, prévia honesta | Tirar o "qualquer golpe do Agressivo corta" e deixar só crítico/contragolpe: Defensivo e Contra-ataque sobem, mas o corte vira raro e quase invisível no JJ e no Boxe (medido antes: 0 cortes no JJ) |
| **D9** | Fases mais curtas que o "8–15 s" do escopo nos strikers (fase 1 e fase 2 com mediana 5–7 s) e tela de até **37–38 s** no JJ quando uma fase vai ao relógio (mediana 24,5–26,5 s) | **Aceitar o relógio de sempre** por fase: os strikers veem o saque, a troca e a alma em 100% das lutas; o JJ passa de 30 s só nas lutas que vão aos pontos | Relógio de 2 rounds por fase (10,7 s): garante ≤ 28 s sempre, mas mexe nos 7 laços e corta a pegada da Finalização (o JJ perde chance) |
| **D10** | Desafio raro: a sugestão "sem perder nenhuma alma" dá 81–95% (a alma volta quase sempre). Proponho **"K.O. no segundo da alma"** (`ko_soul`): 1–20%; JJ ≈ 1–2% | **Aceitar `ko_soul`**, como o D5 do Vigia: o troféu raro é só visual | (b) `no_sign_hit` (nem saque nem agarrão te acertam): 8–48%, raro só no JJ; (c) `no_soul`: não é raro |
| **D12** | Na rodada final o **JJ Finalização** vence 78% das lutas com o dono (prévia 91%) e faz o título em **5 campanhas** (guarda 6); 15 de 19 na mesma ida | **Aceitar e vigiar**: cabe na guarda e a prévia honesta mede ±1,8 em média; é o ruído da prévia de 200 sementes no limiar, no JJ. Se o QA ou o dono acharem pesado: demônio com 10% menos resistência (18T), sem rodar de novo o resto | Enfraquecer o demônio para todos agora (o JJ Por cima e os strikers já vencem com folga) |
| **D11** | Tempo até o título: diferença entre combinações **32%** (meta ≤ 28%) | **Aceitar**: é a do mestre com 24 campanhas (33%); vem da chegada irregular do Contragolpista (D3, Polimento). Sem ele: 19% | Mexer na chegada ao templo agora (fase antiga; D3 já mandou para o Polimento) |

## 15. Resumo
- **O dono do torneio** é o 4º degrau (índice 21; 22 = escada completa), **6 dias (3 min) depois do Vigia**, $ 2.000.000 + 2.500, sem trava.
  Chega pelo **cartaz PROCURA-SE** na vitória do Vigia (o fecho do Vigia some); vencer dá o título **"RECOMPENSA: PAGA"** e o aviso **"DOJO NO FIM
  DA REALIDADE LIBERADO"** (1 vez, nada do dojo aparece).
- **Luta de 2 fases** com o motor da 10b (`luta_inteira`: a vida passa, o sorteio continua). **Fase 1, o caçador (22T/12T/20T): O SAQUE** —
  mão no coldre vazio 1,0 s (espora) → soco do quadril ×1,8, crítico garantido; **golpe forte seu no aviso corta o duelo** (crítico, contragolpe ou
  qualquer golpe no Agressivo): ele cambaleia e fica aberto 1,8 s (×1,5). **Troca ≤ 3 s:** cai, chapéu rola, **a pistola derrete**, levanta
  demônio, barra cheia. **Fase 2, o demônio (36T/5T/20T): A ALMA** — mão em brasa abre 0,8 s → agarrão; se acerta, a vida que ele tirou sai
  dourada do peito e **a barra dele sobe 12%**; **acerte-o no 1 s em que engole e a alma volta**. Máx. 2 por luta, nada sai da luta.
- **Revisão da 10e1:** sinal do chefe **por cima do pano** (regra geral para Vigia e dono, ≥ 0,8 s em 100%), nada sob o letreiro, sombra
  lilás/chão × alma dourada/peito, fecho do Vigia some.
- **Números (rodada final):** título em **1–2 idas** e **1–5 campanhas** (mediana); **15–19 de 19–20** vencem o dono na mesma ida do Vigia,
  ~2 min depois; passou 0; prévia na 1ª luta 90–91%; fase 1 passada em 95–98%; sinais em **100%**; aviso ≥ 0,8 s em 100%; alma volta em 64–91%;
  tela 16,5–25,9 s (mediana); prévia ±1,8 (pior 8,8).
- **Para o dono:** D8 (Agressivo a melhor), D9 (fases curtas nos strikers; JJ até 38 s nas lutas aos pontos), D10 (desafio `ko_soul`),
  D11 (32% de diferença de tempo, a mesma do Vigia), D12 (JJ Finalização no limite: 5 de 6 campanhas).
