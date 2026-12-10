# Fase 10b (chefe Cornélio, luta de 2 fases): relatório do QA

Ponta testada: `104f163e` (branch `fase-10b`). Save real do dono: hash igual antes e depois (`F63E8D61...`). Tudo com APPDATA temporário, janelas com `--position 1950,40 --max-fps 30`.

## 1. Resultado em uma linha
**NÃO PASSA ainda.** A luta, a vida que passa, as 2 fases, os prêmios, o save e a prévia estão corretos. Mas o `ui_audit --estrito` acusa **6 problemas** (um deles é texto invisível de verdade), a virada longa nunca aparece na 1ª vitória, e o HUD mostra o Magno durante a virada.

## 2. Verificações do pacote
| Item | Resultado | Evidência |
|---|---|---|
| `tools/run_tests.ps1` inteiro | OK | "TODOS OS TESTES PASSARAM"; save real intacto |
| `foto.gd` igual à main | OK | hash `69B29583...EB6FB` nos dois |
| `ui_audit --estados todos --estrito` | **FALHOU** | `ESTADOS 1023 \| PROBLEMAS 6`, ignores 13 (limite 15). Ver B1 e B4 |
| `tests/qa_10b_extra.gd` (este QA) | 164/165 | falha só a do B2 |
| `tests/qa_10b_luta_real.gd` (cena real) | OK | `--blocos`, `--lote`, `--fechar`, `--lencol`, `--pular`: 0 falhas fora o B2/skip esperado |

## 3. Critérios e casos do design (§12)
| # | Caso | Resultado |
|---|---|---|
| T1/T2 | w2 não vencido = sem IR; vencidos = cartão DEGRAU 3, "2 FASES" e "FASE 2: ???" | OK (test_fase10b + capturas `f10b_previa_antes`) |
| T3 | `FASE 1: x% - FASE 2: y%` depois de ver o coelho | OK (`f10b_previa_depois`: 100% e 57%) |
| T4 | casos exatos do simulador | OK (test_fase10b) |
| T5 | mesma semente = mesma luta; `briga_lutar` = `chefe_fases` | OK, 6 artes x 6 sementes, 0 divergências |
| T6 | `life0` não muda lutas comuns | OK (foto idêntica) |
| T7 | vida continua | OK: `life_start_2` = vida do fim da fase 1 em **120/120** lutas de cada um dos 24 conjuntos (6 combinações x 4 tamanhos, 2.880 lutas); na cena real a barra do vulto começou em 0,802 = `life_start_2` 0,802 |
| T8 | prévia honesta (1.000 lutas) | **OK com ressalva**, ver §4 |
| T9 | perder na fase 1 | OK nas 6 artes: lost +1, pista +1, `phase2_seen` não muda, carta "ainda não.", capuz gasto, sem mexer em dinheiro/FAMA, degrau não volta |
| T10 | perder na fase 2 | OK nas 6 artes: lost +1, pista +1, `phase2_seen` verdadeiro, motivo "CAIU NO COELHO. A FASE 2 COMEÇOU COM 69% DA VIDA", carta da derrota |
| T11 | 3+ derrotas e 40 derrotas | OK: pistas travam em 2, leitura <= 1, chefe continua o próximo |
| T12/T13 | vitória e desafio | OK: ficha no Dossiê, página `comic_w3` (rara com desafio), troféu no lugar 2 (normal ou raro), título, golpe novo, estilo `world_lua_torta`; 2ª vitória não duplica nada; capuz some só com os 3 desafios feitos |
| T14/T15 | plano B e sem arte | OK (test_fase10b); captura `f10b_fase2_carta_plano_b` ("ESSA EU NÃO VI") |
| T16 | passivas em toda luta | **OK**, ver §5 |
| T17 | fechar no meio | **OK**: fechando na fase 1, na virada e na fase 2 (cena real), ao reabrir `won` 1, lenda e rounds iguais, sem ronda travada |
| T18 | save sujo | OK: 8 formas sujas (negativos, 1e30, texto, lista, w3 sem w2) e save sujo no disco carregam sem quebrar; `clues` 0-2, `phase2_seen` bool |
| T19 | critério 2 (com e sem a noite do chefe) | OK: só `black_cat`, capuz e dinheiro mudam, nas 2 vitórias/derrotas; RNGs iguais |
| T20 | O LENÇOL numa briga comum depois de vencer | OK para K.O. (ver B5) |

Prêmios e menu: a camada `lua_torta` aparece na parede só com `won >= 1` (some se o save for mexido); `f10b_menu_lua_torta` mostra a Lua Torta pendurada ao lado da placa "CIRCO". Esconderijo mostra a cartola no lugar 2 (`f10b_esc_trofeu`, `f10b_esc_trofeu_raro`). Álbum página 3 e rara (`f10b_album_w3_rara`) bonitos e legíveis.

## 4. T8: a prévia contra a luta real
54 casos (6 combinações de arte x 3 tamanhos 0,95/1,075/1,2 do Cornélio x 3 táticas), cada um com a prévia de 200 sementes (o número que o jogador vê) e 1.000 lutas reais com sementes novas.
- Viés médio: **-0,94 ponto** (a prévia é, em média, um pouco mais dura que a luta). Sem viés sistemático.
- Prévia de 200 sementes: pior diferença **7,6 pontos**; **6 dos 54** ficam fora de +-5 (ex.: bjj/2 tamanho 1,075 tática agressiva, prévia 73,5% x real 81,1%).
- A mesma conta com 1.000 sementes: pior **5,4**, dentro do ruído de duas amostras de 1.000.
- Leitura: é ruído de amostra (200 sementes dão até +-7 pontos a 95%); a conta é honesta. Se o dono quiser +-5 garantido na tela, a prévia teria de usar ~500 sementes (custo: prévia mais lenta). Não é bug.

## 5. T16: lençol, sumiço, carta e JÁ VI! em 100% (inclusive jogador forte, R5)
Lógica (luta real por `briga_lutar`, 3 táticas x 40 sementes = 120 lutas por tamanho, 6 combinações, tamanhos 1,0 / 1,2 / 3,0 / 6,0 do Cornélio): **0 falhas nos 24 conjuntos (6 combinações x 4 tamanhos)**.
- Sumiço do Magno na fase 1 (ataque, esquiva, trava ou queda): **120/120** em todos. Com tamanho 3,0 a maioria vira "queda" (98/120) e com 6,0 é 117/120 queda: o R5 está resolvido.
- Vulto golpeia na fase 2 (portanto o 1º JÁ VI!): **120/120**.
Cena real (24 lutas completas: 6 combinações x tamanhos 0,5 (cai na fase 1) / 1,2 / 3,0 / 6,0): lençol cobrindo o ringue na entrada em todas, nenhum lençol no meio, cartola tremendo 1 s antes (ou "some na queda" quando o jogador é forte), virada, carta na entrada da fase 2, e o 1º JÁ VI! cai no 1º golpe do vulto (golpe em 0,90 s, carta em 0,91 s). Pulando a virada e a carta (`--pular`) tudo continua certo (barra do vulto, JÁ VI!, prêmio).

## 6. Bugs
### Para o Programador
**B2 (média, sensação de jogo): a virada longa nunca aparece na 1ª vitória.** Pelo design a virada dura 5,0 s e a carta 1,2 s "na 1ª vez", e 2,0 s / 0,6 s depois. `scripts/estado/chave_mundial.gd:671` usa `primeira = (won == 0)`, mas o `_extras_fases` roda depois de a vitória já ter sido gravada: quem vence de primeira recebe `turn_s 2.0` e `card_s 0.6` (a versão curta) no momento mais marcante do jogo. Só quem perde passa a ver a longa (e vê de novo a cada derrota até vencer).
- Reproduzir: `qa_10b_extra.gd` ("virada: na PRIMEIRA vez ... vence, a virada e longa (turn_s 2.0, card_s 0.6)"), ou jogar a 1ª luta e vencer. Também medido na cena real: virada de 2,0 s, carta de 1,1 s.
- Sugestão: usar "o coelho ainda não foi visto antes desta luta" (`phase2_seen` lido antes da gravação) no lugar de `won == 0`.

### Para o UI/UX
**B1 (média): o texto "2 FASES" da prévia é invisível.** `ui/janela_previa_briga.gd:213-216`: o chip `c_chip` é escuro (#14101a) e o texto foi pintado com a mesma cor (o `ui_audit` acusa `TXT_CONTRASTE contraste 1.00:1` nos estados `f10b_previa_antes` e `f10b_previa_depois`). Na captura é só uma caixa preta vazia ao lado do número. Reprova a fase pelo verificador.

**B4 (média, verificador): 4 achados `AUDIT` no estrito.**
- `f10b_esc_degrau3`: "o capuz está clicável e leva ao Esconderijo ({ })", "o clique no capuz abre o Esconderijo", "o Esconderijo abre na chave mundial" falham (a captura mostra a sala do templo sem capuz). O jogo está certo: na cena real o capuz aparece e abre no mesmo cenário (testado com `QA10B_DESAFIO=1`); o problema é a montagem do estado no verificador. Reproduz sozinho: `--estados f10b_esc_degrau3`.
- `f10a_esc_fechada` (estado da 10a): "a chave fechou (os 2 vencidos e cumpridos)" falha porque agora a chave só fecha com o Cornélio vencido. O estado precisa incluir o `night_w3` vencido com desafio.

**B3 (baixa/média, acabamento): o HUD na virada ainda mostra o Magno.** Durante os 2 a 5 s da virada o topo diz "O MÁGICO, COM TUDO" com a barra vazia e o retrato do Magno, enquanto o coelho já está de pé no lugar dele (capturas `f10b_virada_sugado`, `f10b_virada_lona`, e quadros reais). O HUD só vira "O DA CARTOLA DE VERDADE" quando a carta começa. Sugestão: trocar o HUD quando a Lua Torta acende (o momento do "O COELHO SE LEVANTOU").

### Para o Designer de Jogo / Programador (decisão)
**B5 (baixa): O LENÇOL só acontece em K.O. por dano.** O design §8.1 diz que vitória por pontos faz o lençol no gongo. O `ui/luta_lencol.gd` ignora pontos, finalização e luta curta (golpe antes de 0,15 s). Resultado e chance iguais aos de quem não venceu o chefe (conferido), então é só gesto. Dizer se pode ficar assim.

## 7. As três dúvidas do UI/UX
1. **Faixa vertical atravessando a placa "CIRCO LUA TORTA" em `f10b_fase2_carta`: não é bug.** É a carta virando (escala x 0,05, 0,12 s) captada no meio do giro; na luta real a carta aparece de costas (Lua), vira e mostra a luva (`caps/cap_07` e `cap_08`). Só vale dizer que a carta, ao parar, cobre a placa do circo por ~0,7 s; é teatral e aceitável. Dica: o verificador poderia capturar depois do giro.
2. **"A LONA SOBE E A LUA TORTA ACENDE" solto sobre o cenário:** dá para ler (contorno escuro), mas passa por cima do ônibus claro ao fundo e perde contraste em "TORTA ACENDE". Baixa gravidade; uma faixa escura atrás (como a do letreiro grande) resolveria.
3. **HUD na virada:** é o B3 acima.

Pequenos: o selo "PLANO B!" encosta no alto da carta na fase 2 (captura `f10b_fase2_carta_plano_b`). O ícone da passiva JÁ VI ISSO ainda é o do Diretor de Arte (pendente, não conta).

## 8. Sensação de jogo e visual
- **O que ficou muito bom:** o Circo Lua Torta, o Magno de casaca dourada, a cartola que treme, a virada (o Magno sugado, a lona subindo, a Lua Torta acendendo e o coelho pulando para o ringue) e a carta virando com a luva. As cartas de derrota ("ainda não." e "quase. volta com truque novo.") dão personalidade ao chefe. O motivo de derrota ("CAIU NO COELHO. A FASE 2 COMEÇOU COM 69% DA VIDA") é claro. O álbum e a Lua Torta do menu são um prêmio bonito.
- **Ritmo:** a luta inteira (entrada + fase 1 + virada + carta + fase 2 + fim) fica em torno de 35-50 s, com a parte parada (virada e carta) de 3 a 6 s. Bom, desde que a virada longa apareça na 1ª vitória (B2).
- **O que machuca o feel:** B2 (a virada mais bonita encurtada justo na 1ª vitória), B3 (HUD errado no meio da cena mais forte) e o texto invisível "2 FASES" na prévia, que o jogador vê antes de toda luta (B1).
- Quem muito forte (3x e 6x) vê o Magno sumir na queda, a virada, a carta e o JÁ VI!: não pula nada importante.

## 9. Riscos
- A prévia de 200 sementes erra até 7-8 pontos por caso (ruído); média sem viés.
- O capuz não aparece sem arte escolhida (comportamento da 10a, o QA sempre usa arte).
- Falta o ícone JÁ VI ISSO (em andamento com o Diretor de Arte).

## 10. Testes deste QA (`tests/`)
- `tests/qa_10b_extra.gd`: T8 completo (54 casos, 1.000 lutas), T5/T7, derrotas em 6 artes (fases 1 e 2), vitória, 2ª vitória, desafio, prêmios, menu, T17 (lógica), T18, T19, extremos, 40 derrotas, cidade sem mudança, virada longa na 1ª vez.
- `tests/qa_10b_luta_real.gd`: `--blocos` (T16 por lógica), padrão (1 luta real), `--lote` (4 tamanhos), `--fechar` (T17 na cena), `--lencol` (T20), `--pular`, `--capturas=<pasta>` (quadros reais da virada e da carta), `QA10B_SEM`, `QA10B_DESAFIO`.

## 11. Veredito
**Não pronto para o Diretor revisar.** Devolver: B1 e B4 (UI/UX, verificador a 0), B2 (Programador), B3 (UI/UX). B5 é decisão do Designer. Depois disso o QA refaz run_tests, o ui_audit estrito e as lutas reais.

---

## 12. Reteste nas correções (pontas `e52cb88a`, `1bfe9b82`, `63e3526f`; branch `fase-10b`)

| Item | Resultado | Evidência |
|---|---|---|
| `run_tests.ps1` inteiro | OK | "TODOS OS TESTES PASSARAM"; save real intacto |
| `ui_audit --estados todos --estrito` | **OK** | `ESTADOS 1024 \| PROBLEMAS 0`, ignores 13 (limite 15), TXT_CONTRASTE 0 |
| `foto.gd` igual à main | OK | hash `69B29583...EB6FB` |
| `qa_10b_extra.gd` | OK | 165/165 (inclui "virada longa na 1ª vez") |
| Blocos de 100% (`--blocos`, 6 artes x 4 tamanhos x 120 lutas) | OK | 6 processos, 0 falhas: sumiço do Magno 120/120 (queda quando o jogador é forte), vulto golpeia na fase 2 120/120, vida passa 120/120 |
| Lutas reais em lote (6 artes x tamanhos 0,5 / 1,2 / 3,0 / 6,0) | OK | lençol na entrada, sumiço, virada, carta e JÁ VI! no 1º golpe em todas (as únicas "falhas" do lote são o cronômetro do meu teste a 3x de velocidade com a máquina carregada; refeito a 1x abaixo) |
| B2 virada longa na 1ª vitória | **CORRIGIDO** | cena real a 1x: virada **5,02 s**, carta 1,68 s (antes 2,0 s e 1,1 s); `qa_10b_extra` passa |
| B3 HUD troca na virada | **CORRIGIDO** | cena real: HUD "O MÁGICO, COM TUDO" -> "O DA CARTOLA DE VERDADE" e barra 0,00 -> 1,00 até o fim da virada; captura `f10b_virada_curta` |
| B1 chip "2 FASES" | **CORRIGIDO** | `f10b_previa_antes`: texto legível; ícone do JÁ VI ISSO aparece no cartão da prévia |
| B4 estados do verificador | **CORRIGIDO** | `f10b_esc_degrau3` e `f10a_esc_fechada` sem achados |
| B5 O LENÇOL em vitória por pontos | **CORRIGIDO** | cena real (`--lencol`): vitória por pontos (fim 16,0 s) com a capa no gongo (121 quadros); K.O. continua com a capa (142 quadros); sem vencer o chefe, nenhuma capa |
| Faixa escura na linha de baixo | OK | "A LONA SOBE E A LUA TORTA ACENDE" legível sobre o ônibus |
| Pular a virada/carta | OK | tudo segue certo (barra, JÁ VI!, prêmio) |

### Bug novo (baixo, UI/UX)
**B6:** durante a virada, a barra de vida do Cornélio aparece **cheia mas vermelha** (o estado de "vida baixa" do Magno que acabou de cair ficou na barra; `ui/tela_luta.gd`, `hud_do_adversario_da_fase2`, que só chama `_barras[1].definir(1.0, false)`). Na fase 2 de verdade ela volta a amarela. Dura 2 a 5 s e parece que o coelho já entra quase morto. Ver captura `f10b_virada_curta`. Não reprova a fase sozinho.

### Veredito do reteste
**APROVADO**, com o B6 como acabamento pendente (não bloqueia). Pronto para o Diretor revisar.
