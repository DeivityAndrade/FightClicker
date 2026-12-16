# Fase 10e2 (O DONO DO TORNEIO: O COBRADOR e O CREDOR) - relatório de QA

QA, 2026-12-15. Branch `fase-10e`, **commit testado 547e7c27** (o pedido). Ver o aviso sobre o HEAD no fim da seção "Execuções". APPDATA temporário em
todas as rodadas; o save real do dono conferido por hash antes e depois (igual: `F63E8D61...`). Nada ficou em segundo plano.

## Veredito
**REPROVADA POR 2 BUGS DE LUTA CLARA (média) + 2 baixos.** Regras, números, dados, textos, escada, save, sons e regressões passaram. O que falta
é tela: o **fio dourado da alma é fino e curto demais para ler** (o que o Produtor já suspeitava) e o **relicário acende depois que a alma já
voltou** (24% das almas que voltam). Pronta para o Diretor só depois de B1 e B2 (B3 e B4 podem seguir como polimento).

## Execuções
| O quê | Resultado |
|---|---|
| `tools\run_tests.ps1` SOZINHO no commit 547e7c27 (cópia limpa, 72 grupos) | **TODOS OS TESTES PASSARAM** (exit 0) |
| Cena principal `--headless --quit-after 300` | exit 0, 0 erros, 0 avisos |
| `ui_audit --position 1950,40 --max-fps 30 --resolution 1280x720 --estrito`, **144 estados** (f10e2_*, f10e1_*, f10d1_*, f10d2_*) | **PROBLEMAS 0**; estrito 0 achados em todas as regras; placar ignore **4** (meta <= 15, todos com motivo) |
| `tests/qa_10e2_extra.gd` (novo, headless) | **106 de 106** (ver abaixo) |
| `tests/qa_10e2_luta.gd` (novo, luta real em janela, por quadro, com capturas, sons e troca) | 17 lutas: 1ª vez (vinheta + troca 3 s), pulo da troca, 2ª vez (troca 1 s), derrota na fase 1 e na 2, O LENÇOL |
| `tests/qa_10e2_jj.gd` (novo, headless) | D12, tela inteira, atraso da volta da alma |

**Aviso importante para o Produtor.** Enquanto eu testava, o branch `fase-10e` recebeu 3 commits do 10f1 (docs/textos do dojo, HEAD 884df11e). Minha 1ª
rodada completa do `run_tests` pegou o HEAD novo no meio e **falhou em 2 grupos** (`test_ronda` e "cena principal com erros") por **uma fala do dojo**:
`data/dialogos.json` -> `dojo_volta_1` tem 27 caracteres (máx. 26): "o papel ainda tá em branco." (commit 884df11e, texts(10f1)). **Não é da 10e2**
(no 547e7c27 não existe) mas **bloqueia o `run_tests` do HEAD atual** (B4). Para provar o 547e7c27 criei uma cópia detached fora da pasta
(`git worktree add --detach` no meu rascunho, removida no fim) e rodei tudo nela.

## Critérios (design §13 e escopo 16-20) e pontos pedidos
| # | Ponto | Resultado |
|---|---|---|
| 1 | **Luta clara: o saque** | OK. Em luta real o aviso (`draw_warn`) cai em S e o saque (`draw`) em S + 1,000 s (0,9 -> 1,9 e 7,2 -> 8,2 medidos). Som da espora em S e S + 0,5; o texto "BATA ANTES DELE!" sai no 1º aviso. Ressalva: a pose é a folha `heavy` 0-7 (mãos abertas à frente, base larga, aba baixa); os primeiros 0,2 s são `draw_warn` ou, se você acabou de bater, o `hit` de reação. Ver "mão no coldre" abaixo |
| 1 | **Duelo cortado** | OK. Saque cortado em 1,8 s (aviso 0,9 s): `draw_broken` + "DUELO CORTADO!" + números dourados; sons `dono_draw_broken` no mesmo quadro. 749 cortes no motor em massa, 0 sem golpe forte seu antes |
| 1 | **Troca de fase** | OK. Ele cai de costas, o chapéu rola (`hat_roll` em 0,15 s), a pistola derrete (`pistol_melt`+`ember` em 0,5 s, arena passa de sol a brasa), levanta (`rise` em 1,5 s), a barra enche, nome e retrato viram O CREDOR, letreiro "2ª FASE: O CREDOR" aos 2,25 s. Lê sem explicação. Ver §2 |
| 1 | **Agarrão e alma** | **Lê pela barra, relicário e texto; NÃO lê pelo fio dourado** (B1) e o relicário erra em 24% das voltas (B2) |
| 1 | **O fio dourado precisa ser visível** | **FALHOU (B1)**. Medido em luta real: o fio tem 1+1 px (Y2 e Y1) na base 640x360, **largura máxima 22-23 px** (nunca cobre o caminho do peito à mão, que tem ~60 px) e vive **0,3 s** (9 quadros a 30 fps), uma vez de ida e uma de volta. É um "cometa": a ponta anda até o destino e a cauda a segue, então o fio inteiro nunca aparece. No instante do agarrão o número do dano (vermelho/dourado grande) cai exatamente em cima. Na captura do `ui_audit` (`f10e2_luta_alma_sai`) só se vê um ponto amarelo de ~2 px; no ampliado 4x do meio do voo aparece uma linha creme fina colada ao peito do discípulo. O único sinal dourado que se vê bem é o **relicário aceso no cinto** e o texto "BATA! ELA VOLTA!" |
| 1 | **Sinal >= 1,0 s antes do saque e >= 0,8 s antes do agarrão, também com O LENÇOL** | **OK no motor**: 2.520 lutas (6 combinações x motor normal e O LENÇOL x 7 forças x 3 táticas x 10 sementes) mais os 100 casos: aviso mínimo **1,0000 s** (fase 1) e **0,8000 s** (fase 2); **0** saques/agarrões/cortes com o pano em cima durante o aviso; 0 avisos antes de 0,35 s. Vigia: lanterna -> eco mínimo **0,8000 s** em 90 lutas no jogo real. **Observação (não é bug): no jogo real O LENÇOL nunca aparece contra o dono** (o dono não trava nada, então o plano B nunca abre: 0 de 90 lutas com plano B e 0 com pano), logo o brilho `fx_signal_holster/ember` por cima do pano só existe no motor e nos estados do `ui_audit`; contra o Vigia (que trava) o pano é possível. Brilhos conferidos nas capturas: lanterna (círculo dourado sobre o pano, bem visível), coldre (ícone dourado sobre o pano, visível) e **brasa (anel vermelho sobre pano preto: fraco)** |
| 1 | **Nada sob o letreiro do round** | OK. 0 quadros com aviso de texto sobre letreiro em todas as lutas em janela; 0 avisos começando em faixa de letreiro nas 2.520 lutas; troca nunca divide a tela com letreiro (teste T5 do projeto) |
| 1 | **Aviso de 0,2 s da mão no coldre (UI/UX)** | **Continua claro**, com a ressalva acima: o sinal não é só os 0,2 s do `draw_warn`: são **1,0 s** de som (espora em S e S+0,5) e **0,8 s** da pose `heavy` 0-7 (base larga, mãos abertas, aba baixa). Medido: a pose muda de `idle` para `heavy#0` em S + 0,2 s e fica até o contato (8,17 s), ou seja o jogador vê a mudança por 0,8 s. Se o `hit` de reação cai em S, a pose de aviso só começa em S + 0,2 e o som é o único sinal nesses 0,2 s. A pose "mão acima do coldre" em si é ambígua (parece alcançar/agarrar com as 2 mãos), mas o contexto (espora + texto na 1ª vez + tirinha da prévia) resolve |
| 2 | **Troca: 3 s na 1ª vez, 1 s depois, pulável, vida passa** | OK. Medido em tela: 1ª vez 3,00 s (de 0,3 s a 3,0 s ativa); depois 1,00 s (0,70 s ativa); pulada em 0,6 s: o resultado é idêntico (win, t_end), a fase 2 entra com "LUTEM!", barra dele 1,000, barra do jogador **0,616 = a da fase 1** (`life_start_2`). O letreiro "2ª FASE" não aparece quando se pula (aceitável) |
| 3 | **100 casos** | OK (T1 do projeto: GDScript = Python nos 100; 5 desafios, 73 com fase 2, 55 cortes, 37 almas, 29 voltaram) |
| 3 | **No máximo 2 almas** | OK. 0 lutas com mais de 2 almas em 2.520 + 100 casos; teste unitário do teto (T6) |
| 3 | **Barra dele sobe 12% e a alma volta** | OK. Cura de toda alma entre 0 e 12% da vida máxima dele; `soul_back.player_gain` = dano do agarrão e `opp_loss` = cura gravada, **0 divergências** em massa; volta sempre dentro da janela (T, T + 1,0 s]. O 24% do B2 é visual, não de conta |
| 3 | **Desafio `ko_soul`** | OK (T9: 5 casos marcados, só eles; troféu raro "RELICÁRIO ACESO") |
| 3 | **Escada com 22** | OK (22 adversários; dono = índice 21; vencer leva ao 22 = CAMPANHA COMPLETA) |
| 3 | **Cartaz PROCURA-SE na vitória do Vigia, sem o fecho** | OK. Capturado (`f10e2_cartaz_vigia`): retrato do discípulo, "VIVO. A ALMA SE ACERTA NO RINGUE.", "DIA 7"; `secret_close_line` ausente; a prévia do Vigia não anuncia o cartaz; antes do Vigia vencido não há verso nem cartaz |
| 3 | **Verso da ficha** | OK (visível só depois do Vigia vencido; texto "EM CASO DE DERROTA, A ALMA FICA COM A ORGANIZAÇÃO.") |
| 3 | **RECOMPENSA: PAGA, aviso do dojo e Osmar** | OK. Em 3 vitórias seguidas: título 1 vez, aviso do dojo 1 vez, fala do Osmar 1 vez ("devolveram a sua alma. / que letra miúda, garoto."). Captura do prêmio: carimbo "RECOMPENSA: PAGA" sobre o cartaz (legível; vermelho sobre o rosto), "DOJO NO FIM DA REALIDADE LIBERADO" em marrom |
| 3 | **Motivos de derrota com a fase** | OK nos 4 motivos e nas 2 janelas (capturas `f10e2_fim_f1`: "O SAQUE ENTROU / CAIU NA 1ª FASE"; `f10e2_fim_f2`: "O CREDOR AGUENTOU MAIS QUE VOCÊ / CAIU NA 2ª FASE / ALMA DEVOLVIDA: REGULAMENTO"). Dois defeitos de texto no B3 |
| 3 | **Dossiê** | OK: ficha com os 2 retratos, rap, manchete, testemunha, recorte, carimbo "VENCIDO NA 3ª CAMPANHA" e o desafio; `dossie` com a ficha do dono (`name_f2` "O CREDOR", `portrait_f2`) |
| 3 | **Estante com 8 troféus** | OK (captura `f10e2_estante`: 4 do beco + 4 secretos; 8º = relicário aceso) |
| 3 | **Save v13 antigo e save da 10e1 completo** | OK. Save da 10e1 completo (índice 21, sem data): o dono é o próximo e a data vira hoje + 6; a prévia abre; a luta é a 1ª (vinheta completa). Save com índice 22 sem o dono vencido carrega (estado "end"). Antes do Vigia: o próximo continua sendo o Vigia. Saves sujos: ficha do dono com string/negativo/1e300/lista/null/vazio/campos extras (`souls`, `alma`) carregam e abrem Dossiê, estante e cartaz; luta pendente com `result.bear` lixo e `phase_end` texto carrega e conclui; dono vencido sem o Vigia é descartado com aviso |
| 4 | **Conteúdo proibido** | OK. 0 ocorrências de tiro/bala/cartucho/mira/munição/sangue/grito/dispara/estampido/gatilho/morte/matar/John/Visitante nas 46 chaves de texto do dono e na prévia. **0 moves de pistola** nas 2.520 lutas (só `paw`, `scratch`, `broken`, `lost`). A pistola só aparece parada na mesa e derrete na troca; o único efeito sobre ela é um clareamento de 0,3 s (`_flash`) ao pousar e ao derreter (não é clarão de cano). Chapéu: sem gesto de 2 toques. `secret_dojo_unlocked` é a única chave `dojo` nova no 547e7c27 |
| 5 | **Sons** | OK, ver §3 |
| 6 | **Regressões: urso, PRENSA, Vigia** | OK. T3 do projeto (urso, PRENSA e Vigia: 100 casos cada, idênticos); 42+34+36 estados de tela do `ui_audit` (f10d1, f10d2, f10e1) com 0 problemas; lanterna do Vigia aparece por cima do pano (`f10e1_lanterna_pano`, círculo dourado sobre o pano) |
| 7 | **D12: JJ Finalização** | Ver §4: confirmado no limite, não "pesado demais" no sentido de injusto, mas **o penhasco é íngreme** |

## 2. Detalhe da troca, da vinheta e da 1ª luta (em movimento)
- Vinheta completa de 4,8 s (1ª vez): o sol entra, ele anda com a espora, a juíza recebe a pistola e a deixa na mesa ("SEM ARMAS NO RINGUE. FICA NA MESA. ANOTADO."),
  lê o verso ("VERSO: ALMA SÓ SE GANHA NO RINGUE. E SE DEVOLVE."), a demonstração e o nome ("O ORGANIZADOR / PROFISSÃO: COBRANÇA"). Curta de 1,3 s depois.
- Na 1ª luta (boxe, força 1,0, Agressivo, semente 3): 1º aviso 0,9 s, corte 1,8 s, 4 jabs, troca em 7,2 s, fase 2 com aviso em 1,8 s e agarrão em 2,6 s,
  alma presa por 1,0 s (relicário aceso), K.O. final com a alma voltando. Tela 18,4 s (previsto pelo motor).
- HUD: "O ORGANIZADOR" até a troca, "O CREDOR" na fase 2, retrato trocado.
- Na 2ª vez a troca curta toca só `pistol_melt` (sem `fall`, `hat_roll`, `ember`, `rise`): é o previsto (1,0 s).

## 3. Sons (15 `dono_*`)
Análise por forma de onda dos 15 arquivos (22.050 Hz mono 16 bits):
- Pico **0,27 a 0,49** (os golpes do jogo chegam a 0,92-0,95), **0 amostras estouradas**, DC <= 0,0085, **nenhum começa em clique** além do ataque natural dos impactos.
- Nenhum soa como tiro: `dono_draw_hit` (o "saque") é um baque grave de 0,20 s (taxa de cruzamento por zero 0,019, igual a `punch_1` 0,011; um tiro seria
  ruído de banda larga com ZCR > 0,2) com envelope 0,49 -> 0,20 -> 0,12 -> 0,07 (decai em 40 ms, como um soco).
  Correlação de forma de onda com sons do jogo <= 0,86 (`dono_soul_keep` x `step_2`, `dono_soul_grab` x `bear_land`: parecidos com passo/queda, não com tiro).
- Nos momentos certos, medidos em luta real: `dono_spur` em S e S + 0,5 s; `dono_draw_broken` no corte; `dono_soul_warn` em S da fase 2; `dono_soul_grab` em T e
  `dono_soul_take` em T + 0,1; `dono_soul_swallow` em T + 0,3; `dono_soul_keep` em T + 1,0 (janela fechando); `dono_soul_back` no golpe que devolve; `dono_ko` junto
  do K.O.; troca: `dono_fall` 0,0 s, `dono_hat_roll` 0,15 s, `dono_pistol_melt`+`dono_ember` 0,5 s, `dono_rise` 1,5 s. `dono_draw_hit` também bate no nome da vinheta (como o
  tambor da PRENSA). `dono_walk` do design não existe (a vinheta usa `dono_spur` a cada passo).
- Ressalvas **baixas** (no ouvido, não no código): (a) `dono_soul_back.wav` tem envelope **invertido** (cresce de 0,00 a 0,34 e corta no fim: soa como sino ao contrário, o
  design pedia "sino claro curto"); (b) `dono_soul_take.wav` termina com amplitude 0,045-0,08 (leve estalo no fim); (c) os 2 sinais (`spur`, `soul_warn`) tocam a -6 dB, ~16 dB
  abaixo do pico dos golpes: pode sumir sob a plateia e os socos; só o ouvido do dono decide; (d) quando a alma volta menos de 0,3 s depois do agarrão, `soul_take` e `soul_back`
  tocam no mesmo quadro (ver B2).

## 4. D12: JJ Finalização e a luta pesada demais?
`tests/qa_10e2_jj.gd` (600 sementes por ponto; vetor mediano do design: 16,2T / 9,8T / 39T para o JJ; o motor do jogo `Luta.lutar` com 2 fases):
| Combinação / vetor | Agressivo | Defensivo | Contra-ataque | tela mediana (p90; máx) | luta > 30 s |
|---|---|---|---|---|---|
| JJ Finalização (bjj passiva 1) x0,85 | 15,0% | 18,3% | 0,7% | 24,5-27,4 s (26,5-30,3; 35,7) | 0-15% |
| **JJ Finalização x1,00** | **72,7%** | 56,0% | 17,0% | 21,7-29,0 s (26,7-33,1; 37,3) | 0-40% |
| JJ Finalização x1,15 | 88,7% | 96,2% | 89,8% | 21,3-28,1 s | 0-38% |
| JJ Por cima (bjj passiva 2) x1,00 | 87,0% | 68,8% | 49,3% | 21,8-29,9 s (máx 38,0) | 0-50% |
| (referência) boxe x1,00 | 95,8% | 64,5% | 69,3% | 13,6-18,4 s | 0% |
Bate com o design (72/57/20 e 15/17/1). Achados:
- **Não é pesada demais no ponto mediano** (73% com o Agressivo), mas o **penhasco é íngreme**: com 15% a menos de força a chance cai de 73% para 15%, e com o
  Contra-ataque vai a 0,7%. O jogador de JJ que chega ao dono um pouco fraco não tem tática de salvação (Defensivo 18%).
- **Dura mais**: mediana 22-30 s contra 14-18 s dos outros; 40-50% das lutas do JJ Defensivo passam de 30 s (D9 já previa até 38 s).
- Cortes do duelo por luta: JJ Agressivo ~0,95 (o corte funciona pela tática Agressiva), Defensivo 0,05 (quase nenhum: a regra "bata forte primeiro" é quase inalcançável pelo JJ Defensivo).
- Recomendação ao Designer/Diretor (não bloqueia): manter o D12 como está e, se o dono achar pesado, aplicar a alternativa do design (demônio com 10% menos resistência).
  Antes, olhar a prévia: ela mostra a chance real; mas no x0,85 ela mostra 15% e o jogador pode achar a luta injusta.

## 5. Bugs
| # | Gravidade | Quem corrige | Descrição |
|---|---|---|---|
| **B1** | **Média** (luta clara; regra do dono; já suspeitado pelo Produtor) | UI/UX (`ui/luta_dono.gd` `_fio`, `_peito`, `_mao`, `Z_FIO`) | **O fio dourado da alma não se lê.** 1+1 px (2 px na base 640x360), no máximo 22-23 px de comprimento (a ponta anda até a mão e a cauda a segue: o fio inteiro nunca aparece), 0,3 s de vida, e o número do dano cai em cima. Medido em 3 lutas reais (`qa_10e2_luta.gd`, relatório "fio: 9 quadros, largura max 22,0 px" por alma). Reprodução: `Godot --path . --resolution 1280x720 --position 1950,40 --script res://tests/qa_10e2_luta.gd -- --arte=boxing --f=1.0 --tat=aggressive --sem=3 --primeira --out=<pasta>`, quadros c095 a c099 (t 2,72 a 2,88) e `ui_audit --estados f10e2_luta_alma_sai`. Correção sugerida: 3-4 px de espessura com halo Y1, caminho inteiro do peito à mão (ponta e cauda juntas na metade), 0,45-0,6 s, e tirar o número do dano do caminho (ou subir o fio acima dele). Vale também para o fio de volta |
| **B2** | **Média** (luta clara; o relicário mente) | UI/UX (`ui/luta_dono.gd` `_alma_sai` e `_alma_volta`) | **O relicário acende DEPOIS que a alma voltou e fica aceso até o fim.** O `_alma_sai` acende o relicário por um `tween` 0,3 s + 0,12 s depois do agarrão (`_relic_mudar(1)` no fim da faísca); se o golpe que devolve cai antes disso, `_alma_volta` faz `_relic_mudar(-1)` (que prende em 0) e depois o `+1` pendente acende um ponto que nunca apaga: "1 ponto de luz por alma guardada" fica errado e o K.O. ainda dispara um fio de "alma voltando" por uma alma que já voltou. Medido: **347 de 1.422 almas que voltam (24,4%)** voltam em menos de 0,42 s (mínimo 0,05 s; mediana 0,55 s). Reprodução: `qa_10e2_luta.gd -- --arte=boxing --pas=1 --f=0.9 --tat=defensive --sem=21 --out=<pasta>`: soul_out em 1,7 s, soul_back em 1,8 s, e o `log.txt` mostra `almas=1` de 2,28 s até o fim (6,5 s). Correção: cancelar o `+1` pendente se a alma já voltou (ou usar um contador por alma e só somar se não voltou) |
| **B3** | Baixa/Média (texto) | Programador (`scripts/estado/textos.gd` ~linha 384-388) | **A derrota na 2ª fase diz "O COBRADOR VENCEU NO 2º ROUND"** (o nome da linha usa `opp.name` fixo). Na fase 2 quem venceu é O CREDOR (`name_f2`). Captura `f10e2_fim_f2` (o motivo logo abaixo já diz "O CREDOR AGUENTOU MAIS QUE VOCÊ"). Também: a dica sorteada na derrota da fase 2 pode ser a da fase 1 ("MÃO NO COLDRE: BATA FORTE ANTES DO SAQUE"; no `f10e2_fim_f2` saiu isso), porque `tip_opp_adv_dono` é uma lista de 3 sem filtro por fase (Designer/Roteirista: 1 dica por fase) |
| **B4** | Baixa para o jogo, **bloqueia o `run_tests` no HEAD** | Roteirista/10f1 (`data/dialogos.json`, `dojo_volta_1`) | O commit 884df11e (texts(10f1)) acrescentou a fala `dojo_volta_1` com 27 caracteres (máx. 26): "o papel ainda tá em branco." `DialogosData` a desliga com aviso e `test_ronda` ("DialogosData.carregar() sem erros") e "cena principal com erros" reprovam. Não é da 10e2 (547e7c27 passa limpo). Encurtar 1 caractere |

## 6. Observações e riscos (não são bugs)
1. **O LENÇOL contra o dono é inalcançável no jogo real** (plano B nunca abre contra quem não trava nada): o brilho por cima do pano do dono (R1 do dono) existe, está testado no motor e nos estados do `ui_audit`, mas
   o jogador só o vê no Vigia. Decisão do design (§8.5); registro para o Diretor não contar com ele como prova no jogo real. O brilho da brasa (anel vermelho sobre pano preto) é o mais fraco dos três.
2. **Quem entra muito forte (>= 3x o dono) derruba o caçador antes do 1º aviso** (K.O. em 0,9 a 2,7 s; 284 de 2.520 no grid extremo): não leva golpe e a regra não aparece. Só acontece em
   revanche muito acima da força, sem prejuízo. A 1ª luta normal (força 0,85-1,15) sempre mostra o aviso.
3. **Quando a alma volta em < 0,3 s** o fio de ida e o de volta e os sons `soul_take`/`soul_back` se sobrepõem no mesmo quadro: a leitura "saiu / voltou" vira um piscar só.
   O texto "BATA! ELA VOLTA!" aparece depois do golpe que já devolveu (a luta é automática, então o texto só explica). Aceitável, mas melhora junto com B1/B2.
4. **Tela inteira**: mediana 12,4 s no grid misto (inclui forças altas), 21-30 s no JJ, máximo 38 s (D9 já previsto); 0 lutas > 38 s.
5. **Tirinha da prévia** (4 quadros): os rótulos ficam numa lista abaixo dos 4 quadros, não embaixo de cada um (leitura por ordem 1-4: ok); o 4º quadro não mostra o fio dourado desenhado.
6. `NaN` nos atributos gera aviso de JSON ao salvar (pré-existente desde a 10d2), `Exponent too high` com 1e300 (pré-existente).

## 7. Arquivos de QA
- `tests/qa_10e2_extra.gd`: motor em massa (2.520 lutas), extremos (zero, 1e-300, 1e300, NaN/inf), fluxo Vigia -> cartaz -> dono -> título 1 vez, O LENÇOL no jogo real, saves sujos,
  save v13 antigo, textos (limites de colunas e palavras proibidas).
- `tests/qa_10e2_luta.gd`: luta real por quadro (flags `--primeira`, `--lencol`, `--pular`, `--sem-fotos`), com sons, fio e troca.
- `tests/qa_10e2_jj.gd`: D12 e atraso da volta da alma.
- Capturas, logs e saídas: `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\qa10e2\` (`audit\`, `L1\` (1ª luta), `D21\` (alma volta cedo), `PU\` (pulo da troca), `extra.txt`, `jj.txt`, `audit.txt`).

alinhamento-ui: 144 estados verificados, 0 problemas (estrito 0 achados; ignore 4, todos com motivo); capturas em `...\scratchpad\qa10e2\audit\`.

---

## RETESTE (commit f9cd54d2)
`run_tests.ps1` sozinho: **TODOS OS TESTES PASSARAM** (72 grupos). `ui_audit --estrito` nos 32 estados f10e2_*: **0 problemas**, estrito 0, ignore 3. Save real intacto (APPDATA temporário).

| Bug | Resultado |
|---|---|
| **B2** relicário | **CORRIGIDO.** Reprodução (`--sem=21 --f=0.9 --tat=defensive`): `almas` 0 -> 1 (1,718 s) -> 0 (1,818 s, na volta) e fica 0 até o fim |
| **B3** nome e dica | Corrigido segundo o Produtor; não repeti a captura da janela de fim (o `ui_audit f10e2_fim_f2` passa com 0 problemas) |
| **B4** fala do dojo | Corrigido (os textos do 10f1 saíram do branch; `run_tests` limpo) |
| **B1** fio da alma | **PARCIAL (baixa/média).** Em luta real (1ª luta, `--sem=3 --primeira`, quadros c092 a c107, t 2,62 a 3,12 s) o fio agora é uma **barra creme de 25 x 4 px** com halo, visível por **0,5 s** e o número do dano saiu de cima. Porém (1) a barra tem **largura constante 25 px** em todos os quadros do log (`fio=25.0` de 2,617 a 3,117 s): **não anda**, fica colada ao quadril do discípulo e **termina ~35 px antes da mão dele**; (2) no tamanho normal (640x360) ela é apagada: na captura inteira não a notei de primeira, só ampliada 5x; (3) no quadro de volta (5,34 a 5,57 s) é a mesma barra. O relicário aceso no cinto continua sendo o sinal dourado que se lê. Para ler como "a alma sai e vai": fio crescendo do peito até a mão (largura variando) ou a faísca viajando |

Captura do fio: `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\qa10e2\R1\c096_f2_t2.75.png` (ampliada 5x: `...\qa10e2\zz_c096_f2_t2.75.png`).

**Veredito do reteste:** B2, B3 e B4 fechados; B1 melhorou mas segue fraco. Não bloqueia (o relicário, o texto e as barras já contam a alma); recomendo polimento do fio antes da revisão do dono.
