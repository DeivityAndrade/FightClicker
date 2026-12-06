# Polimento 2f: API da Pegada (Programador -> UI/UX)

Tudo em `GameState.x()`. Vale tudo da 7a2/P2c/P2d/P2e (balão, `convite_ir`, `treino_jogo`, `treino_concluir`, `treino_voltar`). Muda o que vem depois do IR quando o tipo é `"pegada"`.
Design: `polimento2f-design.md`; textos: `polimento2f-textos.md`; lógica: `scripts/minigame_pegada.gd` (`PegadaLogica`). Teste das receitas abaixo: `tests/test_polimento2f.gd` (`_teste_receitas_do_verificador`).

## Convite
- `convite_visivel()` / `convite_mudou(tipo)` / `convite_info().kind` agora podem ser `"spar"` | `"pads"` | `"medida"` | `"pegada"` | `"demo"`. `"pegada"` só aparece para **Jiu-jitsu**.
- Texto do balão: lista `invite_pegada` (mesma regra das outras). Botão `invite_go`. Ícone `icon_pegada_16`.
- `convite_ir()` com `pegada` -> `{kind "pegada", art "bjj", level (0-5), variant "pegada", countdown_s 2, rounds 3, round_s 12, wins_needed 2, duration_s 41 (máximo de tela), first_time (1ª partida da vida), rumor_text "", rumor_crowd false}`.
- Estado: `treino_fora == "pegada"` durante a partida. `fluxo.gd` precisa abrir `ui/tela_pegada.gd` para esse tipo (a fazer pelo UI/UX).

## Durante a partida: `treino_jogo()` devolve `PegadaLogica`
Quem faz o tempo passar é o tick do GameState (a UI NÃO chama `passo`).

### Entrada: `segurar(bool)`
- Botão esquerdo apertado em **qualquer lugar** (menos o SAIR): `segurar(true)`; solto (inclusive fora da janela): `segurar(false)`.
- Só vale com `fase == "jogando"`; fora disso é ignorado (a tela pode chamar sempre). No intervalo o estado volta a "solto": se o jogador continua com o botão apertado ao começar a rodada nova, a tela deve chamar `segurar(true)` de novo quando `fase` virar `jogando`.
- `sair()` = botão SAIR (vale também na contagem).

### `estado()`
`{fase "contagem"|"jogando"|"intervalo"|"fim", rodada (1..3), rodadas (3), relogio, restante (s da rodada), intervalo (s que faltam), contagem, segurando,
encaixe (0..1, a manga), encaixe_estado "aula"|"indo"|"parado", faixa {y (pé), h, v}, dentro (encaixe dentro da faixa), encaixou (firme >= 0,30 s: a posição enche),
barra (0..1 da posição), posicao (0 guarda, 1 passagem, 2 montada), posicoes (3), momento "luta"|"passou"|"raspou", vitorias, derrotas,
resultado_rod ["sua"|"dele"|"" x3], pontos, meta (2 = rodadas para vencer), subidas, raspadas, finalizacoes, escapadas, nivel, primeira_vez,
aula (encaixe ainda parado esperando), rodada_fechada (última rodada que acabou, 1-based, 0 = nenhuma), ultimo_dono ("sua"|"dele"|"")}`.
- Barra vertical: 0 = pé, 1 = topo. A faixa ocupa `[faixa.y, faixa.y + faixa.h]`; o encaixe é um ponto em `encaixe`.
- `momento == "passou"` = pausa de 0,5 s (animação da passagem); `"raspou"` = pausa de 0,8 s (pose cômica). Nas pausas tudo fica parado.
- Contagem e intervalo: faixa e encaixe parados. Na contagem a faixa já está em volta do encaixe (aula). Rodadas 2 e 3 começam com a faixa no pé.
- Poses depois do golpe (a tela mede o tempo desde o evento): **raspou** = `momento == "raspou"`; **levanta** = `momento` volta a `"luta"` depois de um "raspou"; **tapinha** = depois do evento `"finalizou"` (`ultimo_dono == "sua"`, `fase` intervalo ou fim); **tempo** = depois do evento `"tempo"` (`ultimo_dono == "dele"`).

### `pegar_eventos()` (esvazia)
`"subiu"` (selo `pegada_passed` se `posicao == 1`, `pegada_mounted` se 2; pausa 0,5 s), `"finalizou"` (letreiro `pegada_finish`, tapinhas, Osmar `pegada_osmar_finish`), `"raspou"` (rótulo da lista `pegada_swept`, índice = `raspadas - 1` mod 3), `"escapada"` (o encaixe disparou; mostrar `pegada_escape` só se ele sair de dentro da faixa), `"tempo"` (`pegada_time`), `"rodada_sua"`, `"rodada_dele"`, `"fim"`.
Um "subiu" ou "raspou" novo apaga o texto anterior; o letreiro da finalização some no fim do intervalo.

### Tempo (para a tela e o verificador)
Contagem 2 s -> rodada 1 (12 s) -> intervalo 1,5 s ("RESPIRA", `pegada_break`) -> rodada 2 -> intervalo -> rodada 3 -> fim. Máximo 41 s; acaba antes quando alguém chega a 2 rodadas.
Finalizou = rodada sua; acabou o relógio = rodada dele. Raspar não tira ponto nem acaba a rodada.

## Como forçar estados (verificador `tools/ui/audit/estados_p2f.gd`)
O jogo é um objeto simples: dá para mexer nos campos públicos. Abra com `convite["open"] = "pegada"` + `convite_ir()` (ou `GameState._treino.convite_ir()`), pegue `j = GameState.treino_jogo()`.
Base ("parada em jogo"): `j.fase = "jogando"; j.m_estado = "parado"; j.m_ate = 999.0; j.m = M; j.y = clampf(M - j.h/2, 0, 1 - j.h); j.pos = P; j.barra = 0.40`.
- **Contagem / aula**: nada a fazer (`fase contagem`, `aula` true, faixa em volta do encaixe em 0,45).
- **Primeira (faixa caindo da aula)**: abrir com `first_time` e `j.passo(2.0 + 0.5)`.
- **Guarda / passagem / montada paradas**: base com `P = 0 / 1 / 2`.
- **Faixa no topo / no pé (nada cortado)**: base com `M = 0.90` e `j.y = 1.0 - j.h`; base com `M = 0.10` e `j.y = 0.0`.
- **Encaixou (borda clara, barra enchendo)**: base e `j.firme = 0.35; j.barra = 0.60`.
- **Subiu para a passagem / montada**: base com `P = 0` (ou 1), `j.firme = 1.0; j.barra = 0.99; j.passo(0.02)` -> evento "subiu", `momento "passou"` por 0,5 s.
- **Finalizou / tapinha**: base com `P = 2`, `j.firme = 1.0; j.barra = 0.99; j.passo(0.02)` -> eventos "finalizou" e "rodada_sua", `fase "intervalo"`, `resultado_rod[0] == "sua"`. Para o fim da partida (2 a 0): repetir depois do intervalo (`j.passo(1.6)`), ou `j.vitorias = 2; j.fase = "fim"`.
- **Raspou**: base com `P = 1`, `M = 0.90`, `j.y = 0.0; j.barra = 0.005; j.passo(0.02)` -> evento "raspou", `momento "raspou"` por 0,8 s, `posicao` volta a 0. **Levanta**: depois disso `j.passo(0.82)` -> `momento "luta"`.
- **Escapada**: forçar `j.mov = {"alvo": 0.85, "dart": true, "ud": 0.0}; j.m_estado = "indo"` e passar alguns `j.passo(0.02)`.
- **Tempo (rodada dele)**: base, `j.relogio = 11.99; j.passo(0.02)` -> evento "tempo", `resultado_rod[0] == "dele"`, `fase "intervalo"`.
- **Intervalo (RESPIRA, 2/3, faixa no pé)**: o mesmo do tempo ou da finalização; `rodada == 2`, `faixa.y == 0`.
- **Faixa estreita (nível 5)**: abrir com `indice_escada = 5` (`faixa.h == 0,30`) e base com `P = 2`.
- **Prêmio**: `j.vitorias = 2; j.melhor_rod = [3, 3, 0]; j.resultado_rod = ["sua", "sua", ""]; j.fase = "fim"` e `GameState.treino_concluir()`. Variações: virada (`vitorias 2, derrotas 1, melhor_rod [3,1,3]`), zero (`melhor_rod [0,0,0]`, `derrotas 2`), `sair` (concluir antes do fim), `aquecido_ja` (`convite.warm = true` antes).

## Fim ou SAIR
`treino_concluir()` (idempotente) aplica o treino e o AQUECIDO, soma +1 em `permanent.minigames_played.pegada`, salva e devolve:
`{kind "pegada", pontos, meta (2), vitorias, derrotas, resultado_rod [3], subidas, raspadas, finalizacoes, nota (0,25..1), venceu (vitorias >= 2), saiu, treino, atributos {id: n}, fama 0, aquecido (novo), aquecido_ja, sem_luta}`.
- Título: `pegada_reward_title_meta` (venceu), `pegada_reward_title_zero` (`pontos == 0`), senão `pegada_reward_title`. Linha: `pegada_result_line` (`{v}` = vitorias, `{d}` = derrotas, `{f}` = finalizacoes, `{r}` = raspadas). O nome `pegada_name` aparece uma vez, como subtítulo.
- Atributos: `spar_reward_attr`. AQUECIDO: `aquecido` -> `spar_warm_gain`; `sem_luta` -> `spar_warm_none`; `aquecido_ja` -> `warm_kept`.
- Pontos = soma, por rodada, da maior posição alcançada (finalizou = 3). Nota = 0,25 + 0,75 x min(1, pontos / 6). Treino = 20 s x (produção + 3 x por clique) x nota, pela divisão do aparelho da arte. META = vencer a melhor de 3 (pode haver nota 1 sem META se perder 1 a 2 com muitos pontos). O AQUECIDO é o mesmo `bool` do Choque: não acumula, 1 por luta.
- `treino_voltar()` devolve a sala. SAIR leva os pontos feitos até ali (META já batida = AQUECIDO).

## Sorteio (só leitura para a UI)
`convite_vaga("pegada")` -> `"train"`. Quem não é do Jiu-jitsu sorteia exatamente como na main. O ritmo do convite não mudou.

## Save (continua v13, sem campo novo)
`career.training_invite.open|last` aceitam `"pegada"` (`open = "pegada"` sem Jiu-jitsu vira `""`); `permanent.minigames_played` aceita a chave `pegada`.

## Textos (ui_texts.json, já gravados)
`pegada_name`, `invite_pegada` (3), `pegada_tip`, `pegada_round` ({n}, {t}), `pegada_break`, `pegada_pos_0..2`, `pegada_passed`, `pegada_mounted`, `pegada_finish`, `pegada_swept` (3), `pegada_time`, `pegada_escape`, `pegada_osmar_finish`, `pegada_reward_title(_meta,_zero)`, `pegada_result_line`. Reaproveitadas: `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr`, `warm_kept`, `invite_go`, `mini_exit`, `mini_ready`, `mini_go`.
