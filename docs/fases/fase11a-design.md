# Fase 11a — O reencontro e a última luta: design

Designer de Jogo, 2026-12-16. Worktree `fase-11`. Base: `fase11-escopo.md` (F1–F10 aprovadas, luva igual remendada, critérios 1–8 e 14–15),
`fase11a-storyboard.md` (§1 regras J1–J7, §6 luta, §7 derrota, §9.6 pedidos ao Designer), `fase10f2-design.md` e `fase10f2-revisao.md` (renda na
chegada, `acao_principal()`, teto final 6,1%), `fase10d1-design.md` (o roteiro do urso, que o John reaproveita), `fase10e2-design.md` (molde),
`docs/codigo/mapa.md`.
Simulador: **`tools/sim/fase11a_sim.py`** (em cima do `fase10f2_sim.py`; **só acrescenta**). Casos: **`tests/data/fase11a_casos.json`**.
Dados: bloco **`final_fight`** novo em `data/dojo.json` (valores no §3.1; **não gravado por mim**: `data/` é do Programador).
**[ROT]** = Roteirista. **[UI]** = Designer UI/UX. **[PRG]** = Programador. **[CUT]** = Diretor de Cutscenes.

## 0. Em uma frase
No dojo, o botão grande vira **ÚLTIMA LUTA** (PASSAR O POSTO fica menor ao lado). O adversário é o **John Bullet mais velho**, que luta com o
**roteiro do urso** que o motor já tem: os **dois toques de luva** são o aviso fixo de **1,0 s**, e depois vem o **gancho** (golpe forte com
crítico garantido; a Defensiva segura o crítico, o Contra-ataque esquiva mais). Ele é forte demais na chegada (ninguém vence no minuto 0) e
vira vencível depois de **~10 min de treino no dojo** (mediana 10:30, p90 12:30). Perder não custa nada: aparece **quanto faltou** e **1 linha
do motivo**, e dá para tentar de novo na hora. Nenhum código novo de luta.

| Peça | Quando | O que faz |
|---|---|---|
| ÚLTIMA LUTA (modo `final`) | no dojo, da chegada até a 1ª vitória da escola | botão grande → prévia → luta (≤ 2 cliques); PASSAR O POSTO menor ao lado, mesma confirmação |
| O John (`final_fight`) | só no dojo, nunca com o John como lutador | 250T / 110T / 250T × o fator da arte; roteiro do urso (toques → gancho → janela) |
| Derrota sem custo | toda derrota para o John | "faltou" + 1 linha do motivo + 1 fala dele; volta ao dojo; nada muda no save além do contador |
| Vitória (11a) | toda vitória | K.O. e janela de sempre, **sem dinheiro, fama nem Legado**; marca a 1ª vitória; o botão grande volta a ser PASSAR O POSTO |

**Nada muda antes:** o John só existe no dojo; campanha que não chega ao dojo é a mesma da main (`foto.gd` idêntica, critério 1).

## 1. Decisões que já valem
| # | Decisão | Fica assim |
|---|---|---|
| F1–F10 | escopo da Fase 11 | aprovadas como o Diretor recomendou (2026-12-16) |
| F5 | força | vencível na 1ª estadia; mediana 8–15 min de dojo; ≤ 20% vencem na chegada; p90 ≤ 25 min; artes a ±15% |
| F8 | chefe com fases | **não**: uma luta, um traço (os dois toques avisam o gancho) |
| Storyboard 11a | J1–J7, aviso 1,0 s, A1–A4, H1–H3, X1–X4 | o Designer confirma os números aqui (§3, §5) |
| 10f2 D3 | PASSAR O POSTO calmo antes dos 10 min, destaque depois | vale para o botão pequeno enquanto a ÚLTIMA LUTA ocupa o grande |

## 2. O gatilho: ÚLTIMA LUTA (F2)
### 2.1 Regra
| Estado | Botão grande | Botão pequeno ao lado |
|---|---|---|
| Fora do dojo | LUTAR! como hoje (nada muda) | — (ícone do canto como hoje) |
| Dojo, final disponível (§2.3) | **ÚLTIMA LUTA**, sempre em destaque (estilo "pronto", **sem** respirar) | **PASSAR O POSTO**: calmo antes de `hint_s` (10 min), destaque e respira depois (a regra da 10f2 D3) |
| Dojo, final já vencida pela escola, ou lutador = John | **PASSAR O POSTO** como na 10f2 (calmo / destaque) | — |
| Dojo, janela aberta, fala ou luta | os dois desabilitados (como o LUTAR! com janela) | |
- **ÚLTIMA LUTA → prévia da última luta** (1 clique) → **LUTAR** (2º clique) → Reencontro na 1ª vez do save / versão curta depois → luta.
- **PASSAR O POSTO pequeno:** o mesmo caminho de hoje (`aposentar_pedido` → `Fluxo.abrir_aposentar()` → confirmação). 1 clique abre a confirmação.
- **Por que ÚLTIMA LUTA sempre em destaque:** é o clímax e o primeiro clique já é a revelação (a cena toca na 1ª tentativa). A prévia é que diz se
  dá para vencer agora (0% na chegada, §7). Em destaque mas **parado**: quem respira é o PASSAR O POSTO aos 10 min, e dois botões respirando
  brigariam.
- O Espaço continua sendo da sala (não aciona nenhum dos dois).

### 2.2 API (lógica no `dojo.gd`, repasse de 1 linha no `game_state.gd`; a tela só lê)
`GameState.acao_principal() -> Dictionary`:
- fora do dojo: `{mode: "fight", highlight: false, done: false}` (igual);
- dojo **com** final disponível: `{mode: "final", highlight: true, done: false, secondary: {mode: "retire", highlight: s >= hint_s, done: s >= end_s}}`;
- dojo **sem** final disponível: `{mode: "retire", highlight: s >= hint_s, done: s >= end_s}` (igual à 10f2).
- A chave `secondary` só existe no modo `final` (quem lê o modo `retire` não muda). Habilitado: o grande = nenhuma janela/fala/luta aberta; o
  pequeno = `pode_aposentar()` e nenhuma janela (a regra de hoje).
- Novo: **`GameState.final_disponivel() -> bool`** (§2.3) e **`GameState.final_info() -> Dictionary`** `{revealed: bool, won: int, lost: int,
  first_win_campaign: int}` para a prévia e o histórico.
- Casos: `tests/data/fase11a_casos.json → main_button` (11 casos: dojo 0 / 599,9 / 600 / 2400 s × venceu ou não × John ou discípulo; templo).

### 2.3 Quando a final está disponível
`final_disponivel()` = **todas**:
1. `no_dojo()` (a luta só existe no dojo, F4);
2. `lutador_atual() != "first"` (**trava da Carreira 1**: se o lutador da campanha é o próprio John, a final não aparece);
3. `permanent.final_john.won == 0` (até a escola vencer pela 1ª vez; a revanche é da 11b);
4. `data/dojo.json → final_fight` existe e é válido (sem o bloco: o dojo é o da 10f2, com aviso no log).
- **Trava da Carreira 1 (teste obrigatório):** hoje é impossível chegar ao dojo na Carreira 1, mas o teste monta um save de teste no dojo com
  `numero_carreira() = 1` (`first_fighter_campaign` = 1) e prova: `final_disponivel() == false`, `acao_principal().mode == "retire"`, prévia e
  luta da final recusadas (chamar a luta direto devolve erro sem mudar nada). Casos `career1_lock`.

## 3. O John
### 3.1 Ficha (`data/dojo.json → final_fight`; valores fechados)
| Campo | Valor | Nota |
|---|---|---|
| `id` | `opp_final_john` | fora de qualquer liga e escada; não mexe em `indice_escada` |
| `strength` / `agility` / `endurance` | **2,5×10¹⁴ / 1,1×10¹⁴ / 2,5×10¹⁴** (250T / 110T / 250T) | o mesmo corpo: forte e duro; **mais velho = menos rápido** |
| `art_mult` | **`boxing` 0,9 / `bjj` 1,0 / `muay_thai` 1,15** | multiplica os 3 atributos conforme a **arte principal** do lutador (§7.3; D2) |
| `passive` | `{id: "adv_john", bear: {...}}` (§3.2), **sem `locks`** | ele não trava nenhum jeito: **plano B nunca abre**, 2ª arte e O LENÇOL não mudam nada |
| `prize_money` / `prize_fame` | **0 / 0** | nenhum prêmio de poder nem Legado (F9, F6; teto §9) |
| `belt` | não | |
| `style` | `john_old` | folhas `old_*` do storyboard §9.1 |
| `arena` | `arena_dojo` | storyboard §2 |
| `reveal_milestone` | `cena_reencontro_final` | antes dele: silhueta e `final_title_hidden` |
| `defeat_lines` | `final_defeat_1`, `_2`, `_3` | rodízio (§5.3) |

Por que este vetor: o jogador chega ao dojo com **~6,5×10¹³ de atributos somados** e ganha ~10× isso em 10 min de treino (renda 2–3×10¹¹/s na
1ª chegada, `mult_local` ×64). O John fica no ponto que o jogador alcança perto dos 10 min. A forma (força = resistência, agilidade menor) quase
não muda o tempo para vencer (grade no §7.4); escolhi a que conta a história (o mesmo corpo, mais lento).

### 3.2 O roteiro: o do urso, com os números do John (`passive.bear`, **sem `heavy`**)
O motor já tem o roteiro do urso (10d1): **aviso em pé → golpe forte → janela**. Os dois toques são o aviso; o gancho é a patada. **Nenhum laço
de luta muda, nenhum modo novo** (`heavy` ausente = o modo do urso). O que muda é só a tela (folhas `old_*`, sons, texto) e o motivo (§5.2).
| Campo | Valor | No John | Urso (comparação) |
|---|---|---|---|
| `order` | `["paw", "scratch", "scratch"]` | gancho, curto, curto, gancho… | igual |
| `stand_s` | **1,0** | **o aviso dos dois toques: sempre 1,0 s** do 1º toque ao gancho (J3) | 1,0 |
| `on4_s` | 0,6 | do último curto ao começo dos toques | 0,6 |
| `recover_s` | **1,4** | do gancho ao próximo curto (cobre a janela de 1,0 s + 0,4) | 1,6 |
| `scratch_gap_s` | **1,1** | entre dois curtos | 1,2 |
| `paw_mult` | **1,0** | gancho = dano de sempre × 1,0, **crítico garantido** (×2) | 1,5 |
| `paw_crit` | **true** | a Defensiva segura o crítico (`crit_guard`), como sempre | true |
| `paw_dodge_add` | 0,15 | sua esquiva contra o gancho + 0,15 × `dodge_mult` da sua tática (Contra-ataque: +0,30) | 0,15 |
| `scratch_mult` | **0,6** | os golpes curtos (`old_jab`, `old_cross_short`): pequenos, crítico e esquiva de sempre | 0,5 |
| `open_s` / `open_mult` | **1,0 / 1,5** | depois do gancho ele fica 1,0 s com a guarda baixa (2 quadros de recuperação): seus golpes × 1,5 | 1,0 / 1,5 |
| `quiet` | `fight_sign_end_s` 0,15, `sign_s` 0,9, `text_s` **0,7**, `after_s` 1,2, `fill` `scratch` | os toques nunca começam embaixo do letreiro do round; o texto TOC, TOC. (0,7 s) cabe | igual |
Ciclo sem corte: gancho → 1,4 → curto → 1,1 → curto → 0,6 + 1,0 (toques) → gancho = **4,1 s** (≈ 3 ganchos numa luta de 16 s, se ela durar).
O gancho tira **~70% da vida** de um lutador de pé (Boxe, MT: pouca resistência) e **~33%** de um JJ (muita), no ponto da luta (§8). Gancho ×1,4
(medido) derrubava os de pé num golpe só (~100%); ×1,0 deixa quase sempre uma 2ª chance. O tempo para vencer quase não muda (§7.4).

### 3.3 Fórmulas (as do urso; `f` = fator de lentidão da Canela)
```
1º ataque dele  = no horário de sempre (0,9 s ou 1,8 s), empurrado para fora do letreiro (>= 1,35 s): COMEÇAM OS TOQUES; gancho 1,0 s depois
aviso (toques)  = [T − 1,0; T]                         só começa se ele está LIVRE em T − 1,0 (de pé, sem clinch, sem chão)
gancho (T)      = sai ⇔ é a vez do gancho ∧ ele está livre desde T − 1,0
                  dano = dano_dele × 1,0 × crítico garantido (× (1 + (2 − 1) × (1 − crit_guard da sua tática))) × variação
                  esquiva = min(dodge_cap, esquiva_sua + 0,15 × dodge_mult_sua)
                  senão (preso/no chão no meio, ou já preso em T − 1,0): sai um golpe curto do estado ('lost'), sem toques se já estava preso
curto           = dano_dele × 0,6, crítico e esquiva de sempre
janela          = t ∈ (T; T + 1,0]: seus golpes (normais e contragolpes) × 1,5
próximo dele    = gancho → T + 1,4·f;  curto → curto: + 1,1·f;  curto → toques: + 0,6·f, e o gancho 1,0 s depois (o aviso nunca encolhe)
ele nunca contragolpeia (o contragolpe dele some sem sorteio, como o urso)
```

### 3.4 As regras J1–J7 do storyboard, no motor
| # | Regra | Como o motor garante | Teste |
|---|---|---|---|
| J1 | Golpe forte **sempre** depois dos dois toques | o gancho só sai livre desde T − 1,0: todo `paw` em T tem `stand` começando em T − 1,0 | casos: `warning_starts[i] = paws[i] − 1,0` em 100%; no motor, `res.bear.stands` × `paws` |
| J2 | Aviso em 3 canais | tela: pose (`old_gesture_short` 0–0,44 s), som `tap_glove` em +0,11 e +0,33 s, texto só no 1º aviso | [UI] |
| J3 | **Tempo fixo 1,0 s** | `stand_s` 1,0; a Canela atrasa o ciclo, nunca o aviso | casos (todas as artes) |
| J4 | Gancho curvo | só arte | [ART] |
| J5 | Interrupção só à vista | o aviso só começa livre; se no meio vem chão/clinch, a tela mostra a queda/o clinch e o gancho vira curto (`lost`) | §3.5 |
| J6 | Cenário parado | só tela | [UI] |
| J7 | K.O. primeiro | K.O. no meio dos toques: a luta acaba, nada de gancho | casos |

### 3.5 O que interrompe o aviso (por arte; é a regra "livre" do urso)
| Arte (passiva) | O que interrompe | O que se vê |
|---|---|---|
| Boxe Mão rápida | **só o K.O.** | os toques sempre viram gancho (ou o K.O. vem antes) |
| Boxe Contragolpista | **só o K.O.** (esquiva o gancho mais que os outros: Contra-ataque +0,30) | |
| JJ Finalização | **a queda** (pegada ≥ 50%): dali em diante ele está no chão, **sem toques e sem gancho** até o fim | a luta vai ao chão; ele não bate as luvas no chão |
| JJ Por cima | **derrubado**: sem toques até levantar; derrubado no meio dos toques: o gancho morre | a queda de sempre |
| MT Canela | **só o K.O.** (a Canela atrasa o ciclo dele, nunca o aviso) | |
| MT Clinch | **preso**: sem toques no clinch; preso no meio: o gancho morre | o clinch de sempre |
| 2ª arte / O LENÇOL | **não abre** (o John não trava nada) | — |
| Seu golpe comum no meio dos toques | **não interrompe**: ele balança (`old_hit`) e continua carregando | storyboard §6.2 |
Medido (§8): a interrupção **no meio** dos toques é rara (≤ 0,01 por luta): quase sempre o chão/clinch já veio **antes** e o aviso nem começa.
"TOC, TOC." que já saiu termina a vida normal (storyboard §6.4).

## 4. Antes da revelação: a prévia
- **Título** `final_title_hidden` ("QUEM TREINA AQUI"), **retrato em silhueta de grafite**, linha `final_preview_line_hidden`. Depois do marco
  `cena_reencontro_final`: nome `final_name`, retrato, `final_preview_line`.
- **Números honestos:** a prévia é a de sempre (200 sementes 1..200 por tática, a melhor marcada), com o vetor **já multiplicado** pelo `art_mult` da
  arte do lutador. Sem trava, sem plano B, sem linha de desafio (a 11a não tem desafio raro).
- A prévia mostra o "% de chance" de sempre; na chegada é **0%** (§7). Nenhum texto novo cita nome, bala, tiro, "primeiro" ou "mestre" antes do
  marco (critério 3; o `final_name` só é lido depois do marco).

## 5. A derrota que se entende (sem custo)
### 5.1 Quanto faltou (`short`)
| Fim | Linha [ROT] | `n` |
|---|---|---|
| K.O. sofrido | `final_short_ko`: "FALTOU {n}% DA VIDA DELE" | `n = ceil(100 × vida_dele / vida_max_dele)`, de 1 a 100 |
| Tempo (`TEMPO!`, pontos) | `final_short_points`: "NO SINO, ELE ESTAVA {n}% À FRENTE" | `n = ceil(100 × (pct_dele − pct_seu))`, de 1 a 100 (empate exato = 1: o empate é dele, regra 4.6) |
Casos `short` (8). No ponto da luta (§8) o "faltou" mediano é 26–64%; perto da vitória cai para 9–41%: o número **anda** a cada tentativa, e é o
que diz ao jogador "estou chegando".

### 5.2 O motivo (1 linha; a 1ª que valer)
Lido do `res.bear` que o motor já grava (`paws`, `paw_damage`, `scratch_damage`) e do `res.ko`. Rota nova: `nota_adversario` com passiva
`adv_john` → `_nota_john` (como o `adv_slippery` já tem rota por id).
| # | id | Regra | Linha (rascunho do storyboard; [ROT] fecha) |
|---|---|---|---|
| 1 | `reason_adv_john_heavy` | os ganchos fizeram **≥ 50%** do dano que ele te deu (`paw_damage ≥ 0,5 × (paw_damage + scratch_damage)`) | "O GANCHO DEPOIS DOS DOIS TOQUES DECIDIU" |
| 2 | `reason_adv_john_points` | a luta foi até o sino (não houve K.O.) | "ELE AGUENTOU OS 3 ROUNDS" (no lugar de "faltou perna": é o que se viu) |
| 3 | `reason_adv_john_jabs` | o resto | "OS GOLPES CURTOS DELE SOMARAM" |
- O `guard` do rascunho saiu: o John não tem guarda no motor, e a linha mentiria. Medido (§8): nas derrotas dos lutadores de pé o motivo é
  **`heavy` em 68–94%** (a lição certa); no JJ (que aguenta o gancho) é `jabs`/`points`. `{n}` = ganchos que acertaram (para o texto, se o
  [ROT] quiser).
- A dica de sempre embaixo (`tip_*`) continua.

### 5.3 A fala do John e a janela
- Antes da janela: **1 fala curta** (balão de cena, voz `first_old`, pulável), **em rodízio**: `final_defeat_{(lost_antes mod 3) + 1}`, onde
  `lost_antes` = `permanent.final_john.lost` antes desta derrota. Não usa sorteio (a ordem do `rng` não muda) e nunca repete duas vezes seguidas.
  Casos `defeat_line_rotation`.
- Janela de fim (X4): `short` + motivo + dica + **VOLTAR AO DOJO** (D3). O ÚLTIMA LUTA continua a 1 clique (prévia) + 1 (LUTAR).
- **Custo zero:** nenhum atributo, dinheiro, dia, treino ou Legado muda; a campanha não acaba; só `permanent.final_john.lost += 1`. A volta da
  vitória (relógio `s`) segue a regra de sempre (não anda durante a luta).

## 6. A vitória (11a)
- K.O. e letreiro de sempre (storyboard §6.5: ele cai sentado). Janela de prêmio **sem números**: `final_prize_title` + `final_prize_line` [ROT]
  (a 11b troca isto pela cena Vitória final).
- Grava `permanent.final_john.won += 1` e, na 1ª, `first_win_campaign = numero_carreira()`. Nenhum dinheiro, fama, Legado, atributo ou bônus
  (`prize_money` 0, `prize_fame` 0): **`foto.gd` igual** antes e depois da vitória, menos o contador.
- Depois da 1ª vitória da escola: `final_disponivel()` = false → o botão grande volta a ser **PASSAR O POSTO** (como a 10f2), com o destaque pela
  volta. A revanche (clicar no John na esteirinha) é da 11b.

## 7. Força (F5, critério 6)
### 7.1 Como foi medido
Robô de sempre (pilha inteira até a 10f2, 4 cliques/s), **20 linhagens por combinação**, sementes 0–19, até a **1ª chegada ao dojo** de cada
linhagem (campanha 11–16); a estadia é gravada de 15 em 15 s por **30 min** (atributos e renda; o robô compra como sempre). As lutas contra o
John são jogadas nesses pontos (o motor do simulador, as 6 passivas). Dois jogadores:
- **VERDE**: abre a prévia a cada 15 s e luta quando a melhor tática dá ≥ 90% (a regra do robô); se perde, tenta de novo 30 s depois.
- **TEIMOSO**: luta **na chegada** e depois a cada 60 s, com a melhor tática da prévia, valha o que valer.
Cada tentativa: 1 semente nova. (117 jogadores: 3 linhagens não chegaram ao dojo em 24 campanhas.)

### 7.2 Resultado (vetor do §3.1 com `art_mult`)
| Combinação | Renda na chegada (med) | Chance na chegada (média) | Vencem no minuto 0 | **VERDE: 1ª vitória (med; p90)** | TEIMOSO: 1ª vitória (med; p90) | Tentativas do TEIMOSO (med) | Não venceram em 30 min |
|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 2,0×10¹¹ | 0% | 0 de 20 | **11:30; 12:30** | 10:00; 11:00 | 11 | 0 |
| Boxe Contragolpista | 2,9×10¹¹ | 0% | 0 de 20 | **9:15; 12:30** | 8:00; 11:00 | 9 | 0 |
| JJ Finalização | 2,5×10¹¹ | 0% | 0 de 19 | **10:30; 11:45** | 9:00; 11:00 | 10 | 0 |
| JJ Por cima | 2,4×10¹¹ | 0% | 0 de 20 | **10:30; 12:45** | 9:00; 11:00 | 10 | 0 |
| MT Canela | 3,0×10¹¹ | 0% | 0 de 19 | **10:15; 13:00** | 8:00; 12:00 | 9 | 0 |
| MT Clinch | 3,0×10¹¹ | 0% | 0 de 19 | **9:45; 12:15** | 9:00; 11:00 | 10 | 0 |
| **Todas** | 2–3×10¹¹ | **0%** | **0 de 117** | **10:30; 12:30** | **9:00; 11:00** | 10 | **0** |
- **Critério 6:** minuto 0 **0%** (≤ 20%); mediana **10:30** (8–15); p90 **12:30** (≤ 25); medianas por combinação **9:15–11:30**, a **−12% / +10%**
  da mediana das 6 (±15%). Todos vencem na 1ª estadia.
- Por que 0% na chegada: os atributos crescem ~10× em 10 min de dojo, e a chance passa de ~0 a ~99% em **~2 min** de treino (é um degrau, não
  uma rampa). O TEIMOSO perde ~9 vezes antes, quase todas com a prévia em 0%: a prévia avisa, o "faltou" anda, e a 1ª tentativa é a revelação.
- **2ª arte e O LENÇOL:** o John não trava nenhum jeito, então o plano B **nunca abre** (regra 9a `usa_b`): com qualquer 2ª arte a luta é
  **idêntica** à sem 2ª arte (as 6 combinações × as 3 escolhas dão as mesmas medianas). Critério 6 "e as combinações com 2ª arte": iguais por
  construção.
- **Estadias seguintes** (campanhas depois da 1ª chegada): a escola já venceu (o botão volta a ser PASSAR O POSTO). Quem passou o posto sem
  vencer reencontra o John mais forte do seu lado: com a região DOJO, `mult_local` ×96–×112 e ~17% mais rápido até o dojo (10f2).

### 7.3 Por que o `art_mult` (D2)
Com **um vetor só** para todos, a renda no dojo decide: o MT chega com 3,0×10¹¹/s e o Boxe Mão rápida com 2,0×10¹¹/s (economia da 10f, aprovada),
e o tempo para vencer fica 1,4–1,5× maior no Boxe Mão rápida que no MT Clinch, **qualquer que seja a forma do vetor ou o gancho** (grade §7.4).
Medido sem `art_mult` (gancho ×1,4): MT Clinch **−20%**, Boxe Mão rápida **+22%** da mediana: fora do ±15%. O `art_mult` (3 números, um por arte
principal) põe todas dentro sem tocar na economia. O jogador não vê nada disso: a prévia mostra a chance certa, com o vetor dele.
Alternativa (D2): um vetor só e aceitar ±22% (a diferença é a do dojo, não do John).

### 7.4 Grade (calibração; prévia de 100 sementes; medianas VERDE)
| Vetor (F/A/R) e roteiro | JJ Fin | JJ Por cima | Boxe Mão | Boxe Contra | MT Canela | MT Clinch | Todas (med; p90) |
|---|---|---|---|---|---|---|---|
| 180T/120T/180T, gancho ×1,6, sem `art_mult` | 8:15 | 9:00 | 10:00 | 9:15 | 8:15 | 7:00 | 8:45; 11:00 |
| 210T/140T/210T, ×1,6, sem | 9:30 | 10:30 | 11:30 | 10:30 | 8:45 | 8:00 | 10:00; 12:30 |
| 200T/200T/200T, ×1,6, sem | 9:45 | 10:30 | 12:15 | 10:30 | 9:15 | 8:15 | 10:15; 12:45 |
| 170T/140T/260T, ×1,6, sem | 9:45 | 10:30 | 12:00 | 10:00 | 8:30 | 7:45 | 10:00; 12:30 |
| 210T/140T/210T, gancho ×1,3 / curto ×0,65, sem | 9:45 | 10:15 | 11:30 | 10:15 | 8:30 | 8:15 | 10:00; 12:30 |
| 210T/140T/210T, gancho ×2,0 / curto ×0,45, sem | 9:15 | 10:30 | 11:30 | 10:45 | 9:30 | 8:00 | 10:00; 12:45 |
| 250T/110T/250T, ×1,4 / ×0,6, sem | 10:30 | 10:45 | 13:00 | 11:15 | 9:45 | 8:30 | 10:45; 13:15 |
| 250T/110T/250T, ×1,4 / ×0,6, `art_mult` 0,92/1/1,15 | 10:30 | 10:45 | 12:00 | 10:15 | 11:15 | 10:00 | 10:45; 13:00 |
| 250T/110T/250T, ×0,8 / ×0,6, `art_mult` 0,9/1/1,15 | 10:15 | 10:30 | 11:00 | 9:00 | 9:45 | 9:30 | 10:15; 12:00 |
| **250T/110T/250T, ×1,0 / ×0,6, `art_mult` 0,9/1/1,15 (escolhido; prévia 200)** | **10:30** | **10:30** | **11:30** | **9:15** | **10:15** | **9:45** | **10:30; 12:30** |
A forma e o gancho mexem pouco (±1 min); o que separa as artes é a renda. Para mudar a força depois: o vetor inteiro × k muda o tempo ~× k
(×1,17 → +1:15 na mediana).

## 8. A luta por dentro (luta clara; vetor mediano de cada combinação no 1º passo com prévia ≥ 50%, 300 sementes)
| Combinação | ×0,85: Agr / Def / Con | **×1,00: Agr / Def / Con** (melhor − pior) | ×1,15 | Avisos por luta | Ganchos que acertam | Golpes seus na janela, por gancho | 1º aviso (s) | Tela (min; med; máx) | Motivo nas derrotas (×1,0) | Faltou (med; p90) ×1,0 |
|---|---|---|---|---|---|---|---|---|---|---|
| Boxe Mão rápida | 11 / 2 / **26** | 25 / 22 / **55** (33) | 55 / **79** / 75 | 1,0 | 0,45 | 1,48 | 1,80 | 8,0; 8,5; 13,5 | heavy 94%, jabs 6% | 50; 70 |
| Boxe Contragolpista | 15 / 6 / **21** | 32 / 33 / **53** (21) | 50 / 70 / **77** | 1,4 | 0,46 | 0,79 | 1,80 | 8,0; 11,1; 14,7 | heavy 77%, jabs 23% | 46; 78 |
| JJ Finalização | 0 / **22** / 18 | 13 / 40 / **48** (35) | **80** / 80 / 75 | 1,0 | 0,68 | 0,33 | 1,35 | 12,8; 17,7; 19,0 | jabs 70%, points 29%, heavy 1% | 40; 58 |
| JJ Por cima | **24** / 7 / 16 | **57** / 44 / 42 (15) | **88** / 84 / 71 | 0,9 | 0,76 | 0,11 | 1,35 (até 13,35) | 8,8; 14,1; 19,0 | jabs 70%, heavy 24%, points 6% | 26; 56 |
| MT Canela | 9 / 2 / **23** | 23 / 31 / **55** (33) | 40 / 68 / **73** | 1,1 | 0,54 | 0,52 | 1,80 | 8,0; 9,3; 13,9 | heavy 93%, jabs 7% | 62; 77 |
| MT Clinch | 3 / 7 / **12** | 20 / 35 / **42** (21) | 35 / **72** / 65 | 0,9 | 0,48 | 0,50 | 1,80 (até 7,80) | 8,0; 9,4; 14,6 | heavy 70%, jabs 30% | 64; 79 |
- **A lição é a resposta ao aviso:** quem viu os dois toques entende "lá vem o gancho"; a resposta é a **tática**: o **Contra-ataque** (esquiva o
  gancho) é a melhor em 5 de 6 no ponto da luta; a **Defensiva** (segura o crítico do gancho) vira a melhor perto da vitória no Boxe Mão rápida
  e no MT Clinch; o **Agressivo** é o do JJ Por cima (derruba e ele não bate). Melhor − pior **15–35** pontos: a tática importa.
- **J1 medido:** nos 72 casos exatos, **85 ganchos, 85 com os toques inteiros** (1,0 s, ele livre desde o 1º toque); 34 ataques viraram curto
  porque ele já estava preso/no chão quando os toques começariam (sem toques, à vista); **nenhum** aviso começa antes de 1,35 s nem na faixa do
  letreiro do round.
- **1º aviso aos 1,35 s** (JJ: ele ataca primeiro, empurrado para depois do LUTEM!) ou **1,80 s** (os de pé): o aviso aparece em ~100% das lutas.
- **Avisos por luta: ~1** (as lutas são curtas: mediana 8–18 s de tela). Interrompidos **no meio** dos toques: 0,00–0,01 por luta.
- **Gancho tira ~70% da vida** de quem luta de pé e ~33% do JJ (no ponto da luta): ele é **o** golpe da luta, sem ser sempre um K.O. de 1 golpe.
- O JJ Finalização perde por pontos/curtos: ele derruba e a luta vai ao sino; o motivo diz isso (`points`/`jabs`).

## 9. Teto (critério 7)
O robô de força do `teto` não chega ao dojo (o `teto` vai até a Lenda; o dojo e a volta vêm depois da última luta da escada, 10f2 §7). O **trecho
novo** é **chegada ao dojo → 1ª vitória sobre o John**, medido nas estadias de verdade (§7.1, robô VERDE). O que as variantes do teto podem
mudar nesse trecho:
- **2ª arte / O LENÇOL** (`tudo_max_b:sheet`): **0%** (plano B não abre: o John não trava nada);
- **prêmios e nós das variantes** (`so_7a2`, `so_regiao`, `tudo_max`, `tudo_piso`): só a **renda** do trecho; o maior é o `cat_thanks` (+0,2 sobre
  `passive_bonus` 3,7 = **+5%** na equipe). Medi com +5% e, folgado, +10%:
| Combinação | Base (med) | Renda +5%: med; ganho | Renda +10%: med; ganho |
|---|---|---|---|
| Boxe Mão rápida | 11:30 | 10:45; 6,5% | 10:30; 8,7% |
| Boxe Contragolpista | 9:15 | 9:00; 2,7% | 8:30; 8,1% |
| JJ Finalização | 10:30 | 10:00; 4,8% | 9:30; 9,5% |
| JJ Por cima | 10:30 | 10:00; 4,8% | 9:30; 9,5% |
| MT Canela | 10:15 | 9:45; 4,9% | 9:15; 9,8% |
| MT Clinch | 9:45 | 9:30; 2,6% | 9:00; 7,7% |
- **Critério 7: pior trecho do John 6,5%** com a variante real (+5%; Boxe Mão rápida, 45 s em 11:30) e **9,8%** mesmo com o dobro (+10%): ≤ 10%.
  (O passo de 15 s da gravação arredonda: +5% de renda dá ~5% de tempo.) O prêmio da vitória é **0** (dinheiro, fama, Legado), então a final não muda nenhum
  outro trecho: o `teto` de antes continua **6,1%** (10f2).

## 10. Save (continua **v13**; só campos opcionais)
| Onde | Campo | Valor | Validação |
|---|---|---|---|
| `escola.milestones` | `cena_reencontro_final` | `{campaign, version}` como os outros marcos | gravado no **1º quadro** do Reencontro (storyboard §4) |
| `permanent` | `final_john` | `{won: int ≥ 0, lost: int ≥ 0, first_win_campaign: int (−1 = nunca)}` | ausente = `{0, 0, −1}`; número inválido → 0 com aviso; `won ≥ 1` sem `permanent.dojo_reached` → descartado com aviso (a regra das travas de região) |
- Nada por campanha (as tentativas são livres). A 11b acrescenta `cena_vitoria_final` e o título (não é desta parte).
- A cópia do save do dono abre sem erro e **sem nada novo** (ele não chegou ao dojo). `foto.gd`: acrescentar `final_john` e o marco.

## 11. Contrato de dados e motor (Programador)
### 11.1 `data/dojo.json → final_fight` (valores fechados; o Programador grava)
```json
"final_fight": {
  "_doc": "Fase 11a. A ULTIMA LUTA no dojo (design fase11a §3). Roteiro do urso da 10d1 (passive.bear SEM 'heavy'): os dois toques = stand_s, o gancho = paw. art_mult multiplica os 3 atributos pela arte principal do lutador. Sem locks: plano B nunca abre. Premio 0. Bloco ausente = dojo da 10f2.",
  "id": "opp_final_john", "style": "john_old", "arena": "arena_dojo", "profile": "FORTE",
  "name": "final_name", "anon_name": "final_title_hidden", "preview_line": "final_preview_line", "preview_line_hidden": "final_preview_line_hidden",
  "reveal_milestone": "cena_reencontro_final",
  "strength": 250000000000000, "agility": 110000000000000, "endurance": 250000000000000,
  "art_mult": { "boxing": 0.9, "bjj": 1.0, "muay_thai": 1.15 },
  "prize_money": 0, "prize_fame": 0, "belt": false,
  "passive": {
    "id": "adv_john",
    "bear": { "order": ["paw", "scratch", "scratch"], "stand_s": 1.0, "on4_s": 0.6, "recover_s": 1.4, "scratch_gap_s": 1.1,
              "paw_mult": 1.0, "paw_crit": true, "paw_dodge_add": 0.15, "scratch_mult": 0.6, "open_s": 1.0, "open_mult": 1.5,
              "quiet": { "fight_sign_end_s": 0.15, "sign_s": 0.9, "text_s": 0.7, "after_s": 1.2, "fill": "scratch" } }
  },
  "reasons": { "heavy_share": 0.5, "order": ["heavy", "points", "jabs"], "text": "reason_adv_john_{id}" },
  "short": { "ko": "final_short_ko", "points": "final_short_points" },
  "defeat_lines": ["final_defeat_1", "final_defeat_2", "final_defeat_3"],
  "prize_title": "final_prize_title", "prize_line": "final_prize_line",
  "john_screen": { "taps_at_s": [0.11, 0.33], "gesture_s": 0.44, "wind_from_s": 0.44, "antic_from_s": 0.85, "hook_s": 0.1, "hook_follow_s": 0.2,
                   "first_warning_text": "fight_john_taps", "text_first_only": true, "open_frames": 2 }
}
```
- `john_screen` é só tela (storyboard §6.2–6.3: A1 0–0,44, A3 0,44–0,85, A4 0,85–1,0, H1 0,1, H3 0,1–0,3; janela lida pelo corpo, 2 quadros).
- O `art_mult` aplica no **vetor do adversário** em todo lugar (prévia, HUD de risco, luta, revanche da 11b): `adv = [F, A, R] × art_mult[arte principal]`
  (arte desconhecida = 1,0). A `FightData` valida: os 3 atributos > 0, `art_mult` > 0, `bear` pela `_validar_bear` de sempre.

### 11.2 Motor
- **Nenhum laço novo.** A luta do John é `motor_para(adv, tática)` com a passiva `adv_john` (o `RoteiroUrso` em modo urso, `heavy` ausente).
- **Uma rota nova:** `nota_adversario` → se a passiva é `adv_john`, `_nota_john(res)` (§5.2): `heavy` | `points` | `jabs`, `n` = `bear.paw_hits`.
- **Faltou:** função nova `faltou_final(res) -> {kind: "ko"|"points", n}` (§5.1), coberta pelos casos `short`.
- **Luta fora da escada:** começar a final não usa `indice_escada`, calendário, dias de preparo nem guarda (8a1); terminar **não** chama o fim de
  campanha. Ganhar ou perder só soma em `permanent.final_john` (e grava o marco de 1ª vitória).
- Sem `rng` novo: a fala da derrota é por rodízio (§5.3); a semente da luta é a de sempre das lutas.

### 11.3 Testes (`tests/test_fase11a.gd`, headless, save em `user://test/f11a/`)
1. **Casos exatos** (`cases`, 72 lutas nos 6 laços com os sorteios gravados): fim, `t_ko`/`t_end`, vidas, `paws`, `bear_moves`, motivo e faltou iguais
   (tolerância 1e-6 relativa).
2. **J1:** em todos os casos, todo `paw` tem `stand` em `paw − 1,0`; nenhum gancho sem aviso; + 200 lutas sorteadas no motor (6 combinações,
   vetor do `fight_points`) com a mesma checagem.
3. **Botão** (`main_button`), **trava da Carreira 1** (`career1_lock`, §2.3), **rodízio** (`defeat_line_rotation`), **faltou** (`short`), **motivo** (`reasons`).
4. **Custo zero:** perder 3 vezes seguidas num save de teste no dojo: atributos, treino, dinheiro, fama, dia, `legado_em_jogo()` iguais antes e
   depois; só `final_john.lost` = 3. Vencer: idem, só `won` = 1 e `first_win_campaign`.
5. **2ª arte não abre:** com qualquer 2ª arte, `usa_b(adv_john) == false`.

## 12. Pedidos
### Roteirista [ROT]
| id | O que | Regra |
|---|---|---|
| `final_short_ko` / `final_short_points` | "faltou" (§5.1) | `{n}`; ≤ 32 letras; sem "por que perdi?" |
| `reason_adv_john_heavy` / `_points` / `_jabs` | motivo (§5.2) | 1 linha, ≤ 40 letras; o `_points` não pode dizer "cansou" (o motor não tem cansaço) |
| `final_prize_title` / `final_prize_line` | janela da vitória (11a) | sem números; a 11b troca pela cena |
| `final_defeat_1..3`, `fight_john_taps`, `final_title_hidden`, `final_preview_line(_hidden)`, `final_name` | do storyboard §9.3 | antes do marco: sem nome, bala, tiro, "primeiro", "mestre" |
| `final_button` | texto do botão grande | "ÚLTIMA LUTA" |
### UI/UX [UI] (skill `alinhamento-ui`, até 0 problemas)
- Faixa de baixo do dojo com **dois botões**: ÚLTIMA LUTA no lugar e no tamanho do LUTAR! (destaque parado); PASSAR O POSTO menor ao lado (calmo /
  destaque e respira a partir dos 10 min), texto centralizado, fileira alinhada, nada cortado.
- Prévia oculta (silhueta + QUEM TREINA AQUI) e revelada; janela de derrota (faltou + motivo + dica + VOLTAR AO DOJO) depois do balão da fala.
- Estados `f11a_*`: `dojo_final_0` (chegada), `dojo_final_10min` (pequeno em destaque), `previa_oculta`, `previa_revelada`, `toc_toc` (A2),
  `derrota_ko`, `derrota_pontos`, `vitoria`, `dojo_depois` (o grande volta a PASSAR O POSTO). **Números reais** (renda 2–3×10¹¹/s, §7.2).
### Programador [PRG]
§2.2 (`acao_principal`, `final_disponivel`, `final_info`), §3.1/§11.1 (dados + `art_mult`), §5 (`_nota_john`, `faltou_final`, rodízio), §6, §10,
§11.3; mapa do código atualizado. Confirmar no motor se o treino da equipe anda durante a tela de luta (o simulador supõe que sim; se não, cada
tentativa custa ~30 s de renda e o TEIMOSO perde ~1 min, sem mudar o VERDE).
### QA
Critérios 1–7 da 11a com save de teste; a trava da Carreira 1; perder 3× e vencer 1× num save no dojo (custo zero); a prévia com 2ª arte e sem
(mesma chance); a tela de derrota nos 2 fins (K.O. e pontos); `foto.gd` contra a main (campanha sem dojo); conferir o "faltou" contra a barra.

## 13. Critérios da 11a → como provar
| # | Critério | Prova |
|---|---|---|
| 1 | Nada muda antes | `foto.gd` de campanha sem dojo idêntica à main (o John só existe no dojo; nenhum número antigo muda) |
| 2 | Gatilho; ≤ 2 cliques; PASSAR O POSTO em 1 clique; nada fora do dojo; nada com o John lutador | casos `main_button` + `career1_lock` + `ui_audit` |
| 3 | Sem pista antes | busca nos textos da prévia antes do marco + silhueta (QA) |
| 4 | Reencontro 1× por save, pulável, sem mudar número | storyboard + marco no 1º quadro (§10) |
| 5 | Gancho **sempre** depois dos dois toques; derrota com faltou + motivo | teste 2 do §11.3 (J1) + casos `short`/`reasons` |
| 6 | Força: ≤ 20% no minuto 0; mediana 8–15; p90 ≤ 25; artes ±15% | §7.2: **0%**; **10:30**; **12:30**; **−12% / +10%** |
| 7 | Teto ≤ 10% | §9 |

## 14. Comandos
```
PY="C:/Program Files/Blender Foundation/Blender 5.2/5.2/python/bin/python.exe"
SIM_N11A=20 SIM_11A_OUT=$TEMP/f11a_est $PY -I tools/sim/fase11a_sim.py carreira          (~70 min, 6 combinações; para na 1ª estadia)
SIM_11A_OUT=$TEMP/f11a_est $PY -I tools/sim/fase11a_sim.py forca luta teto exportar      (~12 min)
SIM_11A_NPREV=100 SIM_11A_SHAPES="F,A,R;..." SIM_11A_BEAR="paw_mult=1.0" SIM_11A_ARTM="boxing=0.9,bjj=1,muay_thai=1.15" ... grade
```

## 15. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Força do John | **Vencível com ~10 min de treino no dojo** (mediana 10:30, p90 12:30; ninguém vence na chegada: a 1ª tentativa é a revelação) | mais forte: ~13 min de mediana (vetor ×1,25) |
| D2 | Igualar as artes | **`art_mult` por arte principal** (Boxe ×0,9, JJ ×1,0, MT ×1,15; invisível, prévia honesta): todas a ±12% | um vetor só: MT Clinch −20%, Boxe Mão rápida +22% (a diferença vem da renda do dojo) |
| D3 | Janela de derrota | **Só VOLTAR AO DOJO** (a resposta à derrota é treinar; o ÚLTIMA LUTA está a 1 clique da prévia) | + botão TENTAR DE NOVO (vai direto à prévia; convida a perder em série com 0%) |
| D4 | Prêmio da vitória | **Zero** (sem dinheiro, fama ou Legado: o prêmio é a história; nada para "fazendar" na revanche) | fama simbólica (entra no Legado e mexe no teto) |
| D5 | Botão ÚLTIMA LUTA | **Sempre em destaque, parado** (o PASSAR O POSTO pequeno é quem respira aos 10 min) | calmo até a prévia passar de 90% (esconde o clímax de quem chega) |
| D6 | O golpe forte | **O roteiro do urso** (crítico garantido, Defensiva segura, Contra-ataque esquiva, janela 1,0 s ×1,5): nenhum código de luta novo | gancho sem crítico garantido (a Defensiva deixa de ser resposta; só o Contra-ataque) |

## Resumo
- **Gatilho:** no dojo o botão grande vira **ÚLTIMA LUTA** (modo `final` de `acao_principal()`, com `secondary` = o PASSAR O POSTO pequeno), da
  chegada até a 1ª vitória da escola. Fora do dojo e com o John como lutador (Carreira 1), nada aparece (`final_disponivel()`, testado).
- **O John:** 250T / 110T / 250T × `art_mult` (Boxe 0,9 / JJ 1,0 / MT 1,15), roteiro do urso sem código novo: **dois toques = aviso fixo de 1,0 s**,
  depois o **gancho** (×1,0 com crítico garantido; tira ~70% da vida de quem luta de pé), janela de 1,0 s ×1,5; golpes curtos ×0,6. Interrompem:
  chão (JJ), clinch (MT Clinch) e K.O.; golpe comum não interrompe. Sem travas: 2ª arte nunca abre.
- **Força (critério 6):** ninguém vence na chegada (0 de 117); mediana **10:30** de dojo, p90 **12:30**; combinações 9:15–11:30 (−12% / +10%).
- **Derrota:** "FALTOU {n}% DA VIDA DELE" (K.O.) ou "NO SINO, ELE ESTAVA {n}% À FRENTE" (pontos) + motivo `heavy` / `points` / `jabs` (nos
  lutadores de pé o gancho decide em 68–94% das derrotas) + 1 fala em rodízio; custo zero; VOLTAR AO DOJO.
- **Vitória (11a):** K.O. de sempre, prêmio **0**; o botão volta a ser PASSAR O POSTO. **Teto** do trecho novo **6,5%** (+5% de renda; 9,8% com +10%); o resto continua 6,1%.
- **Save v13:** marco `cena_reencontro_final` e `permanent.final_john {won, lost, first_win_campaign}`, só opcionais.
- **6 decisões para o dono (D1–D6)**, todas com recomendação.

## Aprovação do dono (2026-12-16)
O dono aprovou D1–D6 como recomendado ("Aprovo"): John vencível com ~10 min de dojo; art_mult por arte (Boxe ×0,9, JJ ×1,0, MT ×1,15);
derrota só com VOLTAR AO DOJO; prêmio zero; ÚLTIMA LUTA sempre em destaque; golpe forte com as regras do urso.
