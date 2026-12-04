# Fase 8b3: API do Ringue da Lua para a tela (Programador -> UI/UX)

Tudo em `GameState.x()`. A noite do Ringue reaproveita a da briga de beco: mesmos sinais (`briga_mudou(fase)`, `ronda_mudou`, `dossie_mudou`,
`lenda_mudou`) e mesmas funções de prévia/luta. A diferença é `night == "ringue"` e `ronda_ativa == "ringue"`.

## Destrave
- `ringue_aberto() -> bool`: as 3 travas (lenda 6, Apagão vencido, cinturão nacional na linhagem) e fora do complexo.
- `ringue_falta() -> String`: `""` | `"legend_level"` | `"boss_won"` | `"national_belts_min"` | `"elite"` (complexo) | `"unavailable"` (dados ruins).
- `ringue_falta_texto() -> String`: o texto da 1ª trava que falta (`ringue_lock_*`), ou `ringue_open` quando aberto.
- `ringue_degrau() -> int`: 1..3 (3 = o "???", não luta).
- `ringue_visivel() -> bool`: o cartão do Ringue entra no quadro (Apagão aberto, fora do complexo).

## Quadro e Dossiê
- `quadro_noite()` (e `esconderijo().board`): depois do cartão do bandido/chefe entra o do Ringue, `night: "ringue"`:
  `{night, ringue: true, fighter (id), step 1..3, steps_text "DEGRAU n DE 3", key: [{step, id, state "won"|"current"|"next"|"hidden", portrait, silhouette}],
  locked, missing_text, hidden (3º degrau), hidden_text, name ("???" ou anon "O HOMEM DO CRACHÁ"), nickname, profile, passive, challenge{type,text}, challenge_text,
  revenge, challenge_only, style, portrait, known}`. Trancado: `locked: true`, `name` = `node_sealed_name` ("???"), `missing_text` = a trava.
  Cartões DESAFIO dos já vencidos sem desafio entram depois (`challenge_only: true`, `night: "ringue"`).
- `esconderijo()` ganha `ringue: {visible, open, locked, missing, missing_text, step, key, dossier}`.
- `dossie_ringue() -> Array`: 3 fichas (mesmo formato do `dossie()` com `fighter` no lugar de `bandit`, mais `step`; a 3ª `hidden: true`, `missing_text` = "VENÇA {nome} PRIMEIRO").

## Ir, prévia, lutar
- `ronda_ir("ringue", id)`: igual à briga. Retorna info com `night "ringue"`, `kind "ringue_fight"`, `fighter`, `step`, `steps_text`, `entrance_banner` (2 linhas com `\n`),
  `entrance_s` 1.5, `transform_line`, `arena` ("arena_ringue"), `arena_name`, `occurrences`, `spot` (`telhado_caixa` | `telhado_antena`), `challenge`, `nickname`, `profile`.
- `briga_estado()`, `briga_previa()`, `briga_lutar(tática)`, `briga_resultado()`: os mesmos. A luta devolve `night "ringue"`, `fighter`, `arena`, `art`, `entrance_banner`,
  `entrance_s`, `transform_line`, `transform` (ver abaixo), `night_prize` com `win_title`/`line`/`sub` do Ringue (`ringue_win_title`, `ringue_win_line`, `ringue_lose_sub`).
- Prêmio: `fighter`, `step`, `step_won` (degrau vencido agora, 1 ou 2; 0 se não), `key_advanced`, `steps_text`, `opp_balloon` (a fala DELE quando você perde: `ringue_*_win`), `dossier_new`, `style_unlocked`, `style_text`, `challenge_done`, `level_up`, `legend_gain` (1 a 4).
  Vitória na 1ª vez: `title` = DEGRAU VENCIDO e `line` = `ringue_win_line`. Derrota: `sub` = `ringue_lose_sub`, `revenge` true. Vitória repetida (só para o desafio): título de sempre da briga.
- Falas dele (balões): `opp_win_line` e `opp_lose_line` vêm no info de `ronda_ir` e da luta (`transform_line` = balão da transformação, mostrado enquanto o `peak_frame` fica parado).
- A aproximação usa os ids `ringue_occ_*` (nome anônimo até vencer: `O HOMEM DO CRACHÁ` / `O HOMEM DE CAPA`); o letreiro de entrada tem 2 linhas separadas por `\n`.
- `ringue_arte(id) -> Dictionary`: `{opponent (by_data_id), arena, portrait, silhouette, entrance (id da folha), transform (id da folha),
  entrance_frame {w 128, h 136, pivot [64,130]}, hold_peak: true}`.
  Transformação (só visual): na entrada o lutador começa "humano" (`entrance`), vira na 2ª metade do `entrance_s`; a tela segura o `peak_frame` do
  `actions.transform` enquanto o balão `transform_line` fala (balão do adversário). Lê o manifest (`actions.entrance` / `actions.transform`, `peak_frame`).

## Osmar e a lenda 6
- `lenda_fala_pendente() -> int`: nível 1..6 com balão devido (0 = nenhum). Só vale com a sala livre (sem janela de prêmio). 
- `lenda_fala_texto(n) -> String` (balão `cl_lenda_n`, 4 s fixos) e `lenda_fala_dita(n)`: chame ao FECHAR o balão; grava `legend_lines_said` e zera a pendência.
  Não entra em `lines_seen`, não usa sorteio, não mexe na ociosidade.
- `lenda()` já traz nível 6; `max_level` passa a 6.
