# Fase 10c1 (O Visitante, chefe final da lenda): textos (Roteirista)

Gravados em `data/ui_texts.json` (bloco depois de `capi_loss_3`). `data/ronda.json` e código não foram tocados. Tela em MAIÚSCULAS; falas do Visitante, do Capivarão e a legenda do 7º quadro em minúsculas. Até 26 colunas nos letreiros e nas falas. Nada do Naufrágio entrou.

## Nomes e cartão
| id | Texto |
|---|---|
| `night_final_name` / `_nick` / `_anon` | O VISITANTE / O DO DISCO NO CAMPINHO / O HOMEM DA FANTASIA |
| `world_final_card` / `_sub` | CAPÍTULO FINAL / A LENDA SAIU DO PLANETA |
| `world_final_lock` | TEM UMA LUZ NO CÉU. AINDA ESTÁ LONGE. |
| `world_occ_final` (+ `_anon`) | O VISITANTE, NO CAMPINHO / O HOMEM DA FANTASIA |
| `world_short_final_anon` | O DA FANTASIA |
| `night_final_art_notice` (reserva da 10c2) | O CAPUZ APRENDEU UM JEITO |

`world_spot_final` é id de posição (como `world_spot_w1..w3`), não texto: não foi gravado.

## Letreiro do nome (no fim da entrada, 2 linhas, até 26 colunas)
| id | Quando | Linha 1 / linha 2 |
|---|---|---|
| `night_final_entrance_anon` | 1ª vez (`_bandido_conhecido` falso) | O HOMEM DA FANTASIA / DESCEU DO DISCO NO CAMPO (24) |
| `night_final_entrance` | depois | O VISITANTE / VEIO DE LONGE PRA UMA LUTA (26) |

O rascunho do storyboard tinha 27 e 36 colunas (estouravam); encurtei. O `ronda.json` só aponta para `night_final_entrance`: o Programador escolhe o `_anon` quando o nome ainda não é conhecido (mesmo critério do HUD).

## Falas dele (timbre `visitor`)
| id | Quando | Fala |
|---|---|---|
| `night_final_line_win` | o vulto venceu (ele senta e põe a máscara torta) | vou contar / lá em cima. |
| `night_final_line_lose` | o vulto perdeu (ele acena com a mão errada) | saudações, terráqueo / comum como eu. |

## Sinais, resultado e desafio
| id | Texto |
|---|---|
| `world_boing` | BOING! |
| `world_escorregou` | ESCORREGOU! (veja a conferência abaixo) |
| `world_victory_sub` | VITÓRIA (sub do `APAGOU!`; o `alley_ko_banner` já existe e é reusado) |
| `world_final_win_line` | AS LUZES VOLTARAM. O DISCO FOI EMBORA. |
| `world_final_lose_line` | O BAIRRO CONTINUA APAGADO. O DISCO FICOU. |
| `world_ch_final` | VENÇA COM METADE DA VIDA |

`world_final_win_line` e `world_final_lose_line` são extras (o design não listou): uso opcional no cartão de resultado. Na derrota, o letreiro da noite (`SAIU MANCANDO`) segue como está.

## Correções do QA
- **B2, vitória por pontos (~3% das lutas):** `world_final_points_banner` = ELE DESISTIU (12) e `world_final_points_sub` = E VOLTOU PRO DISCO (18). Substituem o "SAIU TONTO E FUGIU" do beco. Combina com a ida embora (sobe a escadinha, o disco sai e as luzes voltam).
- **B6:** `world_short_final_anon` ("O DA FANTASIA") estava duplicada em `ui_texts.json`; ficou uma só.

## Conferência do "ESCORREGOU!"
Conflito **leve, não bloqueia**. A lutadora Rony Sabão ("O Escorrega", liga regional) tem a passiva ENSABOADO, que já mostra **ESCAPOU!** na tela (`fight_opp_block_adv_slippery`) e usa "ELE ESCORREGOU" só no texto do motivo da derrota (`reason_opp_adv_slippery`). Pontos:
- na tela da luta as duas palavras não colidem (ESCAPOU! x ESCORREGOU!);
- é o mesmo efeito (o agarre não pegou), então o jogador entende sem aprender nada novo; e a borracha do Visitante é a única que quica **e** escorrega, o que justifica uma palavra própria;
- o eco com o apelido é até uma piada boa para quem jogou a liga regional.

**Decisão: manter ESCORREGOU!** (o id `world_escorregou` do `ronda.json` e o storyboard já usam). Se o dono preferir zero eco, o plano B é reusar **ESCAPOU!**, ao custo de perder a graça da palavra própria; é só trocar o texto, sem mexer em dados.

## Passiva BORRACHA, pistas e derrota
| id | Texto |
|---|---|
| `opp_passive_adv_borracha_name` / `_line` / `_jeito` | BORRACHA / NO 1º ROUND O SOCO QUICA. QUEM AGARRA ESCORREGA / TODOS NO 1º ROUND |
| `reason_final_rubber` (= `reason_opp_adv_borracha`) | A BORRACHA SEGUROU {n}% DO SEU DANO NO 1º ROUND |
| `tip_final_round1` | AGUENTE O 1º ROUND: DEPOIS ELA CEDE |
| `tip_opp_adv_borracha` (lista de 2) | AGUENTE O 1º ROUND: DEPOIS A BORRACHA CEDE // AGARRAR ESCORREGA. TREINE OS ATRIBUTOS |
| `night_final_clue` (onde) | tem um disco parado / em cima do campinho. |
| `night_final_clue_1` | o zíper dele / é igual ao meu. |
| `night_final_clue_2` | ele molha a fantasia / pra não esquentar. |
| `night_final_clue_effect` | A BORRACHA AFROUXA |

## Dossiê
| id | Texto |
|---|---|
| `night_final_rap` | O QUE FAZ: VEIO DE MUITO LONGE PARA UMA LUTA SÓ. MANIA: CUMPRIMENTA TODO MUNDO COM A MÃO ERRADA. |
| `night_final_headline` | UM DISCO PAROU NO CAMPINHO. O BAIRRO APAGOU |
| `night_final_witness` | "ELE ACENOU COM A MÃO ERRADA. EU ACENEI COM A CERTA, POR VIA DAS DÚVIDAS." - DONA NEIDE, DA JANELA |
| `night_final_clipping` | VISITANTE VOLTA PRA CASA SEM A MÁSCARA |

`night_final_portrait` (no `ronda.json`) é o retrato (arte), não texto.

## Página "O JOGO QUE NINGUÉM APITOU" (`comic_w4`, do garoto do pão)
| id | Texto |
|---|---|
| `comic_w4_title` | O JOGO QUE NINGUÉM APITOU |
| `comic_w4_artist` | DESENHO DO GAROTO DO PÃO |
| `comic_w4_caption` | EU DESENHEI O DISCO COMO BOLA. / O VULTO FEZ 1 A 0. NINGUÉM APITOU. |

A arte mostra o disco como bola gigante e o placar `VULTO 1 x 0 DISCO` (o placar é desenho, não texto).

## Última página "A CIDADE DESENHOU" (`comic_final`, 7 quadros, 7 mãos)
| id | Texto |
|---|---|
| `comic_final_title` | A CIDADE DESENHOU |
| `comic_final_artist` | DESENHO DE VÁRIAS MÃOS |
| `comic_final_caption` | NINGUÉM SABE QUEM ELE É. / TODO MUNDO SABE ONDE MORA: AQUI. |

Legendas por quadro (opcionais, 2 linhas, **nenhuma revela o vulto**; cada um viu uma coisa diferente):
| id | Quem | Legenda | O que o desenho mostra |
|---|---|---|---|
| `comic_final_p1` | Dona Neide | ERA ALTO. / OU ERA O POSTE. | vulto esticado, quase um poste |
| `comic_final_p2` | garoto do pão | TINHA ORELHA DE GATO. / EU VI. JURO. | silhueta com orelhas |
| `comic_final_p3` | Seu Amadeu | ERA LARGO COMO PORTA. / PAGOU À VISTA. | vulto gordo no vão da porta do boteco |
| `comic_final_p4` | vendedor de espetinho | ERA UMA SOMBRA. / NÃO QUIS ESPETINHO. | só uma sombra na parede, o espetinho intacto |
| `comic_final_p5` | Seu Tião | LÁ DE CIMA ERA / UM PONTINHO FIRME. | ponto vista da caixa-d'água |
| `comic_final_p6` | Dona Gilda | NÃO LEMBRO DO ROSTO. / LEMBRO DO PASSO. | só pegadas e passo |
| `comic_final_p7` | Capivarão | desenhei com a luva. / ficou torto. é o nosso. | **o último quadro:** o campinho de manhã, o círculo queimado na grama e as crianças jogando bola dentro, como se fosse o círculo central |

Observação para a arte: o design fala em 6 testemunhas + o canto do Capivarão (=7 quadros) e, à parte, "último quadro: o campinho". Resolvi juntando os dois: o 7º quadro, desenhado pelo Capivarão com a luva, **é** o campinho de manhã. Assim fecham 7 mãos e o fecho da lenda é o quadro dele, com a legenda em minúscula (a voz do Capivarão). Se o Diretor de Arte preferir o campinho como 8º quadro sem mão, `p7` vira só a legenda do Capivarão e a página muda para 8 quadros.

## Carimbo e prêmios
| id | Texto |
|---|---|
| `comic_cover_stamp_text` | FIM DA LENDA |
| `trophy_final_name` / `_rare_name` | BOLA CHAMUSCADA DO BREJO / BOLA COM O ANEL VERDE |
| `world_final_trophy_rare` | TROFÉU RARO: BOLA COM O ANEL VERDE |
| `press_title_final` | O VULTO QUE DEVOLVEU O DISCO |
| `world_final_menu_mark` | O PLACAR DO BREJO NA PAREDE |
| `disc_opt_shorts_color_world_disco` | CALÇÃO DISCO |

## Janela de prêmio do fim da lenda (P4, revisão do Diretor)
Substitui o cabeçalho do beco (`BRIGA GANHA` / `alley_win_line`, 38 caracteres) na vitória sobre o Visitante.
| id | Texto | Caracteres |
|---|---|---|
| `world_final_prize_title` | FIM DA LENDA (mantido: curto, forte, já é o carimbo da capa) | 12 |
| `world_final_prize_line` | O GATO PRETO DORMIU. A BOLA VOLTOU. | 35 |
| `world_final_win_line` (abaixo, inalterada) | AS LUZES VOLTARAM. O DISCO FOI EMBORA. | 38 |

Por quê: a linha provisória ("O CAMPINHO FICOU QUIETO. A LENDA FECHOU.", 40) era mais longa que a do beco (38) e ecoava o "FICOU QUIETO" dele. A nova fala do herói (o Gato Preto, lenda de bairro, descansa) e do campinho (a bola volta a rolar), sem repetir luzes/disco da linha de baixo.

## Capivarão
| id | Quando | Fala |
|---|---|---|
| `capi_final_unlock` | cartão abre | a luz do céu desceu. / no campinho do brejo. |
| `capi_final_seen` | viu a luta | ele tirou a máscara. / eu entendi tudo. |
| `capi_final_win` | vitória | ele foi pra casa. / as luzes voltaram. |
| `capi_final_loss` | derrota | a luz não voltou. / volta que eu espero. |
| `capi_album_end` | última página | acabou o álbum. / vou comprar outro. |
| `capi_final_where` | onde é | no campinho do brejo. / onde eu era mascote. |

## Para o Programador
- `ronda.json` já aponta para quase todos estes ids. Ids novos que ele **não** referencia: `night_final_entrance_anon`, `world_victory_sub`, `world_final_win_line`, `world_final_lose_line`, `night_final_clue_effect`, `opp_passive_adv_borracha_*`, `reason_opp_adv_borracha`, `tip_opp_adv_borracha`, `comic_final_p1..p7`, `world_final_trophy_rare`, `world_final_menu_mark`, `disc_opt_shorts_color_world_disco`. Ligar ao ativar o chefe.
- `tip_opp_adv_borracha` é lista (como as outras dicas); `tip_final_round1` e `reason_final_rubber` seguem o nome do design. Se só um dos pares for usado, o outro é inofensivo.
- Frases sem relógio e sem horário.
