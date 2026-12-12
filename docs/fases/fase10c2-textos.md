# Fase 10c2 (arte do Gato Preto): textos finais (Roteirista)

Gravados em `data/ui_texts.json` (logo depois de `art_focus_muay_thai`). Tela em MAIÚSCULAS, como as outras 2ªs artes. Nada do Naufrágio. Nada revela quem é o vulto.
Decisões do dono: a passiva se chama **O LENÇOL** (não PANO CEGO). Design: o pano enche com **3 golpes levados**, K.O. com ele **abaixo de 40%**, custo dano −20%.

## 1. Nome da passiva
**O LENÇOL** (9 col.), decidido pelo dono. Aviso de risco, já visto na proposta antiga: o golpe final da noite também é `night_move_lencol_name` = "O LENÇOL". São coisas diferentes (golpe final do Magno x passiva do Gato Preto); a UI não mostra os dois juntos, e o letreiro DEBAIXO DO PANO! ajuda a separar. O golpe final continua intacto.

## 2. Ids gravados
| id | Texto | Col. | Onde |
|---|---|---|---|
| `art_gato_preto_name` | GATO PRETO | 10 | nome da arte no cartão |
| `art_gato_preto_teacher` | O CAPUZ | 7 | entra no `{nome}` de `second_art_taught_by` (ENSINA: O CAPUZ) |
| `passive_gato_preto_name` | O LENÇOL | 9 | nome da passiva (cartão, prévia, HUD, `NOME_JEITO["sheet"]`) |
| `passive_gato_preto_line` | A CADA {n} GOLPES QUE VOCÊ LEVA, O LENÇOL COBRE ELE {t} S. VOCÊ BATE LIVRE, COM K.O. SE ELE ESTIVER ABAIXO DE {k}% | ~110 | descrição do cartão e da prévia. Valores: {n}=3, {t}=1,2, {k}=40 (vêm dos dados) |
| `art_card_gato_preto_fight` | O LENÇOL: LEVOU {n}, O PANO CAI NELE. BATA LIVRE POR BAIXO | ~58 | linha curta de luta ({n}=3) |
| `art_focus_gato_preto` | RESISTÊNCIA AGUENTA ATÉ O PANO ENCHER. FORÇA FECHA | 50 | dica de foco |
| `fight_pano_banner` | DEBAIXO DO PANO! | 16 | letreiro quando o pano cobre o adversário |
| `reason_passive_pano_short` | O PANO NÃO ENCHEU: SÓ {n} DE 3 GOLPES | ~36 | derrota: caiu antes de encher |
| `reason_passive_pano_held` | O PANO CAIU {n} VEZES, MAS ELE AGUENTOU | ~39 | derrota: cobriu, bateu, ele ficou de pé |
| `reason_passive_pano_never_hurt` | O PANO CAIU, MAS ELE NUNCA BAIXOU DE 40% | ~40 | derrota: nunca chegou a 40% |

Nota para o Programador: a linha da passiva tem 110 colunas, mais longa que a do Canela (~84); conferir quebra de linha no cartão/prévia (skill alinhamento-ui). Os "3" dos motivos estão fixos no texto (como "DE 3 MARCAS" do Canela); se o dado mudar, trocar o texto.

## 3. Reaproveitados, sem mudança
`night_final_art_notice` ("O CAPUZ APRENDEU UM JEITO", 25, usado como linha extra na janela de prêmio do FIM DA LENDA e no aviso único do Esconderijo), `second_art_taught_by`, `plan_b_preview_line` (vira "PLANO B: O LENÇOL"), `plan_b_both_locked` (Soberano, Açougueiro, Magno). `night_move_lencol_*` não mudou.

## 4. Não gravados (o design os dispensa)
- `plan_b_pano_slip`: E4 ficou sem trava no Visitante.
- `fight_pano_gloved`: o HUD usa 3 pontinhos + ícone, sem nome ao lado.
- `night_final_art_notice_sub/_where/_need` e `tip_gato_preto_unlock`: o escopo não os pede. Se a UI quiser, proponho: "NOVA 2ª ARTE: O LENÇOL" (22), "ESCOLHA NA PRÓXIMA CHEGADA À ACADEMIA" (37), "SÓ COM O MENTOR NA LINHAGEM" (27).
- E9 (James estuda o pano): usa `passive_gato_preto_name` no texto de sempre ("ELE ESTUDOU: O LENÇOL").

## 5. Originalidade
Nenhum nome vem de outro jogo; "debaixo do pano" é expressão comum do português.
