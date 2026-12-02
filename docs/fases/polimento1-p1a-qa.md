# Polimento 1, P1a: relatório do QA

Branch `polimento-p1a-jj`, commit 7ea4e64. QA em 2026-12-02. Todas as rodadas com `APPDATA` temporário (save real intocado; o guarda do `run_tests.ps1` confirmou).

## Veredito: APROVADO (sem bugs bloqueantes; 2 observações menores)

## Provas
| Prova | Resultado |
|---|---|
| `tools/run_tests.ps1` | **TODOS OS TESTES PASSARAM** (sem `FAIL`/`SCRIPT ERROR`; só os `WARNING` esperados dos testes negativos) |
| `tools/refatoracao/foto.gd` vs origin/main (177c5c3, worktree temporário já removido) | **idêntica**: SHA256 `D5653653...DB99` nas duas, 716 linhas |
| `ui_audit --estrito` nos 9 estados pedidos | **ESTADOS 9, PROBLEMAS 0**; ESTRITO 0 achados; placar de ignore 5 (meta <= 15), todos com motivo |
| Capturas olhadas | f5_gym_boneco_foco, f5_chegada_boneco, p1a_bjj_sopa, p1a_bjj_chao(+tira, l0, centro, centro_tira), f6d_numeros_bjj_critico, f8a2_centro_cheia_jj: nada cortado nem torto |

## Critérios de aceite do P1a
1. **Só o crítico grande, normais pequenos, tela legível (clique rápido + Metrônomo):** OK. `p1a_bjj_sopa` e `p1a_sala_sopa` passam a conferência embutida (normais <= 1x, crítico >= 2x, normais vivos <= NUM_MAX_NORMAIS). Ver observação 1 sobre legibilidade.
2. **Aparelhos de arte com o mesmo estilo de número:** OK. `f6d_numeros_bjj` e `_critico` limpos; no boneco do JJ o crítico sai grande ("+360 RESISTÊNCIA!") e os outros atributos pequenos.
3. **Luta: grande só no crítico/forte:** coberto pelo estado `p1a_luta_sopa` e pela suíte; **não rodei esse estado na captura** (não estava na lista pedida).
4. **Chão do JJ:** OK. Tiras `p1a_bjj_chao_tira` / `_l0_tira` / `_centro_tira` mostram entrada, 5 posições (guarda, por cima, cem quilos, montada, chave de braço), arte no estilo do jogo, boneco azul claro no l1 e vermelho no centro. Nenhum soco no boneco com a folha do chão.
5. **foto.gd idêntica:** OK (acima).
6. **ui_audit 0 problemas:** OK.
7. **Caixote (campanha 2 e 3):** coberto pelo teste novo do caixote na suíte (verde); sem reteste manual extra.

## Tentativas de quebrar (script `qa_p1a.gd` / `qa_p1a_b.gd` no scratchpad, headless, cena principal real)
Todas passaram, sem erro de script:
- 200 cliques em ritmo irregular (20 a 110 ms) com auto-soco do Metrônomo a cada 3: entrou na guarda, posição sempre em 0..4, parado volta a `fighter_jj_hold_disc` e respira.
- Trocar de aparelho no meio da passagem (`clicar` e `definir_foco` 30 ms depois): lutador e boneco saem do chão (`fighter_run_disc`, `grappling_dummy_l1_rest_gym`), `_jj_entrou` volta a false; ao voltar ao foco o lutador está de pé.
- 6 rodadas de duplo clique + vai-e-volta de foco entre boneco/corda/saco: sem travar, termina de pé, pos 0.
- Luva 1..4 trocada em plena posição: usa `fighter_jj_hold_glove_lN_disc` (as folhas de luva existem). Nível 5 (não existe no jogo, só testei) cai em `fighter_jj_hold_disc`, sem erro.
- Centro durante o chão: usa `grappling_dummy_l1_jj_hold_center`.
- Comprar a melhoria do boneco no meio do chão: continua em chão (`..._l1_jj_hold`), sem erro.
- Sucessão (`nova_carreira` após derrota) com o lutador no chão: volta `fighter_idle_disc`, `_jj_entrou` false, foco no saco; cliques seguintes normais.
- Trocar o visual do discípulo e clicar/alternar foco 10x: sem erro.
- Boxe (pera) e Muay Thai (saco de chute): continuam com `fighter_punch_disc` / `fighter_low_kick_disc`, sem `fighter_jj_*`.

## Observações (não bloqueiam)
1. **Sopa no aparelho de 3 atributos:** em `p1a_bjj_sopa` (7 cliques/s + Metrônomo) os números pequenos de FORÇA/AGILIDADE/RESISTÊNCIA se sobrepõem em parte e um "00" fica pendurado atrás de outro. Respeita o limite do jogo (NUM_MAX_NORMAIS) e o crítico se destaca; só fica apertado. Gravidade baixa; se o dono reclamar, abrir o espaçamento vertical dos números divididos.
2. **Atraso do contato com troca de foco:** o número, a tremida e o som do clique no chão saem num timer (~2 quadros). Se o jogador trocar de aparelho nesse intervalo, o número ainda sai (no ponto do clique) e o `_impacto` pode aparecer no ponto do boneco já guardado. Efeito de 80 ms, não vi dano visível. Gravidade muito baixa.

## Riscos
- Os timers do contato não são cancelados ao sair do foco (observação 2); inofensivo hoje, mas qualquer efeito futuro ligado a `_impacto` deve lembrar disso.
- Meu teste de sucessão não reentrou no foco do JJ na campanha nova (a arte é reescolhida pelo jogador, o que o script não simulou); a lógica de `_aplicar_arte` zera `_jj_entrou` ao sair do foco e foi confirmada pelo caminho acima.

## Para o Diretor
Pronto para o Diretor revisar.
