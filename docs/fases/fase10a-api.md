# Fase 10a: chave mundial da noite, API para a UI

Programador, 2026-12-09. Design: `fase10a-design.md`; textos: `fase10a-textos.md`. Código: `scripts/estado/chave_mundial.gd` (`_mundo`), repasses no fim do `game_state.gd`;
a noite em si (IR, aproximação, prévia, LUTAR) é a da briga de beco (`briga_beco.gd`), com `night == "world"`. Dados: `data/ronda.json -> nights.world` (agora no `night_order`).
Tudo é lógica: nenhuma tela foi mexida.

## Regras de quem não tem a chave
Nada muda: nem capuz, nem relógio, nem quadro. O cartão da chave só entra no Esconderijo depois que o Ringue abriu (ou a chave abriu).

## Capuz no complexo e no templo
- `capuz_visivel()` / `capuz_info()` voltam a valer em `local_id` `elite` e `temple` **só** quando `chave_mundial_tem_noite()` (aberta + degrau ou desafio pendente).
  O relógio `capuz.hood_s` só anda lá nessas condições. `capuz_info().hideout` é true: o clique abre o Esconderijo em **modo chave**.
- Pontos do prego: `elite_hood_spot` e `temple_hood_spot` (já juntados a `hood.spot_by_location`; sem o ponto no manifest, `spot` = []).
- No complexo/templo `ronda_ir()` (SUSTO), `ronda_ir("alley", ...)` e `ronda_ir("ringue", ...)` continuam recusados.

## Getters (GameState)
| Função | Devolve |
|---|---|
| `chave_mundial_aberta()` | destravada (3 travas), em qualquer lugar |
| `chave_mundial_falta()` | `""` (aberta e no lugar) \| `world_belts_min` \| `ringue_won` \| `legend_min` \| `city` (aberta, fora do complexo/templo) \| `unavailable` |
| `chave_mundial_falta_texto()` | texto pronto (`world_lock_belt`, `world_lock_ringue`, `world_lock_legend`, `world_city_only`) |
| `chave_mundial_tem_noite()` | aberta + no complexo/templo + algo a fazer |
| `chave_mundial_degrau()` / `chave_mundial_visivel()` | 1..3 / o cartão entra no quadro |
| `chave_mundial_alvo(id)` | o vilão com as pistas aplicadas (o que a luta usa) |
| `pistas(id)` | 0..2 |
| `dossie_mundo()` | 3 fichas (Magno, Nonato, "???"): campos do Dossiê do Ringue + `clues`, `clues_max`, `clue_label`, `clue_line` (só vencido), `comic_page`; a "???" traz `ally_clue` e `missing_text` |
| `album()` | páginas na ordem: `{id, fighter, locked:true, title:"???"}` ou `{id, fighter, locked:false, rare, image, title, artist, caption}` (`image` já é a rara com o desafio) |
| `album_capa()` | `{id, image, title}` com a chave aberta, senão `{}` |
| `capivarao_info()` | `{name, bust, line_id, line}` (a fala devida agora) |
| `capivarao_fala_pendente()` | id devido: `unlock`, `first` (só no modo chave), `win_1`, `win_2`, `clue_<vilão>` (pista de onde), `boss_clue`; `""` = nada |
| `capivarao_fala_texto(id)` | texto de qualquer id (também `empty`, `loss`, `album`) |
| `capivarao_fala_dita(id)` | a UI mostrou: grava em `permanent.black_cat.world_seen` e salva. `"album"` marca as páginas atuais |
| `capivarao_fala_album()` | `{id:"album", text}` se há página nova desde a última vez; senão `{}` |

## Esconderijo
`esconderijo()` ganha `world` = `{visible, open, mode, locked, missing, missing_text, step, key[], dossier[], album[], cover, ally, closed}`.
`board`: no **modo chave** só tem os cartões da chave e o resto da cidade vem com `city_only: true` e `city_text` (chave `world_city_card`, padrão "SÓ NA CIDADE"; **sem IR**).
Fora do complexo/templo o cartão da chave vai no fim do quadro, trancado (`missing` = `city` ou a trava).
Cartão da chave: `night "world"`, `world true`, `fighter`, `step`, `steps_text`, `key[]`, `clues`, `clues_max`, `locked`, `missing`, `missing_text`, `challenge_only` (cartão DESAFIO).

## A noite
`ronda_ir("world", "night_w1" | "night_w2")` -> mesmas fases da briga (`briga_estado()`, `briga_previa()`, `briga_lutar(tática)`, `briga_resultado()`, `ronda_concluir()`/SAIR, `ronda_voltar()`).
- `ronda_ativa` e `night` = `"world"`; `kind` = `world_fight`. A UI que testa `night in ["alley","ringue"]` precisa incluir `"world"`.
- Extras no IR, na prévia e na luta: `world`, `fighter`, `step`, `steps_text`, `entrance_banner`, `entrance_s`, `opp_win_line`, `opp_lose_line`, `arena` (`arena_noite_mundial`),
  `arena_name`/`arena_sub` (chaves `arena_noite_mundial_name`/`_sub`), `moment` ({id, sheet_s} do Magno; {id, max_s, short_s} do Nonato), `signal` (textos já traduzidos: `block_text`/`tell_s`, `guard_text`/`guard_open_text`), `clues`, `clues_max`.
- Prévia ganha `clues`, `clues_max` e, com pista, `clue_line` ("PISTA DO CAPIVARÃO: n/2") e `clue_effect_line` (`<id>_clue_effect`). A conta já usa a passiva afrouxada (honesta).
- `info.art` = `{opponent, vulto, arena, portrait, silhouette, entrance, ...}` (arte da noite do vilão; sem transformação).
- Prêmio (`night_prize`): campos da briga + `fighter`, `step`, `step_won`, `key_advanced`, `steps_text`, `clue_new` (0/1), `clues`, `clues_max`, `clue_new_line`, `clue_line` (a pista nova em texto),
  `comic_page_new` (id na 1ª vitória), `comic_rare_new` (id quando o desafio cumpre), `opp_balloon`, `ally_id` e `ally_line` (a fala do Capivarão da hora: `loss` na derrota; na vitória a devida).
  Título/linha/sub: `world_win_title`, `world_win_line` (`_final` no último vilão), `world_lose_sub`.
- Estilos: `world_cartola` (faixa) e `world_1961` (calção), opções novas no `disciples.json`; `estilo_liberado(id)` as conhece.
- Derrota: `clues + 1` (até 2) só para vilão não vencido. Vitória não mexe nas pistas (o desafio usa as que ele tinha).

## Marco e gatilho (fala do Osmar `cl_ginasio_rua9`)
Quando a chave abre (3 travas, em qualquer lugar; checado todo quadro em `atualizar_visivel`, só com sala livre) o jogo grava o marco `world_key_opened` e dispara o gatilho `world_key_opened`, uma vez.

## Chaves de texto buscadas direto pela UI (pelo id)
`capi_name` (nome no busto), `comic_album_title` (título do álbum), `comic_rare_label` (selo da versão rara), `comic_locked` ("???" da moldura vazia; já vem em `title` das páginas trancadas),
`world_city_card` (**não existe ainda**; padrão "SÓ NA CIDADE" dos cartões cinza), `arena_noite_mundial_name` / `arena_noite_mundial_sub` (**não existem ainda**; textos vazios sem elas).
O Roteirista deve acrescentar as 3 que faltam.

## Save (continua v13, só opcionais)
`permanent.black_cat.world` = `{night_w1: {won, lost, first_win_campaign, challenge, clues}, night_w2: {...}}` e `permanent.black_cat.world_seen` = ids de fala vistos
(`unlock`, `first`, `win_1`, `win_2`, `boss_clue`, `clue_<vilão>`, `album:<página>`). Validação: `clues` cortado em 0..2; w2 vencido sem w1 conserta w1; id desconhecido removido;
vencido sem as travas é mantido com aviso; `world_seen` sem lixo nem repetidos. Degrau, páginas e estilos são derivados.

## Testes
`tests/test_fase10a.gd`. **Aviso:** `tests/data/fase10a_casos.json` foi gerado com a semente do Python (`random`), que não é a do Godot: a luta exata (win/ko/t_ko/pct) não se repete.
O teste confere (a) a passiva com pistas, campo a campo, nos 378 casos; (b) a chance de 200 sementes de cada caso a no máximo 15 pontos do simulador, média <= 0,04; (c) a prévia contra 1.000 lutas reais (T12).

## Para o UI/UX: animações e pontos (a lógica não toca em sprite)
- **Nonato:** trocar o idle por `night_w2_glow` enquanto a guarda de 2 rounds vale e tocar `glow_off` quando ela abre. A tela já tem o que precisa: `info.opp_passive.guard_until` (segundos),
  o evento `guard` (acerto na guarda; sinal `signal.guard_text`) e `signal.guard_open_text` na abertura. Não é função da lógica.
- **Magno:** tocar `night_w1_warn` 1 s antes de cada SUMIU!: `info.signal.tell_s` (1,0) e o evento `opp_block` (o instante do acerto que a trava segurou; o aviso é `t - tell_s`).
- **Pontos do capuz** (`fase10a_pecas.json -> _layout`): `elite_hood_spot` (520,68) e `temple_hood_spot` (477,66) precisam entrar no manifest para `capuz_info().spot` deixar de ser `[]`.
- **Registros de arte** (`tools/art/fase10a_viloes.json`, `fase10a_pecas.json`) ainda não estão no manifest: `arte(id)` devolve `entrance` vazio e ids por convenção (`portrait_<id>`) até lá.

## Correções do QA e do B3 (lógica)
- **B2:** a prévia de passiva só de guarda (sem travas) usa `opp_passive_<id>_jeito` quando existe: Nonato mostra "ATRAPALHA: TODOS NOS 2 PRIMEIROS ROUNDS". Passivas com travas e a Blindado não mudam.
- **B5:** com o marco `world_key_opened` gravado e a fala `cl_ginasio_rua9` ainda fora de `lines_seen`, o gatilho é reenviado a cada ~60 quadros (nunca 2 na fila) até a fala tocar. A fala não se perde mais se a vaga estava ocupada.
- **B3 (lógica):** `fighters[i].clue.agility_cut` (Magno 0,2): `chave_mundial_alvo(id)` / `com_pistas` devolve agilidade x (1 - corte x pistas), mínimo 0. Vale para prévia, luta, motivo e risco (todos usam `alvo`).
- **Para o UI/UX (lençol e lista de sumiços):** não há getter novo: os momentos saem da luta já devolvida por `briga_lutar` (`info.events`: ataques dele, `dodge` do jogador, `opp_block`) e de `info.signal` (`tell_s`, `opening_trick`, `trick_every`, `dodge_is_vanish`) e `info.moment` (`when`, `sheet_s`, `sheet_s_short`). Se faltar algo, peça um getter.
