# Fase 10b (Cornélio, chefe de 2 fases): textos (Roteirista)

Gravados em `data/ui_texts.json` (bloco depois de `comic_w2_caption`). `data/ronda.json` e código não foram tocados: os ids de texto de `night_w3` já apontavam para estes. Tela em MAIÚSCULAS; cartas do coelho e balões do Capivarão em minúsculas, até 26 colunas por linha, 2 linhas. O coelho **não fala**: só mostra cartas.

## Nomes
| id | Texto |
|---|---|
| `night_w3_name` / `_nick` / `_anon` | CORNÉLIO / O COELHO DA LUA TORTA / O DA CARTOLA DE VERDADE |
| `night_w3_p1_name` / `_nick` | MAGNO SUMIÇO / O MÁGICO, COM TUDO (o nome é o mesmo do Magno; o apelido marca a casaca dourada) |
| `world_occ_w3` (+ `_anon`) | CORNÉLIO, NO PICADEIRO / O DA CARTOLA DE VERDADE |
| `world_short_w3_anon` | O COELHO |

## Letreiros (3 linhas no máximo, caixa alta)
| id | Texto |
|---|---|
| `night_w3_entrance` (fase 1) | O MAGNO VEIO DE CASACA DOURADA / O COELHO FICOU NA CADEIRA, DE BRAÇOS CRUZADOS |
| `night_w3_turn` (virada) | O MAGNO CAIU NA CARTOLA / A LONA SOBE E A LUA TORTA ACENDE |
| `night_w3_phase2` (fase 2) | O COELHO SE LEVANTOU / E O PICADEIRO FICOU SEM TETO |

## Cartas do coelho (minúsculas, estilo Magno)
| id | Quando | Carta |
|---|---|---|
| `night_w3_card_enter` | entrada da fase 2 | agora é a minha vez. |
| `night_w3_card_win` | vulto vence | bravo. |
| `night_w3_card_lose` | vulto perde na fase 2 | quase. / volta com truque novo. |
| `night_w3_card_not_yet` | vulto perde na fase 1 | ainda não. |

## Sinais, prévia, desafio
| id | Texto |
|---|---|
| `world_ja_vi` | JÁ VI! |
| `world_ja_vi_plan_b` | ESSA EU NÃO VI |
| `world_boss_two_phases` | 2 FASES |
| `world_boss_phase2_hidden` | FASE 2: ??? |
| `world_boss_phase_line` | FASE 1: {a}% · FASE 2: {b}% |
| `world_boss_carry_line` | A VIDA QUE SOBRAR DO MAGNO VAI PARA A FASE 2 (a mais longa: ~44 colunas, quebrar em 2 linhas se faltar largura) |
| `night_w3_clue_effect` | A CARTA DELE FALHA |
| `world_ch_w3` | VENÇA AS 2 FASES COM 40% DA VIDA |

## Passiva (JÁ VI ISSO), pistas e derrota
| id | Texto |
|---|---|
| `opp_passive_adv_ja_vi_name/_line/_jeito` | JÁ VI ISSO / ELE ASSISTIU A CHAVE INTEIRA E MOSTRA A CARTA DO SEU JEITO PRINCIPAL / O JEITO PRINCIPAL |
| `reason_opp_adv_ja_vi` | JÁ VI ISSO: A CARTA DELE SEGUROU O SEU JEITO PRINCIPAL |
| `tip_opp_adv_ja_vi` (2) | ENSINE UMA 2ª ARTE. O PLANO B ELE NÃO VIU // O MAGNO TIRA VIDA DEMAIS. ACABE COM ELE RÁPIDO |
| `reason_w3_fell_p1` | CAIU NO MAGNO. O COELHO NEM SE LEVANTOU |
| `reason_w3_fell_p2` | CAIU NO COELHO. A FASE 2 COMEÇOU COM {n}% DA VIDA |
| `tip_w3_plan_b` (2) | O COELHO JÁ VIU O SEU JEITO. UMA 2ª ARTE ESCAPA DA CARTA // COM PLANO B ELE VIRA A CARTA: ESSA EU NÃO VI |
| `night_w3_clue` (onde) | a lona do circo / está esticada demais. (não entrega a virada) |
| `night_w3_clue_1` | o coelho pisca / antes de puxar a carta. |
| `night_w3_clue_2` | o baralho dele / tem carta repetida. |

`tip_w3_plan_b` e `tip_opp_adv_ja_vi` são listas (como as outras dicas); se o Programador quiser 1 string só, usa a 1ª.

## Dossiê e álbum
| id | Texto |
|---|---|
| `night_w3_rap` | O QUE FAZ: TIRA MÁGICOS DA CARTOLA HÁ 40 TEMPORADAS. MANIA: NUNCA EXPLICA O TRUQUE. NEM O PRÓPRIO. |
| `night_w3_headline` | O COELHO SE LEVANTOU. A LUA ERA DE PAPEL |
| `night_w3_witness` | "A LONA SUBIU DEVAGAR. O COELHO PAROU DE FINGIR TÉDIO. O VULTO NÃO." - VENDEDOR DE ESPETINHO |
| `night_w3_clipping` | COELHO DA LUA TORTA GUARDA A CARTOLA |
| `comic_w3_title` | A NOITE EM QUE A LUA ERA DE PAPEL |
| `comic_w3_artist` | DESENHO DO VENDEDOR DE ESPETINHO |
| `comic_w3_caption` | EU DESENHEI O VULTO NA CARTOLA. / A LUA ERA DE PAPEL. ELE, NÃO. |

## Prêmios
| id | Texto |
|---|---|
| `trophy_world_name` / `_rare_name` | CARTOLA DA LUA TORTA / CARTOLA COM A LUA ACESA |
| `world_trophy_rare` | TROFÉU RARO: CARTOLA COM A LUA ACESA |
| `press_title_world` | O VULTO QUE DEVOLVEU A LUA |
| `world_menu_mark` | A LUA TORTA NA PAREDE |
| `night_move_lencol_name` / `_text` | O LENÇOL / A CAPA COBRE O VULTO. ELE SOME E APARECE DO OUTRO LADO |
| `night_move_new` | GOLPE DA NOITE NOVO: O LENÇOL |
| `world_phase2_seen` | VOCÊ VIU O COELHO LUTAR |
| `disc_opt_top_color_world_lua_torta` | CAMISETA LUA TORTA (segue o padrão `disc_opt_<campo>_<opção>` da FAIXA CARTOLA) |

## Capivarão (em `ui_texts.json`, como as da 10a)
| id | Fala |
|---|---|
| `capi_w3_seen` (1ª vez que vê o coelho lutar) | o coelho levantou. / eu também levantei. |
| `capi_win_3` | a lua era de papel. / acendeu mesmo assim. |
| `capi_loss_3` (opcional; `capi_loss` serve) | ele guarda carta / que ainda não mostrou. |

## Para o Programador
- `world_spot_w3` é id de **posição** (como `world_spot_w1/w2` no `ronda.json`), não texto: não foi gravado em `ui_texts.json`.
- `data/ronda.json → capivarao.lines` ainda não aponta para `capi_w3_seen`, `capi_win_3` e `capi_loss_3`: ligar ao ativar o chefe. Ids de menu/prêmio novos que o `ronda.json` não referencia (`world_trophy_rare`, `world_menu_mark`, `night_move_new`, `world_phase2_seen`) são sugestões para as telas de prêmio, no padrão `ringue_*`.
- Frases sem relógio e sem "21h", como pedido na 10a.
