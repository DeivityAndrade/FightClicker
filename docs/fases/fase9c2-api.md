# Fase 9c2: API para a UI/UX (região TEMPLO e começar mais à frente)

Lógica pronta; nomes e textos dos nós vêm de `data/temple.json` e `ui_texts.json` (Roteirista). Nada abaixo exige sinal novo: a árvore já emite `arvore_mudou`/`permanente_mudou`.

## Região TEMPLO e nós
- `arvore_mapa()` já traz os 5 nós novos (`id`, `region`, `pos`, `neighbors`, `state`, `icon`...). Região nova em `arvore_mapa_info().regions`: `{id "temple", name "TEMPLO", icon "region_temple", lock "temple", open}`; `open` só depois da 1ª subida ao templo (`permanent.temple_reached`).
- Nós: `tpl_gate` (raiz), `tpl_steps`, `tpl_bell` (região `temple`); `ctr_start_gym` (região `center`, depois do `ctr_metro_8`) e `elt_start_center` (região `elite`, depois do `elt_pico`). Ícone dos 2 degraus: `skill_start_ahead`.
- Os degraus ficam `hidden` até o jogador comprar o nó anterior (`ctr_metro_8` / `elt_pico`), como qualquer nó.

## O que a árvore mostra nos degraus
- Item do mapa dos nós de degrau ganha **`start_step`** (a chave só existe neles): `{level, location, location_name, node_id, share_pct, apparatus_level, art_apparatus, anchor_opponent, anchor_name, has_record, attrs_next [F, A, R], text, bought}`.
  - `level` 1 = academia (50% da força, aparelhos nível 1), 2 = centro (25%, nível 2, aparelho da arte montado). O nº do degrau é a ordem dos nós `start_location` na árvore.
  - `text` = `start_ahead_card_<local>` ("COMEÇA NA ACADEMIA").
  - `attrs_next` = o que a campanha receberia agora (registro da linhagem ou, sem registro, o adversário âncora, já multiplicado pela fatia). `has_record` diz se há registro.
- `degraus_do_comeco()` -> a escada inteira (mesmos itens, na ordem 1, 2): serve para desenhar a "linha da escada" ao lado dos degraus.
- `degraus_comprados()` -> int (0..2): quantos valem na PRÓXIMA campanha. Comprar com a campanha viva não muda o local agora: o nó vem com `next_campaign: true`, `buy_now: false` e a etiqueta "VALE NO PRÓXIMO..." de sempre.

## A campanha começou adiantada?
- `comeco_adiantado()` -> `{}` (garagem) ou `{level, max_level, location, location_name, share_pct, apparatus_level, art_apparatus, text}`.
- `cartao_inicio()` ganha `start_level` e `start_text` (só quando a campanha nasceu adiantada; sem os dois campos nos outros casos). Com degrau, o cartão aparece mesmo sem outros nós.
- A campanha adiantada nasce no local certo, sem a cena da 1ª chegada e sem toast de chegada; a janela de escolha da arte abre normal (`escolha_arte_pedida`). Com `art_apparatus`, o aparelho da arte já vem montado depois do ESCOLHER.
- Fala do Osmar (`cl_comeco_academia` / `cl_comeco_centro`): sai pelo gatilho comum de falas, sem trabalho da UI.

## Para o QA / UI
- Nunca chame `mudar()` para "chegar" no local do degrau: já está lá.
- `estado_mudanca()` continua pedindo o cinturão do local seguinte (do centro: o Soberano).
- Save: `career.start_level` e `permanent.start_attrs` são opcionais; v13.
