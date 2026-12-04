# Fase 8b3 — Ringue da Lua: a chave (design)

Designer de Jogo, 2026-12-04. Base: `fase8b-escopo.md` §3.3 e critérios 11–15 (e 17 para o vampiro), `ronda2a-design.md`,
`ronda2a2-design.md`, `fase8b1-design.md` §10, `fase8b1-revisao.md` (D9), `fase8b2-revisao.md` ("Vai para a 8b3"),
`fase8b3-textos.md` (Roteirista, nomes e falas) e `docs/codigo/mapa.md`.
Simulador: `tools/sim/fase8b3_sim.py` (novo; roda em cima do `fase8b2_sim.py`, que traz a 8b1, o P1d, a Ronda, as brigas e o
Apagão; **só acrescenta**). Dados: `data/ronda.json → nights.ringue` (bloco novo), `legend.levels[5]` (nível 6) e 2 opções novas em
`data/disciples.json`. **[ROT]** = texto do Roteirista (já entregue em `fase8b3-textos.md`). **[ART]** = Diretor de Arte.

## 0. A ideia em uma frase
Quem já é **campeão nacional**, venceu o **Apagão** e chegou à **lenda 6** ganha um 3º tipo de noite no Esconderijo: o **RINGUE DA
LUA** no Telhado da Caixa. É a mesma noite da briga de beco (aproximação de 1 ocorrência + luta no motor), em **chave de 3 degraus**:
1º o Lobo (Clóvis Barreto), 2º o Vampiro (Lúcio Vespertino), 3º "???" (o campeão, 8b4, não luta nesta fase). Degrau vencido fica para
sempre na linhagem. Prêmio só visual: ficha no Dossiê e 1 estilo por desafio. O Osmar volta a estranhar a lenda, 1 balão por nível.

## 1. Regras fixas (as mesmas da 2a1/2a2; nenhuma regra nova)
| Regra | Como fica no Ringue |
|---|---|
| Opcional | o capuz continua levando ao Esconderijo; o Ringue é **mais um cartão** do quadro ESTA NOITE. Quem nunca clica não vê nada |
| Relógio parado | `ronda_ativa == "ringue"` congela o jogo como a briga (mesmo `tick_jogo`) |
| 1 capuz = 1 noite | gasta o capuz como qualquer noite; volta no próximo relógio (300 s de sala) |
| Sorteio próprio | **só `_rng_ronda`** (ciclos da aproximação e semente da luta). Nunca `rng`, `_rng_evento`, `_rng_fala`, `_rng_sucessao`, `_rng_treino` |
| Atributos crus | `gs._luta._atributos_cru()` (sem AQUECIDO, sem bônus de liga), como a briga |
| Passivas | só as que já existem (`adv_wide_base`, `adv_blindado`), com os números da liga regional |
| Perder | gasta o capuz e marca REVANCHE. Não volta degrau; não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Lenda da noite | o mesmo bloco `nights.alley.legend`: `floor` 1 + `per_scare` 1 (SUSTO) + `win` 2 → **1 a 4** (nunca passa da melhor ronda de SUSTO, 5) |
| Dinheiro da noite | `pagar_noite()` (nó Lanterna do gato, P1d), **igual** a qualquer noite. É o que garante "quem vai ao Ringue = quem só faz SUSTO" (§10) |
| Gravação única | no LUTAR (2a1 §3.4): fechar no meio não duplica nem perde |
| Sem sangue, vulto sem rosto | igual. A "transformação" é só visual (§4.3) |
| **Complexo (8b2)** | **o capuz e o Esconderijo não aparecem no local `elite`** (decisão do Diretor na 8b2). Vale para todas as noites, não só o Ringue |

## 2. Lenda nível 6
`legend.levels` = [1, 10, 24, 42, 64, **120**]. Nível 6 = lenda ≥ 120. A fórmula do nível não muda (`RondaData.nivel_de`).
- **Por que 120:** com 120 o Ringue abre, na mediana, **1 campanha depois do 1º cinturão nacional** (p75: 3), e as linhas ficam entre
  N+1 e N+4; ninguém fica sem (0% "nunca" até a 17ª). Com 130/140 a abertura vai a N+2–N+3 e as linhas lentas a N+5, e aí o Vampiro deixa
  17% sem vencer até a 17ª (§9.2). A trava continua "difícil" porque são 3 juntas: a lenda quase dobra do nível 5 (64) e o Apagão
  agora pede 110 (§8). Tabela no §9.1.
- **O nível 6 não abre poder.** Nenhum nó da região GATO PRETO usa `black_cat:6` (o maior é `black_cat:5`). Só abre o Ringue (1 das 3 travas).
- **Rua e recorte do nível 6:** a rua ganha a camada `whole_street` ([ART] decide se é arte nova; sem arte, o Programador ignora a camada
  desconhecida). O recorte usa a imagem do 5 e o texto `black_cat_clipping_6` (**falta pedir ao Roteirista**: não está no `fase8b3-textos.md`).
- **Janela de prêmio:** o "nível máximo" (`max_level`, que mostra OCORRÊNCIAS: N) passa a ser o 6. Quem está no 5 vê o próximo nível em 120.
- **Save antigo:** a lenda nunca cai. Quem já tem lenda ≥ 120 vira nível 6 na carga e o `shown_level` mostra a subida 1 vez, no próximo
  prêmio (como na 2a2).

## 3. Destrave: 3 travas juntas, o que falta uma por vez
`nights.ringue.requires = {legend_level: 6, boss_won: "apagao", national_belts_min: 1}`.
| Ordem | Chave | Vale quando | Campo | Texto do que falta [ROT] |
|---|---|---|---|---|
| 1 | `legend_level` 6 | nível da lenda ≥ 6 | `permanent.black_cat.legend` | `ringue_lock_legend`: UM TELHADO TE ESPERA. PRECISA DA LENDA {n} ({n} = 6, o nível) |
| 2 | `boss_won` "apagao" | `permanent.black_cat.boss.apagao.won ≥ 1` | 2a2 | `ringue_lock_apagao` |
| 3 | `national_belts_min` 1 | cinturão nacional na linhagem (**o mesmo teste do botão MUDAR da 8b2**) | 8b1 | `ringue_lock_belt` |
| — | as 3 | aberto | — | `ringue_open`: A LUA SUBIU. O RINGUE ESPERA |
- **Chave desconhecida** no `requires` = Ringue indisponível, com aviso (padrão da 2a1). `REQUISITOS_RINGUE` = as 3 acima.
- **Quando o cartão aparece:** o cartão RINGUE DA LUA (trancado) só entra no Esconderijo **depois que o Apagão abre** (`chefe_aberto`),
  para não encher o quadro de quem ainda está nos bandidos.
- Trancado: título RINGUE DA LUA, subtítulo "???" (`node_sealed_name`), 1 linha com a **1ª trava que falta** na ordem acima, IR
  desligado. A mesma linha no bloco do Ringue no Dossiê.
- **No complexo** (local `elite`): nem capuz, nem Esconderijo, nem Ringue (o local é checado antes das 3 travas).
- O Ringue **não depende do discípulo atual** (como o Apagão): com o cinturão na linhagem, um discípulo recém-nascido também pode ir,
  e a prévia mostra que ele ainda está fraco.

## 4. A noite do Ringue
### 4.1 O quadro ESTA NOITE
| Situação | Cartão do Ringue |
|---|---|
| Apagão ainda trancado | nenhum |
| Apagão aberto, Ringue trancado | RINGUE DA LUA "???" + a 1ª trava que falta, IR desligado |
| Ringue aberto | cartão do **próximo degrau** não vencido: silhueta, anônimo [ROT] (O HOMEM DO CRACHÁ / O HOMEM DE CAPA), perfil, passiva, desafio em 1 linha, "DEGRAU {n} DE 3" (`ringue_key_step`) e REVANCHE se já perdeu. Tipo "RINGUE" |
| Lobo e Vampiro vencidos | o cartão vira o **3º degrau "???"** (`ringue_champ_hidden`), IR desligado (campeão é da 8b4). Entram os cartões **DESAFIO** dos que faltam cumprir (como os dos bandidos) |
| Tudo vencido e cumprido | só o "???" |
A chave (1º LOBO / 2º VAMPIRO / 3º ???) aparece no topo do cartão, com o degrau atual marcado.

### 4.2 Linha do tempo (≤ ~50 s, igual ao Apagão)
| Passo | Tempo | O que muda da briga |
|---|---|---|
| Contagem | 2 s | o desafio do degrau em letra menor |
| Aproximação | até 8 s | 1 ocorrência no telhado (`fighters[i].approach`, §4.4) |
| Prévia | o jogador decide | a mesma `janela_previa`: chance por tática (200 sementes), passiva, chance do desafio por tática |
| Entrada | 1,5 s (`entrance_s`) | letreiro de 2 linhas (`ringue_*_entrance`) + balão de transformação (`ringue_*_transform`) [ROT] |
| Luta | ≤ 19 s | arena `arena_ringue` (TELHADO DA CAIXA) |
| Prêmio | ~4 s | DEGRAU VENCIDO (`ringue_win_title`, `ringue_win_line`) ou o "saiu mancando" com `ringue_lose_sub` |

### 4.3 Transformação (só visual)
No letreiro de entrada o lutador entra "humano" (crachá / capa) e vira lobo/vampiro na 2ª metade do 1,5 s. **Não mexe na luta:**
atributos, passiva e semente são os mesmos; é só troca de sprite [ART]. Na prévia, silhueta.

### 4.4 Aproximação (`fase8b3_sim.py aprox`, 300 partidas por perfil; gravado)
| Lutador | `gap` (s) | `warn_s` | `look_s` | AVISO falso | SUSTO: atento / médio / distraído |
|---|---|---|---|---|---|
| Lobo (`telhado_caixa`) | 1,4–2,4 | 0,50 | 1,8 | 40% | 90 / 77 / 61% |
| Vampiro (`telhado_antena`) | 1,0–1,6 | 0,40 | 1,8 | 35% | 58 / 49 / 35% |
O Lobo é o `gate` do telhado (90/79/60); o Vampiro é a aproximação mais alerta do jogo (intervalo e aviso curtos). Aqui o SUSTO só vale
lenda +1: nenhum dos 2 desafios pede SUSTO (o "pegar de surpresa" já é do Apagão).

## 5. Os 2 lutadores
| Degrau | id | Nome / apelido / anônimo [ROT] | Perfil | Força | Agilidade | Resistência | Soma | Passiva | Desafio |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `opp_ringue_lobo` | CLÓVIS BARRETO / O LOBO DO CONDOMÍNIO / O HOMEM DO CRACHÁ | FORTE | 2,0B | 1,0B | 3,0B | 6,0B | `adv_wide_base` (Base larga): trava a queda do Por cima (`td_base`/`td_cap` 0,25) | **VENÇA EM ATÉ 2 ROUNDS** (`early_finish`, `max_round` 2) |
| 2 | `opp_ringue_vampiro` | LÚCIO VESPERTINO / O POETA DO SERENO / O HOMEM DE CAPA | RÁPIDO | 1,225B | 2,45B | 2,275B | 5,95B | `adv_blindado` (Blindado): no 1º round leva 60% do dano | **VENÇA COM 70% DA VIDA** (`clean_win`, `min_life` 0,7) |
| 3 | `opp_ringue_campeao` | ??? (8b4) | — | — | — | — | — | — | — |
(Para comparar: Apagão 2,5B; campeão nacional 9,2B.)

### 5.1 Como cheguei aos números
1. **Alvo** (meu, o escopo não fixa número para os 2 da chave): Lobo = degrau de entrada, vencido **0–1 campanha** depois de abrir;
   Vampiro = o primeiro que dá trabalho, **1–3 campanhas** depois do Lobo, "nunca até a 17ª" ≤ 10%; desafio do Lobo fácil (é o 1º
   estilo), do Vampiro **20–40% por tentativa**. A prévia ≥ 50% numa tática sempre existe para o discípulo do fim da campanha (critério 4
   da liga vale aqui também: nunca imbatível).
2. **Sondas de escala** (`SIM_RG_ESC` 0,5 / 0,6 / 0,7 / 0,85 / 1,0 sobre um ponto de partida 2,0/1,0/3,0B e 1,75/3,5/3,25B), as 6
   combinações a 4/s + Boxe a 3/s, 6 × 17 (amostra pequena pelo tempo), Apagão com `legend_min` 110:
| Escala | Lobo: 1ª vitória (camp. depois de abrir); nunca; 1ª noite; desafio/tentativa | Vampiro: 1ª vitória (depois do Lobo; p25–p75); nunca; 1ª noite; desafio/tentativa |
|---|---|---|
| 0,50 | 0; 0%; 31%; 77% | 0 (0–1); 6%; 56%; 69% |
| 0,60 | 0; 0%; 29%; 79% | 1 (0–2); 6%; 42%; 56% |
| **0,70** | 0; 0%; 29%; 87% | **1 (1–3); 6%; 24%; 33%** |
| 0,85 | 0; 0%; 27%; 87% | 3 (1–4); **19%**; 10%; 13% |
| **1,00** | **0 (0–1); 2%; 26%; 68%** | 4 (2–5); **35%**; 3%; 10% |
3. **Escolha:** Lobo na escala **1,0** (o Lobo quase não sente a escala: o que o segura é a noite em que o discípulo ainda está fraco, não
   o número) e Vampiro na **0,7** (1,225B / 2,45B / 2,275B). Com 0,85 o Vampiro já deixa 19% sem vencer até a 17ª e o desafio cai a 13%.
4. Os 2 ficam com a mesma soma (~6B), mas o Vampiro é RÁPIDO com Blindado (o 1º round dele leva 60% do dano) e o desafio pede sair
   inteiro: é ele que segura. Para comparar, o discípulo que vence o Vampiro está com soma **~7B** (p25 6,1B, p75 8,0B) na noite: é o
   número de partida do campeão da 8b4 (30–50% na prévia de quem acabou de chegar).

### 5.2 Os desafios (fechados)
| Lutador | Tipo | Regra exata (motor, igual à 2a1) | Texto [ROT] | Meta | Medido (por tentativa / na 1ª vitória) |
|---|---|---|---|---|---|
| Lobo | `early_finish`, `max_round` 2 | venceu **e** `ko` **e** `floor(t_ko / round_length) + 1 ≤ 2` | `ringue_ch_lobo`: VENÇA EM ATÉ 2 ROUNDS | fácil (1º estilo da chave) | **68% / 74%** |
| Vampiro | `clean_win`, `min_life` 0,7 | venceu **e** vida do jogador no fim ≥ 70% (`pct[0] ≥ 0,7`) | `ringue_ch_vampiro`: VENÇA COM 70% DA VIDA | 20–40% | **33% / 29%** (escala 0,7) |
- O SUSTO não entra em nenhum dos 2 (o desafio de surpresa é a marca do Apagão). Sem SUSTO a prévia mostra a chance do desafio normal.
- Por que não endurecer o Lobo: com `max_round` 1 o desafio vai a 0–41% **conforme a arte** (Boxe Mão rápida 16–41%, Jiu-jitsu 0–6%), ou
  seja, injusto entre as 6. `clean_win` 0,6 daria ~25–45% e igual entre as artes, mas repete o tipo do Vampiro. Fica como alavanca (§13).

## 6. Prêmios (só visual e lore)
| Quando | Prêmio | Onde | Campo |
|---|---|---|---|
| Vencer o Lobo (1ª vez) | ficha no Dossiê (retrato, nome, apelido, ficha, manchete, testemunha [ROT], carimbo "VENCIDO NA {n}ª CAMPANHA") + recorte curto; a chave passa ao degrau 2 | Dossiê, bloco RINGUE DA LUA | `ringue.opp_ringue_lobo.won ≥ 1` |
| Vencer o Vampiro (1ª vez) | a ficha dele; a chave passa ao "???" | idem | `ringue.opp_ringue_vampiro.won ≥ 1` |
| Desafio do Lobo | estilo **CALÇÃO RASGADO** (`shorts_color` = `ringue_rasgado`, tokens g0/g1/g2/cream, com o gato) | personalização do **próximo** discípulo | `ringue.opp_ringue_lobo.challenge` |
| Desafio do Vampiro | estilo **FAIXA VINHO** (`headband_color` = `ringue_vinho`, tokens r0/r1, com o gato) | idem | `ringue.opp_ringue_vampiro.challenge` |
| 3º degrau | ficha fechada `dossier_missing_prev` ("VENÇA {nome} PRIMEIRO": o nome do Vampiro se já vencido, senão "???") | Dossiê | — |
- **Condição dos estilos (fechada):** o estilo libera quando `challenge` vira true, e `challenge` só vira true **numa vitória que cumpre o
  desafio** (2a1: `f.challenge = tinha or (venceu and feito)`). Vencer sem cumprir dá só a ficha e o cartão DESAFIO volta ao quadro.
  Cumprir depois (outra noite, degrau já vencido) libera o estilo. Nunca se perde. A prévia mostra a chance do desafio por tática.
- "Rasgado" é só cor nesta fase (o slot é `shorts_color`). Se o [ART] quiser um rasgo desenhado, entra como `mark` próprio sem mudar o id.
- Sem troféu, título ou marco no menu na 8b3 (são do campeão, 8b4).

## 7. O Osmar desconfia (`cl_lenda_1..6`), sem tocar no `_rng_fala`
O BUG-2 da Ronda mostrou o problema: as falas da lenda iam pelo sorteio normal (`dialogos.melhor(..., _rng_fala)`), mudavam o
`_rng_fala`, as falas vistas e o tempo de balão. Por isso saem por um **canal próprio, sem sorteio**:
1. Quando o prêmio de **qualquer noite** (SUSTO, briga, chefe, Ringue) tem `level_up` = true, grava junto (mesmo `salvar()`)
   `permanent.black_cat.legend_line_due` = o nível novo.
2. Na volta à sala, **depois** que a janela do prêmio fecha, o Osmar mostra **1 balão** `cl_lenda_{n}` [ROT] por **4 s fixos**. Sem
   sorteio: é sempre a fala do nível `n` (se pulou nível, só a do `n`).
3. Grava `permanent.black_cat.legend_lines_said` += n (lista, sem repetir) e zera `legend_line_due`. **Não** entra em `school.lines_seen`.
4. O balão **não** usa `_rng_fala`, **não** reinicia o relógio de ociosidade, **não** conta no intervalo entre falas do Osmar e **não**
   cancela fala normal (se cair junto, a normal espera os 4 s pelo relógio de tela, sem sortear de novo).
5. Só existe para quem usa o capuz (a lenda só sobe com noite). Fala pendente no complexo espera a volta ao centro (não há noite lá).
6. Não é retroativo: quem chega à 8b3 com o nível 5 já mostrado não ouve 1–5; ouve a 6 quando chegar.
- Textos `cl_lenda_1..6` no `fase8b3-textos.md` §6. Onde guardar (`dialogos.json` com um gatilho que o sorteio ignora, ou `ui_texts`) é
  escolha do Programador; a regra acima não muda. Os testes da Ronda que comparam "quem não joga" seguem sem apagar `lines_seen`.

## 8. D9: o Apagão (`legend_min`)
Pendência da 8b1 (Apagão vencido na 1ª noite aberta 38–40%, meta ≤ 35%; abre e 1ª vitória ≥ 8). Agora o Apagão é trava do
Ringue, e medi os 2 limiares com a mesma corrida da chave (8 linhas × 6 jogadores × 17 campanhas, 48 linhagens):
| `legend_min` | Apagão abre (campanha, med) | 1ª vitória (med) | Vence na 1ª noite aberta (meta ≤ 35%) |
|---|---|---|---|
| 100 (hoje) | 7 | 7 | **40%** (48) |
| **110** | **8** | **8** | **31%** (48) |
- **Decisão: `legend_min` 110.** Fecha as duas metas (≤ 35% e ≥ 8) de uma vez. O Ringue não fica mais longe por isso: a lenda 6 (120)
  já pede mais que 110, então a trava que manda é a da lenda. Quem já venceu o Apagão não perde nada (vitória gravada nunca cai).
  Quem tinha o Apagão aberto com lenda 100–109 sem ter vencido volta a ver "PRECISA DE 110 DE LENDA" (`dossier_missing_legend_min`, já
  existe) por poucas noites (+1 a +5 de lenda por noite). Caso raro e sem perda; não vale regra nova no código.
- Amostra pequena (48 linhagens). O QA reconfere com o `ronda2a_sim.py chefe` cheio (4 × 14) e `SIM_BOSS_REQ=lenda=110`.

## 9. Curva: quando abre e quando se vence
Corrida: `fase8b3_sim.py chave`, 6 combinações a 4/s (Boxe também a 3/s), 6 jogadores × 17 campanhas por linha (amostra pequena, pedida
pelo tempo), robô médio na Ronda, briga/chefe/Ringue com prévia ≥ 50% na melhor tática; depois de vencer, o robô volta pelo DESAFIO
com a tática de maior chance de desafio. N = campanha do 1º cinturão nacional. O Ringue é **observador** no simulador (não dá economia e
congela o jogo), então a carreira é a mesma com e sem Ringue.
### 9.1 Lenda, Apagão e abertura do Ringue (8 linhas × 6 jogadores; Apagão com `legend_min` 110)
| Combinação | cps | 1º nacional N | Lenda no fim de N / N+1 / N+2 | Apagão abre / 1ª vitória | Apagão na 1ª noite | Ringue abre (N+) com lenda 6 = 120 / 130 / 140 |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 4/s | 8 | 120 / 130 / 145 | 9 / 9 | 67% | 2 / 2 / 2 |
| Boxe Mão rápida | 3/s | 9 | 161 / 182 / 199 | 8 / 8 | 33% | 1 / 1 / 1 |
| Boxe Contragolpista | 4/s | 8 | 133 / 141 / 163 | 7 / 7 | 50% | 3 / 4 / 5 |
| Boxe Contragolpista | 3/s | 9 | 182 / 190 / 198 | 7 / 8 | 17% | 1 / 1 / 1 |
| Jiu-jitsu Finalização | 4/s | 8 | 111 / 128 / 139 | 8 / 8 | 17% | 2 / 3 / 5 |
| Jiu-jitsu Por cima | 4/s | 8 | 113 / 135 / 149 | 8 / 8 | 17% | 2 / 3 / 4 |
| Muay Thai Canela | 4/s | 7 | 119 / 125 / 132 | 9 / 9 | 33% | 2 / 3 / 4 |
| Muay Thai Clinch | 4/s | 7 | 110 / 110 / 123 | 8 / 9 | 17% | 3 / 4 / 5 |
| **Todas (48)** | | 8 | | **8 / 8** | **31%** | **N+1 (p25 1, p75 3; 58% já em N+1)** / N+2 / N+2 (p75 5) |
- Ninguém fica sem o Ringue até a 17ª em nenhum limiar até 160. Quem clica a 3/s chega ao nacional mais tarde, com mais noites, e abre logo.
- A "prévia na noite que abre" sai ~0% na maioria: a noite em que as travas fecham costuma cair no começo de uma campanha (discípulo
  com soma ~0,5B). A vitória vem nas noites do fim da campanha (soma 6–7B, p90). É o mesmo desenho do Apagão.

### 9.2 A chave (Lobo 2,0/1,0/3,0B; Vampiro 1,225/2,45/2,275B; robô com lenda 6 = 120)
| Combinação | cps | Lobo: 1ª vitória (camp. depois de abrir); nunca | Lobo: desafio/tentativa | Vampiro: 1ª vitória (camp. depois do Lobo); nunca | Vampiro: desafio/tentativa |
|---|---|---|---|---|---|
| Boxe Mão rápida | 4/s | 0; 0 de 6 | 86% | 1; 0 | 27% |
| Boxe Mão rápida | 3/s | 0; 0 | 100% | 0; 0 | 62% |
| Boxe Contragolpista | 4/s | 0; 0 | 50% | **4; 1** | 17% |
| Boxe Contragolpista | 3/s | 0; 0 | 55% | 2; 0 | 38% |
| Jiu-jitsu Finalização | 4/s | 0; 0 | 83% | 2; 1 | 57% |
| Jiu-jitsu Por cima | 4/s | 0; 0 | 71% | 1; 0 | 50% |
| Muay Thai Canela | 4/s | 1; 0 | 62% | 3; 0 | 8% |
| Muay Thai Clinch | 4/s | 0; 1 | 57% | 2; 1 | 33% |
| **Todas (48)** | | **0 (p25–p75 0–1); 2%** | **68%** (1ª vitória 74%) | **1 (1–3); 6%** | **33%** (1ª vitória 29%) |
- Vence na 1ª noite aberta: Lobo 26%, Vampiro 24%. Noites abertas até vencer: Lobo 5 (p75 7), Vampiro 5 (p75 8).
- Linha mais lenta: Boxe Contragolpista 4/s (Vampiro 4 campanhas depois do Lobo). Muay Thai Canela tem o desafio do Vampiro mais duro (8%).
- Discípulo na noite em que vence o Vampiro: F 2,39B / A 2,10B / R 2,49B, soma **7,1B** (p25 6,1B, p75 8,0B) → ponto de partida da 8b4.
- (Lobo medido na trilha de escala 1,0 e Vampiro na de 0,7 da mesma corrida; o Lobo vence na mesma campanha em que abre nas duas, então
  a contagem do Vampiro não muda.)

### 9.3 Conferência com tudo junto e lenda 6 = 130 (sensibilidade)
Corrida própria com os números finais dos 2 lutadores, 6 combinações a 4/s, 36 linhagens, robô com 130: Ringue abre N+3 (p25 1, p75 4);
Lobo 1ª vitória 0 (0–2), nunca 3%, desafio 70%; **Vampiro 2 (1–3), nunca 17%**, desafio 23%. Por isso fiquei com 120 (D1): com 130 o
Ringue abre ~1 campanha depois e a janela até a 17ª fica curta para o Vampiro nas linhas lentas.

## 10. Critérios 11–15 (parte da 8b3)
| # | Critério | Por que vale (design) | Como se prova | Placar no design |
|---|---|---|---|---|
| 11 | Quem não usa o capuz = igual (foto idêntica à da main antes da 8b3) | tudo da 8b3 mora em `permanent.black_cat`, `career.black_cat_hood` e nas opções de estilo com `requires` (o sorteio do discípulo só usa opções `enabled` **sem** `requires`, `disciples_data.gd` l. 100/299, então as 2 novas não mudam o `rng`). O `legend_min` e o nível 6 só existem para quem tem lenda | T17 (`foto.gd`) | **cumpre no design**; prova é do QA |
| 12 | Quem vai ao Ringue = quem só faz SUSTO | o Ringue é a noite da briga com outro adversário: mesmo relógio parado, mesmo `pagar_noite()`, só `_rng_ronda`, lenda 1–4 (≤ 5 do SUSTO), nada de poder; o balão do Osmar fica fora do `_rng_fala` (§7) | T18 (o `_teste_quem_briga_igual` da 2a1 com o Ringue) + T16 | **cumpre no design**; prova é do QA |
| 13 | `teto` ≤ 10% com tudo junto, **24 jogadores** | o Ringue não dá economia (troca uma noite de SUSTO por uma de luta que paga igual) e a regra "sem capuz no complexo" não toca o modo força (sem estadia). Logo o teto é o da 8b2 | `SIM_NF=24 SIM_STUDY=own SIM_BOSS_REQ=lenda=110 fase8b3_sim.py teto` | **parcial, igual à 8b2 até aqui**: Boxe Mão rápida 4/s 5,2% / 4,6%, 3/s 4,5% / 6,3%; Boxe Contragolpista 4/s 4,3% / 4,1%, 3/s 5,6% / 4,6%; Jiu-jitsu Finalização 4/s 7,8% / 4,4% (CENTRO 0 / 1), os mesmos números da tabela 7.5 da 8b2 (pior trecho de todas lá: **8,1%**). A corrida inteira com 24 é longa (> 1 h na máquina carregada): fica para o QA rodar até o fim |
| 14 (8b3) | Destrave só com lenda 6 + Apagão + cinturão nacional | §3 | T1–T7 (save no ponto certo e no errado) | cumpre no design |
| 15 | Perder é pequeno | §1, §4 | T8, T11 | cumpre no design |
| 17 (Vampiro) | sem sangue; busca batman/morcego/gotham = 0 | o Vampiro não tem sangue nem dente com sangue [ART]; **o letreiro [ROT] "UM MORCEGO POUSA NO TELHADO" quebra a busca** | busca no repositório | **pendente: D5** |

## 11. Contrato de dados e API
### 11.1 `data/ronda.json → nights.ringue`
| Campo | Valor | Uso |
|---|---|---|
| `id` / `kind` | `ringue` / `ringue_fight` | kind novo no `RondaData.KINDS` (lógica = a do `alley_fight`) |
| `name`, `arena` | `ringue_name`, `arena_ringue` | [ROT] / [ART] |
| `requires` | `{legend_level: 6, boss_won: "apagao", national_belts_min: 1}` | §3; `REQUISITOS_RINGUE` |
| `entrance_s` | 1,5 | letreiro |
| `fighters[]` | 3 entradas, `step` 1..3 | ordem da chave = `step` |
| `fighters[i]` | `id, step, approach{id, name, spot, gap_min, gap_max, warn_s, look_s, fake_warn}, name, nickname, anon, profile, strength, agility, endurance, passive{id, ...}, challenge{type, max_round ou min_life, text}, dossier{portrait, rap_sheet, headline, witness}, clipping, entrance_banner, transform_line, style{id, field, option}` | formato do `bandits[i]` + `step`, `anon`, `entrance_banner`, `transform_line` |
| `fighters[2]` | `{id: opp_ringue_campeao, step: 3, hidden: true}` | sem atributos; o parser aceita `hidden` sem o resto e nunca deixa lutar (a 8b4 preenche) |
| `night_order` | **acrescentar `"ringue"`** depois de `"alley"` quando o kind existir (não gravei para o parser atual não avisar) | Programador |
| lenda da noite | usa `nights.alley.legend` (1 a 4) | §1 |
Também: `legend.levels[5]` = 120, `clipping_text_by_level[6]` = `black_cat_clipping_6`, `street_layers_by_level[6]` = as do 5 + `whole_street`;
D9: `nights.alley.boss.requires.legend_min` = 110 (era 100).

### 11.2 `data/disciples.json`
`shorts_color` += `{id: "ringue_rasgado", enabled: false, requires: "black_cat_style:ringue_rasgado", mark: "cat"}`;
`headband_color` += `{id: "ringue_vinho", enabled: false, requires: "black_cat_style:ringue_vinho", mark: "cat"}`.
`estilo_liberado(id)` passa a olhar também `permanent.black_cat.ringue` (lutador com `challenge` true e `style.id` = id).

### 11.3 Save (v13, só campos opcionais, sem migração)
| Campo | Formato | Validação |
|---|---|---|
| `permanent.black_cat.ringue` | `{opp_ringue_lobo: {won, lost, first_win_campaign, challenge}, opp_ringue_vampiro: {...}}` | a mesma `_beco.validar`. Vampiro com `won ≥ 1` e Lobo com `won = 0` = conserta o Lobo para `won = 1` (degrau nunca volta), com aviso. Ringue vencido sem as travas = mantido, com aviso (como o chefe). Id desconhecido = removido |
| `permanent.black_cat.legend_line_due` | int 0..6 | fora da faixa = 0 |
| `permanent.black_cat.legend_lines_said` | lista de int 1..6 sem repetir | lixo removido |
- O **degrau atual não é gravado**: é o 1º `fighters[i]` (por `step`) com `won = 0`. Assim o save não consegue dizer "degrau 2" sem o 1.
- A foto (`foto.gd`) já apaga `permanent.black_cat` e `career.black_cat_hood`.

### 11.4 API (seção "o Ringue" no `briga_beco.gd` ou módulo irmão `ringue.gd`, à escolha do Programador; repasse de 1 linha no `game_state.gd`; mapa atualizado)
`ringue_aberto() -> bool`, `ringue_falta() -> String` (`""` / `"legend_level"` / `"boss_won"` / `"national_belts_min"`, nessa ordem; `"elite"`
no complexo), `ringue_falta_texto()`, `ringue_degrau() -> int` (1..3), `ronda_ir("ringue", id)`; o resto reaproveita `briga_estado`,
`briga_previa`, `briga_lutar`, `briga_resultado` e `dossie` (com o bloco RINGUE DA LUA). Para o §7: `lenda_fala_pendente() -> int` e
`lenda_fala_dita(n)`.

## 12. Casos de teste (Programador/QA)
| # | Montagem | Esperado |
|---|---|---|
| T1 | save com lenda 120−1, Apagão vencido, cinturão nacional | Ringue trancado; falta `legend_level`; "PRECISA DA LENDA 6" |
| T2 | lenda 120, Apagão aberto e **não** vencido, cinturão nacional | falta `boss_won` |
| T3 | lenda 120, Apagão vencido, **só** cinturão regional | falta `national_belts_min` |
| T4 | as 3 juntas | aberto; cartão do Lobo, DEGRAU 1 DE 3 |
| T5 | as 3 juntas, discípulo no local `elite` | sem capuz e sem Esconderijo |
| T6 | `requires` com chave desconhecida | indisponível + aviso |
| T7 | Apagão trancado | nenhum cartão do Ringue no quadro |
| T8 | perder do Lobo | capuz gasto, `lost` +1, REVANCHE, degrau 1; carreira, Legado, FAMA, dias, AQUECIDO iguais |
| T9 | vencer o Lobo sem o desafio | ficha + degrau 2 + cartão DESAFIO do Lobo; sem estilo |
| T10 | vencer o Lobo de novo cumprindo | CALÇÃO RASGADO liberado no próximo discípulo; `challenge` true |
| T11 | perder do Vampiro com o Lobo vencido | degrau continua 2 |
| T12 | vencer os 2 | cartão "???" com IR desligado; 3ª ficha fechada no Dossiê |
| T13 | lutas exatas | `tests/data/fase8b3_casos.json` (`fase8b3_sim.py exportar`, rodar **depois** de gravar os números finais): 2 lutadores × 7 regras (sem arte + 6) × 3 atributos × táticas, semente 77, `win/ko/t_ko/pct` e `chance_200` |
| T14 | prévia honesta | 1.000 lutas por lutador: vitória real a ±5 pontos da prévia |
| T15 | gravação única | fechar no meio da luta/prêmio: nada duplicado nem perdido |
| T16 | Osmar | subir de nível numa noite → 1 balão `cl_lenda_n` na volta; `_rng_fala`, `school.lines_seen`, ociosidade e falas normais iguais às de quem subiu sem balão (só `legend_lines_said` muda); 2ª vez no mesmo nível: nada |
| T17 | critério 11 | `foto.gd` de uma campanha inteira sem capuz = foto da main antes da 8b3 |
| T18 | critério 12 | `test_ronda2a._teste_quem_briga_igual` refeito com a noite do Ringue no lugar da briga (mesmo relógio) |
| T19 | save sujo | `ringue` com lixo, Vampiro vencido sem Lobo, `legend_line_due` 9 → validação do §11.3 |
| T20 | save antigo com lenda ≥ 120 | nível 6 na carga, subida mostrada 1 vez |

## 13. Decisões que precisam do dono
| # | Decisão | O que eu fiz | Alternativa (alavanca) |
|---|---|---|---|
| D1 | Limiar da lenda 6 | **120**: Ringue abre N+1 (p75 N+3), linhas entre N+1 e N+4, ninguém sem; Vampiro com 6% "nunca" | 130 (abre N+2–N+3, mas o Vampiro sobe a 17% "nunca" na amostra); 140 (lentas a N+5) |
| D2 | D9 do Apagão | **`legend_min` 110**: 1ª noite 31% (meta ≤ 35%), abre/vence na 8 | manter 100 (40% na 1ª noite, como foi aceito na 8b1) |
| D3 | Força do Vampiro | **escala 0,7** (1,225B/2,45B/2,275B): 1ª vitória 1 campanha depois do Lobo (1–3), ~6% sem vencer até a 17ª, desafio 33% | 0,85 (mais duro: 3 campanhas, mas 19% nunca e desafio 13%) |
| D4 | Desafio do Lobo | **fica fácil** (2 rounds, 68% por tentativa): é o 1º estilo da chave | `clean_win` 0,6 ("VENÇA COM 60% DA VIDA", ~25–45%, igual entre as artes; o Roteirista troca 1 texto) |
| D5 | Palavra "MORCEGO" no letreiro do Vampiro (critério 17 pede busca = 0) | **proponho trocar** a 1ª linha (Roteirista), ex.: "UMA ASA PRETA POUSA NO TELHADO" | o Diretor aceita a exceção que o Roteirista pediu (o "morcego" é o bicho, sem herói) |
| D6 | Textos e arte que faltam | `black_cat_clipping_6` (Roteirista) e a camada de rua `whole_street` ([ART]; sem arte, a camada é ignorada) | recorte do 6 = texto do 5 |

**Aprovado pelo dono em 2026-12-04: D1–D6 como propostos pelo Designer** (lenda 6 = 120; Apagão legend_min 110; Vampiro escala 0,7; desafio do Lobo fica em 2 rounds; trocar "MORCEGO" no letreiro; faltantes de texto/arte entram nesta fase).

## 14. Resumo
- **Ringue da Lua** = 3º tipo de noite no Esconderijo, com as regras da briga de beco (opcional, relógio parado, `_rng_ronda`, atributos
  crus, lenda 1–4, perder só gasta o capuz). Nunca no complexo.
- **Destrave:** lenda 6 (**120**) + Apagão vencido + cinturão nacional; o Esconderijo mostra 1 trava por vez. Abre ~1 campanha depois do
  1º cinturão nacional (linhas entre N+1 e N+4), ninguém fica sem.
- **Chave:** Lobo 2,0/1,0/3,0B (Base larga; desafio 2 rounds, 68%) → vencido na campanha em que abre; Vampiro 1,225/2,45/2,275B
  (Blindado; desafio 70% da vida, 33%) → 1 campanha depois (1–3), 6% sem vencer até a 17ª; 3º degrau "???" (8b4). O discípulo que fecha a
  chave tem ~7B de soma (base do campeão).
- **Prêmios:** ficha no Dossiê por vitória; CALÇÃO RASGADO (Lobo) e FAIXA VINHO (Vampiro) por desafio, no próximo discípulo, com o gato.
- **Osmar:** `cl_lenda_1..6` por canal próprio, sem sorteio, fora do `_rng_fala` e do `lines_seen`.
- **D9 fechado:** Apagão `legend_min` 100 → **110** (1ª noite 40% → 31%; abre/vence na 8).
- **Critérios:** 11 e 12 cumprem por construção (provas T17/T18 do QA); 13 igual à 8b2 nas linhas medidas (corrida inteira com 24 fica
  para o QA); 17 depende de trocar "MORCEGO" no letreiro (D5).
