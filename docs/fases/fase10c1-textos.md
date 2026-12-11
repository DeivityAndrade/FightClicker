# Fase 10c1 (Capitão Naufrágio, o fim da lenda): textos (Roteirista)

Gravados em `data/ui_texts.json` (bloco depois de `capi_loss_3`). `data/ronda.json` e código não foram tocados: os ids já existem lá e batem com estes. Tela em MAIÚSCULAS; falas do capitão e balões do Capivarão em minúsculas, até 26 colunas por linha.

## Decisões minhas
| # | Decisão | Por quê |
|---|---|---|
| DN5 | A passiva se chama **MARÉ CHEIA** (id `adv_mare_cheia`; `opp_passive_adv_mare_cheia_name`) | A Marisol Maré já tem a passiva de nome **MARÉ** (`opp_passive_adv_tide_name`, "A maré sempre volta"). "A MARÉ" seria o mesmo nome na ficha de duas lutadoras. "CHEIA" separa as duas e ainda descreve o que se vê: a água sobe a cada ataque. |
| Sinais | **MARÉ SOBE! / ONDA! / MARÉ BAIXA** ficam | São a mecânica, não o nome da passiva; no calibre o jogador vê o nome da passiva na ficha e os sinais só na luta, sem confusão. |
| Letreiros | **PADARIA, BOTECO, GARAGEM, ZONA PORTUÁRIA 38 KM, MARÉ MANSA: todos confirmados** | Nada a repintar nos PNGs. "MARÉ MANSA" no casco é de propósito: o navio se chama "maré mansa" e leva a ONDA (a piada dispensa explicação). "BOTECO" e "GARAGEM" são curtos e já cabem no letreiro. |
| Falas do DA | **"rio à vista!"** (quadro 5 do momento) e **"abaixa o mastro!"** (viaduto): confirmadas | Curtas, de quem acredita no mapa. O capitão é sério; a graça é o resto. |
| Perfil | FORTE na ficha (não existe "PESADO" nos dados) | Sem mudança de texto. |
| Osmar | Conferi `data/`: **não existe** fala antiga sobre rio, enchente ou pesca. `osmar_rio` é livre | Fala: `essa avenida já foi rio.\nmeu pai pescava aí.` |

## Nomes e cartão
| id | Texto |
|---|---|
| `night_final_name` / `_nick` / `_anon` | CAPITÃO NAUFRÁGIO / O CAPITÃO DO RIO QUE NÃO EXISTE / O DO NAVIO |
| `world_occ_final` (+ `_anon`) | CAPITÃO NAUFRÁGIO, NO CONVÉS / O DO NAVIO |
| `world_short_final_anon` | O CAPITÃO |
| `world_final_card` | CAPÍTULO FINAL |
| `world_final_card_sub` | UM NAVIO NA AVENIDA. NO MAPA, ISSO É RIO |
| `world_final_lock_river` | O NAVIO AINDA ESTÁ SUBINDO O RIO |

## Entrada, falas e sinais
| id | Texto |
|---|---|
| `night_final_entrance` (2 linhas) | O CAPITÃO VEIO PELO RIO DO MAPA DE 1800 / A AVENIDA LEMBROU E O NAVIO SAIU NAVEGANDO |
| `night_final_line_enter` | rio à vista! |
| `night_final_line_bridge` | abaixa o mastro! |
| `night_final_line_win` | isso aqui é / terra firme? |
| `night_final_line_lose` | o papagaio / não conta pra ninguém. (o pombo; ele não percebe o erro) |
| `world_mare_sobe` / `world_onda` / `world_mare_baixa` | MARÉ SOBE! / ONDA! / MARÉ BAIXA |

## Passiva, prévia, desafio, pistas, derrota
| id | Texto |
|---|---|
| `opp_passive_adv_mare_cheia_name/_line/_jeito` | MARÉ CHEIA / ATACA EM ONDAS DE 3. A ONDA BATE FORTE, A MARÉ BAIXA DEIXA ELE ABERTO / A TÁTICA, NÃO O JEITO |
| `night_final_tide_line` (3 linhas) | DEFENSIVO AGUENTA A ONDA / CONTRA-ATAQUE ESQUIVA E PUNE / AGRESSIVO APOSTA NA MARÉ BAIXA |
| `night_final_tide_def/_con/_agr` (versão por tática, se a prévia lado a lado precisar) | AGUENTA A ONDA / ESQUIVA E PUNE / APOSTA NA MARÉ BAIXA |
| `night_final_clue_effect_1` / `_2` | A ONDA BATE MENOS / A MARÉ BAIXA DURA MAIS |
| `world_ch_final` | VENÇA SEM SER PEGO POR NENHUMA ONDA |
| `night_final_clue` (onde, 3 linhas) | tem um navio no meio / da avenida. ninguém / sabe como chegou. |
| `night_final_clue_1` | ele conta as ondas / nos dedos. |
| `night_final_clue_2` | depois da terceira / ele fica olhando o mapa. |
| `reason_final_wave` | A ONDA TE PEGOU {n}x (o "x" evita plural: serve para 1) |
| `tip_final_tactic` | NA PRÉVIA, {tática} RESPEITA MELHOR A MARÉ |

## Dossiê
| id | Texto |
|---|---|
| `night_final_rap` | O QUE FAZ: ATRACOU O NAVIO NA AVENIDA E AINDA NÃO ACHOU O PORTO. MANIA: PERGUNTA QUAL É O RUMO A QUEM ESTÁ PARADO. |
| `night_final_headline` | A AVENIDA VIROU RIO. DEPOIS DESVIROU |
| `night_final_witness` | "O NAVIO PASSOU NA MINHA PORTA. PEDI SÓ QUE NÃO ENCOSTASSE NO TOLDO." - SEU AMADEU |
| `night_final_clipping` | NAVIO SOBE A AVENIDA E ASSENTA NA PADARIA |

## Álbum
| id | Texto |
|---|---|
| `comic_w4_title` / `_artist` | O NAVIO NA AVENIDA / DESENHO DO SEU AMADEU |
| `comic_w4_caption` | DESENHEI O NAVIO NA AVENIDA. / NO PAPEL, ELE ENTROU NO BOTECO. |
| `comic_w4_rare_caption` (nova, versão rara) | COLORI O RIO A LÁPIS. / DIZEM QUE ELE JÁ FOI AZUL. |
| `comic_final_title` / `_artist` | A CIDADE DESENHOU / DESENHO DE VÁRIAS MÃOS |
| `comic_final_caption` (legenda geral) | NINGUÉM SABE QUEM ELE É. / TODO MUNDO SABE ONDE ELE MORA: AQUI. |
| `comic_cover_stamp_text` | FIM DA LENDA |

### A última página: 7 quadros, 7 testemunhas, nenhuma igual
Cada um desenhou o vulto de um jeito. Nenhum texto revela quem é. Sugestão de quem faz qual quadro (a ordem é a da leitura):
| id | Quem | Legenda (a mão de cada um) | Vulto desenhado |
|---|---|---|---|
| `comic_final_p1` | Dona Neide | ALTO. TÃO ALTO / QUE NÃO COUBE NO PAPEL. | altíssimo, cortado pela moldura |
| `comic_final_p2` | garoto do pão | BAIXINHO. COMO EU. / EU ACHO. | pequeno, de capa grande demais |
| `comic_final_p3` | Seu Amadeu | GORDÃO, MAS RÁPIDO. / RÁPIDO DEMAIS. | largo, com linhas de movimento |
| `comic_final_p4` | vendedor de espetinho | TINHA ORELHA DE GATO. / JURO. | capuz com duas pontas |
| `comic_final_p5` | Seu Tião | NEM FORMA TINHA. / ERA SÓ SOMBRA. | mancha preta no poste |
| `comic_final_p6` | Dona Gilda | CHEIRAVA A ROUPA LIMPA. / ISSO EU SEI. | um varal com a capa (dica doce, sem revelar) |
| `comic_final_p7` | Capivarão (traço torto, de luva) | de manhã cedo. / a vela no varal. | **sem vulto**: o navio na frente da padaria, vela pendurada como lençol |
| `comic_final_p7_note` (canto do quadro 7, bilhete) | Capivarão | desenhei com a luva. / ele não está aí. o navio sim. | |
- Eu fechei o 7º quadro com o Capivarão (a seis testemunhas da cidade somou-se ele): assim "ninguém no navio" é dito por quem sabe e não conta. Se o Diretor de Arte preferir a legenda geral por cima do último quadro, `comic_final_caption` serve; `p7` e `p7_note` são minúsculos de propósito (é a mão dele).

## Prêmios, menu, Capivarão, escola
| id | Texto |
|---|---|
| `trophy_final_name` / `_rare_name` | ÂNCORA COM INTERROGAÇÃO / ÂNCORA DOURADA, AINDA COM DÚVIDA |
| `world_trophy_final_rare` | TROFÉU RARO: ÂNCORA DOURADA |
| `press_title_final` | O VULTO QUE AFUNDOU O NAVIO NA RUA (alternativa mais longa do Designer: "...UM NAVIO EM TERRA FIRME", 42 colunas; usei a curta) |
| `world_menu_mark_final` | O MASTRO COM A VELA DE VARAL |
| `disc_opt_top_color_world_vela` | CAMISETA VELA |
| `capi_final_unlock` | ouvi um rangido / na avenida. de madeira. |
| `capi_final_seen` | a rua virou rio. / eu só olhei. |
| `capi_final_win` | a vela virou lençol. / ele virou lenda. |
| `capi_final_loss` | caiu na água. / seca e volta. |
| `capi_album_end` | acabou o álbum. / vou comprar outro. |
| `capi_final_where` | siga o sulco no asfalto. / complexo ou templo. |
| `osmar_rio` | essa avenida já foi rio. / meu pai pescava aí. |
| `night_final_art_notice` (reservado, 10c2) | O CAPUZ APRENDEU UM JEITO |

## Para o Programador e a UI/UX
- `world_spot_final` é id de **posição** (como `world_spot_w3`), não texto: não gravado.
- `night_final_portrait`, `trophy_final_ancora(_rare)` e `comic_cover_stamp_fim` são ids de **sprite** do `ronda.json`: nada a gravar.
- Ids novos fora do `ronda.json` (sugestões, ligar quando houver tela): `world_short_final_anon`, `world_occ_final_anon`, `opp_passive_adv_mare_cheia_*`, `night_final_tide_def/_con/_agr`, `comic_w4_rare_caption`, `comic_final_p1..p7` e `_p7_note`, `world_trophy_final_rare`, `world_menu_mark_final`, `disc_opt_top_color_world_vela`.
- `night_final_clue` e `night_final_entrance` têm 3 e 2 linhas; `night_final_entrance` tem a linha 2 comprida (~42 colunas): quebrar se faltar largura.
- O passivo MARÉ (Marisol) e MARÉ CHEIA (capitão) ficam em fichas diferentes; conferir na ficha do dossiê que as duas não aparecem juntas truncadas como "MARÉ...".
