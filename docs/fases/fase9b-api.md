# Fase 9b: API para a tela (liga mundial, Bento, placa)

Lógica: `scripts/estado/liga_mundial.gd` (`GameState._mundial`), dados em `data/league_world.json`, textos em `ui_texts.json` / `dialogos.json`.
Teste: `tests/test_fase9b.gd` (casos exatos em `tests/data/fase9b_casos.json`; regerar com `-- gerar`). Save continua v13.
Arquivo `league_world.json` ausente = jogo da 9a (escada de 14).

## Escada e HUD
- A escada tem 18 adversários: índices 14 `opp_mun_1` (Cadeado), 15 `opp_mun_2` (Pião), 16 `opp_mun_3` (Maré), 17 `opp_mun_champ` (Bento). Todos `location: "elite"`, `league: "world"`, arena `arena_mundial` (`arena_da_luta`).
- Depois do Soberano o jogo já pede o complexo (`estado_escada() == "move"`). **"CAMPANHA COMPLETA" só vale depois do Bento** (`escada_completa()` cresceu).
- `GameState.liga_mundial_existe()`, `liga_mundial_aberta()`, `cinturao_mundial()`. Para o HUD: texto `league_world_next` ("PRÓXIMA LUTA MUNDIAL: {d} DIAS") no lugar de `league_national_next` quando `proximo_adversario().league == "world"`; nome da liga `league_world_name`; telão `screen_world_name`; arena `arena_mundial_name`.
- Janela de vitória do Soberano: o resumo ganha `world_invite: true` (textos `league_world_invite_title|line`, no lugar de `belt_national_soon`).

## Prévia (`previa()`)
- Contra os 3 mundiais: as chaves de sempre (`opp_passive_*`, `opp_passive_hits_text` = "ATRAPALHA: {jeito}") e o PLANO B da 9a2.
- Contra o Bento: `opp_passive_hits_text` = "ELE LÊ O SEU {JEITO}. GUARDA FECHADA NOS 2 PRIMEIROS ROUNDS" (sem arte: só a guarda, texto `opp_passive_guard_hits`), `opp_read` (tipo lido, "" sem arte), `legend_sign` (placa), `coach_line` e `james_line` (id da fala ou "").
- Falas da prévia: ao mostrar a prévia do Bento chame **`GameState.previa_bento_vista()`**: grava os marcos (`world_champ_seen`, `james_world_said`: saem 1 vez) e devolve `{coach_line, coach_fala {id, speaker, text}, james_line, james_fala}`. `lutar()` também grava, por segurança.

## Placa DIAS SEM CAIR
- `GameState.placa_dias()`: -1 = nunca derrubado; senão os dias (já com o teto 99.999).
- `GameState.placa_info()` -> `{days, legend, full_entrance, text}`: `days` é o número a mostrar (14.976 quando `legend`), `text` já pronto ("ESTÁ HÁ 1.204 DIAS SEM CAIR", `legend_sign_one` com 1, `0 DIAS SEM CAIR` com 0). `full_entrance` = entrada completa (enquanto a escola nunca o derrubou).
- Save: `permanent.world_champ_sign {campaign, day, banked}` (opcional). Gravado na vitória sobre o Bento; `banked` soma no fim de toda carreira.

## `lutar()` / `luta_atual()` contra o Bento (só apresentação; não muda o resultado nem `screen_seconds`)
- `opp_passive`: ganha `legend: true` e `read_kind` (= `block_kind`, o jeito lido que a trava segurou; sinais por tipo de sempre).
- `intro_line` (texto `entry` ou `entry_again`), `intro_again` (bool).
- `legend_moment {id, full, frames [ids], frame_s, sign_s, walk_s, stool_s, total_s (11 cheio / 6,5 curto), max_s, zero_s, sign_days, sign_legend, sign_text}`. Pulável; relógio parado como a apresentação do James (`_pre`).
- `loss_pose` ("knee_rope"), `wins_line`, `loses_line`, `legend_zero` (true quando o jogador venceu: o telão zera a placa em `zero_s` antes do cinturão; `sign_zero_text`), `hermes_line` / `hermes_fala` (só na derrota do jogador; balão no canto, corta se apertar).
- Todos os mundiais: `screen_marks` (telão ao vivo) como na liga nacional.

## Vitória (`concluir_luta()` -> resumo)
- Bento: `world_belt: true`, `first_world_belt` (1ª da linhagem), `world_belt_again` (textos `belt_world_again`), `legend_zero: true`, `legend_sign_text` ("0 DIAS SEM CAIR").
- Textos: `belt_world_title|line|unlock|soon|label|again`, derrota para o Bento `belt_world_lost`. (O texto de unlock do Roteirista é "VOCÊ ESTÁ NO TOPO DA LIGA"; o design citava "TEMPLO NA MONTANHA LIBERADO": decisão do Produtor.)
- `summary.belts` do fim de carreira conta 4; `escola.roster[].world_belt`; `permanent.world_belts`, `first_world_belt_campaign`.

## Marcos e falas do Osmar
- `world_league_opened` (1ª chegada ao complexo com a liga; balão `cl_liga_mundial` depois da fala `cl_primeiro_complexo`; save parado no complexo também), `world_belt_first` (`lg_osmar_vitoria`), `world_champ_seen` (`lg_osmar_previa`), `james_world_said` (`lg_james_previa`, só com o respeito do James). `lg_hermes` (falante `hermes`, voz do Osmar).

## Arte (ids previstos)
`arena_mundial` (estádio, telão MUNDOVISÃO), ícones `adv_padlock`, `adv_spin`, `adv_tide`, `adv_legend_read`, quadros `montage_stairs|sacks|eggs`, pose `knee_rope`.
