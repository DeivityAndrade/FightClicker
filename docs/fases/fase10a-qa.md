# Fase 10a (chave mundial da noite: Magno Sumiço e Seu Nonato): relatório do QA

QA, 2026-12-09. Branch `fase-10`, ponta `742170f5`, worktree `E:\Fightclicker\.claude\worktrees\fase-8b`. Critérios: `fase10-escopo.md` (10a: itens 1 a 6, 20, 21, 22), `fase10a-design.md` (D1 a D8, trava = Vampiro), `fase10a-api.md`, `fase10a-textos.md`.
Save real do dono: backup feito antes, `APPDATA` temporário na pasta de trabalho, hash do `save.json`, `save.json.bak` e `opcoes.cfg` igual no fim. Janelas em `--position 1950,40 --max-fps 30`, sem captura de monitor.

**VEREDITO: REPROVADO (1 bug alto, 2 médios, 2 baixos).** A lógica está sólida e a arte é bonita e impactante, mas o capuz do complexo some atrás do painel da loja (o jogador não acha a porta da chave) e o Magno mostra pouco o que o faz ser o Magno. Ver "Bugs".

## 1. Critérios de aceite

| # | Critério | Resultado | Evidência |
|---|---|---|---|
| 1 | Quem não usa o capuz = igual (foto) | OK | `tools/refatoracao/foto.gd` na main (`6bf89359`, cópia por `git archive`) e na `fase-10`: `foto_main.txt` e `foto_10a.txt` com o mesmo SHA256 (`69B29583...`). A 1ª tentativa deu diferente só porque as duas rodaram juntas na mesma pasta `user://test/foto_robo*`; rodada sozinha deu idêntica |
| 2 | Quem vai à chave = quem faz SUSTO (mesmos dias, treino, FAMA, Legado, liga, rng; só muda o Gato Preto) | OK | `tests/qa_10a_extra.gd::_criterio_2`: mesmo save no complexo e no templo, com e sem a noite, vitória e derrota (4 casos): 0 campos diferentes fora de `black_cat`, `black_cat_hood` e dinheiro; `rng`, `_rng_evento`, `_rng_treino` iguais |
| 3 | Destrave testado no ponto certo e no errado; o Esconderijo diz o que falta; nada noturno no complexo/templo fora da chave | OK | 8 combinações das 3 travas: falta na ordem do design (cinturão, Ringue, lenda), aberta só com as 3. Lenda 149/150/151/99999/0/-5 corretas. No complexo SUSTO e brigas continuam recusados. Capturas `f10a_esc_trancada_*` |
| 4 | Dificuldade 50 a 80% na prévia; raro ≤ 20% | OK com ressalva | Nonato 52 a 72% e desafio 0 a 9% (sim do Designer, `test_fase10a` T12 prévia honesta: 1.000 lutas a ±5 pontos). Magno fica 70 a 98% (acima de 80% em 5 de 6 combos), o que o Designer já declarou como "degrau de entrada" (D5). Confirmei no motor real: Magno a tamanho igual dá 82 a 92% de vitória |
| 5 | Perder é pequeno | OK | 40 derrotas seguidas: `lost` 40, `clues` 2 (teto), lenda só sobe (+1 a +2 por derrota, 150 -> 190), dinheiro, FAMA, treino, escada, Legado, AQUECIDO, `career_number`, `world_belts` iguais; o Nonato não abre sem vencer o Magno; derrota depois de vencido não dá pista |
| 6 | Prêmios (fichas, páginas, estilos) no lugar certo, persistem, não mudam número de dia | OK | álbum 2 páginas trancadas -> página normal -> rara com o desafio; estilos `world_cartola` e `world_1961` liberados; fala devida em ordem `unlock`, `first`, `clue_*`/`win_*`, `boss_clue`; capturas `f10a_premio_*`, `f10a_album_*` |
| 20 | Teto ≤ 10% | OK (ressalva herdada R1) | `fase9c2_sim.py teto` (8 jogadores, 3/s): pior trecho com CENTRO cheio 8,5% (JJ Finalização); com CENTRO vazio 10,7% (MT Canela, `opp_reg_3`), o mesmo R1 já registrado na 9c2/9c1. A 10a não toca economia (a noite congela o jogo, sem ganho de treino; a foto da main é idêntica) |
| 21 | `run_tests.ps1` verde, save de teste | OK | `TODOS OS TESTES PASSARAM`, 65 arquivos, 8.566/8.566 asserts, `test_fase10a` 98/98, cena principal sem erro, cena torta do verificador reprova cada regra |
| 22 | `ui_audit --estados todos --estrito` com 0 problemas, `ignore` ≤ 15 | OK | `ESTADOS 994 | PROBLEMAS 0`, `PLACAR IGNORE: total 13 (meta <= 15) | com motivo 13 | sem motivo 0`. 32 estados `f10a_*` e capturas olhadas (ver 4) |

## 2. Lutas reais longas (cena principal, sem forçar evento): `tests/qa_10a_luta_real.gd`
Rodado pelo Fluxo de verdade (capuz -> Esconderijo -> IR -> aproximação -> prévia -> LUTAR), sorteio por semente achada em busca (instâncias separadas), fim da luta lido pelo relógio da luta (`_clock`). 51 itens, 0 falhas.

| Pedido | Resultado | Evidência |
|---|---|---|
| `night_w1_warn` toca 1 s antes do SUMIU! | OK | luta natural do Magno (JJ Por cima), SUMIU! em 6,30 s, `night_w1_warn` começa em 5,30 s |
| Lençol do momento e troca de arena | OK | luta natural de 8,10 s: `camadas` vira `arena_ringue` em t=5,48 s (virada do 1º round, 5,33 s), volta ao terraço em 6,48 s (1 s). Premio abre depois |
| Coelho na cadeira | OK | `coelho_seat` (590, 336) igual ao manifest, já sentado durante o letreiro de entrada e durante toda a luta, some junto com o terraço no lençol |
| Nonato com glow nos 2 primeiros rounds, depois `glow_off` | OK | `night_w2_glow` desde o início; `guard_until` 10,67 s; `night_w2_glow_off` em 10,68 s junto com `guarda=false`; o brilho nunca volta |
| O BRILHO APAGOU | OK | sinal na captura `f10a_luta_w2_apagou.png` (ícone da luva) e `guard_open_text` ligado ao mesmo instante |
| Entrada do Ginásio da Rua 9 (luzes e aplauso) | OK | 5 luzes, cadeiras aplaudem, arena volta ao terraço em ~4 s, pulável por clique |
| Derrota -> pista -> prêmio | OK | pista 1, linha "ele fica de luz só no começo...", fala `loss` do Capivarão, REVANCHE |

## 3. Pistas, álbum, falas, Osmar, textos, save

* **Pistas:** derrota dá +1 até 2, só para vilão não vencido; a passiva afrouxa só à noite; prévia mostra "PISTA DO CAPIVARÃO: n/2" e a linha do efeito. Testado em `test_fase10a` (T7, T8, T12) e nas lutas reais.
* **Álbum normal/raro, desafios, estilo de prêmio:** OK (capturas e `qa_10a_extra`).
* **Fala do Capivarão:** 1 fala por visita ao Esconderijo (`capivarao_fala_dita` ao mostrar); ordem correta. Observação de ritmo em "Observações".
* **Fala do Osmar `cl_ginasio_rua9`:** cena real (`--osmar`): com lenda 149 sem marco; ao subir para 150 o marco `world_key_opened` grava e o balão do Osmar aparece ~1 s depois. Marco e gatilho uma vez só. Risco R2 abaixo.
* **Texto `world_city_card` "SÓ NA CIDADE":** faz sentido. Ele só aparece no modo chave (complexo/templo) como cartão cinza no lugar dos cartões da cidade, uma vez por aba (`BECO | SÓ NA CIDADE`, `RINGUE | SÓ NA CIDADE`; captura `f10a_esc_aba_beco.png`), e o inverso aparece na cidade como `SÓ NO COMPLEXO E NO TEMPLO` (cartão da chave trancado, IR cinza). Os dois textos se completam, sem contradição. Não é bug.
* **Save:** o save real do dono (v13, campanha 6, sem `black_cat`) carrega sem aviso, chave fechada (`world_belts_min`), álbum com 2 trancadas, capa escondida, Capivarão calado, tick não cria `world`, regravar não inventa `world`. Valores extremos no bloco `world`: lista, texto, null, ficha numérica, `won` 1e30, negativos, `clues` texto/NaN/INF/1e30, ids estranhos: todos viram bloco válido (clues 0 a 2, won/lost ≥ 0), API (`album`, `dossie_mundo`, `esconderijo`, fala) não quebra. `world_seen` com 5.000 itens/lixo/string/número vira lista curta sem repetidos. Atributos 1e300, 0 e 1e-300 na luta: roda e premia sensato.
* **Cidade sem mudança:** garagem, academia e centro com a chave aberta x chave desligada nos dados: quadro (sem o cartão da chave), capuz, `hideout` e Dossiê iguais; IR da chave recusado; cartão da chave trancado `city`. Complexo/templo com a chave toda feita == chave desligada (sem capuz).
* **Capuz só onde deve:** garagem/academia/centro nunca entram em modo chave; complexo e templo só com algo a fazer (próximo degrau ou desafio pendente; só o desafio pendente também liga). Capturas `f10a_capuz_*`.

## 4. Sensação de jogo e visual
**Visual: forte.** Terraço do shopping com neon que falha, carrinhos, lua, o Magno com cartola e o coelho pequeno sentado na beira (letreiro "A CARTOLA TREME NO ESCURO"), o lençol branco cobrindo o ringue enquanto a arena vira o Ringue da Lua, o ginásio da Rua 9 acendendo luz por luz com cadeiras vazias aplaudindo, o Nonato azulado e translúcido no brilho, o álbum de quadrinho (página normal e rara com selo), a aba MUNDIAL com o mapa de 3 degraus e o busto do Capivarão. Alinhamento limpo. É o tipo de coisa que o dono pediu.

**Jogo gostoso: parcial.** A luta do Nonato é a mais legível (dura 10 a 15 s, o brilho e o "O BRILHO APAGOU" aparecem em toda luta que passa de 10,67 s, com o Nonato precisando mesmo de ser aguentado). A do Magno entrega pouco do que promete (bug B3): as lutas dele duram 3 a 6 s e o que o faz especial (SUMIU!, cartola tremendo, lençol) quase nunca aparece.

Medido no motor real, `--blocos` (Magno com atributos do tamanho dele, 40 sementes, 1ª tática):

| Arte / passiva | Vitória | Duração média | Lutas com SUMIU! | Lutas com lençol (fim ≥ 6,83 s) |
|---|---|---|---|---|
| Boxe 1 (Mão rápida) | 90% | 5,2 s | 5% | 2% |
| Boxe 2 (Contragolpista) | 87% | 6,2 s | 0% | 27% |
| JJ 1 (Finalização) | 87% | 5,5 s | 0% | 10% |
| JJ 2 (Por cima) | 92% | 5,5 s | 20% (até 33% mais fraco) | 12% |
| MT 1 (Canela) | 82% | 6,0 s | 0% | 5% |
| MT 2 (Clinch) | 85% | 6,0 s | 10% | 10% |

Contra o jogador forte (2x o tamanho) o Magno cai em 2 s e nada aparece.

## 5. Bugs

### Para UI/UX (e Diretor de Arte, para o ponto do prego)
* **B1 | ALTA | Capuz do complexo fica ATRÁS do painel da loja.** `elite_hood_spot` = (520, 68) na base 640x360; o painel da direita (aberto por padrão) começa em x ≈ 508. Reproduzir: `tools/ui/ui_audit.gd -- --estados f10a_capuz_complexo`, olhar a captura `f10a_capuz_complexo.png` (recorte do lugar: o prego não aparece, só o painel "VIZINHO DA CASA 12"). Com o painel aberto o jogador não vê nem clica o capuz, e o capuz é a única porta da chave no complexo (`ui/garagem.gd:42`, `fluxo.gd:205`). O estado do verificador só afirma `cap.visible` (não vê a sobreposição). O do templo (477, 66) fica livre, mas pequeno. Corrigir: mover o prego do complexo para x < 500 e reforçar o estado do verificador com a conferência de interseção com o painel.
* **B4 | BAIXA | Cartão da chave com a chave FECHADA (os 2 vencidos e os 2 desafios feitos) continua pedindo "SÓ NO COMPLEXO E NO TEMPLO" e IR cinza** quando o jogador está na cidade (`f10a_esc_fechada.png`): parece que ainda há o que fazer lá. `chave_mundial.gd:cartoes()` (`falta() == "city"` mesmo com `closed`). Esconder o cartão ou trocar por "CHAVE FEITA" (Programador).

### Para o Programador (e Roteirista na chave de texto)
* **B2 | MÉDIA | Prévia do Seu Nonato mente sobre o brilho.** Mostra "ATRAPALHA: TODOS NO 1º ROUND" (`scripts/estado/liga_regional.gd:49` usa `opp_passive_guard_hits` para toda passiva com `guard`), mas o brilho dura 2 rounds e o próprio painel ao lado diz "OS 2 PRIMEIROS ROUNDS" (captura `f10a_previa_w2_pistas.png`). O texto certo existe e nunca é lido: `opp_passive_adv_brilho_jeito` = "TODOS NOS 2 PRIMEIROS ROUNDS" (`ui_texts.json:1282`). Usar `opp_passive_<id>_jeito` quando existir também no ramo `guard`.
* **B5 | BAIXA (risco) | A fala do Osmar da chave pode se perder.** `escola_falas.gd:_guardar_vaga` só troca a vaga com prioridade estritamente maior; se outra fala `defer` de prioridade 9 já espera na vaga quando a chave abre, `world_key_opened` é descartado e, com o marco já gravado, nunca mais dispara. Reproduzido com `QA10A_SEMGAR` vazio: com a retomada de `cl_garagem_salva` ocupando a vaga, o balão `cl_ginasio_rua9` não tocou em 90 s de jogo; sem essa vaga, tocou em 1 s. Sugestão: `persiste` + reenfileirar, ou disparar o gatilho de novo enquanto a fala não estiver em `lines_seen`.

### Para o Designer de Jogo (com o UI/UX)
* **B3 | MÉDIA (sensação) | O Magno quase não mostra a passiva nem o momento.** Tabela da seção 4: SUMIU!/cartola tremendo em 0 a 10% das lutas (20 a 33% só no JJ Por cima), lençol em 2 a 27% (mediana ~10%), porque o lençol só entra se a luta passa de 6,83 s e as lutas dele duram 3 a 6 s. Como cada pista no Magno vale +0 a +4 pontos (design §5), a pista dele também quase não é sentida. Sugestão: lençol na entrada ou numa hora fixa que toda luta alcança (ex.: 2,5 s), e/ou subir o pesinho da trava do embalo para o SUMIU! aparecer mais (ou aceitar que o Magno é "o rápido que cai rápido" e deixar o lençol como cena de entrada).

## 6. Riscos e observações
* **R1 (herdado, 9c2):** teto com CENTRO vazio 10,7% a 3/s (MT Canela); com o CENTRO cheio, 8,5%. O simulador é em Python e não executa o código da 10a; a prova de que a 10a não mexe na economia é a foto idêntica e o critério 2.
* **R2:** ver B5 (risco da fala única do Osmar).
* **R3 (ritmo):** o Capivarão fala 1 vez por visita. Quem só entra no Esconderijo pelo complexo vê `unlock` na 1ª visita, e o "oi, eu sou o capivarão" (`first`) só aparece depois, na tela de prêmio da 1ª luta. Se o jogador abrir o Esconderijo na cidade antes (o mais provável, a chave abre lá), a ordem sai certa. Polimento, não bug.
* **R4:** o capuz do templo (pilar, ~8 px) é discreto; vale um brilho/pulsar como o do capuz da cidade para o jogador ver que a chave voltou.
* O texto `arena_noite_mundial_sub` ainda fala em "ESCADA ROLANTE PARADA", a arte tem escada de concreto: só texto, sem efeito.

## 7. Testes novos (`tests/`)
* `tests/qa_10a_extra.gd` (155 asserts, 155 OK): travas, cidade sem mudança, capuz por local, save do dono (`QA10A_SAVE=<caminho>`), valores extremos, 40 derrotas, derrota que não mexe na carreira, gatilho e marco do Osmar, critério 2, textos.
* `tests/qa_10a_luta_real.gd`: lutas reais pela cena principal (`--headless`, ou janela com `--position 1950,40 --max-fps 30`); modos `--blocos` (estatística do Magno), `--osmar` (balão na cena real), `--capuz` (checagem de capuz x painel; mede só o container, use a captura da B1).

## 8. Veredito
**Não pronto para o Diretor revisar.** Precisa voltar para: UI/UX/Arte (B1 alta, B4), Programador (B2, B5) e Designer (B3). Depois de B1 e B2 corrigidos e do B3 decidido (aceitar ou ajustar), o QA refaz `f10a_capuz_complexo`, a prévia do Nonato e as 3 rodadas de lutas reais.

---

## 9. Reteste na ponta `b7d469a7` (branch `fase-10`)

Correções testadas: B1 a B5 (commits `9aafe3d0` e `c7b9bf3f`), B3 refeito pelo design §13, arena "Circo Lua Torta", Capivarão v3, capuz do complexo e do templo.

| Verificação | Resultado | Evidência |
|---|---|---|
| `tools/run_tests.ps1` completo | OK | "TODOS OS TESTES PASSARAM"; save real intacto durante o teste |
| `ui_audit --estados todos --estrito` | OK | `ESTADOS 995 \| PROBLEMAS 0`; 13 ignores (limite 15) |
| `foto.gd` igual à main | OK | hash `69B29583...EB6FB` igual ao da main |
| `tests/qa_10a_extra.gd` | OK | 155/155 |
| `tests/qa_10a_luta_real.gd` (cena real, 6 combinações de arte/passiva, Nonato, derrota com pista) | OK | 108 itens, 0 falhas |
| B1 capuz visível e clicável (complexo e templo) | OK | capturas `f10a_capuz_complexo.png` (pendurado na parede, fora do painel) e `f10a_capuz_templo.png` (no pilar, à esquerda do painel); "capuz clicável" e "abre o Esconderijo" OK nas lutas reais |
| B2 prévia do Nonato | OK | captura `f10a_previa_w2_pistas.png`: "OS 2 PRIMEIROS ROUNDS ... ATRAPALHA: TODOS NOS 2 PRIMEIROS ROUNDS"; `guard_until` = 10,67 s |
| B3 lençol na entrada | OK | 6/6 lutas reais: a arena troca durante o letreiro, nenhum lençol no meio da luta (captura `f10a_luta_w1_lencol.png`) |
| B3 SUMIU! com a cartola tremendo 1 s antes | OK | 6/6 lutas reais com 1 sumiço e 1 aviso, casando (aviso em 2,60 s, sumiço em 3,60 s) |
| B3 "truque do outro lado" | OK | Magno espelhado em 7 a 36 quadros em todas as 6 lutas |
| B3 pista = -20% de agilidade | OK | prévia do Nonato com 2 pistas mostra agilidade 3,80T (cortada); `qa_10a_extra` cobre |
| B3 frequência (simulação, 40 sementes por caso) | OK com ressalva | de 0,9x a 1,0x o poder base: 95% a 100% das lutas têm >=1 SUMIU!; a 1,3x: 85% a 90%; a 2,0x: 70% a 75%; a 4,0x: 2% a 12% (o jogador mata antes do 1º ataque) |
| B4 cartão da chave completa | OK | `f10a_esc_fechada.png`: "CHAVE COMPLETA. OS DOIS CAÍRAM", sem cadeado nem IR cinza |
| B5 fala do Osmar com vaga ocupada | OK | `--osmar`: com outra fala na vaga (`cl_garagem_salva`), `cl_ginasio_rua9` chega 5,9 s depois e entra em `lines_seen` |
| Coelho na cadeira, arena `arena_noite_mundial`, Nonato (brilho 2 rounds, `glow_off`, O BRILHO APAGOU) | OK | itens da luta real |
| Save real do dono | OK | hash antes e depois iguais (`F63E8D61...`) |

Visual e sensação: o Circo Lua Torta (lona listrada, plateia, placa com a lua, cortina, coelho na cadeira) ficou muito mais bonito e combina com o Magno. O lençol na entrada com o letreiro "A CARTOLA TREME NO ESCURO" dá o susto antes da luta e agora aparece sempre. A cartola tremendo e o SUMIU! deixam a luta legível. Nenhum corte ou desalinhamento visto nas capturas da fase.

### Bugs
Nenhum bug novo. B1 a B5 estão CORRIGIDOS.

### Observações (não bloqueiam)
- R5: com o jogador muito mais forte que o Magno (2x ou mais) a luta acaba antes do 1º ataque dele e o SUMIU! some em parte das lutas (a 4x, quase todas). É coerente (ele cai antes), só vale o Designer saber que o "quase toda luta" vale na faixa em que o jogador chega no limite da chave.
- R6: na captura `f10a_esc_fechada.png` a fala do Capivarão aparece cortada ("TEM GENTE DE LONGE / CH"); é a máquina de escrever no meio da frase (a captura é tirada com a fala ainda digitando), não é texto cortado.
- Teto (R1): sem mudança em relação à rodada 1 (herdado, fora desta fase).

### Veredito do reteste
APROVADO. Pronto para o Diretor revisar. Os testes novos desta rodada: `tests/qa_10a_luta_real.gd` (agora com `_magno_b3` e `--blocos` pela regra nova de sumiços).
