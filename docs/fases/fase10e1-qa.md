# Fase 10e1 (O VIGIA) - relatório de QA

QA, 2026-12-15. Worktree `fase-10e`, commit ea9ce1a8. APPDATA temporário em todas as rodadas; o save real do dono conferido por hash antes e depois (igual).

## Veredito
**REPROVADA POR UM BUG (média) + 2 ressalvas.** Tudo o mais passou. Pronta para o Diretor só depois da correção B1 (o resto pode seguir como polimento).

## Execuções
| O quê | Resultado |
|---|---|
| `tools\run_tests.ps1` sozinho | **TODOS OS TESTES PASSARAM** (exit 0) |
| `ui_audit --position 1950,40 --max-fps 30 --resolution 1280x720 --estrito`, 112 estados (f10e1_*, f10d1_*, f10d2_*) | **0 problemas**; estrito 0 achados; ignore 4 (meta ≤ 15) |
| `tests/qa_10e1_extra.gd` (novo, headless) | 98 de 99 (a falha é premissa errada minha, ver abaixo; nenhum bug) |
| `tests/qa_10e1_luta.gd` (novo, luta real em janela, por quadro) | 9 lutas: pé, chão, clinch, vinheta 1ª vez, O LENÇOL |

## Critérios (design §13 e escopo 1-15)
| # | Critério | Resultado |
|---|---|---|
| 1 | Nada muda antes (sem PRENSA) | OK: save antes da PRENSA e save do dono (cópia) abrem sem ficha nova |
| 2 | Data/escada | OK: PRENSA vencida -> índice 20, data hoje+6, linha "PRÓXIMO INSCRITO… DIA n", sem fecho da 10d (T4 do projeto). Vencer o vigia -> índice 21, fecho só na 1ª vitória; 2ª sem fecho. Fecho lido: "LISTA CONFERIDA. NINGUÉM MAIS CONSTA." (não anuncia dono, final nem "em breve"; prévia também limpa) |
| 3 | Luta clara | OK com ressalvas R1 e R2 (abaixo) |
| 4 | Ritmo 8-20 s | OK: t_end 5,0-16,0 s em 3.024 lutas (6 combos x 2 motores incl. O LENÇOL x 7 forças x 3 táticas); T12 do projeto passa |
| 5 | Honesto / prévia | OK (T8: prévia 14,5% x real 14,2%; testes do projeto) |
| 7 | Vinheta | OK: completa só com won+lost==0, curta depois, mesmo resultado com/sem |
| 12 | ui_audit | OK, 0 problemas |
| 15 | Sinal | OK: em 3.024 lutas, lanterna->eco mínimo medido **0,8000 s**; 0 eco sem forte antes; 0 lanterna em faixa de letreiro; 0 forte com T+0,5 > 16; 0 lanterna antes de 0,35 s; **0 jab com lanterna**; eco em 98,9% das lutas (>= 95%) |
| Casos | Os 100 casos de `fase10e1_casos.json` batem (T1), T2/T3 (urso e PRENSA idênticos), T4-T12 passam |

## Pontos pedidos
1. **Luta clara.** Capturas olhadas: vinheta (cumprimento: a sombra leva a mão ao quepe; juíza "FICHA: UM INSCRITO. NO LOCAL: DOIS. ANOTADO."), prévia com a tirinha de 3 quadros (LANTERNA / ECO / BATA!), lanterna com "A SOMBRA REPETE!", eco com a sombra batendo lilás, janela com "BATA!" e a sombra deitada, jab com a sombra parada no chão. Em movimento (luta real, 1ª lanterna em 1,5 s, forte 1,8, eco 2,3, janela até 2,8, jab 3,2): lanterna e sombra descolam no mesmo quadro; o jab não levanta nada. Tempos iguais de pé, no chão e no clinch (forte->eco sempre 0,5 s; massa: eco no clinch 17 vezes, chão coberto pelos 100 casos e pela luta real bjj). "BATA!" e o aviso da trava não cobrem o letreiro **exceto no bug B1**.
2. **Arte nova.** Faixas certas na tela: `jab` (sem lanterna), `ground_jab` (visto em luta real, 5,7 s), `window_ground` e `window_clinch` (olhos fechados; vistos em luta real), `sombra_bow` (vinheta). Troféus: 3 nichos ocupados na estante (7º lugar com a lanterna; o raro tem a sombra lilás) e janela de prêmio com a lanterna dourada. OK.
3. **Sons.** Os 8 `mestre_*.wav` (drum, echo_hit, keys, lantern_off, lantern_on, shadow_land, shadow_rise, whoosh): 22.050 Hz mono 16 bits, pico 0,29 a 0,44 (os golpes do jogo chegam a 0,92-0,95), sem DC, fim em silêncio: **não estouram**. Nos momentos certos, medidos em luta real: lantern_on e shadow_rise exatos em L, echo_hit exato em E, shadow_land em E+0,5, drum no nome da vinheta, keys na ronda, lantern_off no K.O. Semelhança: correlação de forma de onda com `cib_*` e `bear_*` <= 0,40 (nenhuma cópia); a família é parecida no timbre grave/abafado, mas nenhum soa igual a um da PRENSA ou do urso. `mestre_tap` do design não existe (o desistir usa o som de sempre): aceitável. O eco soa junto com hit_heavy/punch_crit do jogador no mesmo instante (camada de sempre).
4. **Regras e dados.** 100 casos OK; desafio `no_heavy` (7 casos marcados, 93 não) OK; escada de 21 OK; linha do próximo inscrito depois da PRENSA OK; fecho só na 1ª vitória sobre o vigia OK; motivo da derrota exibido na janela de fim ("A SOMBRA DEITOU E VOCÊ NÃO BATEU" + dica) OK nos 4 motivos; ficha no Dossiê (`dossie()` traz a ficha do vigia depois da vitória) OK; save v13 antigo (escada da 10d2 completa, índice 20, fight_day -1) -> vigia com data hoje+6 OK; saves sujos (ficha do vigia string/negativa/enorme/texto, vigia sem PRENSA descartado com aviso, `result.bear` do vigia com listas/lixo/null) carregam sem quebrar.
5. **Regressões.** Urso e PRENSA: T3 (100+100 casos) idênticos; PRENSA não mostra mais o fecho (esperado).
6. **Lanterna através do pano.** Ver R1/R2: **aceitável, não bloqueia**, mas piora a leitura de forma real (média-baixa).

## Bugs
| # | Gravidade | Quem corrige | Descrição |
|---|---|---|---|
| **B1** | **Média** (quebra regra explícita: "BATA! não fica sobre o letreiro") | Programador (`scripts/estado/torneio_secreto.gd` `info_mestre` e/ou `ui/luta_mestre.gd` `_abrir`) | Com O LENÇOL (plano B, 56% das escolhas de Por cima/Clinch) o pano é cortado no gongo; se ele cobre o fim do round, o eco empurrado cai **exatamente em R** (ex.: eco em 5,3333) e "BATA!" sai por cima do letreiro "2º ROUND" (22 quadros). Causa: `window_text_at` só testa se `e + 0,8` passa do próximo R, não se o eco já cai dentro de `[R, R+1,1)`; `_abrir` não olha `t._banner.visible` (o `aviso_trava` olha). Reprodução: `qa_10e1_luta.gd -- --arte=muay_thai --pas=2 --f=1.0 --tat=counter --sem=12 --lencol` (relatório "quadros com aviso sobre letreiro=22"; captura `luta12/c018_t5.58.png` na pasta de rascunho). Correção sugerida: pular o aviso se o eco cair em `[R-0,1, R+sign+after)` ou se o banner estiver visível, e passar o aviso para a próxima janela |
| **B2** | **Baixa/Média** (luta clara) | UI/UX + Artista (`ui/luta_mestre.gd` `_agendar_eco`) | No **clinch** a sombra **fica de pé** durante toda a janela (`sombra_echo_clinch#2` até E+0,5, só então `idle_clinch`); o `sombra_sink` só existe para "em pé". A regra do jogo é "sombra deitada = bata", e no clinch a sombra de pé contradiz. A janela segue marcada pelos olhos fechados (`window_clinch`) e pelo BATA!, mas a leitura 100% da sombra falha aí. Reprodução: `--arte=muay_thai --pas=2 --sem=4`, t 4,8-5,3 (`luta2/c017_t5.11.png`); estado do ui_audit `f10e1_luta_janela_preso`. No chão a sombra termina deitada (ok) |
| **B3** | **Baixa** (polimento) | UI/UX (`ui/luta_mestre.gd` `_acompanhar_demo`) | Na vinheta completa a sombra continua em `sombra_bow` (mão no quepe, em loop) durante `demo_lantern` e `demo_heavy`, em vez de `sombra_hold`; só muda no eco. Fica um quadro estranho (cumprimentando enquanto ele demonstra a regra) |

### Ressalvas (não são bugs de código)
- **R1 - lanterna através do pano (ponto 6).** Medido: sob o pano some tudo (ele e a sombra). Dois casos: (a) o forte já saiu antes do pano e o eco é empurrado para o fim do pano: a lanterna e o forte foram vistos antes, mas o eco bate no mesmo quadro em que o pano sai (zero aviso depois do pano); (b) a lanterna cai debaixo do pano e o forte sai quando ele sai: o 1º sinal é o próprio forte (x0,8) e a sombra de pé por 0,5 s. Em nenhum caso o jogador leva golpe de surpresa que ele não pudesse ter previsto antes do pano, e coberto ele não ataca. **Aceitável para esta fase**, mas como O LENÇOL é a escolha de 56% nas travas, recomendo (Diretor decide) fazer `lantern_through_sheet` (o dado já tem o campo e ninguém lê) na 10e2 ou polimento.
- **R2 - tirinha da prévia.** Os 3 quadros e rótulos estão certos; o rótulo "LANTERNA" é mais largo que seu quadro (ficou rente). Só estética.
- **Nota do meu teste.** A falha 98/99 do `qa_10e1_extra.gd` foi uma premissa minha (nome anônimo vem da UI `NomeAdv`, não de `proximo_adversario().name`); removida. A cobertura de eco "no chão" na massa aleatória foi 0 (o motor raramente põe o vigia de costas em lutas aleatórias); o chão foi coberto pelos 100 casos e pela luta real bjj.
- NaN nos atributos gera aviso de JSON no salvar (pré-existente, igual à 10d2; não é da 10e1).

## Arquivos de QA
`tests/qa_10e1_extra.gd` (motor em massa, extremos, fluxo urso->PRENSA->vigia, saves sujos, save v13 antigo, cópia do save do dono) e `tests/qa_10e1_luta.gd` (luta real por quadro com folha, camada da sombra, aviso, letreiro, pano e sons). Capturas e logs: `C:\Users\deivi\AppData\Local\Temp\claude\4ea5d9e6a0b1fa65\ba632f0d-dc81-4067-8465-81b47bdd6b21\scratchpad\` (`audit\`, `luta1`..`luta13`).

alinhamento-ui: 112 estados verificados, 0 problemas (ignore 4, todos com motivo).

---

## RETESTE (commit 74b1d0a0)
`run_tests.ps1` sozinho: **TODOS OS TESTES PASSARAM**. `ui_audit --estrito` nos estados f10e1_*: **0 problemas**, estrito 0 achados, ignore 12 (meta <= 15). Save real do dono intacto (APPDATA temporário).

| Bug | Resultado do reteste |
|---|---|
| **B1** BATA! sobre o letreiro | **CORRIGIDO.** Reprodução original (`--arte=muay_thai --pas=2 --sem=12 --lencol`): eco em 5,333 agora sem aviso (`window_text_at=[]`), 0 quadros com aviso sobre letreiro. Mais 6 lutas (pano em bjj/muay_thai, sementes 11, 21, 22, 23; sem pano 4, 5, 7, vinheta): 0 quadros sobre letreiro em todas. Efeito colateral aceito: em lutas curtas pode não sair nenhum BATA! (boxe sem 7: dois ecos, nenhum aviso) |
| **B2** sombra de pé na janela | **CORRIGIDO** nos 3 estados, em luta real: de pé `sombra_echo -> sombra_sink` (2,3-2,8); chão `sombra_sink_ground` (7,44-7,70); clinch `sombra_sink_clinch` (4,94-5,24), depois `idle_clinch` |
| **B3** cumprimento na demonstração | **CORRIGIDO**: na vinheta a sombra faz `rise -> bow` e passa para `sombra_hold` na lanterna/direto, depois `echo -> sink -> idle` |

### Novo: B4 (pedido do Diretor) - "BATA!" fraco e alto: **BUG, baixa/média, UI/UX** (`ui/luta_mestre.gd` `_aviso_texto`, chamado em `_abrir` com `UiTema.Y2, alto=true`)
Comparado com "A SOMBRA REPETE!" (capturas na pasta de rascunho: `luta33\c004_t1.60.png` x `luta4\c022_t7.41.png`, `luta4\c024_t7.61.png`, `luta33\c023_t7.37.png`):
- **Cor:** a SOMBRA REPETE! é amarelo saturado (Y1 f5d26b); o BATA! é Y2 (fff3c4, quase branco-creme), de menos contraste sobre a plateia clara. É o aviso mais importante da luta e o mais apagado.
- **Fade:** vive 0,7 s com 0,21 s de esmaecer; como a janela só dura 0,5 s, na captura do ui_audit (`f10e1_luta_janela`) ele pegou o meio do fade e saiu cinza/transparente (o "BATAI" apagado que o Diretor viu). No quadro do auge (`luta4\c022_t7.41.png`) ele está opaco, mas ainda creme.
- **Posição:** fica fixo 157 px acima do pivô (`base.y - 99 - 58`): em pé cerca de 45 px acima da cabeça dele (a SOMBRA REPETE! fica a 20 px); **no chão e no clinch flutua ~100 px acima da ação** (`luta33\c023_t7.37.png`, lutador deitado), sobre a plateia e longe dos números.
- Tamanho igual (escala 2). Sugestão: usar Y1/Y0 (ou o mesmo estilo da SOMBRA REPETE!), baixar para a mesma altura (ou seguir a cabeça da pose atual: mais baixo no chão) e segurar opaco pela janela inteira (0,5 s) antes de esmaecer.

### Veredito do reteste
B1, B2 e B3 fechados. **B4 aberto** (visual, não mexe em regra): recomendo corrigir antes do Diretor, é pequeno. Demais ressalvas (R1 lanterna sob o pano, R2 rótulo LANTERNA) continuam como estavam.

## Reteste B4 (Produtor, 2026-12-15)
- B4 corrigido em ui/luta_mestre.gd: cor Y1, 34 px acima da cabeça em cada estado, opaco a janela inteira. ui_audit estrito f10e1_* 0 problemas; run_tests passou. Capturas no auge de pé e no chão conferidas pelo Produtor.
