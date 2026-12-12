# Fase 10c2 (arte do Gato Preto): textos propostos (Roteirista)

Proposta para o Produtor aprovar com o dono. **`data/ui_texts.json` não foi tocado** e nada foi commitado. Tela em MAIÚSCULAS, como as outras 2ªs artes. Sem nada do Naufrágio. Nada revela quem é o vulto.
Os textos abaixo usam o nome **PANO CEGO** (minha recomendação). Se o dono ficar com O LENÇOL ou trocar por outro, é só substituir o nome nas linhas marcadas com `{nome}`.

## 1. Nome da passiva: manter O LENÇOL ou trocar?

Conflitos reais: (1) o **golpe final da noite** (10b) já é `night_move_lencol_name` = "O LENÇOL" e aparece em toda vitória da noite; (2) o Magno tem um lençol branco na entrada; (3) os dois lençóis anteriores cobrem **o ringue** ou **o vulto**, e a passiva cobre **o adversário**. Quem lê "O LENÇOL" na prévia vai achar que é o golpe final de novo.
Os nomes de passivas do jogo são curtos e sem artigo (MÃO RÁPIDA, FINALIZAÇÃO, CANELA, CONTRAGOLPISTA, POR CIMA, CLINCH); "O LENÇOL" é o único com artigo.

| Opção | Nome | Colunas | Prós | Contras |
|---|---|---|---|---|
| A | **O LENÇOL** (manter) | 9 | já está em tudo (escopo, conceito, dados) | mesmo nome do golpe final e quase o do Magno; o jogador mistura os três |
| B | **PANO CEGO** | 9 | casa com o letreiro DEBAIXO DO PANO!; diz o efeito (ele fica cego); sem artigo, igual às outras passivas; não é lençol | "cego" é um pouco seco |
| C | **CAPA CEGA** | 9 | liga com a capa do vulto e com o capuz que ensina | o pano do storyboard é "da família da capa", mas a capa do vulto é outra coisa na tela (cobre ele) |
| D | **ESCURINHO** | 9 | tom de bairro ("ficar no escurinho"), gracinha | não diz o que faz; some a ligação com o letreiro |

**Recomendo B, PANO CEGO.** Motivo: o nome e o letreiro (DEBAIXO DO PANO!) falam a mesma palavra, o jogador junta sem ler; nada repete o golpe final nem o Magno. O golpe final continua **O LENÇOL** (não mexer). Troca só de texto: o id de dados pode continuar `lencol` ou virar `pano`, o Programador decide, a tela não depende do nome.

## 2. A arte e a 3ª escolha de 2ª arte

Cartão da fileira "2ª ARTE (PLANO B)", no mesmo formato dos outros (arte + `ENSINA: {nome}` + passiva). No lugar do retrato do mentor, o capuz no prego, sem rosto.

| id proposto | Texto | Col. | Onde |
|---|---|---|---|
| `art_gato_preto_name` | GATO PRETO | 10 | nome da arte no cartão (como "BOXE", "MUAY THAI") |
| `art_gato_preto_teacher` | O CAPUZ | 7 | valor que entra no `{nome}` de `second_art_taught_by`, dando **ENSINA: O CAPUZ** (15) |
| `passive_gato_preto_name` | PANO CEGO | 9 | nome da passiva (cartão, prévia, HUD) |
| `passive_gato_preto_line` | A CADA {n} GOLPES QUE VOCÊ LEVA, O PANO COBRE ELE {t} S. VOCÊ BATE LIVRE. K.O. ATÉ {k}% | até ~84 | descrição do cartão e da prévia |
| `art_card_gato_preto_fight` | PANO CEGO: LEVOU {n}, O PANO CAI NELE. BATA LIVRE POR BAIXO | 58 | linha curta de luta (equivale a `art_card_muay_thai_fight`, 62) |
| `art_focus_gato_preto` | RESISTÊNCIA ENCHE O PANO MAIS RÁPIDO. FORÇA FECHA | 49 | dica de foco, só se a tela de arte tiver (as outras têm 40–48) |

Tamanhos de referência: `passive_boxing_line` ~66, `passive_muay_thai_line` ~84, `passive_top_control_line` ~105. A linha da passiva cabe. Os números (`{n}`=4, `{t}`, `{k}`) são do Designer, não escolhi nenhum.
O `art_focus_gato_preto` pressupõe que o Designer ligue o pano a Resistência (levar golpe); se o foco for outro, troco a frase. Como 2ª arte o "jeito" vale ×0,6, então a prévia mostra os números já enfraquecidos, como nas outras.

Linha de quem ensina: **ENSINA: O CAPUZ** (15 col., menor que "ENSINA: {nome}" com mentor, que chega a ~22).

## 3. Letreiro e sinais na luta

| id proposto | Texto | Col. | Quando |
|---|---|---|---|
| `fight_pano_banner` | DEBAIXO DO PANO! | 16 | o pano cobre o adversário (limite do storyboard: 16, cabe) |
| `fight_pano_gloved` | PANO CEGO | 9 | nome curto ao lado dos 4 pontinhos no HUD (opcional; se o ícone 9x9 bastar, não precisa) |

Alternativas para o letreiro, se o dono quiser mais curto: `NO ESCURO!` (10) ou `PANO NELE!` (10). Mantenho **DEBAIXO DO PANO!** por já estar no escopo e no storyboard.

## 4. Prévia honesta

A prévia já usa `plan_b_preview_line` = "PLANO B: {passiva}", então com a passiva nova vira **PLANO B: PANO CEGO** (20). Nada novo a escrever. Sobra uma linha só para o Visitante, que não trava nada mas o pano **escorrega na borracha** se o E4 virar trava leve:

| id proposto | Texto | Col. | Condição |
|---|---|---|---|
| `plan_b_pano_slip` | A BORRACHA FAZ O PANO ESCORREGAR | 31 | só se o Designer ativar a trava leve no Visitante (E4); senão, nem grave |

Soberano e Açougueiro: sem texto novo, `plan_b_both_locked` ("ELE TRAVA OS DOIS JEITOS") já cobre.

## 5. Motivo da derrota (quando a passiva está em uso)

Estilo igual aos `reason_passive_*` (curtos, com número).

| id proposto | Texto | Quando |
|---|---|---|
| `reason_passive_pano_short` | O PANO NÃO ENCHEU: SÓ {n} DE 4 GOLPES | você caiu antes de encher |
| `reason_passive_pano_held` | O PANO CAIU {n} VEZES, MAS ELE AGUENTOU | cobriu, bateu, e ele ficou de pé |
| `reason_passive_pano_never_hurt` | O PANO CAIU, MAS ELE NUNCA BAIXOU DE 60% | mesma lógica de `*_never_hurt` |

## 6. Aviso único de ganhar a arte

`night_final_art_notice` **já existe** em `ui_texts.json` (linha 1437): **O CAPUZ APRENDEU UM JEITO** (25). Mantenho: é curto, não revela o vulto e não depende do nome da passiva. Dois acompanhamentos opcionais:

| id proposto | Texto | Col. | Onde |
|---|---|---|---|
| `night_final_art_notice_sub` | NOVA 2ª ARTE: PANO CEGO | 23 | 2ª linha do aviso (para o jogador saber o nome na hora) |
| `night_final_art_notice_where` | ESCOLHA NA PRÓXIMA CHEGADA À ACADEMIA | 37 | só para quem já tinha vencido antes da 10c2 (aviso ao abrir o Esconderijo); sem `lin_mentor` aparece também "COMPRE O MENTOR NA LINHAGEM" |
| `night_final_art_notice_need` | SÓ COM O MENTOR NA LINHAGEM | 27 | quando a arte existe mas o nó `lin_mentor` ainda não foi comprado |

Janela de prêmio do FIM DA LENDA (1 linha a mais, escopo §2.5): usar **`night_final_art_notice`** como a linha extra, abaixo de `world_final_win_line` (38). 25 colunas cabe com folga.

## 7. Tooltip, álbum e estilo

O escopo **não pede** álbum nem estilo novos (nenhuma página, troféu ou calção da 10c2). Só um tooltip:

| id proposto | Texto | Col. | Onde |
|---|---|---|---|
| `tip_gato_preto_unlock` | VENÇA O VISITANTE E COMPRE O MENTOR PARA ENSINAR O CAPUZ | 55 | dica no cartão trancado da fileira 2ª ARTE, se a UI mostrar trancados (hoje os outros cartões não aparecem sem o destrave; se não aparece, descartar) |

## 8. Resumo, para aprovar

- **Decidir com o dono:** nome da passiva. Recomendo **PANO CEGO** (opções: O LENÇOL, CAPA CEGA, ESCURINHO).
- **Novos ids (11 obrigatórios):** `art_gato_preto_name`, `art_gato_preto_teacher`, `passive_gato_preto_name`, `passive_gato_preto_line`, `art_card_gato_preto_fight`, `fight_pano_banner`, `reason_passive_pano_short`, `reason_passive_pano_held`, `reason_passive_pano_never_hurt`, e os reaproveitados (`night_final_art_notice`, `plan_b_preview_line`) sem mudança.
- **Opcionais (dependem de decisão do Designer/UI):** `art_focus_gato_preto`, `fight_pano_gloved`, `plan_b_pano_slip` (só se E4 virar trava), `night_final_art_notice_sub/_where/_need`, `tip_gato_preto_unlock`.
- **Nada muda:** `night_move_lencol_*` (golpe final), `night_final_art_notice`, `second_art_taught_by`, `plan_b_*`.
- **Para o Programador:** `second_art_taught_by` recebe `{nome}` = valor de `art_gato_preto_teacher`; o capuz vem no lugar do retrato. Os números `{n}`, `{t}`, `{k}` vêm do Designer.
- **Originalidade:** nenhum nome tirado de outro jogo; "pano cego" e "debaixo do pano" são expressões comuns do português.
