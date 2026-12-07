# Fase 9a2: arte (Diretor de Arte)

Placeholder gerado por código, no padrão dos ícones da ELITE (8b2): 16x16, contorno ink de 1 px, paleta fechada.
Gerador: `tools/art/make_arte_fase9a2.gd` + `tools/art/manifest_9a2.py`. Prancha: `docs/arte/mockups/fase9a2_prancha.png`.

## Região LINHAGEM (tema: a árvore da escola; madeira e verde)
| Sprite | O que é |
|---|---|
| `skill_lineage_mentor` | `lin_mentor`: pergaminho do mentor com o B do plano B |
| `skill_lineage_cross` | `lin_cruzado`: 2 faixas de mão em X (azul e vermelha), nó de ouro |
| `skill_lineage_school` | `lin_escola`: fachada da escola, telhado vermelho, bandeirinha |
| `skill_lineage_roots` | `lin_raizes` (marco): árvore com as raízes grossas embaixo da terra |
| `icon_region_lineage` (+ atalho `region_lineage`) | tronco que abre em 2 galhos (as 2 artes) |
| `icon_region_lineage_9` | árvore 9x9 da plaquinha |
| `ui_map_region_label_lineage` | plaquinha 9-slice 16x13 (4,1,1,1), texto claro |
| `map_tile_lineage_region` | ladrilho 32x32: terra escura com raízes |
| `map_node_s/b_owned_root` | anel do nó comprado (tom `root`) |

Manifest: `skill_map.icon_by_node` (os 4 nós, nada a mudar no `_icone`), `region_icons`, `region_label`, `region_tiles`,
`tone_by_branch_or_region.lineage = root` e `owned_by_tone.root`.
**[UI/Programador]** `ui/janela_mapa.gd` tem as regiões fixas: pôr `"lineage"` em `ORDEM_REGIOES` e
`_tiles["lineage"] = _imagem("map_tile_lineage_region")` (como a ELITE na 8b2).

## Selo PLANO B
- `ui_seal_plan_b`: 9-slice 18x13 (6,3,6,3), mesma altura da fita de revanche. Contorno ink, borda gr3, fundo gr1 (verde da LINHAGEM).
  Texto pela UI: "PLANO B" em white 1x, centralizado, y 3.
- `ui_seal_plan_b_text`: 33x11 já escrito (letra 3x5), para lugar apertado.
- Manifest: `by_data_id.plan_b`.

## Folhas de luta do discípulo (conferido no manifest e no disco)
As 28 ações de `by_data_id.player_fight.actions` (Boxe, Jiu-jitsu, Muay Thai, chão, reações, KO) existem em `_disc` e
`_disc_layered` para as 5 luvas (sem luva e l1..l4): 280 folhas, nenhum arquivo faltando. **O plano B não precisa de lutador novo.**
Única ação sem versão do discípulo: `fight_player_gesture(_short)`, que é o gesto só do John (a tela já não chama para o discípulo).

## Para a versão final (artista humano)
Os 4 ícones e o selo são legíveis em 1x, mas um artista refaria o pergaminho (o B fica pequeno) e as raízes com mais capricho.
Tudo é 1 sprite por arquivo, mesmo tamanho: basta trocar o PNG.
