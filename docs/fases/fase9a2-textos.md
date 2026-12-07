# 9a2: textos da segunda arte, LINHAGEM e mentor

Dono dos textos: Roteirista. Números e lógica: Designer/Programador. Não toquei em `data/`.
Tom: quem já apanhou com aquilo e ensina com a cara inchada. Nada de lição longa.

Convenção (igual à P2f): rótulos em MAIÚSCULAS; **balões do mentor em minúsculas, com `\n`**, até 50 caracteres por balão (contando o `\n` e `{discipulo}` literal). Nomes e descrições dos nós em caixa normal (como a ELITE). Valores literais prontos para o json.

## 1. Nós da LINHAGEM (novas)
| Chave | Texto |
|---|---|
| `lin_node_mentor_name` | O mentor ensina |
| `lin_node_mentor_desc` | Quem apanhou com a arte ensina de graça. Quase. |
| `lin_node_cruzado_name` | Treino cruzado |
| `lin_node_cruzado_desc` | Misturar as artes e levar um chute em cada. |
| `lin_node_escola_name` | Escola de duas artes |
| `lin_node_escola_desc` | Dois quadros na parede, uma conta para pagar. |
| `lin_node_raizes_name` | Raízes |
| `lin_node_raizes_desc` | Todo golpe tem um avô. Você finalmente conheceu os dois. |

## 2. Janela da arte e mural (novas)
| Chave | Texto |
|---|---|
| `second_art_title` | 2ª ARTE (PLANO B) |
| `second_art_none` | NENHUMA |
| `second_art_taught_by` | ENSINA: {nome} |
| `second_art_hint` | ENTRA QUANDO TRAVAM O SEU JEITO |
| `second_art_no_mentor` | NENHUM MENTOR LUTOU OUTRA ARTE |
| `mural_teaches` | ENSINA {ARTE} |

## 3. Prévia, luta e vitória (novas)
| Chave | Texto |
|---|---|
| `plan_b_preview_line` | PLANO B: {passiva} |
| `plan_b_both_locked` | ELE TRAVA OS DOIS JEITOS |
| `plan_b_fight_banner` | PLANO B! |
| `plan_b_win_line` | VENCEU NO PLANO B |

## 4. Falas do mentor (novas; 2 balões por arte, pulável)
`{discipulo}` = nome do discípulo. Contagem entre parênteses.
| Chave | Texto |
|---|---|
| `lin_mentor_boxing_1` | "{discipulo}, boxe é apanhar de pé\naté acertar." (46) |
| `lin_mentor_boxing_2` | "esquiva, espera, soca.\nnessa ordem. aprendi caro." (49) |
| `lin_mentor_bjj_1` | "{discipulo}, o chão não tem pressa.\nnem você." (45) |
| `lin_mentor_bjj_2` | "levei tanta chave que aprendi\na dar a minha." (44) |
| `lin_mentor_muay_thai_1` | "{discipulo}, perna sem canela\né perna de visita." (48) |
| `lin_mentor_muay_thai_2` | "chute bom vem do quadril.\nmeu joelho que o diga." (47) |

## 5. OBS-3: Açougueiro (Câmara Fria) sem mentir
Hoje `opp_passive_adv_acougueiro_line` diz "PESA PELA METADE", mas só o Soberano é ×0,5. No Açougueiro o Clinch é ×0,85 e a Finalização é ×1,25.

| Chave | Situação | Texto | Status |
|---|---|---|---|
| `opp_passive_adv_acougueiro_line` | jeito travado (Mão rápida, Contragolpista, Por cima, Canela) **e Clinch** | GUARDA FECHADA NO 1º ROUND, E O SEU JEITO PESA MENOS | **existe: trocada** (sai o "PELA METADE") |
| `opp_passive_adv_acougueiro_line_open` | Finalização (×1,25) | GUARDA FECHADA NO 1º ROUND. NO CHÃO, ELE CEDE | nova |
| `opp_passive_adv_acougueiro_hits_open` | linha "ATRAPALHA" no lugar, Finalização | AJUDA: FINALIZAÇÃO. NO CHÃO ELE CEDE | nova |

- **Clinch:** "PESA MENOS" é verdade para ×0,85 e para ×0,5, então a mesma linha serve; não precisa de chave própria. Se o Programador preferir texto separado: `opp_passive_adv_acougueiro_line_clinch` = "GUARDA FECHADA NO 1º ROUND, E O CLINCH PRENDE UM POUCO MENOS" (opcional, não pedi).
- `opp_passive_hits` ("ATRAPALHA: {jeito}") e `opp_passive_misses` não têm "metade": ficam como estão.
- `_hits_open` não cita número (o ×1,25 é balanço, não texto).

## 6. Outros "METADE" no `ui_texts.json` (conferido)
| Chave | Veredito |
|---|---|
| `opp_passive_half` ("ATRAPALHA: {jeito} (METADE)") | **fica**: só é usado para o campeão nacional (Soberano), que é ×0,5 de verdade (`liga_nacional.gd:138`). Não vale para o Açougueiro (a prévia dele usa `opp_passive_hits`). |
| `opp_passive_adv_champion_line`, `reason_opp_adv_champion`, `tip_opp_adv_champion` | ficam (Soberano, ×0,5) |
| `stake_lose`, `hint_legacy` | ficam (outro assunto: Legado) |

Nenhuma versão nova de "metade" é necessária. Atenção ao Programador: se um dia `opp_passive_half` for usado com mult diferente de 0,5, precisa de chave irmã (`opp_passive_less` = "ATRAPALHA: {jeito} (UM POUCO)"); hoje não é preciso.

## 7. Resumo de chaves
- **Já existe, só trocada:** `opp_passive_adv_acougueiro_line`.
- **Novas (26):** 8 dos nós, 6 da janela/mural, 4 de prévia/luta/vitória, 6 falas, `_line_open` e `_hits_open`.
