# QA da 9a2 (segunda arte, plano B, LINHAGEM, mentor, prévia honesta, minigame com 2 artes)

Branch `fase-9a2-telas` (52c2a3a). APPDATA isolado; o save real do dono não foi tocado (guarda: 4/4 PASS).

## Veredito: APROVADO

Nenhum bug encontrado. Nenhum item para corrigir.

## Resultados
| Item | Resultado |
|---|---|
| `tools/run_tests.ps1` inteiro (59 testes + cena torta + cena principal 120 frames + guarda do save) | TODOS PASSARAM, 0 FAIL, rodado em paralelo com o verificador, sem falha por tempo |
| `test_fase9a2` (lógica: 180 casos, T14, save, mentor, prévia x luta) | PASS |
| `ui_audit --estados todos --estrito` | 884 estados, **PROBLEMAS 0**, placar de ignore = **12** (meta <= 12) |
| Capturas da 9a2 (23 estados `f9a2_*`) | Vistas: janela da arte, prévia com selo PLANO B, fala do mentor, mapa com LINHAGEM. Nada torto nem cortado |
| QA próprio `tests/qa_9a2_fluxo.gd` | 43/43 PASS |

## Critérios (design 9a §13/§15 e api 9a2)
- **Sem o nó `lin_mentor`:** fileira não existe, `escolher_arte(..., "boxing")` é recusado sem mudar nada, escolher normal funciona, mural sem `teaches`, sem fala. OK.
- **Escolher NENHUMA (`""`):** segunda vazia, `last_second_art` vazio, save sem o campo, sem fala. OK.
- **Opções:** 2 opções para Muay Thai, 1 para Boxe (a própria arte fora), nenhuma marcada de início; `auto` lembra a última válida e, se ela virou a principal, cai em nenhuma. 2ª igual à principal e id inexistente são recusados. OK.
- **Mentor:** 2 balões, sem `{}` sobrando, todos <= 50 caracteres; a fala fica pendente até `fala_mentor_dita`. OK.
- **Save:** v13 sem os campos novos abre sem 2ª arte; ida e volta em disco mantém a 2ª arte; tirar o nó e carregar descarta a 2ª arte (aviso no log, esperado). 200 escolhas seguidas nunca deixam 2ª == principal. OK.
- **Açougueiro:** `both_locked` com Boxe+qualquer, motor principal nas 3 táticas ("ELE TRAVA OS DOIS JEITOS"). OK.
- **Trocar de tática:** `previa()`/`risco_tatica()` funcionam nas 3 táticas; trocar de tática com a luta já gravada não muda a tática, nem o `plan_b`, da luta. OK.
- **LINHAGEM:** fechada sem cinturão nacional, aberta com ele; comprar sem herança falha; comprar com herança desconta (100.000 -> 95.000). OK.
- **Telas e letreiro PLANO B, mural "ENSINA", vitória "VENCEU NO PLANO B":** presentes no verificador (`estados_9a2.gd`) e sem problema.

## Observações (não bloqueiam)
1. Prévia, cartão da passiva do plano B: a última linha ("2 EM 10 VITÓRIAS POR K.O.") fica colada na borda de baixo do cartão. O verificador não acusa; vale o UI/UX dar 1 px de respiro se for mexer na tela.
2. `data/league_world.json` está modificado no worktree (trabalho do Designer da 9b, em paralelo). Não é da 9a2: a bateria passou com ele assim, mas ele não pode entrar no PR da 9a2.
3. O arquivo `tests/qa_9a2_fluxo.gd` é novo e não foi comitado (instrução do Produtor).

## Riscos
- Balanceamento do plano B não foi remedido por mim: confiei em `test_fase9a2` (prévia x luta <= 5 pontos, T14 com e sem 2ª arte), que passou.

Pronto para o Diretor revisar.
