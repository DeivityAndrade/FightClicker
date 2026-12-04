# Fase 8b4: API do campeão do Ringue para a tela (Programador -> UI/UX)

Tudo em `GameState.x()`. Vale tudo da `fase8b3-api.md`; o campeão é o 3º lutador do Ringue (`opp_ringue_campeao`, `hidden` agora false):
mesma noite, mesmos sinais e funções (`ronda_ir("ringue", id)`, `briga_previa()`, `briga_lutar()`...).

## Chave e quadro
- `ringue_degrau()` vai até **4** (4 = chave fechada, os 3 vencidos). `steps_text` nunca passa de "DEGRAU 3 DE 3".
- Com os 3 vencidos o **cartão principal do Ringue some** do quadro; ficam só os cartões `challenge_only` dos que faltam desafio.
  `esconderijo().ringue.closed` = true nessa situação. Com o Lobo e o Vampiro vencidos, o cartão do campeão aparece (`hidden` false, `name` = "O HOMEM DA VISEIRA"
  até vencer, depois "DERMEVAL NOGUEIRA"; `portrait` = `portrait_opp_ringue_campeao_silhouette` antes, `portrait_opp_ringue_campeao` depois).
- `chave()`/`ringue.key`: o 3º item agora tem `state` "won"|"current"|"next" (nunca "hidden" com os dados da 8b4), `portrait`, `silhouette` preenchidos.
  Manifest `ringue_lua.steps[2]` já aponta para os retratos novos; fita `ui_ringue_slot_champ` no lugar de `ui_ringue_slot_won` no degrau 3 vencido
  (ver `champion_art` do manifest).
- `dossie_ringue()[2]` = ficha do campeão (como as outras, com `press_title`; vazio até vencer). `esconderijo().ringue.james_clipping` = `{headline, source}`
  ou `{}`: 1 recorte a mais no bloco RINGUE DA LUA (só depois da fala do James).

## Noite do campeão
- `ronda_ir("ringue", "opp_ringue_campeao")`: info igual à dos outros com `blackout: {after_round 1, dark_s 1.2, chains true, closer true}` (só informação; a prévia não traz).
  `entrance_banner` (2 linhas), `transform_line` = o balão de entrada dele ("hoje o expediente\né mais longo."; não há transformação, só o balão), `spot` "telhado_corrente".
- `briga_lutar(tatica)`: `info.blackout` = `{after_round, dark_s, chains, closer, t}` (t = 5,33 s) **só se a luta passa de t**; senão `{}`.
  Na virada: luz apaga `dark_s`, correntes com gancho descem (`chains`), ele volta mais perto (`closer`, fica assim até o fim). Som `chain_creak`. Só visual.
- Passiva `adv_acougueiro` (CÂMARA FRIA): `opp_passive_*` na prévia e `opp_passive` na luta como o Blindado (guarda no 1º round) + `block_kind`/`block_text` pelas travas.
  Motivo da derrota: `opp_note` {id "adv_acougueiro", n = % da vida que a guarda segurou}.
- `previa().challenge.line_by_tactic[t]` = `ringue_ch_come_back` ("VOLTE MAIS FORTE") nos cartões do Ringue quando o desafio dá 0 de 200; `by_tactic[t]` continua o número (0).

## Prêmio (`night_prize` de `briga_lutar` e `briga_resultado()`), só no campeão
`champion` true, `trophy_new` ("" | "normal" | "rare"), `trophy_line`, `trophy_rare_line`, `press_title_new` (bool), `press_title`, `press_title_line`,
`hood_new` (true só na vitória que cumpre o desafio pela 1ª vez) com `hood_line` ("CAPUZ NOVO: CAPUZ DE VISEIRA EMBAÇADA"), `menu_mark_new`/`menu_mark_text`
(FECHOU O AÇOUGUE DA LUA, só aviso). Além dos campos de sempre (`dossier_new`, `challenge_done`, `step_won` 3, `key_advanced`...).
Prateleira: `esconderijo().trophies` agora tem o lugar **1** do Ringue (`state` "empty"|"normal"|"rare", `sprite` = `trophy_ringue_gancho` / `trophy_ringue_corrente`, `name`).
Marco do menu: `parede_menu()`/`parede_camadas()` ganha `ringue` (requisito `black_cat_ringue_won`: `permanent.black_cat.ringue.opp_ringue_campeao.won >= 1`).

## Capuz de viseira (liga/desliga na personalização)
- `capuz_viseira_opcao() -> Dictionary`: `{}` sem o prêmio (desafio do campeão não cumprido); senão
  `{label "CAPUZ", variant ("capuz_viseira" | ""), options [{id "capuz_viseira", text "VISEIRA", selected}, {id "", text "COMUM", selected}]}`.
- `capuz_viseira_ligado() -> bool`; `definir_capuz_viseira(ligado: bool) -> bool` (false = sem o prêmio; grava `permanent.black_cat.hood_viseira` e salva).
  Padrão: **ligado** ao ganhar (campo ausente = ligado).
- `capuz_info().variant` ("" | "capuz_viseira"): o capuz no prego. Para o vulto (aproximação, luta, prêmio, retrato): quando `capuz_viseira_ligado()`, usar
  `layers.head_viseira[corte]` no lugar de `layers.head[corte]` e `portrait_vulto_viseira` (manifest `ringue_lua.champion_art.hood_variant`). Só visual.

## Osmar e James
- Osmar 7 (1ª vitória) e 8 (desafio): `lenda_fala_pendente()` devolve 7 ou 8 (o 8 só depois do 7 dito); `lenda_fala_texto(n)` = `cl_lenda_n`; `lenda_fala_dita(n)` aceita 1..8.
  Mesmo canal sem sorteio (4 s). Se uma subida de nível ocupa o lugar, a do Ringue espera o próximo retorno à sala.
- James: `lutar()` contra o James nacional traz 1 item a mais no fim de `intro_falas` ({id "rival_jr_ringue", speaker "rival", text}) e o id em `intro_lines`
  (1 vez na linhagem; só com o campeão vencido e o respeito). `james_ringue_pendente()` (puro) e `james_ringue_recorte()` ({headline, source} | {}).

## Save (v13, só opcionais)
`permanent.black_cat.ringue.opp_ringue_campeao` {won, lost, first_win_campaign, challenge}; `james_ringue_said` (bool); `hood_viseira` (bool); `legend_line_due` 1..8; `legend_lines_said` 1..8.
