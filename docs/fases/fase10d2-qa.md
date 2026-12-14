# Fase 10d2 (A PRENSA, 2º degrau do Torneio do Não Consta): QA

QA, 2026-12-14. Branch `fase-10d2`, commit `5aea4225`. Testado contra `fase10d-escopo.md` (valem para os dois + 16, 17, 18 + fecho), `fase10d2-design.md` (C1–C7) e
`fase10d2-textos.md`. Tudo em APPDATA temporário; o save real do dono não foi tocado (md5 `9cfea653…` igual antes e depois; backup em `%TEMP%\qa10d2\savebak`).
Nenhum arquivo de `scripts/`, `scenes/`, `ui/` ou `data/` foi mexido. Testes extras: `tests/qa_10d2_*.gd` (luta, extra, bloqueio, fim, montagem).

## Veredito
**Pronto para o Diretor revisar, com 1 bug de gravidade média (B1) e 4 de gravidade baixa (B2–B5).** Nenhum bloqueia a leitura da luta: a prensa se entende na 1ª luta
(gesto, flash vermelho, EMPERROU!, tapas, "plim"). O que falha é o sinal secundário da trava (NÃO DOBRA! / TRAVOU!), que quase nunca aparece. Os números
(ritmo, teto, O LENÇOL) batem com o design; há 3 ressalvas de medição para o Diretor decidir (R1–R3 no fim).

## Resultado dos critérios
| # | Critério | Resultado | Evidência |
|---|---|---|---|
| 1 | Nada muda antes (foto) | **OK** | `foto.gd` headless: md5 `a32227f4eee11a400dde65577364ed0c` (igual ao pedido). Os 100 casos do urso da 10d1 batem (`test_fase10d1` + T3 da 10d2) |
| 2 | Convite/data | **OK** | `qa_10d2_extra.gd` fluxo: urso vencido -> `fight_day` = hoje + 8 (dia 9 com hoje 1), HUD "PRÓXIMA LUTA SECRETA: 8 DIAS"; save no ponto errado (antes do urso) e save do dono (garagem, sem fichas): nada novo, sem envelope |
| 3 | Luta clara, em movimento | **OK, com B1/B2** | ver "Luta clara" abaixo. Gesto em 100% das lutas; texto EMPERROU! em ~95% dos emperras |
| 4 | Ritmo | **OK** | tela 8,0 a 19,0 s (intro 1,5 + t_end 5 a 16 + 1,5; `qa_10d2_extra`: 3.150 lutas, t_end 5,00–16,00); tempo morto no templo p90 3:08–3:54 (máx 3:54 < 10 min); 1 clique = 91–299% da renda (>= 25%) |
| 5 | Honesto e nunca imbatível | **OK com ressalva R2** | táticas: >= 50% em todo vetor ×1,0 (79–93%); melhor − pior >= 15 em 8 de 12 pontos; prévia × real: média 1,2, pior 8,0 (200 sementes) |
| 6 | Medido com O LENÇOL | **OK com ressalva R3** | diferença de tempo até vencer **22%** (<= 28%); O LENÇOL é escolhido em **56%** (meta ≤ 50%; aceito C7) |
| 7 | Momentos | **OK** | vinheta completa ~4,0 s só na 1ª luta, curta ~1,2 s depois, pulável (capturas `v*.png`); mesma semente com e sem vinheta = mesmo resultado (T8 verde) |
| 8 | Arte | **OK** | folha completa com emperra em pé, no chão e no clinch; capturas legíveis; nenhuma peça "quadro parado" onde a amostra prometia movimento |
| 9 | Originalidade | **OK** | busca por mestre/dono do torneio/em breve/cadeado/dojo/silhueta e por nomes conhecidos nos 35 textos novos: 0 |
| 10 | Teto <= 10% | **OK com R1 informado** | `fase10d1_sim.py teto` (24 jogadores, tudo junto + O LENÇOL): pior trecho **8,0%** (CENTRO normal) e **10,2%** só no R1 (CENTRO vazio, MT Clinch, trecho regional `opp_reg_3`, anterior ao templo). Ganho máximo no trecho do urso: 5,5%. O ciborgue não dá bônus, então não entra no teto |
| 11 | `run_tests.ps1` verde | **OK** | `tools\run_tests.ps1` sozinho: "TODOS OS TESTES PASSARAM", EXIT 0, 9.305 checagens, 0 FAIL, 0 SCRIPT ERROR; guarda do save real verde |
| 12 | `ui_audit` 0 problemas, ignore <= 15 | **OK** | `f10d2_*` (30 estados): 0 problemas, ignore 3. `--estados todos --estrito` (feito em 2 metades por tempo): 372 + 317 estados, **0 problemas**; ignore distintos nas duas metades somados: **11** |
| 16 | Ritmo do ciborgue (<= 2 campanhas depois da 1ª chegada) | **OK pela leitura do design, ressalva R1b** | medida completa 10×18 abaixo |
| 17 | Leitura do ciborgue (>= 95%, janela junto com o gesto) | **OK** | 3.150 lutas no motor: 99,56% com emperra (os 0,44% são JJ forte que vence antes de 1,8 s); 1º emperra sempre 1,8–1,9 s; em jogo, 62 emperras medidos: o 1º quadro `jam_*_start` caiu no mesmo quadro do evento (atraso máx 0,033 s = 1 quadro a 30 fps; típico 0–0,008 s) |
| 18 | Travas diferentes | **OK** | urso `fast_hands`+`shin`; ciborgue `submission`+`counter_punch`; nenhum em comum; Boxe encontra trava nos dois, MT no urso, JJ no ciborgue; ninguém trava os 6 |

## 1. Luta clara em movimento (prioridade 1)
Método: `tests/qa_10d2_luta.gd` roda a luta REAL (`GameState.lutar` -> `TelaLuta`, cena principal, janela no 2º monitor, 30 fps), captura a cada 0,35 s (a cada 0,1 s
em volta de cada emperra) e grava um log por quadro (folha, quadro, fase do emperra, luz, aviso, estado) e a lista de sons que começam a tocar. 54 lutas ao todo
(boxe/JJ/MT, passivas 1 e 2, forças 0,6–1,4, 3 táticas) e capturas de 8 delas.

| Item | Resultado |
|---|---|
| EMPERROU! começa no mesmo quadro do gesto | **OK.** Boxe agressivo sem=1: evento 1,800 s; log: `1.733 idle#3` -> `1.800 jam_start#0 fase=jam halo=true aviso=true`. 62 emperras: atraso máx 0,033 s |
| Luz vermelha | **OK com ressalva de leitura.** O flash vermelho do corpo inteiro (0,2 s) lê muito bem; a luz-piloto vermelha/verde pintada na ombreira é pequena em 640x360 e quase não se distingue (observação O1) |
| Faísca | **OK** (`cib_spark` + pontos amarelos no cotovelo no quadro do gesto) |
| Tapas aos 0,3 e 0,7 s | **OK.** Log de sons: `1.800 cib_jam, 1.800 cib_spark, 2.100 cib_slap, 2.500 cib_slap, 2.800 cib_plim`; quadro 1 do `jam_hold` em 2,136 e 2,536 |
| Números dourados na janela | **OK, porém sutil (O2).** Dentro da janela os números saem em dourado escuro (Y0 `e0a040`) com um brilho em cruz; fora, amarelo claro (Y1 `f5d26b`). A diferença existe, mas é de matiz |
| "plim" no fim | **OK.** `2.800 cib_plim` (T + 1,0), `jam_release` quadros 0–1 e volta ao `idle` em 3,0 s; o tique recomeça 0,4 s depois (`heavy` em 3,13 s) |
| Mesmo no chão e no clinch | **OK.** `jam_ground_start` (JJ, 5 emperras vistos) e `jam_clinch_start` (MT Clinch, 3 emperras vistos), atraso 0–0,022 s, com luz, faísca e EMPERROU! (exceto B2) |
| "tss" só no contato do direto | **OK.** 7 tiques = 7 `cib_tss` (3,233 / 4,233 / 5,233 s ...); nenhum no `idle` nem no `held_clinch`; o código só toca em `heavy`/`ground_punch` (`luta_ciborgue.gd:463`) |
| Entrada completa e curta | **OK.** Completa ~4,0 s: luz apaga + linha vermelha, cai pelo teto, pousa, ergue a prensa, trava, 3 tapas (3 `cib_slap`), destrava, nome; sons `cib_drop`, `cib_land`, `cib_drum` tocam. Curta ~1,2 s: já no ringue, tapa, nome "A PRENSA / O BRAÇO É DA USINA". Pulável |
| K.O. e derrota à vista | **OK.** K.O.! em cima da queda (capturas `D1_m.png`); janela de fim com o motivo (4 motivos conferidos nas capturas `fim_*`) |
| Emperra com O LENÇOL em cima | **OK.** Pano cobre 7,63–8,83 s; o emperra que cairia em 8,2 sai em **8,833 s**, quando o pano sai, com o gesto inteiro |
| 8 sons `cib_*.wav` | **OK.** Existem (0,16–0,40 s, não mudos) e os 8 tocam em jogo (tss, jam, plim, slap, spark, drum; drop e land na vinheta completa) |
| NÃO DOBRA! / TRAVOU! | **FALHA em jogo: B1** |

**Pergunta-régua (1ª luta): "deu para entender a prensa?"** Sim: em 1,8 s ele para o soco no meio, fica vermelho, aparece EMPERROU!, bate no cotovelo duas vezes e
"plim"; o jogador bate forte nesse intervalo e vê os números dourados. A vinheta completa mostra a mesma imagem 1 vez antes do sino. O que o jogador NÃO lê é o
"metal trava chave e contragolpe" durante a luta (B1): isso só sai na prévia e no motivo da derrota.

## 2. Fluxo
- **Vitória do urso:** janela "URSO VENCIDO" mostra "PRÓXIMO INSCRITO… DIA 9" (`f10d2_vitoria_urso.png`; `secret_next_name` = "O INSCRITO Nº 13"), e o calendário "PRÓXIMA LUTA SECRETA: 8 DIAS". OK.
- **Prévia anônima:** "O INSCRITO Nº 13", silhueta, "PROFISSÃO: PRENSISTA. BRAÇO: DA USINA.", cartão TIQUE E TRAVA, travas, desafio com chance. OK. (A chance do desafio na prévia da captura é 39%; ver O3.)
- **Prêmio:** PRENSA VENCIDA, PARAFUSO DA PRENSA DOURADO, +$1,00M +1,50K fama; 1ª vez com "LISTA CONFERIDA. NÃO CONSTA MAIS NADA." (`f10d2_premio_fecho.png`); raro "PARAFUSO ASSINADO / DESAFIO CUMPRIDO". OK.
- **Prateleira do Esconderijo:** 2º troféu (comum e raro) no 6º lugar. OK. Nenhum texto de mestre/dono/"em breve".
- **Fala do fecho:** `cl_torneio_secreto_fim` entra na fila e é pedida na sala calma (gatilho `defer`; `qa_10d2_extra`: `balao=cl_torneio_secreto_fim`, `lines_seen` gravado). Ver B4 sobre quem fala.
- **Desafio raro:** vence antes do fim com o golpe final em janela. Medido no simulador: 8–29% por combinação (Boxe Contragolpista 0%, aceito C3).
- **O ciborgue não treina no templo** (`estado_templo_secreto` depois da vitória: só o parceiro do urso) e **o envelope some depois do urso** e não volta para o ciborgue (volta na campanha seguinte). OK.
- Escada completa depois do ciborgue (índice 20, `fight_day -1`); vitória repetida não paga de novo; `concluir_luta` 2× não duplica; `lutar` sem luta/duplicado não quebra.

## 3. Save (v13, opcionais)
`qa_10d2_extra.gd` (84 checagens, todas PASS) + `test_fase10d2` T5/T6 + `test_save`:
- Save continua v13; save da 10d1 (índice 19, `fight_day -1`) vira "A PRENSA em hoje + 8"; save antes do urso, nada muda; **cópia do save do dono** abre sem erro e sem nada novo.
- **`permanent.secret` corrompido** (12 jeitos): string, número, array, null, vazio, ficha como string/array, `won` negativo/texto/enorme (1e30, 1e300)/fração, `challenge > won`, id desconhecido ou vazio: todos carregam, valores caem no intervalo 0–1.000.000.000, `challenge` limitado a `won`.
- **Vitória no ciborgue sem o urso vencido: descartada com aviso** (também com `won` do urso 0 ou ficha do urso vazia). Só derrotas no ciborgue sem urso sobrevivem (`lost` 4): inofensivo.
- **`career.fight.result.bear.jams` corrompido** (string, null, negativos, 1e30, 500 itens, texto, "nan", `bear` string/nulo/vazio): carrega, `luta_atual()` não quebra (jams filtrados a [0, 1000] e no máximo 100).
- Atributos extremos na luta (0, 1e-300, 1e300, só força, só resistência, 1e30/1/1, NaN/inf/negativo): a luta fecha sem erro.

## 4. Medição completa (obrigatória no fechamento) — Python do Blender, `-I`
Comandos: `fase10d2_sim.py luta honesta desafio calib` e, em 10 jogadores × 18 campanhas × 6 combinações a 4/s, `SIM_N10D=10 SIM_K10D=18 fase10d2_sim.py carreira ritmo`;
teto: `SIM_10C2_TETO=1 fase10d1_sim.py teto` (24 jogadores). Os números **reproduzem o design** (mesmas tabelas §8).

**Ritmo (critérios 4, 6, 16)** — 1ª chegada, visitas ao templo até vencer, prévia, vitória real, tempo total:
| Combinação | 1ª chegada (camp.) | campanhas da 1ª chegada até vencer (med; p90; nunca) | visitas (med; máx) | prévia 1ª luta (med; p25) | vitória real | tempo total (med) |
|---|---|---|---|---|---|---|
| Boxe Mão rápida | 11 | 1; 5; 0 | 1; 2 | 90%; 98% | 36/40 (90%) | 400:45 |
| Boxe Contragolpista | 12 | 2; 99; 2 | 2; 2 | 88%; 91% | 18/22 (82%) | 446:51 |
| JJ Finalização | 13 | **4**; 99; 1 | 1; 2 | 96%; 98% | 22/22 (100%) | 425:51 |
| JJ Por cima | 11 | 0; 4; 0 | 1; 3 | 81%; 91% | 41/45 (91%) | 367:19 |
| MT Canela | 12 | 0; 8; 0 | 1; 1 | 94%; 98% | 31/35 (89%) | 371:03 |
| MT Clinch | 10 | 2; 99; 1 | 2; 2 | 90%; 97% | 33/39 (85%) | 387:24 |
- Diferença de tempo entre combinações: **22%** (367:19 a 446:51; meta 28%). Templo (urso + ciborgue): sem compra p90 3:08–3:54; 1 clique 91–299% da renda.

**Táticas (300 sementes, ×0,85 / ×1,00):** melhor tática >= 50% em todo ×1,0 (Boxe MR 89%, Boxe Ctr 89%, JJ Fin 92%, JJ Pc 86%, MT Can 93%, MT Cli 80%); melhor − pior >= 15 em 8 de 12.
**Luta:** sinal 100% em todas as combinações e forças; 1º emperra 1,8–1,9 s; emperras por luta 1,7–2,8; tela 8,0–19,0 s.
**2ª arte:** O LENÇOL é a escolha do robô em 56% (JJ 17%, Boxe 17%, MT 11%); ganha do MT por 0,3–2 pontos só nos 2 jeitos travados. **Prévia × real:** média 1,2, pior 8,0.
**Desafio raro:** Boxe MR 15%, Boxe Ctr 0%, JJ Fin 8,5%, JJ Pc 19%, MT Can 29%, MT Cli 24% (×1,0).
**Teto:** ver critério 10 (8,0% e 10,2% no R1).

## Bugs
| # | Gravidade | Quem corrige | Bug |
|---|---|---|---|
| **B1** | **Média** | UI/UX (régua de avisos de `luta_ciborgue.gd`/`tela_luta.gd`) + Designer (decidir o sinal) | **NÃO DOBRA! / TRAVOU! quase nunca aparece em jogo.** `aviso_menor_livre()` só deixa o aviso menor sair se nenhum EMPERROU! cair a menos de 1,9 s, e `aviso_livre()` também some com banner do jogador na tela. Mas as chaves/contragolpes bloqueados se concentram no 2º/3º round, junto dos emperras (8,2 s e 13,6 s). Medido (`qa_10d2_bloqueio.gd`, 2 combinações travadas × 3 táticas × 399 sementes): **216 de 251 bloqueios (86%) caem dentro da janela de 1,9 s de um emperra** e são suprimidos. Reprodução: `Godot --path . --resolution 1280x720 --position 1950,40 --max-fps 30 --script res://tests/qa_10d2_luta.gd -- --arte=bjj --pas=1 --f=1.0 --tat=defensive --sem=4 --out=<pasta>`: bloqueio da chave em 7,65 s; `AVISOS_T` só `[1.8, 8.21]`, nenhum texto de trava (na tela só "PEGADA!" do jogador). O jogador só vê o número cinza. Efeito: a lição "metal trava chave e contragolpe" não lê na luta, só na prévia e na derrota. Sugestões: dar prioridade ao bloqueio sobre o espaçamento quando o emperra está a mais de 0,9 s, ou mostrar a trava no cartão/HUD do jogador (o `ui_audit` não pega isso: os estados `f10d2_trava_*` mostram EMPERROU!/PEGADA!, não a trava) |
| **B2** | Baixa | UI/UX | **EMPERROU! (texto) some quando há banner do jogador na tela** (SUPER UPPERCUT!, CLINCH!, PEGADA!) ou outro aviso < 1,9 s antes. M5 do design só protege o letreiro do round. Medido: 3 de ~60 emperras em 40 lutas (~5%), sempre sem o texto mas com gesto, flash, luz, faísca e janela. Reprodução: MT passiva 2 (Clinch) defensivo sem=2: banner 7,02–8,55 s, emperra em 8,2 s, `aviso=false`. Não derruba o critério 17 (o gesto é o sinal), mas é o "sinal que falha" do aviso. Sugestão: deixar EMPERROU! passar por cima de banner do jogador, ou encurtar o banner |
| **B3** | Baixa | Roteirista | **Vaza o nome antes da 1ª vitória:** `reason_opp_adv_cib_gears` = "A PRENSA PEGOU VOCÊ NO TIQUE" aparece na janela de derrota logo abaixo de "O INSCRITO Nº 13 VENCEU NO 4º ROUND" (`f10d2_fim_gears.png`). Os motivos do urso não citam o nome. Sugestão: "O TIQUE PEGOU VOCÊ" ou "O INSCRITO PEGOU VOCÊ NO TIQUE" |
| **B4** | Baixa | Roteirista/Diretor | **Quem fala o fecho:** `cl_torneio_secreto_fim` ("conferi o braço 2 vezes. consta.") tem falante `coach` (o Osmar), mas o texto do Roteirista diz que é a juíza ("a mesma figura que conferiu a ficha do urso"). Na boca do Osmar a frase conta outra coisa. Decidir: criar o falante da juíza ou reescrever a fala |
| **B5** | Baixa | UI/UX | **Falta estado no `ui_audit` para a desistência (`tap_out`)**, previsto no design §12 ("desistência (tap_out)"). Conferido à mão em jogo (JJ Finalização defensivo sem=6, finalização aos 7,65 s: `tap_out#0..5`, legível), mas sem trava automática |

### Observações (não são bugs)
- **O1:** a luz-piloto pintada na ombreira (vermelha na janela, verde no "plim") é pequena demais para ler em 640x360; quem lê é o flash vermelho do corpo, o EMPERROU! e a faísca.
- **O2:** número dourado (Y0) × número normal (Y1) só difere de matiz e pelo brilho em cruz. Se o Diretor quiser mais separação, é cor/tamanho (mesmo mecanismo aprovado do urso).
- **O3:** a prévia mostra "CHANCE DO DESAFIO: 39%" na tática selecionada na captura (acima da régua de raro <= 20%; o design já aceitou 8–29% e o Contragolpista 0%).
- Os avisos de `WARNING` de Godot vistos nos logs (save sem discípulo, aparelho de outra arte, 2ª passiva sem meta) são dos estados de teste do `ui_audit`/`test_fase10d1` e já existiam.

## Ressalvas de medição (para o Diretor, não são bugs)
- **R1 (teto):** 10,2% só no R1 (CENTRO vazio, MT Clinch, trecho regional anterior ao templo) e 8,0% com CENTRO normal; informado, não corrigido.
- **R1b (critério 16):** pela leitura do design ("visitas ao templo": 1–2) passa em todas. Pela leitura literal "campanhas depois da 1ª chegada", a mediana do **JJ Finalização é 4** (> 2; um jogador chegou cedo e só voltou ao templo na campanha 13); as outras 5 combinações ficam em 0–2. O design já avisou isso (§8.1).
- **R2 (critério 5):** melhor − pior < 15 em 4 de 12 pontos (Finalização ×0,85, Canela ×1,0, Clinch ×0,85 e ×1,0). Mesma régua aceita na 10d1 (D4).
- **R3 (critério 6):** O LENÇOL em 56% (meta ≤ 50%), aceito pelo dono em C7; remedir se travas ou O LENÇOL mudarem.
- A prévia × real tem pior caso 8,0 pontos (Boxe Mão rápida ×0,85 agressivo), mesmo ruído de 200 sementes da 10d1 (8,5).

## Arquivos
- Testes novos: `tests/qa_10d2_luta.gd` (luta real em movimento + sons), `tests/qa_10d2_extra.gd` (massa, extremos, fluxo, fora de ordem, saves sujos, cópia do dono),
  `tests/qa_10d2_bloqueio.gd` (B1), `tests/qa_10d2_fim.gd` (sementes de finalização), `tests/qa_10d2_montagem.gd` (folha de contato das capturas).
- Capturas e logs: `%TEMP%\qa10d2\` (`L1_m1.png` luta completa, `L2_m1.png` clinch, `V1_m.png` entrada completa, `D1_v.png` entrada curta, `D1_m.png` derrota, `S1_m.png` desistência, `B3_m.png` bloqueio sem sinal; `audit10d2\` os 30 estados da fase).
- `tools/sim/fase10d2_vetores.json` foi regravado pelo simulador e restaurado com `git checkout` (nenhum arquivo do jogo alterado).

---

## Reteste (commit `1e2b227e`, 2026-12-14)
Conferido nas capturas (`%TEMP%\qa10d2\audit_re\`), `ui_audit` com janela nos `f10d2_*` e `tests/test_fase10d2.gd` headless sozinho.

| Item | Resultado |
|---|---|
| `ui_audit --estrito` nos 34 estados `f10d2_*` | **0 problemas**, ignore 3 (meta <= 15) |
| `test_fase10d2.gd` | **188/188 PASS**, sem erro de script |
| `qa_10d2_trava_regua.gd` | 123 lutas com bloqueio: aviso aparece em **123 (100%)** (antes, sem contar banner: 48%); a guarda do save real passou |
| **B1** | **Corrigido.** `f10d2_trava_contra`: "TRAVOU!" legível logo abaixo do letreiro "3º ROUND"; `f10d2_trava_sub`: "NÃO DOBRA!" abaixo de "SUPER PEGADA!"; `f10d2_trava_junto`: "NÃO DOBRA!" (cinza, mais fraco) acima de "EMPERROU!" sem se cobrirem. Ressalva pequena: no cinza o aviso é menos contrastado que o EMPERROU!, mas lê |
| **B2** | **Corrigido** nas capturas: EMPERROU! visível com o banner "3º ROUND" e junto da trava |
| **B3** | **Corrigido:** `reason_opp_adv_cib_gears` = "O TIQUE PEGOU VOCÊ NO FIM", sem o nome |
| **B4** | **Corrigido:** fala do Osmar (`coach`): "um urso, agora um braço. / me pergunto quem vem." (não afirma mais que ele conferiu o braço) |
| **B5** | **Corrigido:** `f10d2_tap_out` mostra FINALIZOU! com a prensa derrubada no chão, legível |
| Ficha no Dossiê | `f10d2_ficha_aba`: aba SECRETO com Armando Pardo e A PRENSA ("O DO BRAÇO EMPERRADO", "VENCIDO NA 2ª CAMPANHA", desafio); `f10d2_ficha_ler`: janela com o que faz, manchete, testemunha e desafio, sem corte |
| Desvio do UI/UX (sem o corte de 0,9 s) | **Aceito:** os dois avisos ficam em lugares diferentes e nas capturas nunca se cobrem; com o corte seria 79,7% em vez de 100% |

**Veredito do reteste: B1 a B5 corrigidos, nenhum bug novo achado. Pronto para o Diretor fechar a 10d2.** As ressalvas de medição R1–R3 acima seguem como estavam (decisão do Diretor).
