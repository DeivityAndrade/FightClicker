# Fase 8b1 (Liga nacional): relatório do QA

QA, 2026-12-03. Worktree `E:\Fightclicker\.claude\worktrees\fase-8b`, branch `fase-8b`, commit `6de7c69`. Base de comparação: `origin/main`
(`86420fd`, o P1d). Nada de `scripts/`, `scenes/`, `ui/`, `data/` foi mexido. Arquivos novos do QA: `tests/qa_f8b1_extra.gd`,
`tests/qa_f8b1_noite.gd`. Todos os testes usaram `APPDATA` temporário (o `test_real_save_guard` confirmou o save do dono intacto).

## Veredito
**APROVADO COM RESSALVAS.** Zero bug de gravidade média/alta. 3 bugs baixos (B1 e B3 de UI/UX, B2 de texto) e 2 observações. `saida`/`honesta` do simulador não terminaram (ver §2). As pendências
já aceitas pelo Produtor (D1 e D9) continuam como estavam e não reprovam.

## 1. Testes automáticos
| Item | Comando | Resultado |
|---|---|---|
| Bateria completa | `tools/run_tests.ps1` (APPDATA temporário) | **TODOS OS TESTES PASSARAM**, `RESULTADO: 23 ok, 0 falhas` / `9 ok, 0 falhas` / cena torta `TORTA: OK`, cena principal `--quit-after`, guarda do save real `4/4 PASS`. 52 arquivos `test_*.gd`; `test_fase8b1.gd` incluso. Nenhum `SCRIPT ERROR` |
| Foto determinística (critério 1) | `tools/refatoracao/foto.gd` na `origin/main` (cópia via `git archive`) e na `fase-8b` | **idênticas byte a byte** (595.453 bytes cada, `cmp` sem diferença) |
| Identidade do motor (critério 1) | `tests/qa_f8a1_ident.gd` na main e na 8b | **iguais** (37.800 lutas, 7 combinações x 6 adversários x 3 táticas x 300 sementes) |
| QA extra (novo) | `tests/qa_f8b1_extra.gd` | **52/52 PASS**, sem erro de script (ver §4) |

## 2. Simulador (`tools/sim/fase8b1_sim.py`, base p1d `fim_meio`)
Rodado em 3 processos paralelos. Amostras **menores que as do design** (cada modo completo passa de 40 min): `ident` 6 jogadores x 6
campanhas; `campanha` 12 x 12 (o design usa 48 x 12); `teto` 8 jogadores (o design usa 12/24); `chefe` 4 jogadores x 14 campanhas.
| Modo | Resultado |
|---|---|
| `ident` (SIM_NI=6, K=6) | **todos os jogadores iguais** nas 12 linhas = nada muda antes do centro |
| `campanha` (12 x 12) | 1º cinturão nacional, mediana 200:55 a 248:27 min (4/s) e 234:56 a 299:54 (3/s); campanhas do 1º Vale ao 1º nacional (mediana) **1 a 3** (design: 2–4; JJ Finalização em 1, conhecido); tempo morto no centro p90 **7:19 a 9:00** (máx. 9:47) <= 10 min; lutas **8,0–19,0 s**; 1 clique / renda **65% a 194%** (>= 25%). **Diferença entre combinações: 23,7% (4/s) e 27,7% (3/s)** (meta 15%): pendência D1, aceita, não reprova |
| `chefe` (4 x 14) | Apagão abre na **8 (7–8)** e 1ª vitória na **8 (7–9)**; 47 de 48 linhagens vencem (nunca 2%); **vence na 1ª noite aberta 38%** (meta 35%: pendência D9, aceita; o design tinha 40%); desafio "antes do apagão" **13%** (<= 20%) |
| `teto` (8 jogadores) | pior trecho **nacional 9,6%** (JJ Finalização 3/s, CENTRO vazio, `tudo_max`, no campeão) <= 10%; Nac1 8,4%, Nac2 8,5%, James 7,4%. O pior de todos (14,4%) é o **Muralha, antes da liga** (Muay Thai Clinch 3/s `so_regiao`): ruído de 8 jogadores num trecho que não passa pela liga (o design media 9,5–10,4% com 12–24); ver O1 |
| `saida`, `honesta`, `trava` | **NÃO CONCLUÍDOS.** `saida` calcula antes os "estados" (6 combos x 3 cps x campanhas): passou de 75 min com a amostra do design e de 15 min com amostra reduzida (SIM_NEST=6, SIM_KEST=8, SIM_NH=300), sem imprimir; abortei. Cobertura alternativa: `test_fase8b1.gd` confere chance da prévia = motor e os 192 casos exatos do simulador passam no Godot. "Melhor tática >= 50%" e "prévia a ±5 pontos" **não foram refeitos hoje**; vale o do design (>= 74%, pior 2,6) |

## 3. Verificador de alinhamento (`ui_audit`)
`--estados todos --estrito --resolution 1280x720 --position 1950,40 --max-fps 30` -> **`ESTADOS 719 | PROBLEMAS 0`**, saída 0. O novo
`ignore` do telão (`telao_ao_vivo.gd`) tem motivo escrito; placar de `ignore` dentro do limite (o audit não acusou). Capturas `f8b1_*`
olhadas (23 arquivos): telão, replay crítico e queda, prévia dos 3 James e dos outros, vitória com o cinturão, fim com 3 cinturões,
HUD (16 dias, hoje, mudar, campanha completa), cartaz do convite, sinais "LEU O CONTRA" e "PERNA DE PAU".
- Telão ligado só na nacional: na captura `f8b1_telao_so_na_nacional` (arena regional) o telão não existe (só a placa pintada AO VIVO da arte antiga).
  No código `_montar_telao` sai se `_arena_pre != "arena_nacional"` (`ui/tela_luta.gd:379`).
- Telão de verdade: mostra o recorte ampliado dos 2 lutadores, pixel grosso, linhas de varredura, selo "AO VIVO" com ponto vermelho e
  vira "REPLAY" no crítico (zoom visível em `f8b1_telao_replay_critico`). Sem segunda simulação e sem SubViewport (shader com
  `hint_screen_texture`), como pedido pelo dono.
- Ver B1 abaixo (o telão cobre um letreiro).

## 4. Tentativas de quebrar (`tests/qa_f8b1_extra.gd`, 52 checks)
| Cenário | Resultado |
|---|---|
| Save antigo na academia depois do James (`ladder_index` 10, `gym`) | `estado_escada()=="move"`; 200 ticks de 5 s: **relógio parado** (dia 1 -> 1); `proximo_adversario()` vazio; prévia no "move" não quebra; sem dinheiro `mudar()` = false e continua "move"; com dinheiro vai para `center`; ida e volta no save mantém o índice |
| Save no centro com `ladder_index` 11 e 10 campos nacionais trocados por lixo (`null`, `"x"`, `[]`, `-5`, `1e30`, `{}`, `true`, `1.5`, `-1e30`) | nenhum erro de script; índice sempre dentro de 0..14; `national_belts` >= 0; `rival` e `rival_spoke` continuam dicionários; avisos (`push_warning`) coerentes ("Placar do James inválido: zerado", "Marcos inválidos") ; luta e 2º ida-e-volta de save passam |
| Contadores absurdos (`nac_met` -1, `nac_school_wins` -7, `school_wins` 9,9e30, `last_win_campaign` -2, tipos numéricos) | corrigidos para 0 ou limite (1e9); tipo numérico vira vazio |
| `national_belts`=5 com índice 3 | não vira cinturão (o cinturão sai do índice, não do contador) |
| Estudo do James (mesmo jeito / mudou) | prévia `ELE ESTUDOU O SEU {jeito}` com a chance igual à de `fase8b1_casos.json`; com outro jeito só a guarda + "VOCÊ MUDOU"; 2 vitórias na mesma campanha não trocam o `prev`; campanha 4 estuda o jeito da 3 |
| 60 lutas seguidas alternando ganhar/perder + save/load a cada luta | placar coerente (`nac_school_wins` <= `nac_met`), escada termina no índice 14 |
| Perder para o campeão | sem cinturão nacional, `national_belts` 0 |
| Telão fora da arena nacional | não é criado (código e captura) |

## 5. Noite animada cronometrada (≤ ~60 s)
`tests/qa_f8b1_noite.gd`: 16 noites do chefe Apagão com o relógio do jogo (que é o tempo de parede da animação: contagem 2 s + aproximação 8 s
+ luta + prêmio ~4 s). Contagem + aproximação **10,0 s** em todas; luta **5,0 a 11,7 s**; total **19,0 a 25,7 s** sem contar o tempo de
decidir na prévia. Teto de projeto: 10 + 16 (`time_limit`) + 4 = 30 s. **OK (<< 60 s).** Limite da medição: não é uma noite desenhada com
janela e cliques; é a mesma conta de tempo que a tela usa.

## 6. Critérios de aceite (§12)
| # | Critério | Veredito | Evidência |
|---|---|---|---|
| 1 | Nada muda antes | **OK** | foto idêntica à da main (cmp), `qa_f8a1_ident` igual (37.800 lutas), `sim ident` 100% iguais |
| 2 | A liga abre | **OK** | `qa_f8b1_extra` (academia depois do James: move, relógio parado, MUDAR leva ao centro) e `test_fase8b1` (16 dias, marco, "campanha completa" só depois do campeão); capturas `f8b1_hud_*` |
| 3 | James estudou | **OK** | `test_fase8b1` + extra; capturas `f8b1_previa_james_estudou/outro/nada` |
| 4 | Nunca imbatível e honesto | **NÃO REFEITO** | `saida`/`honesta` não terminaram (§2); casos exatos e chance da prévia = motor passam no Godot |
| 5 | Ritmo | **OK com D1** | tempo morto p90 <= 9:00, lutas 8–19 s, clique/renda >= 65%, campanhas 1–3; diferença 24%/28% (D1 aceita) |
| 6 | Casos exatos | **OK** | 192 casos no `test_fase8b1.gd`, sem falha |
| 7 | Cinturão | **OK** | `test_fase8b1`; capturas `f8b1_vitoria_cinturao_nacional` e `f8b1_fim_retire_nacional` ("COMPLEXO DE ELITE LIBERADO", 3 cinturões) |
| 8 | Sinais | **OK** | `_teste_sinais_novos`; capturas "LEU O CONTRA", "PERNA DE PAU", "SAIU DA CHAVE" |
| 9 | Pendências | **OK** | BUG-2 coberto pela bateria; `chefe` refeito (8/8, 1ª noite 38% = D9); noite animada 19–26 s (§5); `teto` 9,6% |
| 10 | Testes e ui_audit | **OK** | `run_tests.ps1` verde; `ui_audit --estrito` 719 estados, 0 problemas |
| Telão (pedido do dono) | AO VIVO só na nacional, leve, replay ~0,5 s | **OK** | shader de tela, `DUR_REPLAY` 0,5 s, replay no crítico (`tela_luta.gd:1509`) e na queda (`:1731`); fora da nacional não é criado |

## 7. Bugs e observações
| # | Gravidade | Dono | Descrição |
|---|---|---|---|
| B1 | Baixa | UI/UX | O telão (z 560 dentro do mundo z 100) fica **acima** de letreiros do HUD: em `f8b1_luta_leu_contra.png`, ao lado de "COMBO X3" aparece só "CR" e o resto do letreiro some atrás do telão. O design pedia o telão abaixo dos letreiros. Reproduzir: luta na arena nacional com combo e um segundo letreiro à direita do COMBO. O verificador não acusa (o `ignore` do telão cobre) |
| B2 | Baixa | Roteirista/UI | Prévia do James: "ELE ESTUDOU O SEU MÃO RÁPIDA" (concordância). `f8b1_previa_james_estudou.png` |
| B3 | Baixa (visual) | UI/UX | Replay da queda (`f8b1_telao_replay_queda.png`): o telão mostra pernas e a logo do ringue, quase sem ver o lutador caindo (ponto `base + (0,-22)`, zoom 2,7, limite `Y_MIN`). Não quebra nada |
| O1 | Observação | Designer | Teto: Muralha (antes da liga) deu 14,4% com 8 jogadores; o design tinha 9,5–10,4% com 12–24. Provável ruído, mas vale `teto` com 24 jogadores, já que a margem é curta |
| O2 | Observação | Programador | `tests/qa_f8a1_ident.gd` grava por padrão em `res://tests/qa_ident_out.txt` (dentro do projeto); sem `--out=` suja a árvore (apaguei o meu) |

Nenhum bug de gravidade média ou alta.

## 8. Riscos
- Margem do teto de 10% é curta (nacional pior 9,6% com 8 jogadores, 9,9% no design); se a 8b2 passar de 10%, encolher o ×1,2 da equipe do
  `cat_thanks` (regra da 2a).
- "Ele estudou o seu MÃO RÁPIDA": concordância ("o seu MÃO RÁPIDA") fica estranha no texto da prévia; é do Roteirista (ver B2).
