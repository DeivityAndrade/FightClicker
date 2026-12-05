# Polimento 2d: API do Aparador e das vagas do sorteio (Programador -> UI/UX)

Tudo em `GameState.x()`. Vale tudo da 7a2/P2c (balão, `convite_ir`, `treino_jogo`, `treino_concluir`, `treino_voltar`). Muda o que vem
depois do IR quando o tipo é `"pads"`. Design: `polimento2d-design.md`; textos: `polimento2d-textos.md`; lógica: `scripts/minigame_aparador.gd` (`AparadorLogica`).

## Convite
- `convite_visivel()` / `convite_mudou(tipo)` / `convite_info().kind` agora podem ser `"spar"` | `"pads"` | `"demo"`. `"pads"` só aparece para **Muay Thai**.
- Texto do balão: lista `invite_pads` (por `open_since % n`, como as outras). Botão `invite_go`. Ícone `icon_aparador_16`.
- `convite_ir()` com `pads` -> `{kind "pads", art, level (0-5), variant "pads", countdown_s 2, duration_s 30, goal 55, first_time (1ª partida da vida, 25% mais lenta),
  targets [{id, strike, radius_px}] (ordem fixa: high, mid, chest, low), rumor_text "", rumor_crowd false}`.
- Estado: `treino_fora == "pads"` durante a partida. `fluxo.gd` precisa abrir `ui/tela_aparador.gd` para esse tipo (TODO do UI/UX).

## Durante a partida: `treino_jogo()` devolve `AparadorLogica`
Quem faz o tempo passar é o tick do GameState (a UI NÃO chama `passo`).
### Como a tela informa o clique (única entrada, `bater`)
1. O centro de cada aparador vem do manifest (`minigame_layout.pads.targets.<id>`), o raio de `info.targets[].radius_px` (ou `pads.targets[].radius_px`), em px da tela 640x360.
2. Só o aparador **levantado** conta: `estado().alvo` é o id dele (`""` = nenhum levantado; então nem chame, ou chame: é ignorado).
3. No botão esquerdo apertado, a tela mede a distância do clique ao centro do aparador levantado:
   - dentro do raio -> `bater(estado().alvo)`;
   - fora -> `bater("")`.
   (Clicar dentro de um aparador que NÃO está levantado também é "fora": `bater("")`. Não mande o id dele: um id diferente do levantado já vale como fora.)
4. `bater()` devolve o evento: `""` ignorado (sem aparador levantado, na contagem ou no fim; clique duplo depois de acerto não pune), `"fora"`, `"acerto"`, `"ouro"` ou `"rodado"`.
- `sair()` = botão SAIR (vale também na contagem).

### `estado()`
`{fase "contagem"|"jogando"|"fim", contagem, tempo, restante, momento "espera"|"alvo", alvo (id levantado ou ""), ouro (o levantado é de ouro), alvo_frac (1 -> 0, anel que encolhe),
combo (sequência), tier (0..2: muda de cor em 5 e 10), marcas (canelas 0..2), marcas_max (3), pontos, meta (55), acertos, foras, perdidos, ouros, rodados, melhor, nivel,
aula (o 1º aparador da partida está levantado: pulsa), primeira_vez, ultimo_golpe {target, strike, pts, gold, rodado, fora}}`.
`ultimo_golpe` vale depois de qualquer clique que contou: no acerto, `pts` é o total do "+N" (já com sequência, ouro e rodado) e `strike` o golpe (`jab`, `elbow`, `knee`, `low_kick`;
no rodado a tela solta o `spin_kick`); no fora, `fora` true, `pts` 0 e `strike` é o do aparador que estava levantado (golpe de raspão).

### `pegar_eventos()` (esvazia)
`"sobe"` (um aparador subiu: ver `estado().alvo`), `"acerto"`, `"ouro"` (acerto num de ouro: balão `pads_gold_shout`, rótulo `pads_gold_label`), `"rodado"` (CHUTE RODADO: letreiro `pads_spin`, balão `pads_spin_shout`; se
o aparador era de ouro o evento continua `"rodado"` e `ultimo_golpe.gold` é true), `"fora"` (rótulo da lista `pads_miss`, índice = `foras % n`; balão raro `pads_miss_shout`), `"passou"` (baixou sem ninguém acertar: **nenhum texto**), `"fim"`.
Rótulo do golpe do acerto: `pads_hit_high|mid|chest|low` pelo `ultimo_golpe.target`. Listas escolhem por índice determinístico, nunca pelo `_rng_fala`.

### Regras que a tela vê
- Fora: 0 ponto, zera sequência e canelas, o aparador cai e o próximo só sobe 0,70 s depois. Aparador que baixa: zera a sequência. Aparador levantado quando o tempo acaba não conta.
- Selo da sequência: `pads_combo` ({n} = `combo`); trocar para `pads_combo_5` / `pads_combo_10` conforme `tier` 1 / 2 é opcional. Contador: `pads_count` ({n} = pontos, {meta}).
  Selo das canelas ○○○: `marcas` de `marcas_max`.

## Fim ou SAIR
`treino_concluir()` (idempotente) aplica o treino e o AQUECIDO, soma +1 em `permanent.minigames_played.pads`, salva e devolve:
`{kind "pads", pontos, meta, acertos, foras, perdidos, ouros, rodados, melhor, nota (0,25..1), venceu (pontos >= meta), saiu, treino, atributos {id: n}, fama 0, aquecido (novo), aquecido_ja, sem_luta}`.
- Título: `pads_reward_title_meta` (venceu), `pads_reward_title_zero` (`acertos == 0`), senão `pads_reward_title`. Linha: `pads_result_line` ({n} = pontos, {a} = acertos).
- Atributos: `spar_reward_attr`. AQUECIDO: `aquecido` -> `spar_warm_gain`; `sem_luta` -> `spar_warm_none`; `aquecido_ja` -> **`pads_warm_kept`** ("AQUECIDO JÁ GUARDADO", ícone `icon_warm_16` apagado).
  O Choque também devolve `aquecido_ja`, e hoje não mostra a linha; se quiser mostrar no Choque, use a mesma chave `pads_warm_kept` (não criei `warm_kept` para não mexer no Choque).
- Treino = 20 s x (produção + 3 x por clique) x nota, pela divisão do aparelho da arte (kick_bag). META = pontos >= 55. O AQUECIDO é o mesmo `bool` do Choque: não acumula, 1 por luta.
- `treino_voltar()` devolve a sala. SAIR leva os pontos feitos até ali (META já batida = AQUECIDO).

## Sorteio com vagas (só leitura para a UI)
- `convite_vaga(id)` -> `"train"` (Choque e Aparador) ou o próprio id. `convite_sortear(eleg, ultimo, seguidos, warm, u)` e `convite_semente` seguem como na P2c; `seguidos` agora conta a vaga.
- Quem não é do Muay Thai sorteia exatamente como na main. O ritmo do convite (relógio) não mudou.

## Save (continua v13, sem campo novo)
`career.training_invite.open|last` aceitam `"pads"` (`open = "pads"` sem Muay Thai vira `""`); `permanent.minigames_played` aceita a chave `pads`.

## Textos (ui_texts.json)
`pads_name`, `invite_pads` (3), `pads_tip`, `pads_count`, `pads_combo(_5,_10)`, `pads_hit_high|mid|chest|low`, `pads_spin`, `pads_spin_shout`, `pads_gold_label`, `pads_gold_shout`,
`pads_miss` (3), `pads_miss_shout` (3), `pads_reward_title(_meta,_zero)`, `pads_result_line`, `pads_warm_kept`. Reaproveitadas: `spar_warm_gain`, `spar_warm_none`, `spar_reward_attr`, `mini_exit`.
