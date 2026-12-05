# Fase 8b4 (Ringue da Lua: o campeão): textos (Roteirista)

Id: `opp_ringue_campeao`. Nada foi gravado em `data/`: é proposta para o Programador ligar. Tela em MAIÚSCULAS; balões em minúsculas, ≤ 26 caracteres por linha, sem "à", sem "º". Letreiro ≤ 40 caracteres por linha.

## Tom
- Fecha o Ringue da Lua com o mais pesado e o mais calado: um homem de turno longo, que trata a luta como expediente. Fala pouco, em frases de balcão.
- Sem sangue em nenhum texto (só existe no visual dele). Quem perde "fecha o caixa", "vai pra casa", "apaga".
- Vulto sem rosto, sem nome nas falas dos outros. Original: nada de vilão conhecido; o apelido vem do ofício, não de filme.

## 1. O campeão (degrau 3)
| Campo | Texto |
|---|---|
| Nome real (revelado ao vencer) | DERMEVAL NOGUEIRA |
| Apelido | O AÇOUGUEIRO |
| Anônimo (antes de vencer) | O HOMEM DA VISEIRA |
| Cartão fechado (já existe) | ??? / ??? |
| Entrada (letreiro, 2 linhas) | UMA CORRENTE ARRASTA NO ESCURO / E A VISEIRA EMBAÇA A LUA INTEIRA |
| Ficha (Dossiê) | O QUE FAZ: ABRE O AÇOUGUE ÀS 5H E SÓ FECHA DEPOIS DA LUTA. MANIA: PESA O ADVERSÁRIO ANTES, NA BALANÇA DO BALCÃO. |
| Prévia depois de vencer os 2 (já existe `ringue_champ_hidden`) | sem mudança; ao vencer o campeão o nome real aparece |

Visual de apoio (para o Artista, não vai em tela): touca de rede, viseira embaçada, avental branco, galocha, cutelo, corrente com gancho. Rosto nunca à mostra.

## 2. Falas dele (balões)
| Momento | Fala |
|---|---|
| Entrada | hoje o expediente\né mais longo. |
| Vitória dele | fechei o caixa.\npode ir pra casa. |
| Derrota dele | tá bom. o açougue\nabre amanhã mesmo. |

## 3. Prêmios
| Item | Texto |
|---|---|
| Troféu normal | GANCHO DA CÂMARA FRIA |
| Troféu raro (desafio) | CORRENTE DO BALCÃO |
| Título da imprensa | CAMPEÃO DO RINGUE DA LUA |
| Marco na parede do menu | FECHOU O AÇOUGUE DA LUA |
| Variação do capuz/capa (prêmio raro, só visual) | CAPUZ DE VISEIRA EMBAÇADA |

## 4. Desafio
| Chave sugerida | Texto |
|---|---|
| `ringue_ch_campeao` | VENÇA COM [DES]% DA VIDA |
(Se o Designer preferir rounds: VENÇA EM ATÉ [DES] ROUNDS. O texto acompanha o número dele.)

## 5. Recorte do Dossiê (campeão)
| Campo | Texto |
|---|---|
| Manchete | O AÇOUGUEIRO FECHOU MAIS CEDO. A LUA FICOU ATÉ O FIM |
| Testemunha | "ARRASTOU UMA CORRENTE, PESOU O OUTRO E ERROU O PESO. O VULTO ESPEROU." - SEU TIÃO, DA CAIXA-D'ÁGUA |
| Recorte curto (hover) | AÇOUGUEIRO FECHA O TELHADO |

Obs: se a fonte não tiver apóstrofo, "CAIXA DE ÁGUA" (igual à 8b3).

## 6. James (liga nacional, só para quem venceu o campeão e já teve o respeito dele)
| Onde | Texto |
|---|---|
| Fala (balão, no nacional) | vi um sujeito de capuz\nno Ringue. luta igual a vocês. |
| Recorte no Dossiê, manchete | JAMES VIU UM VULTO DE CAPUZ NO RINGUE. COMENTOU QUE LUTA PARECIDO |
| Recorte no Dossiê, fonte | "NÃO FALOU O NOME. NEM EU PERGUNTEI." - JAMES |
Limite do escopo: 1 fala só, diferente das do regional. Ninguém diz quem é.

## 7. Osmar desconfiando (`cl_lenda_*`, coach, `repeat: "once"`, ≤ 26 por linha)
Disparam depois de vencer o campeão. Não concluem nada.
| Fala |
|---|
| ouvi corrente arrastando\nno telhado. era a lua? |
| alguém lavou o telhado.\ncheiro de câmara fria. |

## Complemento (FINAL)

### A. Passiva `adv_acougueiro` (formato e largura iguais ao Blindado e ao Campeão: caixa-alta, 1 linha ~60 caracteres)
| Chave | Texto |
|---|---|
| `opp_passive_adv_acougueiro_name` | CÂMARA FRIA |
| `opp_passive_adv_acougueiro_line` | GUARDA FECHADA NO 1º ROUND, E CADA JEITO SEU PESA PELA METADE |
| `reason_opp_adv_acougueiro` | A CÂMARA FRIA SEGUROU {n}% DA VIDA DELE E TRAVOU SEU JEITO |
| `tip_opp_adv_acougueiro` | lista de 2: "AGUENTE O 1º ROUND SEM SE DESGASTAR" / "NENHUM JEITO SOZINHO RESOLVE. TREINE OS ATRIBUTOS" |
| `opp_passive_adv_acougueiro_jeito` (se a prévia pedir, como as outras) | TODOS OS JEITOS |

Notas: a `_line` tem 61 caracteres (a do Blindado Estudioso tem 70; cabe). "Nota da prévia" = `reason_opp_adv_acougueiro` (usa
`{n}` como o Blindado). Se a `_line` estourar a largura, versão curta: "GUARDA NO 1º ROUND E TODO JEITO PESA PELA METADE" (48).
Troquei o "NO 1º ROUND NÃO SENTE NADA" proposto: dizia mais do que a guarda faz (ela segura 60%, não 100%).

### B. Liga/desliga do capuz de viseira (D5 mudou: escolha na personalização)
Mesmo padrão de `disc_label_*` / `disc_opt_*` (rótulo de 1 palavra, opção curta).
| Chave | Texto |
|---|---|
| `disc_label_hood` | CAPUZ |
| `disc_opt_hood_viseira` | VISEIRA |
| `disc_opt_hood_plain` | COMUM |
Só aparece para quem tem o capuz (desafio cumprido). Padrão ligado ao ganhar; "COMUM" volta ao capuz de sempre. O aviso de prêmio
(`hood_line`, "CAPUZ NOVO: {nome}") segue como está. `ringue_hood_viseira` = CAPUZ DE VISEIRA EMBAÇADA (tabela 3).

### C. Conferência
- `ringue_ch_come_back` = **VOLTE MAIS FORTE**: aprovado como está (16 caracteres, mais curto que
  "CHANCE DO DESAFIO: 0%", então cabe; fala com o jogador sem prometer nada). Sem alterações.
- Busca por sangue, batman, morcego e gotham neste complemento: 0.

## Para o Programador
- Chaves novas em `ui_texts` após o bloco `ringue_*` da 8b3. `opp_ringue_campeao` herda nome/apelido/anônimo da tabela 1.
- A busca por batman/morcego/gotham e por "sangue" nos textos deste arquivo dá 0.
- [DES] só na linha do desafio; não inventei número.

## Revisão de textos do Programador
Versões FINAIS (chaves em data/ui_texts.json). Referência de largura: ringue_occ_lobo = 28 caracteres.
| Chave | Texto final | Nota |
|---|---|---|
| ringue_occ_campeao | DERMEVAL, NA CORRENTE | era 32 caracteres; encurtado para caber como o do lobo |
| ringue_occ_campeao_anon | O HOMEM DA VISEIRA | mantido (par de "O HOMEM DO CRACHÁ") |
| ringue_menu_mark | FECHOU O AÇOUGUE DA LUA | mantido |
| ringue_hood_new | CAPUZ NOVO: {nome} | mantido |
| ringue_james_headline | JAMES VIU UM VULTO DE CAPUZ NO RINGUE. LUTA PARECIDO | cortado "COMENTOU QUE"; ninguém diz quem é o vulto |
| ringue_james_source | "NÃO FALOU O NOME. NEM EU PERGUNTEI." - JAMES | mantido |
