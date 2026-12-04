# Fase 8b2 (Complexo Pico Azul) - Relatório do QA

Branch `fase-8b`, commit d9d6c73. QA em 2026-12-03/04. Save real do dono não tocado (APPDATA temporário por processo; o guarda do `run_tests.ps1` confirmou "igual antes e depois").
Tudo rodou em paralelo, cada processo com saída e APPDATA próprios.

## Veredito: APROVADO (sem bug bloqueante; 3 observações para o Diretor)

## Rodadas automáticas
| Item | Resultado |
|---|---|
| `tools/run_tests.ps1` completo | **TODOS OS TESTES PASSARAM** (inclui `test_fase8b2.gd`, cena principal, guarda do save real) |
| `ui_audit --estados todos --estrito` (1280x720, `--position 1950,40 --max-fps 30`) | **744 estados, PROBLEMAS 0** (inclui os 25 `f8b2_*`) |
| `foto.gd` branch x `origin/main` (worktree da main) | Só diferem 18 linhas: `arvore_mapa` / `arvore_mapa_info` (a região ELITE e os nós `elt_*` agora existem no mapa, fechados/escondidos). Resto igual (dinheiro, treino, liga, rng, hash do save). Esperado |
| `fase8b2_sim.py estadia` (amostra reduzida: 4 jogadores x 12 campanhas, 4/s, Boxe Mão rápida, JJ Finalização, MT Canela) | Tempo morto nos 10 min: p90 1:58/2:10/1:56... máx 3:39 (só com aparelho/reforço/loja: p90 até 4:56). Meta <= 10 min: OK. Nenhuma estadia sem dinheiro; menor saldo ao vencer o campeão $435.995. 1 clique = 69-295% da renda. |
| `fase8b2_sim.py teto` (reduzida: `SIM_NF=8`, `SIM_STUDY=own`) | **Pior trecho 9,4% (JJ Por cima 4/s, CENTRO 0, tudo_max, opp_reg_2) <= 10%**. O design mediu 8,1% com 24 jogadores; com 8 sobe 1,3 ponto. Passa, mas com folga pequena (ver Riscos) |

Limites da amostra: com 12 campanhas e a 1ª mudança na campanha 7-9, só se veem 3-5 campanhas depois dela. Por isso as colunas "ELITE fecha" e "respeito" saíram "nunca" na mediana em algumas linhas: é corte da amostra, não prova de falha. O design mediu 20 campanhas (fecha em 4-7). Não repeti com a amostra cheia.

## Critérios de aceite (design §10 / escopo 7-10)
| # | Critério | Resultado | Evidência |
|---|---|---|---|
| 1 | MUDAR só com o cinturão nacional; com ele e $100.000 leva ao complexo; tempo morto p90 <= 10 min | OK | Teste QA: sem cinturão `estado_mudanca()="locked"` e `mudar()` recusa; com cinturão e $99.999 `"missing"`; com $100.000 `"ready"`, muda, cobra, e mudar de novo no complexo recusa. Sim: p90 <= 4:56 |
| 2 | Legado: ELITE só com `elite_reached`; nenhum nó antigo muda; fecha em 4-7 campanhas | OK (fechamento só pela amostra do Designer) | `git diff origin/main --stat` não lista `skill_tree.json`, `center.json`, `generators.json`, `training.json`, `league_*.json`. Teste QA: com 60.000 de Legado e sem `elite_reached`, nós `elt_*` escondidos no mapa, `comprar_no("elt_catraca")` e `("elt_pico")` recusam, região ELITE fechada. Captura `f8b2_mapa_elite_aberto.png` boa |
| 3 | Respeito: 1 vez, pulável, <= 20 s; depois `rival_jr_*` e cartaz assinado | OK | Teste QA: 5 balões; escrita de cada um 1,84-2,18 s (+0,4 s cabe nos 3,5 s do balão, `duracao_fixa` nunca corta o texto); 5 x 3,5 = 17,5 s <= 20. 2ª vitória em outra campanha: não repete. Salvar e recarregar: não repete. Derrota: sem respeito e sem cartaz. Cartaz vazio antes e preenchido depois. Pular: botão PULAR visível (`f8b2_respeito_pular.png`) e coberto por `test_fase8b2.gd`. `rival_jr_*` e regional: cobertos por `test_fase8b2.gd` (PASS) |
| 4 | Teto <= 10% | OK, margem pequena | 9,4% (amostra 8). Design: 8,1% (24) |
| 5 | Nada muda antes: foto igual até o campeão | OK | `foto.gd`: só `arvore_mapa*` (ELITE no mapa). Testes: save 8b1 sem campos elite carrega, roda 30 s, MUDAR "ready", muda |
| 6 | `run_tests` verde; `ui_audit --estrito` 0 | OK | acima |

## Testes de quebrar (script fora do projeto: `scratchpad/q8/qa_f8b2.gd` e `qa_osmar.gd`)
- Compra sem dinheiro: Comissão com treino 0 e reforço sem treino recusam. 300 compras seguidas da Comissão com treino 1e300: custo e treino finitos, save sem `inf`/`nan`. PASS.
- Save 8b1 antigo (sem campos elite, no centro com cinturão): carrega, continua e muda para o complexo, ligando `elite_reached`. PASS.
- Campos elite ruins (-5, 1e300, "x", null, [], {}, 3.7, true, -1e18, NaN) em `elite_reached`, `elite_campaign`, `respect_campaign`, `elite_staff`, `crew_upgrades` (id estranho), nível de melhoria: carrega sempre; `elite_campaign` vira inteiro >= 0; NaN na Comissão vira 0; Comissão 1e15 em save no complexo é limitada; avisos no console ("Gerador do centro fora do centro: zerado", "Reforço desconhecido: descartado"). PASS.
- Osmar: 1ª chegada fala `cl_primeiro_complexo` (única). Voltando ao complexo (outra campanha, 1ª já vista) toca `complexo_volta_*` e não repete a 1ª. PASS (com `_ultimo_comentario` antigo; ver observação 3).
- Dois falsos alarmes meus (teste mal montado, não bugs): "derrota e depois vitória" (a derrota encerra a luta; reabrir exige novo estado) e a fala de volta em headless logo no começo (ver obs. 3).

## Capturas `f8b2_*` (q8/audit_out)
Vistas: complexo cheio, EQUIPE com Comissão e reforços, mapa ELITE aberto, respeito, MUDAR pronto. Tudo legível, nada cortado a olho, textos centralizados.
Observação visual (baixa): em `f8b2_mudar_pronto.png` o título "COMPLEXO PICO AZUL" do cartão do MUDAR encosta na faixa vermelha do topo do cartão (parte de cima das letras parece comida pela faixa). O verificador não acusa. Dono: UI/UX, olhar de perto.

## Bugs
Nenhum bloqueante.

## Observações / riscos
1. Teto com folga de 0,6 ponto (9,4% na amostra de 8). Se o Designer mudar números da ELITE, remedir com 24.
2. Amostra do simulador de estadia reduzida: fechamento da ELITE e respeito em 4-7 campanhas não reconferidos (só o do Designer, 20 campanhas).
3. Fala de volta ao complexo (`complexo_volta_*`, repetível) espera a vaga no máximo `defer_max_seconds` (15 s) e só toca se já passaram 60 s do último comentário. Se a chegada acontece logo depois de outro comentário (ex.: comentário da arte), a fala some. É o mesmo padrão do centro (8a2), logo comportamento aceito, mas o Diretor pode querer `persiste` nessas falas.
4. Foto da 8b2 vs main difere nas 18 linhas do mapa da árvore: confirmado esperado.
