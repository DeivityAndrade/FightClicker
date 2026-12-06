# Polimento 2e — Arte do NA MEDIDA (para o UI/UX)

Diretor de Arte, 2026-12-06. Placeholder em pixel art **gerado por código**: um sprite por arquivo, tamanhos padronizados, fácil de trocar.
Tudo já está no `assets/sprites/manifest.json` (ids abaixo) e o contrato da tela está em `minigame_layout.medida`.

## Regra da tela: TUDO x2 (D2)
- Fundo pintado em **320x180 nativo**, desenhado **x2** (nearest) = 640x360. Folhas de personagem **112x104**, pivô **(56,98)**, desenhadas **x2**.
- **Ordem de desenho:** `medida_bg` → Osmar → `medida_ropes` → parceiro → lutador → fx (sopro, números) → HUD/barra.
  (As cordas passam na frente do Osmar: ele fica "fora das cordas".)
- **Pés na tela (1x, 640x360):** lutador **(268, 280)**, parceiro **(368, 280)**, Osmar **(480, 208)**.
  Canto do quadro = pés − pivô×2: lutador (156, 84), parceiro (256, 84), Osmar (368, 12).
- **Faixa da barra:** y ≥ **292** até 360, escura (d1) e lisa. Sugestão: barra `[128, 304, 384, 20]`.
- **Parede lisa para PREPARAR e a frase:** retângulo `[180, 60, 280, 108]` (tela).
- A lâmpada fica em x 320, y 40–56 (logo abaixo de um HUD de ~40 px).

## Arquivos

| id (manifest) | Arquivo | Tamanho do quadro | Quadros | fps / loop | Uso |
|---|---|---|---|---|---|
| `medida_bg` | `assets/sprites/minigame/medida_bg.png` | 320x180 | 1 | — | Fundo (x2). Ringuezinho depois do expediente: lona gasta, 2 cordas, balde e toalha no canto, uma lâmpada |
| `medida_ropes` | `assets/sprites/minigame/medida_ropes.png` | 320x180 | 1 | — | Só cordas, postes e toalha (o resto transparente), por cima do Osmar (x2, em 0,0) |
| `spar_partner_box_open_body` | `minigame/spar_partner_box_open_body.png` | 112x104 | 2 | 12 | Abre a guarda no CORPO (c < 0,5): segura o quadro 1; fechar = ao contrário |
| `spar_partner_box_open_head` | `minigame/spar_partner_box_open_head.png` | 112x104 | 2 | 12 | Abre a guarda no ROSTO (c ≥ 0,5): segura o quadro 1 |
| `spar_partner_box_hit_body` | `minigame/spar_partner_box_hit_body.png` | 112x104 | 7 | 14 | Verde no corpo (com `fight_player_body_shot`, no hit_frame dele) |
| `spar_partner_box_hit_head` | `minigame/spar_partner_box_hit_head.png` | 112x104 | 7 | 14 | Verde no rosto (com `fight_player_hook`) |
| `spar_partner_box_guard` | `minigame/spar_partner_box_guard.png` | 112x104 | 3 | 12 | Amarelo: o jab bate na guarda fechada |
| `spar_partner_box_block_tap` | `minigame/spar_partner_box_block_tap.png` | 112x104 | 6 | 12 | Vermelho / caiu na finta: bloqueia e dá o tapinha. `hit_frame` 3, `hit_point` (−35, −67): o lutador passa a bufar ali |
| `spar_partner_box_laugh` | `minigame/spar_partner_box_laugh.png` | 112x104 | 4 | 8, loop | Ri (caiu na finta) |
| `spar_partner_box_knockdown` | `minigame/spar_partner_box_knockdown.png` | 112x104 | 7 | 10, loop, `loop_from` 3 | DIRETO: cai sentado (0–2), tonto com olhos girando e estrelinhas (3–6 em loop). Sem sangue |
| `spar_partner_box_getup` | `minigame/spar_partner_box_getup.png` | 112x104 | 2 | 6 | Levanta rindo; depois `spar_partner_box_idle` |
| `spar_partner_box_idle`, `spar_partner_box_feint` | (já existiam, do Choque) | 112x104 | 4 / 6 | — | Guarda e finta |
| `medida_osmar_idle` | `minigame/medida_osmar_idle.png` | 112x104 | 4 | 4, loop | Osmar de braços cruzados, fora das cordas |
| `medida_osmar_count` | `minigame/medida_osmar_count.png` | 112x104 | 2 | troca manual | Agachado contando: quadro 0 = 1 dedo ("um..."), 1 = 2 dedos ("dois..."). `head_anchor` = saída do balão |
| `medida_osmar_isso` | `minigame/medida_osmar_isso.png` | 112x104 | 3 | 8 | Opcional: "ISSO!" no DIRETO (soco no ar, sem aparador) |
| `fight_player_medida_puff[_glove_l1..l4]_disc` (+ `_layered`) | `assets/sprites/fight/…` e `assets/sprites/disciple/…` | 112x104 | 2 | 5, loop | Lutador BUFANDO (bochecha cheia, ombros caídos), 5 luvas + camadas/paleta do discípulo, como no Choque. `mouth_point` por quadro: (13,−64), (13,−65) |
| `medida_fx_puff` | `minigame/medida_fx_puff.png` | 12x10 | 3 | 10 | Sopro saindo da boca (pivô (1,6) = boca; posicionar em fighter_feet + mouth_point×2) |
| `icon_medida_16` | `assets/sprites/ui/icon_medida_16.png` | 16x16 | 1 | — | Balão do convite, prêmio, título (molde do `icon_aparador_16`) |

Os golpes do lutador (`fight_player_idle`, `jab`, `hook`, `body_shot`, `heavy`) já existiam e não mudaram.
Nomes sem sufixo no `minigame_layout.medida`: o jogo acrescenta a luva e `_disc` / `_disc_layered`, como no Choque.

## Sequências (resumo; detalhe em `minigame_layout.medida.partner_note`)
- Brecha aberta: `idle` → `open_body`/`open_head` (pelo `c`), segura o quadro 1.
- Verde: `hit_body` / `hit_head`. Amarelo: `guard`. Vermelho: `block_tap` → o lutador `medida_puff` a partir do quadro 3 (+ sopro).
- Finta: `feint` na piscada; se cair: `block_tap` e depois `laugh`.
- DIRETO: `fight_player_heavy` → `knockdown` (loop 3–6) + `medida_osmar_count` (0 e 1 com os balões) → `getup` → `idle`.

## Como gerar de novo
`python tools/art/poses_p2e.py`, depois `make_golpes_jogador.gd` (FC_LUTADOR=disc FC_CAMADAS=1 FC_GOLPES=tools/art/golpes_p2e.json),
`make_arte_polimento2e.gd` e `python tools/art/manifest_p2e.py` (comandos no topo do `make_arte_polimento2e.gd`).
O rosto novo do lutador ("puff"/"puff2") foi **acrescentado** em `tools/art/personagem_lib.gd` (FACES_SIDE); nenhum rosto existente mudou.

## Prévia
- `docs/arte/mockups/polimento2e_prancha.png` — 8 cenas x2 sobre o fundo (com uma barra de mentira) + todas as folhas x2 + ícone e sopro.
- `docs/arte/mockups/polimento2e_cena.png` — a cena principal em 640x360.

## Limites (placeholder)
Um pixel artist humano melhoraria: a bochecha do "bufando" (1 px de diferença; o sopro ajuda a ler), a pose de braços cruzados do Osmar
(de perfil fica pouco clara), os olhos girando do knockdown (2 posições de 1 px; as estrelinhas é que contam a história) e a luz pintada
da parede (faixas concêntricas de 3 tons).
