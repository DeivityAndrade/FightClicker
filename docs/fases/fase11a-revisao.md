# Fase 11a — Revisão do Diretor (reencontro e última luta)

Diretor de Jogo, 2026-12-17. Worktree `fase-11`, até `bef93842`.
Base: `fase11-escopo.md` (critérios 1–8 e 14–15), `fase11a-design.md`, `fase11a-storyboard.md`, `fase11a-qa.md`.

## Veredito
**APROVADA COM RESSALVAS.** O bug que travava a tela (B1) e a faísca invisível (B4) foram corrigidos; o resto passa.
As ressalvas são de registro (B2, B3), não seguram a 11b.

## Correções conferidas
| Item | Estado |
|---|---|
| B1 — tela parada depois da fala do John na derrota | corrigido em `bef93842` (aceita ids `final_`/`rematch_`); estado novo `f11a_derrota_jogada` joga a derrota até a janela, 0 problemas |
| Sair no meio da cena segurava a trava 120 s | corrigido em `bef93842` |
| B4 — faísca dos dois toques não se via | refeita 13x13 em 3 quadros (`f900b04e`), visível na captura |
| R2 — verificador não rodava a luta até o fim | resolvido pelo estado `f11a_derrota_jogada` |
| Verificador | 15 estados `f11a_*`, **0 problemas**; `run_tests` verde |

## O que ficou bom
- **Nada muda antes** (foto idêntica à 10f2): a fase final não mexe em quem ainda não chegou ao dojo.
- **Gatilho claro:** ÚLTIMA LUTA grande desde a chegada; prévia com silhueta e "A LASCA NO POSTE É RECENTE." guarda a surpresa sem pista.
- **Luta clara (regra do dono):** em 1.080 lutas, todo gancho veio 1,0 s depois dos dois toques. Com a faísca maior, o aviso lê também
  nos toques seguintes, não só no "TOC, TOC." do primeiro.
- **Derrota explica:** quanto faltou + motivo + dica + VOLTAR AO DOJO. Perder custa zero, tenta de novo na hora. Nada anti-incremental.
- **Reencontro** pulável, toca 1 vez, versão curta de 1,5 s; tom contido (o John não comemora, não transforma).
- Nada de bala, tiro ou sangue na prévia, na cena ou na luta.

## Decisões
**B2 — ESC só pula segurado 0,5 s → fica assim.** É o padrão de todas as telas do jogo; o ESC tocado sem querer não deve pular a cena
mais importante da história. Clique e ESPAÇO já pulam a partir de 0,3 s. O storyboard deve ser lido como "clique/ESPAÇO a partir de 0,3 s;
ESC segurado, como em todo o jogo". Sem tarefa.

**B3 — resultado gravado antes da tela → fica assim nesta fase.** Derrota custa zero; a vitória gravada antes protege o jogador (fechar o
jogo não tira a vitória que o motor já decidiu). Marcar o reencontro no 1º quadro segue a regra de todas as cenas do jogo. O único efeito
ruim é perder uma cena, e isso a 11b cobre (abaixo). Sem tarefa na 11a.

**R3 — cena Vitória final ligada à 1ª vitória → já resolvido no design da 11b.** `fase11b-design.md` prevê a cena **pendente ao carregar**
(`won ≥ 1` sem o marco `cena_vitoria_final` → toca ao abrir o save). **Vira critério do QA da 11b:** fechar o jogo no meio da luta vencida
e reabrir tem de tocar a Vitória final 1 vez, e só 1 vez.

**R1 — 11b no mesmo branch.** O QA da 11b roda de novo `test_fase11a*`, `qa_11a_extras.gd` e `qa_11a_ui.gd` (S1–S9 todos passando).

**R4 — `ui_audit todos` não rodado.** Fica para o fechamento da 11b, que já exige `--estados todos --estrito` (critério 15).

## Fica para a Fase 13 (polimento)
- Nome "john bullet" no R7 pequeno e em minúsculas: avaliar maior/maiúsculas sem mexer na escolha 7 do dono (faixa e posição iguais).
- Ícone pequeno de PASSAR O POSTO no dojo é discreto; só se entende pela dica.
- Pose `gesture_short` quase igual à guarda nos avisos seguintes: reforço visual, se o teste do dono pedir.
- Avisos de JSON com INF/NaN no log (impossível no jogo real): limpar quando houver folga.

## Resumo para o Produtor
- 11a **aprovada com ressalvas**: B1 (trava na derrota) e B4 (faísca) corrigidos, 15 estados com 0 problemas, testes verdes.
- B2 (ESC segurado) e B3 (vitória gravada antes da tela) ficam como estão: são o padrão do jogo e protegem o jogador.
- R3 já tem resposta no design da 11b (Vitória final pendente ao abrir o save); vira critério do QA da 11b.
- Para a Fase 13: nome do John no R7, ícone do PASSAR O POSTO, pose do aviso. Pode seguir com a 11b.
