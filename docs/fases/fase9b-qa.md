# Fase 9b: QA (liga mundial, Bento Arrimo, cinturão mundial, placa DIAS SEM CAIR)

QA, 2026-12-08. Branch `fase-9b` (cf0f8c2..53eadde), worktree `fase-8b`. APPDATA temporário; save real do dono conferido (md5 igual antes e depois). Nada de `scripts/ui/data` foi alterado.

## Veredito: APROVADO (com 1 bug baixo e 3 observações de balanceamento para o Designer)

## Resultados medidos
| Prova | Resultado |
|---|---|
| `tools/run_tests.ps1` inteiro | **TODOS OS TESTES PASSARAM** (inclui `test_fase9b.gd`, guarda do save real, cena principal, cena torta) |
| `ui_audit --estados todos --estrito` (janela 1280x720, monitor 2, 30 fps) | **906 estados, 0 problemas**; ESTRITO 0 achados; `ignore` = **12** (limite 12); 22 capturas `f9b_*` conferidas (ex.: `f9b_entrada_dias`) |
| `foto.gd` worktree x main (920c58d) | **idênticas** (`cmp`, 647.761 bytes) |
| `fase9b_sim.py ident` (48 jogadores, 6 combinações, 10 campanhas) | **48 de 48 iguais** até o 1º campeão nacional (2.620 vitórias comparadas) |
| `fase9b_motor.gd -- honesta nh=200` | prévia x luta real: **pior 3,2 pontos** (meta <= 5) |
| Teto (`fase8b2_sim.py teto`, SIM_NF=8, SIM_STUDY=own) | pior trecho **9,4%** (<= 10%). Observação: esse simulador não inclui os prêmios mundiais nem o ciclo mundial; o `fase9b_sim.py` não tem seção `teto`, então a medida é a da 8b2 (como no QA da 9a). Folga de 0,6 ponto |
| Script de QA `tests/qa_9b_extra.gd` (novo) | **105/105 PASS** |

## Critérios do §12
| # | Critério | Resultado |
|---|---|---|
| 9 | Nada muda antes; data da 1ª luta mundial no complexo | OK: foto igual, `ident` 48/48. Save no complexo com índice 14 mostra Cadeado com data (`fight_day=13`, "PRÓXIMA LUTA MUNDIAL" via estado `f9b_hud_mundial_*` sem problema) |
| 10 | Ritmo 2-4 campanhas, lutas 8-20 s, morto <= 10 min, clique >= 25%, combinações <= 15% (28% aceito) | **OK com ressalvas** (ver observações). 4/s com 2ª arte: medianas 2-5 (JJ Finalização 5, as outras 5 em 2-4); lutas 8,0-19,0 s; morto p90 6:58-8:24 (máx 8:55); clique 90-295%; diferença **26%** (<= 28). 3/s sem 2ª arte: medianas 3-5; diferença **33%** (> 28%) |
| 11 | Honesto e nunca imbatível; prévia x real <= 5 | OK: 3,2 pontos; design mediu 80-96% com melhor tática nos 4 |
| 12 | Osmar o reconhece em 1 fala; momento não muda a luta | OK: `test_fase9b` (mesma semente, mesmo resultado, `screen_seconds` sem o momento; marco `world_champ_seen` sem repetir) |
| P1 | Plano B | OK: `usa_b` correto para as 6 combinações x 2 segundas artes x 4 mundiais; no motor real o plano B nunca piorou a luta em nenhum caso (24 pares) |
| P2 | Placa | OK (ver abaixo) |
| P3 | Campanha seguinte | OK: entrada curta (6,5 s) com `entry_again`, força igual |
| 21-23 | run_tests / ui_audit / teto | OK / OK (0 problemas) / OK 9,4% |

## Cenários para quebrar (`tests/qa_9b_extra.gd`)
- **Save com índice 14**: no complexo abre com o Cadeado e data; fora do complexo (center, garage) vira `move`; 15 e 17 abrem com Pião e Bento; 18, 19, 99 viram `end` (clampado em 18); -3 volta ao 0. Sem erro. `lutar()` contra o Cadeado funciona.
- **Bento derrubado 2 vezes** (campanhas 3 e 4, e uma 3ª na 5, via `aposentar()` e `nova_carreira()` reais): queda dia 40 -> 0; dia 41 -> 1; dia 70 -> 30; aposenta -> `banked` 30; campanha 4 dia 10 -> 40; 2ª queda regrava `{campaign 4, day 12, banked 0}` e `world_belt_again`; campanha 5 dia 1 -> `{5,1,0}`; `world_belts` = 3; salvar/recarregar via JSON mantém a placa; `banked` gigante respeita o teto 99.999.
- **Save v13 sem o campo**: abre igual, placa = lenda 14.976, salvar não inventa o campo. **Campo inválido** (string, array, null, int, `{}`, campanha string, dia negativo, campanha futura, booleanos): removido com aviso, volta à lenda. `banked` negativo, float e 1e30: aceitos e saneados (dias 1, 2, 99.999). Sem texto negativo em nenhum caso.
- **Entrada curta depois da 1ª queda**: 3 combinações de placa, sempre 6,5 s, `entry_again`; dia da queda (0 dias) também curta, texto "0 DIAS SEM CAIR".
- **Pular a entrada**: coberto pelo estado `f9b_entrada_pulada` do verificador (luz volta, banquinho no canto). Não testei pular em cada instante da entrada (montagem, placa, andando) nem pular a placa zerada; risco baixo (`_finalizar_bento` é idempotente pelo guarda `_pre != "bento"`).
- **Plano B contra cada mundial e o Bento**: ver P1. Medida de vitória pela minha amostra (60 lutas, força 85% do degrau) é só um teste de "não piora"; os números de balanceamento valem os do motor do Designer.

## Bugs
| # | Gravidade | Descrição | Reproduzir | Quem corrige |
|---|---|---|---|---|
| B1 | **Baixa** (cosmético; só no dia seguinte a uma queda, em cada campanha) | Placa pintada mostra "1 DIAS SEM CAIR". O texto `legend_sign_one` ("ESTÁ HÁ 1 DIA SEM CAIR") está certo na prévia e na lógica, mas o telão (`ui/tela_luta.gd:2699` `_bm_montar_placa`) desenha dígitos sobre `telao_bento_placa_base.png`, que já traz "DIAS SEM CAIR" pintado | Placa com 1 dia (`placa_dias()==1`) e entrada curta | **Artista** (variante da base com "DIA", ex.: `telao_bento_placa_base_um`) + **UI/UX** (usar quando `dias == 1`). Não bloqueia a fase |

## Observações para o Designer (não são bugs)
1. **3 cliques/s** (§8.6): medianas 3-5 (JJ Finalização 5, Boxe Contragolpista 5 com p75 = 10 campanhas e 492 min de tempo); diferença entre combinações **33%** (> 28% aceito). Fora da meta de 2-4 em 2 de 6 linhas. Cliques mais lentos pesam mais; decidir se aceita.
2. **2ª arte** (§8.6): custo da 2ª arte não aparece como atraso (JJ Finalização 380 min com ou sem). Mas o plano B contra o Bento só deu vitória em 4 de 50 (Boxe Mão + Finalização), 36/36 (Contragolpista + Canela), 42/44 (Clinch + Finalização); **JJ e Muay Thai Canela com a 2ª arte escolhida pelo robô: 0 vitórias**. Coerente com o D6 da 9a (JJ), mas MT Canela + Mão rápida não ajuda.
3. **Bento x1,08** (§8.6): não foi medido nesta rodada (decisão sua; o x1,15 gravado já tem JJ Finalização em 5).
4. Teto: ver nota acima (simulador sem os prêmios mundiais).
5. `belt_world_unlock` diz "VOCÊ ESTÁ NO TOPO DA LIGA" (o design citava "TEMPLO NA MONTANHA LIBERADO"): decisão registrada do Produtor, já na API.

## Riscos
- Dia 1 de campanha nova soma +1 dia na placa (banked 30 vira 31): coerente com o §5, só registrar.
- Teto com 0,6 ponto de folga (herdado da 8b2).
- Arquivos novos deixados por mim: `tests/qa_9b_extra.gd` (não comitado). Os `.import`/`.uid` modificados no status são anteriores ao meu trabalho.

## Conclusão
**Pronto para o Diretor revisar.** Um bug baixo (B1) para Artista/UI/UX, sem bloquear; observações 1 e 2 vão para o Designer decidir com o dono.
