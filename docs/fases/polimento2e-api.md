# Polimento 2e: API do Na Medida (Programador -> UI/UX)

Tudo em `GameState.x()`. Vale tudo da 7a2/P2c/P2d (balão, `convite_ir`, `treino_jogo`, `treino_concluir`, `treino_voltar`). Muda o que vem depois do IR quando o tipo é `"medida"`.
Design: `polimento2e-design.md`; textos: `polimento2e-textos.md`; lógica: `scripts/minigame_medida.gd` (`MedidaLogica`).

## Convite
- `convite_visivel()` / `convite_mudou(tipo)` / `convite_info().kind` agora podem ser `"spar"` | `"pads"` | `"medida"` | `"demo"`. `"medida"` só aparece para **Boxe**.
- Texto do balão: lista `invite_medida` (por `open_since % n`, como as outras). Botão `invite_go`. Ícone `icon_medida_16`.
- `convite_ir()` com `medida` -> `{kind "medida", art "boxing", level (0-5), variant "medida", countdown_s 2, rounds 3, round_s 10, duration_s 30, goal 58, first_time (1ª partida da vida), rumor_text "", rumor_crowd false}`.
- Estado: `treino_fora == "medida"` durante a partida. `fluxo.gd` precisa abrir `ui/tela_medida.gd` para esse tipo (TODO do UI/UX).

## Durante a partida: `treino_jogo()` devolve `MedidaLogica`
Quem faz o tempo passar é o tick do GameState (a UI NÃO chama `passo`).
### Entrada: `bater()` (sem argumento)
- Botão esquerdo apertado em **qualquer lugar** da área de jogo (menos o SAIR): `bater()`. A tela não mede nada de lugar; o resultado só depende de onde está o ponteiro.
- Devolve o evento: `""` ignorado (contagem, intervalo, fim, na pausa do golpe, na queda do DIRETO; clique duplo não pune), `"verde"`, `"carregou"` (o verde que enche a 3ª marca), `"direto"`, `"jab"` (amarelo), `"bloqueio"` (vermelho), `"fintou"` (clicou no verde piscando; vale como vermelho).
- `sair()` = botão SAIR (vale também na contagem).

### `estado()`
`{fase "contagem"|"jogando"|"intervalo"|"fim", troca (1..3), trocas (3), relogio, restante (s da troca), intervalo (s que faltam), contagem, ponteiro (0..1), dir (+1/-1),
momento "brecha"|"pausa"|"finta"|"queda", brecha {c, w, amarelo} (verde = c +- w/2; amarelo = c +- amarelo), piscando (verde da finta piscando),
marcas (0..3), marcas_max (3), carregado (3 marcas: o próximo verde é o DIRETO), pontos, meta (58), por_troca [3], verdes, jabs, bloqueios, perdidos (pontos tirados pelo vermelho),
diretos, fintas, caiu_finta, nivel, primeira_vez, aula (a 1ª brecha da partida está à vista), ultimo_golpe {zona "verde"|"amarelo"|"vermelho"|"direto", strike (id de moves.json), pts, c}}`.
- Barra: `brecha.c` e `brecha.w` em 0..1 da largura da barra. Na contagem e no intervalo o ponteiro está parado em 0 e a brecha já está à vista, parada (a cena ensina antes do texto).
- `ultimo_golpe` vale depois de qualquer clique que contou: verde `pts` 2 (`strike` `body_shot` se `c < 0,5`, senão `hook`), DIRETO `pts` 8 (`heavy`), jab `pts` 1, vermelho/finta `pts` **-1** (ou 0 se não havia ponto: piso) com `strike` `jab` (sem quadro de impacto, o parceiro bloqueia e devolve).
- O `-1` só se mostra se `ultimo_golpe.pts < 0` (com 0 pontos o rótulo `medida_block` / `medida_feinted` aparece sem número). O valor nunca vem do texto: é `ultimo_golpe.pts`.

### `pegar_eventos()` (esvazia)
`"brecha"` (saiu brecha nova: ver `estado().brecha`), `"verde"` (rótulo `medida_hit_body`/`medida_hit_head` por `ultimo_golpe.c`), `"carregou"` (selo `medida_charged`), `"direto"` (letreiro `medida_direto`, queda de 1,5 s, contagem do Osmar `medida_count_osmar[0..2]` em 0,0 / 0,5 / 1,0 s), `"jab"` (`medida_jab`), `"bloqueio"` (`medida_block` + `medida_penalty` com `{n}` = `-ultimo_golpe.pts` se > 0), `"fintou"` (`medida_feinted` + `medida_penalty`), `"finta"` (o verde começou a piscar: `medida_feint`; piscar ~0,09 s), `"reaparece"` (o verde voltou, em outro lugar), `"fim_troca"`, `"fim"`.
Fila de textos da P2d: golpe novo apaga os flutuantes do anterior; o letreiro e os balões do DIRETO somem quando a brecha seguinte sai (`"brecha"`).

### Tempo (para a tela e o verificador)
Contagem 2 s (só antes da 1ª) -> troca 1 (10 s) -> intervalo 1,5 s ("RESPIRA", `medida_break`) -> troca 2 -> intervalo -> troca 3 -> fim. Partida = 35 s. Marcas do DIRETO passam de uma troca para a outra.
Pausa sem poder bater: verde 0,30 s, jab 0,30 s, vermelho/finta **0,60 s** (lutador bufando), DIRETO 1,50 s (parceiro sentado, Osmar contando).

## Como forçar estados (verificador `tools/ui/audit/estados_p2e.gd`)
O jogo é um objeto simples: dá para mexer nos campos públicos, e o tick de `GameState` só soma tempo. Receita: abrir com `GameState._treino.convite_ir()` (ou
`convite["open"] = "medida"` + `convite_ir()`), pegar `j = GameState.treino_jogo()` e:
- **Contagem / aula parada**: nada a fazer (fase `contagem`, `aula` true).
- **Primeira / ponteiro chegando na aula**: `j.passo(2.0 + 0.40)` (nível qualquer; 1ª partida = `info.first_time`).
- **Ponteiro em lugar certo**: `j.p = 0.55` (e `j.dir = 1`); a brecha: `j.b["c"] = 0.22; j.b["w"] = 0.20` (verde perto da borda), `0.78` (outra borda), `j.b["w"] = 0.079` (verde estreito; nível 5, troca 3: use `j.nivel`/`j.troca` já ajustados ou só escreva `b.w`).
- **Acerto no corpo / no rosto / jab / bloqueio**: ponha `j.p` no verde, no amarelo (`|p - c|` entre `w/2` e `amarelo`) ou no vermelho e chame `j.bater()`. Corpo = `b.c < 0,5`; rosto = `b.c >= 0,5`.
- **Bloqueio com número**: antes de bater no vermelho faça `j.pontos = 20`. Sem pontos o `-1` não aparece (piso).
- **Finta**: `j.b["finta"] = true` com `j.momento = "finta"; j.ate = j.t + 0.35` (piscando); para "caiu na finta" chame `j.bater()` nesse estado.
- **Carregado**: `j.marcas = 3`. **DIRETO**: `j.marcas = 3`, `j.p` no verde, `j.bater()` (queda 1,5 s).
- **Intervalo**: `j.passo(2.0 + 10.0)` (a troca 1 acaba aos 10 s depois da contagem) -> `fase "intervalo"`, `troca` 2.
- **Prêmio**: `j.pontos = 62; j.verdes = 19; j.passo(40)` ou `GameState.treino_concluir()` (SAIR); `venceu` com `pontos >= 58`. Estados: `aquecido` (padrão com META), `aquecido_ja` (faça `convite.warm = true` antes), zero (`pontos = 0`, 0 acertos), `sair` (concluir antes do fim).

## Fim ou SAIR
`treino_concluir()` (idempotente) aplica o treino e o AQUECIDO, soma +1 em `permanent.minigames_played.medida`, salva e devolve:
`{kind "medida", pontos, meta (58), verdes, jabs, bloqueios, perdidos, diretos, fintas, caiu_finta, por_troca [3], nota (0,25..1), venceu (pontos >= meta), saiu, treino, atributos {id: n}, fama 0, aquecido (novo), aquecido_ja, sem_luta}`.
- Título: `medida_reward_title_meta` (venceu), `medida_reward_title_zero` (`pontos == 0`), senão `medida_reward_title`. Linha: `medida_result_line` (`{n}` = pontos, `{v}` = verdes, `{d}` = diretos).
- Atributos: `spar_reward_attr`. AQUECIDO: `aquecido` -> `spar_warm_gain`; `sem_luta` -> `spar_warm_none`; `aquecido_ja` -> **`warm_kept`** (alias de `pads_warm_kept`, mesmo texto "AQUECIDO JÁ GUARDADO", ícone `icon_warm_16` apagado). O Choque também devolve `aquecido_ja` e a janela pode mostrar a mesma linha (D8).
- Treino = 20 s x (produção + 3 x por clique) x nota, pela divisão do aparelho da arte (Boxe = pera). META = pontos >= 58. O AQUECIDO é o mesmo `bool` do Choque: não acumula, 1 por luta.
- `treino_voltar()` devolve a sala. SAIR leva os pontos feitos até ali (META já batida = AQUECIDO).

## Sorteio (só leitura para a UI)
- `convite_vaga(id)` -> `"train"` (Choque, Aparador e Na Medida) ou o próprio id. Quem não é do Boxe sorteia exatamente como na main.
- O ritmo do convite (relógio) não mudou.

## Save (continua v13, sem campo novo)
`career.training_invite.open|last` aceitam `"medida"` (`open = "medida"` sem Boxe vira `""`); `permanent.minigames_played` aceita a chave `medida`.

## Textos (ui_texts.json)
`medida_name`, `invite_medida` (3), `medida_tip`, `medida_round` ({n}, {t}), `medida_break`, `medida_count` ({n}, {meta}), `medida_charged`, `medida_hit_body`, `medida_hit_head`, `medida_jab`,
`medida_block`, `medida_penalty` ("-{n}"), `medida_feint`, `medida_feinted`, `medida_direto`, `medida_count_osmar` (3, sequência), `medida_block_shout` (3, opcional),
`medida_reward_title(_meta,_zero)`, `medida_result_line`, `warm_kept` (alias). Reaproveitadas: `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr`, `mini_exit`, `mini_ready`, `mini_go`, `pads_gold_shout`.
