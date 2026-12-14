# Fase 10d2 — Torneio secreto: o ciborgue A PRENSA (design)

Designer de Jogo, 2026-12-13. Base: `fase10d-escopo.md` (§3.4, §3.5, §3.6, E1–E9 aprovados; critérios 1–12 e 16–18), `fase10d1-design.md` (o
torneio, a escada, o formato de roteiro `passive.bear`, D1–D7), `fase10d1-storyboard.md` (régua de avisos, letreiro do round), `cenas-curtas.md`
§3a (vinheta do ciborgue), `linguagem.md` (voz). Código lido: `scripts/roteiro_urso.gd`, `scripts/estado/torneio_secreto.gd` (por grep).
Simulador: **`tools/sim/fase10d2_sim.py`** (roda em cima do `fase10d1_sim.py`, pilha inteira + o urso; só acrescenta).
**Revisão 2 (2026-12-14):** decisões C1–C7 tomadas (§13); texto ajustado à folha atual da PRENSA (emperra no chão e no clinch, chão de
costas, desistência); **números fechados**: medidos contra a 10d1 final (urso 3,9T/1,45T/3,9T, 14 dias, D1–D7; `league_secret.json` sem mudança
desde a aprovação). Só voltam a mexer se a 10d1 mudar ou o teste em jogo pedir. O que ainda falta medir está no §8.8.
Casos exatos já gerados: **`tests/data/fase10d2_casos.json`** (100).
Dados: o 2º adversário de **`data/league_secret.json`** (valores fechados no §10.1; **não gravado por mim**: `data/` é do Programador nesta etapa).
**Arte aprovada pelo dono: A PRENSA** (operário de usina com braço de prensa hidráulica). Folha em `assets/sprites/opponents/opp_sec_ciborgue/`,
registro em `tools/art/fase10d2_ciborgue_sprites.json` (quadro 176x144, pivô (90,138), virado para a esquerda). Este documento segue a folha.

---

## 0. Em uma frase
Depois do urso vem a 2ª inscrição: **A PRENSA**, um operário de usina com o **braço esquerdo de prensa hidráulica** (guarda canhota: o braço de
metal é o da frente). Feito aqui, por gente, com parafuso. Ele bate **no tique de uma máquina**: o mesmo direto da prensa, um por segundo, o
mesmo "tss" do compressor, do começo ao fim (**não cansa**). De tempos em tempos a **prensa emperra** no meio do soco: a luz-piloto da ombreira fica vermelha,
ele olha o braço e bate no cotovelo com a mão de gente. **Nessa hora, e só nessa hora, ele está aberto por 1 s** (seus números em dourado, ×2). Metal não dobra e máquina não erra o tempo:
ele trava **Finalização** e **Contragolpista**.

## 1. Decisões
| # | Decisão | Fica assim |
|---|---|---|
| E1, E4, E5 | escopo | aprovadas: ciborgue; trava Finalização + Contragolpista; NÃO CANSA + EMPERRA |
| D6 (10d1) | formato | **o mesmo `passive.bear`** da 10d1, com 1 campo novo: `heavy: "jam"` (§3.2). O motor ganha ~20 linhas no `RoteiroUrso` (o modo "jam"); nenhum laço da luta muda |
| **M1** | O emperra não é golpe | **Nenhum sorteio, nenhum dano, nenhum evento de golpe**. Se fosse uma "patada de dano 0", o jogo mostraria ESQUIVOU! ou um 0 num cotovelo: mentira na tela |
| **M2** | Sem aviso antes | `stand_s = 0`: **a janela começa junto com o gesto** (critério 17). O sinal é o próprio braço travando. Nada de "rangido" antes: seria um 2º sinal |
| **M3** | Emperra cedo | a ordem começa pelo emperra: **o 1º emperra sai aos 1,8–1,9 s** (o 1º tique sai antes, se cair na faixa do LUTEM!). O jogador vê a regra antes de qualquer K.O. |
| **M4** | Emperra em qualquer estado | no chão (Por cima, Finalização), preso no Clinch ou logo que o pano sai: **o braço emperra igual** (defeito da máquina, não ataque). **C1 decidido**: com o gesto inteiro em cada estado (`jam_*`, `jam_ground_*`, `jam_clinch_*`) |
| **M5** | Nunca sob o letreiro do round | se a vez do emperra cairia na faixa do letreiro (a mesma da 10d1 §3.2a), ele dá **mais um tique** e emperra no próximo. O ritmo não para |
| **M6** | Ele não contragolpeia | como o urso (N5): nada sai de surpresa; o que ele faz é sempre o tique |

## 2. Onde e quando: o 2º degrau
| Peça | Regra |
|---|---|
| **Escada** | o ciborgue é o **índice 19** (2º da liga `secret`, `location temple`, arena `arena_hangar`); **20 = escada completa** (CAMPANHA COMPLETA). Degrau da escada (E8): zera com `indice_escada`, como o urso |
| **Data** | vencer o urso → `fight_day` = hoje + **`prep_days` 8** (4 min de templo), pela regra de sempre da escada (luta vencida → próxima data). O HUD continua `secret_next` ("PRÓXIMA LUTA SECRETA: {d} DIAS") |
| **Perder** | derrota de liga (fim de carreira, Legado com `defeat_share`, motivo §4). APOSENTAR antes da data vale |
| **Envelope** | **some depois do urso, como hoje (D2)**. O ciborgue chega pela **janela de vitória do urso** (1 linha nova, `secret_cib_next_line`: "PRÓXIMO INSCRITO: {anon}. DIA {n}") e pelo calendário. Sem objeto novo. (C2, decidido) |
| **Nome anônimo** | até a 1ª vitória da linhagem: `secret_cib_anon` (ex.: "O INSCRITO Nº 13"), como o urso (`NomeAdv`) |
| **Save antigo** | save no templo com a escada completa da 10d1 (`indice_escada = 19`, `fight_day = -1`): com o 2º adversário no arquivo, o índice 19 vira o ciborgue e a regra da 5.3 (`fight_day -1` com luta pela frente) põe a data em hoje + 8. Testar com a cópia do save do dono (ponto certo: urso vencido nesta campanha; errado: antes do urso) |
| **Nada muda antes** | o ciborgue é o último da escada e só existe depois do urso; nenhum número antes dele muda (`foto.gd` idêntica até o urso) |

**Código que hoje supõe "1 adversário só" no torneio** (o Programador generaliza; nenhuma regra nova):
`torneio_secreto.gd` `e_urso` (= tem `bear`: o ciborgue também tem!) → separar por `bear.heavy`; `_urso_dado`, `urso_vencido`, `urso_no_templo`
(continuam só do urso, por id); `ficha`, `trofeus`, `ao_vencer`, `primeira_vez`, `desafio_cumprido` (por id do adversário); `convite_visivel`
(só com o 1º da liga pela frente); `luta.gd _nota_bear` (o ciborgue tem a sua, §4); `ajustar_previa` (bloco `bear` com `heavy`).

## 3. A PRENSA: TIQUE E TRAVA (nome provisório da passiva; Roteirista)

### 3.1 Ficha
| Campo | Valor | Nota |
|---|---|---|
| `id` | `opp_sec_ciborgue` | liga `secret`, arena `arena_hangar` (ele **cai pelo buraco do teto** do hangar na vinheta) |
| Nome / apelido / anônimo / ficha | `secret_cib_name` (**A PRENSA**, aprovado), `secret_cib_nick`, `secret_cib_anon`, `secret_cib_ficha` | operário de usina; braço de prensa hidráulica (esquerdo, o da frente na guarda canhota); mão de gente com luva de raspa. Textos: Roteirista |
| `profile` | `FORTE` | metal: muita força e resistência |
| Força / Agilidade / Resistência | **12T / 4T / 13T** | o urso é 3,9T/1,45T/3,9T; o jogador cresce ~×2 a cada 2 min no templo (medido, §8.1) |
| `prep_days` | **8** | 4 min depois do urso. Com 14 dias (7 min) o jogador cresce ×7 a ×13 conforme a arte: a diferença entre artes explode (§8.1) |
| `prize_money` / `prize_fame` | **1.000.000 / 1.500** | um degrau acima do urso (800k/1.300); só LOJA e próxima campanha |
| `belt` | não | prêmio = ficha, troféu, marco e o fecho da 10d (§6) |
| `style` | `cyborg` | folha `opp_sec_ciborgue_*` (idle, heavy, jab, jam_start, jam_hold, jam_release, hit, dodge, fall, ground_bottom_idle, ko, entrance, land, victory) + retratos |

### 3.2 O roteiro (dados: `passive.bear` com `heavy: "jam"`)
O laço da luta é o de cada arte (os 7 de hoje), com os **4 sorteios por ataque de sempre** em cada golpe dele. O roteiro só decide **quando** ele
ataca, **quanto** vale o golpe e **quando ele emperra**.

| Regra | Detalhe |
|---|---|
| **Ordem** | `order = [paw, scratch, scratch]`, com `heavy: "jam"`: `paw` = **EMPERRA**, `scratch` = **TIQUE** (o golpe de máquina) |
| **1º ataque** | no horário de sempre (0,9 s ou 1,8 s). **Sem subida** (o `primeiro` do urso não existe no modo jam): o 1º da ordem é o emperra. Se cair na faixa do LUTEM! (antes de 1,35 s), sai um tique e o emperra vem 1 s depois (1,9 s) |
| **TIQUE** (`scratch`) | um golpe normal dele, dano × `scratch_mult` **0,6**, crítico e esquiva de sempre. Um a cada `scratch_gap_s` **1,0 s** (antes do emperra: `on4_s` **1,0 s**, o mesmo tique) |
| **EMPERRA** (`paw` no modo jam) | em `T`: **não é golpe** (nenhum sorteio, dano 0, nenhum evento de golpe). Grava `T` em `paws`/`jams`. A janela abre **em T** |
| **Janela (aberto)** | `t ∈ (T, T + open_s]`, `open_s` **1,0 s**: seus golpes (normais e contragolpes) × `open_mult` **2,0** |
| **Depois do emperra** | o próximo tique vem em `T + recover_s` **1,4 s** (a janela fecha em 1,0; o braço destrava, "plim", e o tique volta 0,4 s depois) |
| **Letreiro do round** | `quiet` igual ao urso. Se a vez do emperra cai numa faixa (antes de 1,35; 4,63–7,43; 9,97–12,77), **sai um tique no lugar** (a ordem não anda) e o emperra tenta de novo no tique seguinte |
| **Lentidão** | todos os intervalos × o fator de lentidão do laço (Canela: a perna marcada **amassa** o metal e o tique atrasa). O pano empurra como sempre. **Ele mesmo nunca desacelera** (não cansa) |
| **Estados** | emperra **livre, no chão, preso no clinch** (M4, `jam_free_only: false`). Coberto pelo pano ele não ataca; a vez dele sai quando o pano sai |
| **Contragolpe dele** | não existe (M6) |
| **Guarda de round, `life0`, travas** | as de sempre |

**Linha do tempo** (ele ataca primeiro aos 0,9 s; sem Canela nem pano):
`0,9 tique · 1,9 EMPERRA (aberto 1,9–2,9) · 3,3 tique · 4,3 tique · 5,3 tique (o emperra cairia no 2º ROUND) · 6,3 · 7,3 tique · 8,3 EMPERRA (aberto
até 9,3) · 9,7 · 10,7 tique · 11,7 · 12,7 tique (3º ROUND) · 13,7 EMPERRA (aberto até 14,7) · 15,1 tique`.
Com o 1º ataque aos 1,8: `1,8 EMPERRA · 3,2 · 4,2 · 5,2 · 6,2 · 7,2 tique · 8,2 EMPERRA · 9,6 · 10,6 · 11,6 · 12,6 tique · 13,6 EMPERRA · 15,0`.
**3 emperras em 16 s**, o 1º sempre aos 1,8–1,9 s; entre eles, **tique, tique, tique** sem parar. Duas leituras e nada mais.

### 3.3 Fórmulas
```
tique         = dano_dele × scratch_mult × (crítico de sempre) × taken_sua × variação        (esquiva de sempre)
emperra       = nada (sem sorteio); janela = (T, T + open_s]
seu_golpe     = de sempre × (open_mult se t ∈ janela | 1 fora dela)
próximo_dele  = t + (recover_s se foi emperra | on4_s se o próximo é emperra | scratch_gap_s) × fator_de_lentidão_do_laço
emperra sai   ⇔ é a vez do emperra ∧ t fora das faixas do letreiro         (senão: tique, a ordem não anda)
```

### 3.4 Travas (o metal)
| Seu jeito | Trava | Leitura |
|---|---|---|
| Finalização (`submission`) | `sub_base` 0,5, `sub_cap` 0,5 | **a articulação não dobra**: a chave entra pela metade |
| Contragolpista (`counter_punch`) | `ko_per_charge` 0,5, `ko_cap` 0,5 | **a máquina não erra o tempo**: o contragolpe carregado não derruba |
| Mão rápida, Canela, Por cima, Clinch | livres | o urso trava Mão rápida e Canela; Por cima e Clinch o Visitante já trava |
- **Critério 18:** urso (Mão rápida, Canela) × ciborgue (Finalização, Contragolpista): **nenhum jeito em comum**; Boxe encontra trava nos 2 (um
  jeito em cada), MT no urso, JJ no ciborgue; ninguém trava os 6 (cada um trava 2).
- Plano B (9a, sem mudança): Finalização e Contragolpista abrem plano B contra ele se a 2ª arte não for travada e for melhor. Sinal da trava:
  `opp_block` de sempre (texto do Roteirista: algo como TRAVOU! / NÃO DOBRA!).
- Medido (§8.2): a trava pesa pouco no Contragolpista com este roteiro (sem trava ou com 0,5 dá quase o mesmo: o K.O. de contragolpe é do 3º round
  e a luta costuma acabar antes). Ela **lê** (o número cinza aparece), mas não é o que decide. Aceitável: o 1º corte de força é a trava (escopo §7).

### 3.5 A lição é a tática
| Tática | Contra o tique | Na janela |
|---|---|---|
| **Agressivo** | leva o tique cheio (1,25) | **bate forte (1,35) × 2,0**: a janela vale mais para quem bate forte. **A melhor na maioria** |
| **Defensivo** | aguenta (0,85), mas a luta fica longa, e **ele não cansa** | bate pouco (0,85) × 2,0. **A pior** contra ele (exceto no Clinch, onde segurar e bater no joelho vale) |
| **Contra-ataque** | esquiva e contragolpeia muito (ele bate toda hora) | o contragolpe só cai na janela se a esquiva foi logo antes dela |
Leitura para o jogador (prévia, Roteirista): **"ELE NÃO CANSA. QUANDO O BRAÇO TRAVA, BATA."** O contrário do urso: lá a Defensiva aguentava a
patada; aqui esperar não adianta, porque o ritmo dele nunca cai.

### 3.6 Luta clara (régua do dono)
| Momento | O que o jogador vê e ouve |
|---|---|
| **Entre emperras (tique)** | ele bate **um direto da prensa por segundo** (folha `heavy`, contato no quadro 1, "tss" do compressor no contato), sempre o mesmo golpe, a mesma pose. **O jab da mão de gente (`jab`) fica de reserva**: o roteiro não o usa (2 golpes diferentes quebrariam o "tique"). A **luz-piloto da ombreira** fica verde. Nada muda até a prensa travar |
| **Emperra (T)** | no mesmo quadro: `jam_start` quadro 0, **a prensa para no meio do soco**, a luz da ombreira vira **vermelha**, faísca curta; quadro 1 (0,1 s): travou em L, vapor no cotovelo, a cabeça olha o braço. Som `cib_jam` (servo engasgando). **Ele não bate**: não há número de dano dele |
| **Janela (T a T + 1,0)** | `jam_hold` em loop (6 fps): a mão de gente **bate no cotovelo por baixo** (quadro 1 = o tapa, som de lata); **seus números saem em dourado** (o mesmo dourado do urso aberto). Texto `fight_cib_jam` (EMPERROU!) pela régua de avisos |
| **Fecha (T + 1,0)** | `jam_release` quadro 0: a prensa dispara para cima de uma vez, **"plim"** + vapor, **a luz volta a verde** (fim da janela); quadro 1: guarda. 0,4 s depois o tique recomeça |
| **No chão (de costas)** | tique = `ground_punch` (a prensa sobe reta contra quem está por cima; "tss" no contato, quadro 1). Emperra = `jam_ground_start` → `jam_ground_hold` (tapas) → `jam_ground_release` ("plim", luz verde), nos mesmos tempos do em pé. Leva golpe: `ground_hit`. Desiste na Finalização: `tap_out` (bate a prensa na lona 3 vezes) |
| **Preso no clinch** | parado: `held_clinch` (curvado, a prensa pendurada empurrando). Emperra = `jam_clinch_start` → `jam_clinch_hold` → `jam_clinch_release`, mesmos tempos. Leva golpe: `hit_clinch` |
| **Som do tique (C6)** | o **"tss" sai só no contato do direto** (`heavy` quadro 1; no chão, `ground_punch` quadro 1). O `idle` (quadro 2) e o `held_clinch` (quadro 3) ficam **sem** "tss": um ritmo só na tela, o do tique |
| **Letreiro do round** | o emperra nunca começa com o letreiro na tela nem 1,2 s depois (M5); o tique segue normal por baixo do letreiro |
| **Dá para dizer o que ele faz 1 s antes?** | **Sim**: entre emperras ele só faz o tique, no mesmo tempo. O emperra não é previsto, mas **não é perigo**: é a chance, e ela começa junto com o gesto (critério 17: sem atraso que engane) |

### 3.7 Casos de borda
| Caso | Regra |
|---|---|
| K.O. dele no meio da janela | cai normal; a janela acaba. K.O. e derrota sempre à vista |
| Seu golpe no mesmo instante do emperra | sai antes e **não** está na janela (a janela é `(T, …]`) |
| Pano em cima dele na vez do emperra | o ataque é empurrado pelo pano (regra de sempre); o emperra sai quando o pano sai, com o braço já travando |
| Canela (perna marcada) | o tique atrasa (×1 + `slow_per_mark` × marcas); a janela é sempre 1,0 s |
| Clinch | o emperra sai preso; os joelhos na janela × 2,0 |
| Finalização depois da queda | o emperra sai no chão; a chave continua travada (§3.4) |
| Luta que acaba antes do 1º emperra | não acontece na prática: o 1º emperra sai aos 1,8–1,9 s e o K.O. mais cedo medido veio depois (sinal 100%, §8.3) |

## 4. Prévia e motivo da derrota
- **Prévia:** a chance de sempre (200 sementes, já com o roteiro e as travas). Linha da passiva `opp_passive_adv_cib_*` (Roteirista). Com
  Finalização/Contragolpista: "ELE TRAVA: {jeito}" e, se entra, "PLANO B: {nome}" (já existe). Bloco `bear` da prévia ganha `heavy "jam"`,
  `open_s`, `open_mult`, `tick_s` (= `scratch_gap_s`) para a UI.
- **Motivo da derrota** (`nota_adversario` para `adv_ciborgue`, a 1ª que valer; textos `reason_opp_adv_cib_*`, dica `tip_opp_adv_cib`):
  1. `metal`: seu jeito principal é travado e a luta foi **sem** plano B;
  2. `jam`: houve ≥ 1 emperra e **nenhum** golpe seu entrou numa janela ("o braço travou e você não bateu");
  3. `tick`: a luta foi **até o fim do tempo** (pontos) ("ele não cansa: luta longa é dele");
  4. `gears`: o resto.

## 5. Desafio raro (opcional, C3): "DERRUBE O CIBORGUE COM O BRAÇO EMPERRADO"
`challenge {type "ko_open", text "secret_cib_ch"}`: **vencer antes do fim** (K.O., finalização, chute rodado, pano…) **com o golpe final dentro de
uma janela** (`t_ko ∈ (T, T + open_s]` de algum emperra). Lido no resultado (`res.bear.jams` e `t_ko`). Prêmio: só o troféu raro (visual), não
mexe no teto. A prévia mostra a chance nas mesmas 200 sementes. Resultado na §8.4. Medidas e descartadas: "acertar todas as janelas" (Boxe/MT
65–72%, JJ 0%: o JJ bate a cada 2,25 s e não cabe numa janela de 1 s) e "vencer antes do 3º emperra" (quase igual a vencer: não é raro).

## 6. Prêmios e fim da 10d (só visual e lore)
| Item | Regra |
|---|---|
| Dinheiro / fama | **$ 1.000.000 + 1.500** |
| Ficha no Dossiê | `permanent.secret.opp_sec_ciborgue {won, lost, first_win_campaign, challenge}` (mesmo formato do urso); textos de ficha `secret_cib_rap/headline/witness`, recorte `secret_cib_clipping` |
| Troféu | `cib_bolt` (comum na vitória; raro `cib_bolt_rare` com o desafio), 6º lugar na prateleira (`tela_esconderijo`) |
| Marco | `secret_cyborg_won` (escola/menu: `secret_cib_menu_mark`); título da imprensa `press_title_cib` |
| **Fecho da 10d** | na **1ª vitória da linhagem** sobre o ciborgue: 1 linha de fecho (`secret_10d_close_line`, Roteirista) na janela de vitória, depois do prêmio. **Sem** mestre, dono do torneio, cadeado, silhueta ou "em breve" (escopo §4). Depois: CAMPANHA COMPLETA como hoje |
| No templo | **nada** (o ciborgue não treina no templo; só o urso, E9). Ver C4 |
| Números | nenhum bônus: `foto.gd` igual com e sem a vitória |

## 7. Vinheta (só apresentação; `cenas-curtas.md` §3a)
`moment` `arm_jam_entrance`. **Completa 4,0 s** só na 1ª luta da linhagem contra ele (`won + lost == 0`); depois **curta 1,2 s** ("entra já dando
um tapa no cotovelo; guarda; sino"). Pulável depois de 0,3 s. Marcos `full` (folhas da PRENSA): `0,0 dark_line` (luz apaga, linha vermelha varre) · `0,5 drop` (`entrance` em
loop enquanto cai pelo buraco do teto) · `1,0 land` (`land` quadro 0: punho no chão, poeira, tremida 2 px, queda metálica) · `1,4 pose`
(`land` 1–2, ergue a prensa) · `1,7 arm_lock` (`jam_start`: a prensa trava no meio, luz da ombreira vermelha) · `2,4 elbow_tap` ×3 (`jam_hold`
quadro 1 em 2,4 · 2,75 · 3,25, irregulares; os 2 toques ritmados são só do 1º lutador) · `3,4 unlock` (`jam_release`: "plim", luz verde) · `3,6
name` (+ `secret_cib_entrance` / `_anon`). Não muda evento, sorteio, dano, chance nem prévia (critério 7). **É a mesma imagem da regra**: o jogador vê o braço travar antes do
sino e reconhece o emperra na luta.

## 8. Medições (Python do Blender, `-I`; ciborgue 12T/4T/13T, roteiro §3.2; tudo com O LENÇOL; urso da 10d1 final)
Comandos: `fase10d2_sim.py carreira ritmo` (10 jogadores × 18 campanhas × 6 combinações, 4/s), `luta desafio honesta`, `calib` (compacto).

### 8.1 Ritmo (critérios 4, 6, 16)
Carreiras: 10 jogadores × 18 campanhas × 6 combinações, 4/s, com o urso da 10d1. O robô luta antes da data só no VERDE, no dia no AMARELO, e
passa o posto no VERMELHO (regra de sempre).

**Crescimento no templo depois do urso** (mediana dos atributos, usado para escolher a data, C5):
| Combinação | na vitória sobre o urso | +3 min | +5 min | +7 min |
|---|---|---|---|---|
| JJ (as 2) | 2,0–2,1T / 1,3T / 5,0–5,2T | ×2,1 | ×3,5 | ×6,5–7 |
| Boxe (os 2) | 3,0T / 3,4T / 2,3T | ×1,8–2,0 | ×2,7–3,3 | ×6–7 |
| MT (os 2) | 3,4–3,9T / 2,4–2,8T / 2,4T | ×2,4–2,7 | ×4,2–6,6 | ×11–13 |
Com 14 dias (7 min) a MT chega com o dobro da JJ: nenhum ciborgue serve aos dois. Com 8 dias (4 min) a diferença cai pela metade.

| Combinação | 1ª chegada ao templo (campanha, med) | visitas ao templo até vencer o ciborgue (med; máx) | prévia na 1ª luta com ele (med; p25) | vitória real | passou (VERMELHO no dia) | min do urso ao ciborgue (med) | tempo total até o ciborgue (med) |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 11 | 1,5; 3 | 90%; 98% | 36 de 40 (90%) | 1 | 4,2 | 400:45 |
| Boxe Contragolpista | 12 | 2; 3 (2 nunca nas 18) | 88%; 91% | 18 de 22 (82%) | 4 | 5,9 | 446:51 |
| JJ Finalização | 13 | 2; 3 (1 nunca) | 96%; 98% | 22 de 22 (100%) | 3 | 4,5 | 425:51 |
| JJ Por cima | 11 | 1; 3 | 81%; 91% | 41 de 45 (91%) | 2 | 4,2 | 367:19 |
| MT Canela | 12 | 1; 3 | 94%; 98% | 31 de 35 (89%) | 0 | 3,3 | 371:03 |
| MT Clinch | 10 | 2; 3 (1 nunca) | 90%; 97% | 33 de 39 (85%) | 2 | 3,6 | 387:24 |
- **Critério 16 (≤ 2 campanhas depois da 1ª chegada): duas leituras** (revisão do Diretor, 2026-12-14):
  | Leitura | Resultado | Vale? |
  |---|---|---|
  | **Por idas ao templo** (campanhas que chegam ao templo, até a 1ª vitória sobre a PRENSA) | mediana **1 a 2** (= 0 a 1 campanha depois da 1ª chegada); o urso, no mesmo robô, é 1 | **esta é a que vale**: mede o degrau, que só existe no templo |
  | Por campanhas de calendário (conta também as campanhas que nem chegam ao templo) | mediana 0–2, **menos o JJ Finalização: 4** (um jogador chegou ao templo na campanha 6 e só voltou na 13) | não: mede a chegada ao templo, que é da 9c, não deste degrau |
- **Nunca venceram a PRENSA nas 18 campanhas:** **2 no Boxe Contragolpista, 1 no JJ Finalização, 1 no MT Clinch** (4 de 57 jogadores). São
  jogadores que chegaram ao templo só nas últimas campanhas simuladas ou perderam para o urso nelas; nenhum ficou preso na PRENSA com várias
  idas. **Risco 1 da 10e:** o 3º degrau vem depois deste, então esses jogadores (os 2 jeitos que a PRENSA trava + o Clinch) chegam ao topo
  ainda mais tarde; o design da 10e tem de medir campanhas até o topo **por combinação** e olhar a cauda, não só a mediana.
- O robô só luta com ~90% (espera o VERDE); a data de 8 dias deixa ele chegar lá. Um jogador que luta no dia, sem esperar, luta com menos.
- **Tempo até a 1ª vitória sobre o ciborgue:** 367–447 min → **diferença 22%** (meta ≤ 28%, critério 6).
- **Templo** (urso + ciborgue, 15 min por estadia): maior intervalo sem compra p90 2:52–3:54 (≤ 10 min, critério 4); 1 clique = 91–299% da
  renda sem a mão (≥ 25%).

### 8.2 Táticas (vetor mediano das lutas do ciborgue, 300 sementes) — critério 5
| Combinação | ×0,85: Agr / Def / Con (melhor − pior) | ×1,00: Agr / Def / Con (melhor − pior) |
|---|---|---|
| Boxe Mão rápida | **34** / 2 / 17 (32) | **89** / 44 / 75 (45) |
| Boxe Contragolpista | **44** / 25 / 42 (19) | 86 / 71 / **89** (17) |
| JJ Finalização | 11 / **21** / **21** (10) | **91** / 82 / 63 (28) |
| JJ Por cima | **43** / 14 / 16 (30) | **85** / 68 / 56 (29) |
| MT Canela | **53** / 16 / 42 (36) | **93** / 86 / 83 (10) |
| MT Clinch | 16 / **26** / 15 (12) | 67 / **80** / 66 (13) |
- **Uma tática ≥ 50% em toda combinação** no vetor mediano (×1,0: 80–93%). Em ×0,85 a melhor fica 21–53% (a Finalização sem plano B: 21%).
- **A lição lê:** Agressivo é a melhor em 8 de 12 pontos (bater forte na janela ×2,0); Defensivo é a pior em 7 (esperar não adianta contra quem
  não cansa). Exceção honesta: o **Clinch** (segurar e bater de joelho) prefere a Defensiva.
- **Melhor − pior ≥ 15:** sim em 8 de 12. Ficam abaixo: Finalização ×0,85 (10), Canela ×1,0 (10), Clinch ×0,85 (12) e ×1,0 (13). Os mesmos
  "a tática pesa menos" da 10d1 (D4), em outros jeitos. `open_mult` 1,6 dava 4–6 pontos a menos de separação; 2,0 é o escolhido.

### 8.3 Luta clara (critério 17)
| Medida | Resultado |
|---|---|
| Sinal (emperra antes do fim) | **100%** das lutas, todas as combinações e forças (critério 17: ≥ 95%) |
| 1º emperra | **1,8 s** (ele ataca 2º) ou **1,9 s** (ataca 1º: tique aos 0,9 na faixa do LUTEM!, emperra 1 s depois) |
| Emperras por luta | 1,7–2,3 (strikers, lutas curtas) e 2,8 (JJ, lutas até o fim) |
| Janela começa junto com o gesto | por construção (`stand_s` 0; a janela é `(T, T + 1,0]` e o quadro 0 do `jam_start` é T) |
| Emperra sob o letreiro do round | 0 (regra M5; o teste T2 confere nos casos) |
| Tela | 8,0–19,0 s (mediana 12,9–19,0): dentro de 8–20 s (critério 4) |

### 8.4 Desafio raro (400 sementes, melhor tática para o desafio)
| Combinação | ×0,85 | ×1,00 | ×1,15 |
|---|---|---|---|
| Boxe Mão rápida | 9,8% | 15,2% | 23,0% |
| Boxe Contragolpista | **0,0%** | **0,0%** | **0,0%** |
| JJ Finalização | 1,2% | 8,5% | 28,5% |
| JJ Por cima | 6,8% | 19,2% | 26,0% |
| MT Canela | 25,0% | 29,0% | 30,8% |
| MT Clinch | 6,5% | 24,0% | 20,8% |
- **Os 39% da captura da prévia (QA O3) não são o jogador mediano:** o estado `f10d2_previa_*` (`tools/ui/audit/estados_10d2.gd`, `_forca()` →
  `_forte(12T)`) usa Boxe Mão rápida com **12T / 8,0T / 12T**, contra o mediano da luta de 7,1T / 7,9T / 6,5T (≈ ×1,7 em força e resistência).
  Jogador forte vê mais chance (×1,15 já dá 23%): **prévia e simulador concordam; não é bug.**
- Raro no ponto da luta (×1,0): 8–29%, um pouco acima da régua ≤ 20% na Canela e no Clinch (aceito com a C3: o desafio só dá troféu visual).
- **Contragolpista 0%**: o K.O. dele vem do contragolpe, que nasce de uma esquiva; o emperra não é golpe, então não há esquiva logo antes da
  janela. Com plano B (MT ou O LENÇOL) é possível. Aceito pelo dono (C3).

### 8.5 2ª arte, plano B e O LENÇOL (critério 6)
Só Finalização e Contragolpista abrem plano B. Escolha da 2ª arte (melhor tática, ×0,6):
| Combinação | sem 2ª arte | melhor 2ª arte (×0,85 / ×1,0) |
|---|---|---|
| Boxe Contragolpista | 44% / 89% | O LENÇOL 55% / 93% (MT 55% / 92%) |
| JJ Finalização | 21% / 91% | O LENÇOL 61% / 100% (MT 60% / 98%, Boxe 99%) |
| as 4 não travadas | — | plano B não entra (mesma chance com qualquer 2ª arte: empate) |
- **Fatia na escolha do robô: O LENÇOL 56%**, JJ 17%, Boxe 17%, MT 11% (meta: nenhuma > 50%, critério 6): **passa da meta**. O LENÇOL vence o
  MT por **0,3 a 2 pontos** nos 4 pontos com plano B (empate técnico; com O LENÇOL "rende mais contra quem bate sem parar", como o escopo
  previu). Aceito pelo dono (C7).

### 8.6 Prévia honesta (critério 5)
180 pontos (6 combinações × 5 forças × 3 táticas × sem/com O LENÇOL), prévia 200 × real 1.000: **média 1,2 pontos; pior 8,0** (Boxe Mão
rápida ×0,85 Agressivo: 34% × 42%). O pior é o ruído de 200 sementes, o mesmo caso da 10d1 (8,5) e da 10c2; o motor da prévia é o da luta.

### 8.7 Teto (critério 10)
O teto de sempre vai até o campeão nacional (10d1 §8.6): o ciborgue tem data fixa no templo e nada desta fase dá bônus antes dele: **não muda o
teto** (9,5% na 10d1). Medir o templo no teto fica para o QA, se o Diretor quiser.

### 8.8 O que ainda falta medir
| Item | Quem | Como |
|---|---|---|
| Casos exatos no motor do jogo (T1–T3, T7, T9) | Programador | `tests/data/fase10d2_casos.json` (100 casos já gerados: 61 vitórias; fins dano 72, pontos 13, joelhada 5, pano 4, chão 3, K.O. 2, chute rodado 1; **todos com emperra**; 7 com o desafio) |
| Teto com o templo inteiro (urso + ciborgue) | QA, se o Diretor quiser | o teto de sempre não chega ao templo (§8.7) |
| `foto.gd` antes do urso idêntica (critério 1) | QA | por construção não muda; conferir no jogo |
| Clareza em movimento (critérios 3 e 17) | QA + dono | a pergunta-régua na 1ª luta: "deu para entender a prensa?" |
| Save do dono no ponto certo e no errado (T5) | QA | cópia isolada do save |

## 9. Save (continua v13; só opcionais)
| Campo | O que é |
|---|---|
| `permanent.secret.opp_sec_ciborgue` | `{won, lost, first_win_campaign, challenge}` (só depois da 1ª luta) |
| marco | `secret_cyborg_won` (1ª vitória; marco da escola/menu e o fecho da 10d) |
| `career.fight.result.bear` | o mesmo bloco opcional; no ciborgue grava `{jams, open_hits}` |
- `validar_permanente`: ficha do ciborgue com `won ≥ 1` sem o urso vencido (`opp_sec_urso.won ≥ 1`): descartada com aviso.
- `foto.gd` já tira `permanent.secret`; acrescentar o marco novo.

## 10. Contrato de dados e motor (Programador)

### 10.1 `data/league_secret.json`: 2º item de `opponents` (valores fechados do Designer; o Programador grava)
```json
{
  "id": "opp_sec_ciborgue", "location": "temple", "league": "secret",
  "name": "secret_cib_name", "description": "secret_cib_ficha", "nick": "secret_cib_nick", "anon_name": "secret_cib_anon",
  "entry": "secret_cib_entrance", "entry_anon": "secret_cib_entrance_anon",
  "profile": "FORTE", "style": "cyborg",
  "strength": 12000000000000, "agility": 4000000000000, "endurance": 13000000000000,
  "prize_money": 1000000, "prize_fame": 1500, "prep_days": 8, "belt": false,
  "passive": {
    "id": "adv_ciborgue",
    "locks": { "submission": { "sub_base": 0.5, "sub_cap": 0.5 }, "counter_punch": { "ko_per_charge": 0.5, "ko_cap": 0.5 } },
    "bear": {
      "heavy": "jam", "order": ["paw", "scratch", "scratch"],
      "stand_s": 0.0, "on4_s": 1.0, "recover_s": 1.4, "scratch_gap_s": 1.0,
      "paw_mult": 0.0, "paw_crit": false, "paw_dodge_add": 0.0, "scratch_mult": 0.6,
      "open_s": 1.0, "open_mult": 2.0, "jam_free_only": false,
      "quiet": { "fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 0.7, "after_s": 1.2, "fill": "scratch" }
    }
  },
  "moment": { "id": "arm_jam_entrance", "full": [
      {"t": 0.0, "step": "dark_line"}, {"t": 0.5, "step": "drop"}, {"t": 1.2, "step": "pose"}, {"t": 1.7, "step": "arm_lock"},
      {"t": 2.4, "step": "elbow_tap"}, {"t": 2.75, "step": "elbow_tap"}, {"t": 3.25, "step": "elbow_tap"},
      {"t": 3.4, "step": "unlock"}, {"t": 3.6, "step": "name"} ],
    "full_s": 4.0, "short_s": 1.2, "skip_after_s": 0.3, "skippable": true },
  "cyborg_screen": { "tick_sheet": "heavy", "spare_sheet": "jab", "jam_start_s": 0.2, "jam_hold_fps": 6, "unlock_at_s": 1.0,
    "pilot_light": "shoulder", "light_ok": "green", "light_jam": "red", "tss_on": "contact", "open_color": "Y2",
    "jam_sheets": { "stand": "jam", "ground": "jam_ground", "clinch": "jam_clinch" } },
  "fight_line": "opp_cib_fight_line", "next_line": "secret_cib_next_line",
  "dossier": { "rap_sheet": "secret_cib_rap", "headline": "secret_cib_headline", "witness": "secret_cib_witness" },
  "clipping": "secret_cib_clipping",
  "challenge": { "type": "ko_open", "text": "secret_cib_ch" },
  "trophy": { "id": "cib_bolt", "sprite": "trophy_cib", "sprite_rare": "trophy_cib_rare", "name": "trophy_cib_name", "name_rare": "trophy_cib_rare_name" },
  "prize_title": "secret_cib_prize_title", "prize_line": "secret_cib_prize_line", "close_line": "secret_10d_close_line",
  "press_title": "press_title_cib", "menu_mark": "secret_cib_menu_mark"
}
```

### 10.2 Validação (`FightData._validar_bear`)
| Campo | Faixa (sem `heavy`) | Com `heavy: "jam"` |
|---|---|---|
| `heavy` | ausente = urso | `"jam"`; outro valor = inválido |
| `stand_s` | 0,8–2,0 | **deve ser 0** (critério 17: a janela começa no gesto) |
| `paw_mult`, `paw_crit`, `paw_dodge_add` | como hoje | ignorados (o emperra não é golpe); aceitar 0 |
| `jam_free_only` | — | bool, padrão false |
| `on4_s` | 0–3 | 0,5–3 (é o tique antes do emperra) |
| o resto | como hoje | como hoje (`recover_s ≥ open_s`) |
Inválido = sem roteiro + aviso (como hoje).

### 10.3 Motor (`scripts/roteiro_urso.gd`, porta de `Roteiro` em `fase10d2_sim.py`)
Só o `RoteiroUrso` muda; os 4 pontos de cada laço do `luta.gd` ficam iguais.
- `_init`: `jam = B.get("heavy", "") == "jam"`; com `jam`, `primeiro = false` (sem subida).
- `ataque()` com `jam` (substitui o corpo inteiro):
  1. `tipo = order[k % n]`; se `tipo == paw`: na faixa do letreiro (`t` dentro de alguma `zonas`, aberta) → `cur = scratch`, **k não anda**
     (`extras += 1`); senão, se livre ou `not jam_free_only` → `cur = jam`; senão `cur = scratch` (`jam_lost += 1`, k anda).
  2. se `tipo != paw`: `cur = scratch`, k anda.
  3. `prox[1] = t + g × f`, `g = recover_s` (cur jam) | `on4_s` (o próximo da ordem é paw) | `scratch_gap_s`; `f = (prox[1] − t) / base` como hoje.
  4. `log.append([t, cur])`; se `cur == jam`: `paws.append(t)` e **devolve true** (o laço dá `continue`: nenhum sorteio, nenhum evento de golpe).
- `em_pe()` com `jam`: sempre false (postura do jogador: `open` na janela, `on4` livre fora dela, `held` preso).
- `numeros()` (quem 1) e `acerto()` (quem 1): o `cur` nunca é `jam` ali (o emperra não chega); o tique é o `scratch` de hoje.
- `resultado()`: + `jams` (= `paws`), `jam_lost`; `moves` com `"jam"`. Evento: o emperra entra na lista de eventos **só para a tela**
  (`{t, who 1, type "jam", until T + open_s}`, sem dano, fora do sorteio), como o pano (`sheet_on`) já faz.
- `nota_adversario` → `_nota_cib` (§4). `Luta.desafio_ko_aberto(res, open_s)` (§5).
- **Sem `heavy`: nada muda** (os 100 casos do urso batem idênticos; o teste confere).

### 10.4 Estado e tela
- `torneio_secreto.gd`: generalizar por id (§2): ficha, troféus (`trofeus()` devolve os 2), `ao_vencer` (marco `secret_cyborg_won`, fecho da 10d),
  `desafio_cumprido` por `challenge.type` (`no_paw` | `ko_open`), `extras_luta` (`cyborg` em vez de `bear` para a tela), `info_luta`.
- `luta_atual().cyborg` {events [{t, kind tick|jam|open|close|unlock}], jams, open_s, open_mult, tick_s, screen (`cyborg_screen`), challenge_done,
  defeat_reason}; prévia ganha `cyborg` e `cyborg_challenge`; resumo da vitória ganha `secret_close_line` (1ª vez).

## 11. Casos de teste (`tests/data/fase10d2_casos.json`, gerados por `fase10d2_sim.py exportar` **depois que os números fecharem**)
100 lutas exatas (6 combinações × 14 + 16 com O LENÇOL de plano B no JJ Finalização e no Boxe Contragolpista), com `draws`, `bear_moves`
(`[t, jam|scratch]`), `jams`, `challenge`, `events`.
| Teste | O que confere |
|---|---|
| T1 | os 100 casos batem (eventos, `bear_moves`, fim) com tolerância 1e-6 |
| T2 | nenhum `jam` consome sorteio nem gera dano; nenhum `jam` começa numa faixa do letreiro; **todo** caso tem `jam` antes do fim |
| T3 | sem `heavy` (os 100 casos do urso da 10d1): idênticos |
| T4 | escada: urso vencido → próximo = ciborgue, `fight_day` = hoje + 8; vencer → "end" (índice 20) |
| T5 | save antigo com a escada da 10d1 completa (índice 19, `fight_day -1`) → data nova; save antes do urso → nada muda |
| T6 | perder para o ciborgue → fim de campanha, motivo do §4 |
| T7 | `ko_open`: `challenge` = venceu antes do fim ∧ `t_ko` dentro de uma janela |
| T8 | vinheta: mesma semente com e sem → mesmo resultado; completa só na 1ª luta |
| T9 | `heavy "jam"` com `stand_s ≠ 0` → aviso e sem roteiro |
| T10 | envelope: some depois do urso (D2) e não volta para o ciborgue; volta na próxima campanha (urso pela frente) |

## 12. UI/UX e Arte (com a skill `alinhamento-ui`)
| Tela | O quê |
|---|---|
| Vitória do urso | a linha `secret_cib_next_line` (próximo inscrito + dia) no lugar de CAMPANHA COMPLETA |
| HUD / calendário | `secret_next` de sempre, nome anônimo até a 1ª vitória |
| Prévia | cartão da passiva (TIQUE E TRAVA) + travas + plano B; linha do desafio |
| Luta | tique = `heavy` ("tss" só no contato, C6; luz verde na ombreira); emperra = `jam_start` (luz vermelha, faísca, `cib_jam`) → `jam_hold` (tapas no cotovelo, números dourados, EMPERROU! pela régua) → `jam_release` quadro 0 em T + 1,0 ("plim", luz verde). No chão: `ground_punch`, `ground_hit`, `jam_ground_*`, `tap_out`; preso: `held_clinch`, `hit_clinch`, `jam_clinch_*`. Queda: o último quadro de `fall` termina de costas, igual ao `ground_bottom_idle`. `jab` sem uso (reserva) |
| Vinheta | §7 (completa/curta, pulável) |
| Vitória do ciborgue | prêmio, troféu, marco e, na 1ª vez, a linha de fecho da 10d |
| Prateleira | 6º lugar (troféu `cib_bolt`) |
| Arte | **A PRENSA aprovada, folha completa** (`tools/art/fase10d2_ciborgue_sprites.json`), com emperra em pé, no chão e no clinch (C1). O UI/UX copia o registro para o manifest e **tira o "tss" do `idle` e do `held_clinch`** (C6; o `_tempos` e as notas do registro ainda citam o "tss" no `idle`: vale o C6) |
| `ui_audit` | prévia com e sem plano B; luta: tique em pé e no chão, emperra em pé, no chão e no clinch, janela, desistência (`tap_out`); vitória com e sem fecho |

## 13. Decisões (2026-12-14)
| # | Decisão | Ficou assim | Quem decidiu |
|---|---|---|---|
| C1 | A prensa emperra no chão e no clinch? | **Sim, sempre**, com o gesto inteiro em cada estado (`jam_ground_*`, `jam_clinch_*`; o Artista já desenhou) | Produtor |
| C2 | Como chega a 2ª luta | **Pela vitória do urso**: a linha `secret_cib_next_line` + a data no calendário; o envelope some (D2) | dono |
| C3 | Desafio raro | **"Derrube-o com o braço emperrado"** (`ko_open`): o Contragolpista só consegue com plano B | dono |
| C4 | Ciborgue no templo depois de vencido | **Não** (só o urso, E9) | dono |
| C5 | Data | **8 dias (4 min) depois do urso** | dono |
| C6 | O "tss" | **Só no contato do direto** (`heavy`/`ground_punch` quadro 1); `idle` e `held_clinch` sem "tss" | Produtor |
| C7 | O LENÇOL em 56% da escolha de 2ª arte contra ele (meta ≤ 50%) | **Aceito**: ganha do Muay Thai por 0,3–2 pontos, só nos 2 jeitos travados. Remedir se as travas ou O LENÇOL mudarem | dono |

**Para o Diretor saber (não pede decisão nova; é a mesma régua da D4):** melhor − pior ≥ 15 falha em 4 de 12 pontos (Finalização ×0,85,
Canela ×1,0, Clinch ×0,85 e ×1,0; §8.2).

## 14. Resumo
- **A PRENSA** é o 2º degrau do Torneio do Não Consta: índice 19 da escada, **8 dias (4 min) depois do urso**, $ 1.000.000 + 1.500 de fama,
  12T/4T/13T. Chega pela vitória do urso (o envelope some, D2).
- Mesmo roteiro da 10d1 com `heavy: "jam"`. O **tique** é o direto da prensa a cada 1,0 s (×0,6), com "tss" só no contato, e **nunca
  desacelera**. A cada 3 ataques a **prensa emperra** (não é golpe, sem sorteio), em pé, no chão ou no clinch: a luz da ombreira fica vermelha,
  ele bate no cotovelo, e a **janela de 1,0 s começa no gesto**, com os golpes do jogador ×2,0. O "plim" e a luz verde fecham. Nunca sob o
  letreiro do round; o 1º emperra aos 1,8–1,9 s.
- Trava **Finalização e Contragolpista** (0,5; nada em comum com o urso). Lição: **bata forte quando trava** (Agressivo é a melhor em 8 de 12).
- Números **fechados** contra a 10d1 final: sinal 100%; tela 8–19 s; 1–2 visitas ao templo até vencer (critério 16 ok); tempo até ele
  367–447 min (22%); prévia média 1,2 pontos (pior 8,0); O LENÇOL 56% (aceito, C7); desafio raro 8–29%, Contragolpista 0% (aceito, C3).
- C1–C7 decididas. Falta: o motor do jogo bater os 100 casos exatos, o QA e a 1ª luta do dono (§8.8).
