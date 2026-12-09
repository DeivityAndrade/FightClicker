# Fase 9c1: API para a tela (Programador -> UI/UX)

Tudo em `GameState` (repasses de `scripts/estado/templo.gd`). Textos de rascunho em `data/ui_texts.json` e `data/dialogos.json`; o Roteirista refina em `fase9c1-textos.md`. Nenhuma função daqui muda número de jogo; tudo só existe depois do 1º cinturão mundial (exceto a dica, que vive na prévia do Bento).

## Mudança para o templo
- `mudanca()` (como no centro e no complexo): no complexo devolve o cartão do templo (`location "temple"`, `cost` 500000, `mult` 16, `title`, `effect_text`, `no_fights_text`, `arrived_text`, `hud_next_text`) e `state`: `"locked"` (sem cinturão mundial: **o botão não existe**), `"missing"` (sem $500.000), `"ready"`. No templo devolve `{}` e `estado_mudanca()` = `"none"`.
- `mudar()` leva ao templo. Sem cena. Depois: `local_mudou("temple")`, `permanente_mudou`, gatilho `temple_arrival` (fala do Osmar). `no_templo()`, `sufixo_aparelhos()` = `"_temple"`, `mult_local()` = 16 x (1 + bônus).
- HUD: o texto `hud_next_move_temple` vem em `mudanca().hud_next_text` (o `bloco_proxima` já mostra o cartão MUDAR quando `state` é `ready`/`missing`).
- Chegada: `chegada_do_templo()` -> `{first_lines (ids dos 3 balões da 1ª chegada, em ordem; a tela toca em sequência como o respeito do James: só o 1º sai pelo gatilho `temple_arrival`, os outros são `cl_primeiro_templo_2|3`, gatilho `temple_arrival_more` que o código nunca dispara), first_line, again_group, max_seconds (15), trigger}`. A fala sai pelo fluxo de falas de sempre. A vista por ~1,5 s antes do HUD voltar é da tela (não há estado de jogo para isso).

## Anúncio e aviso único
- Janela do cinturão mundial: `resumo` da vitória ganha, só na 1ª vez da linhagem, `temple_unlocked: true`, `temple_title` ("TEMPLO NA MONTANHA LIBERADO") e `temple_line`. Troque `belt_world_unlock` e `belt_world_soon` por esses dois. Nas vitórias seguintes as chaves não existem (continua `world_belt_again`).
- Save antigo: `aviso_templo()` -> `{title, line}` ou `{}` (sem efeito colateral; entrar na fila de pendências do `fluxo.gd`, nunca sobre luta, cena, fala, minigame ou Ronda). Ao fechar: `aviso_templo_visto()` (grava `temple_notice_seen` e salva).

## Gerador, reforços e 7ª melhoria (aba EQUIPE / aparelhos)
- `geradores_do_local()` no templo traz `temple_climbers` (id, nome, `base_cost` 200B, `draw_thresholds [1,5,12,25]`). Compra/custo/produção: `comprar_gerador`, `custo_gerador`, `producao_gerador`, `quantidade_gerador`, `pessoas_desenhadas` (os mesmos da Comissão).
- Reforços: `reforcos_do_gerador("temple_climbers")` (4) e `comprar_reforco(id)`.
- 7ª melhoria: `melhorias_do_aparelho(id)` devolve 7 no templo; `proxima_melhoria`/`comprar_melhoria` como sempre (ids `*_temple`, `visual_level` 1).

## Objetos e ciclo do dia
- `objetos_do_templo()` -> `[{id, spot, sprite, hover, source_line}]` (só no templo). `spot` é o nome do ponto no manifest (`temple_obj_<id>_spot`), `hover` de 1 linha. Sem clique e sem prêmio.
- `ciclo_do_dia()` -> `{phase ("morning"|"afternoon"|"sunset"|"night"|"dawn"), index, fraction (0..1 dentro da fase), cycle (0..1 na volta), seconds}`; `{}` sem o templo. Anda com o relógio da campanha (para quando a sala não está ativa). Uma volta = 720 s, 6 partes de 120 s (72 s parada + 16 degraus de 3 s); abre na tarde; `step` 0 = parado, 1..16 = degrau da troca (`temple.json -> day_cycle`). Só visual.

## Dica de 2ª arte contra o Bento (só texto)
- Prévia do Bento (`previa()`): `plan_b_tip_line` e `plan_b_tip_art` (só quando a 2ª arte está liberada e a da carreira não é a da dica). Mostre abaixo de "ELE LÊ O SEU {JEITO}" / "PLANO B: ...".
- Fim de carreira (derrota para o Bento): `textos_fim()` ganha `bento_tip` (a mesma linha), para entrar como 3ª dica depois das duas de `tip_opp_adv_legend_read`. A chave nem existe nos outros fins.
- Janela da arte: `segundas_artes_para(arte)` marca o cartão certo com `bento_tip: true` e `bento_tip_tag` ("CONTRA O POSTE"); só com o marco `world_champ_seen` e dica não fraca. `dica_bento_da_escolha(arte_id, passiva = 0)` devolve a dica da arte principal (para recalcular quando a passiva marcada muda; passiva 0 = a marcada por padrão). A etiqueta não marca nada sozinha.
- `dica_bento()` -> `{art, art_name, weak, line}` ou `{}`.

## Save
Continua v13. Campos opcionais: `permanent.temple_reached`, `permanent.temple_campaign`, `career.generators.temple_climbers`, nível 7 dos aparelhos, local `temple`, reforços `climb_up_*` no `crew_upgrades`, marcos `temple_arrival` e `temple_notice_seen`.
