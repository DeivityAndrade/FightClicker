# Fase 11b — QA

Testado sobre o HEAD 8017bc06 da branch fase-11. Os testes do QA estão no commit 0605aa9e.
O Produtor transcreveu este relatório a partir da mensagem do QA.

**Veredito: NÃO está pronta para o Diretor.** Há 1 bug crítico e 1 médio.

## Bugs

### B1 — CRÍTICA (`ui/fluxo.gd`): o LUTAR da prévia não faz nada
- **Onde:** acontece na ÚLTIMA LUTA e na REVANCHE.
- **Causa:**
  1. `Fluxo._abrir()` liga `modal_aberto = true`.
  2. `_lutar_final` e `_lutar_revanche` chamam `final_lutar` / `revanche_lutar` antes de `_fechar()`.
  3. `pode_agora()` e `revanche_pode_agora()` recusam porque o modal está aberto, e devolvem `{}`.
- **Origem:** o bug vem da 11a. Os testes da 11a chamavam a API direto, sem passar pela janela, então não pegaram.
- **Prova de correção:** em `qa_11b_ui.gd --so=U7`, o caso "U7 LUTAR leva à luta" tem que passar.

### B2 — MÉDIA (`ui/cena_ui.gd`): rever os créditos pela foto no dojo também toca o epílogo
- **Causa:** `_ao_cena_terminada` chama `_fim_da_cadeia()`, que zera `_rever` antes de chegar o `proxima_cena("fim_epilogo")`.
- **Efeito:** o epílogo toca de novo e `_fim_da_cadeia` roda duas vezes. Na garagem o erro não aparece, porque ela usa `_sem_epilogo`.
- **Prova de correção:** U3[dojo] tem que passar.

### B3 — BAIXA: lâmpada errada no V7
O prop `lamp` da arena (posição 306,62) continua na tela depois do `stage_cut`. Fica cerca de 20 px longe do lugar da lâmpada da garagem.

## Pontos levantados pelo Produtor

### Balão do V7
**Não acontece no jogo real.** Nenhuma fala acontece no V7. O balão que aparece na captura vem do `ui_audit`, que adianta o relógio da cena.

O problema existe em potencial: se um dia houver fala no V7, o balão pode passar da borda. **Sugestão:** limitar o balão ao retângulo da câmera em `ponto_da_foto`.

### Observação (Designer)
A chance de vencer a revanche varia com a mistura de atributos do jogador:

| Mistura | Chance |
|---|---|
| Mistura real do jogo | 64–78% |
| Atributos iguais e extremos | ~97% |

## Resultados
- **`run_tests`:** passou inteiro. As falhas antigas de `test_fase10d2` e `test_arvore_apos_derrota` não se repetiram.
- **`qa_11a_ui`:** 31/32. A S9 falha como já se esperava, porque na 11b a 1ª vitória toca a cena em vez da janela. **O teste precisa ser atualizado.**
- **`ui_audit --estrito`:** 50 estados (`f11a_*` + `f11b_*`), 0 problemas, IGNORE 7.
  - Ficaram de fora o `todos` e os estados antigos puros.
- **`foto.gd`:** idêntica à da main.
- **Save real do dono:** o md5 é o mesmo antes e depois.

## Critérios
| Critério | Resultado |
|---|---|
| 9 | OK |
| R3 | OK |
| 10 | OK, menos o "rever" (B2) |
| 11 | OK |
| 12 | Lógica OK; a tela falha (B1) |
| 13 | OK |
| Foto nos 5 locais | OK |
| Save sujo | OK |
| 14 | OK |
| 15 | Parcial |

## Riscos
- O `ui_audit` nunca clica em LUTAR. Falta um teste que clique no botão da prévia.
- As capturas de V7/V8 feitas pelo audit adiantam o relógio. Use `qa_11b_real.gd` para ver em tempo real.

## Testes novos
| Arquivo | Resultado |
|---|---|
| `tests/qa_11b_extras.gd` | 325/325 |
| `tests/qa_11b_ui.gd` | U1–U7 |
| `tests/qa_11b_real.gd` | — |

## Reteste (QA, commit 5da443ff)
- `tests/qa_11b_ui.gd` U1-U7 inteiro: **83/83**, 0 SCRIPT ERROR. U3[dojo] (rever créditos toca só os créditos) e U7 (LUTAR da prévia leva à luta) verdes: B1 e B2 corrigidos.
- U1 ajustado no teste (a cena começa sozinha pela pendência e já corre em tempo real): vitória final 19,44 s, créditos 24,0 s, epílogo 2,6 s.
- Captura em tempo real (`tests/qa_11b_real.gd`, V7 em 15,0 s): a lâmpada da arena sumiu (B3 corrigido). Nota: a lâmpada própria da garagem também não aparece no V7; confirmar com a Arte se é intencional.
- Não rodei run_tests (já passou). Save real do dono não foi tocado.
- Veredito: pronto para o Diretor revisar.
