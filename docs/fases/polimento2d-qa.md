# Polimento 2d: QA do Aparador (Muay Thai) e das vagas do sorteio

QA, 2026-12-05. Branch `polimento-2d` (worktree `fase-8b`), 7 commits sobre `origin/main` (2dd4435). Nada de `scripts/`, `scenes/`, `ui/`, `data/` foi alterado.
Save real do dono: pasta inteira com 2034 arquivos, hash antes = hash depois (`9533fced...`), `save.json`/`.bak`/`opcoes.cfg` iguais. Todas as rodadas usaram
`APPDATA` temporário. Janelas no 2º monitor (`--position 1950,40 --max-fps 30 --audio-driver Dummy`); nenhum Godot ficou aberto; a cópia da main no scratchpad foi removida.

## Veredito
**Pronto para o Diretor revisar.** Nenhum bug bloqueante. Critérios 1 a 5 cumpridos com medição própria. Ficam 3 retoques baixos (UI/UX e Diretor de Arte), nenhum reprova.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em <= 5 s; robô médio >= 10 acertos na 1ª partida | **OK** (robô faz 29 acertos; 1º aparador 99,6-100%; clicar a esmo rende menos que o distraído) |
| 2 | Convites/h iguais à main; nada novo fora do Muay Thai | **OK** (14,90/h; sorteio idêntico; mesmo instante de cada convite) |
| 3 | `foto.gd` idêntica à main | **OK** (md5 igual) |
| 4 | Teto <= 10% com 24 jogadores; AQUECIDO não acumula | **OK** (pior trecho 8,1%; 1 AQUECIDO só) |
| 5 | `ui_audit --estrito` = 0 | **OK** (814 estados, 0 problemas, ignore 12) |

### 1. Critério 1
**Entendi sem ler o design?** Olhando só a frase `pads_tip` ("CLIQUE NO APARADOR ANTES QUE ELE BAIXE.") e a captura `p2d_contagem`: sim. O Osmar segura um aparador branco grande
na frente do corpo, "PREPARAR" está no alto, a frase diz verbo (clicar), alvo (aparador) e pressa (antes que baixe). Quando o primeiro sobe (`p2d_primeira`/`alvo_*`), o anel claro
em volta do aparador mostra onde clicar. Observação: a frase fica pequena, no pé da tela (y 343), sobre o piso quadriculado; o contorno preto segura a leitura, mas é a parte mais fraca da instrução.

**Robô** (`tests/qa_p2d_primeira.gd`, `AparadorLogica` real, 1.000 partidas por linha, reação 0,25 s + mão 0,30 s fixas, mira gaussiana sigma 8 px recortada em 3 sigma, círculo de acerto = `radius_px`):
| Perfil | 1ª vez | Nível | Acertos (mín.) | >= 10 | 1º aparador | Foras | Pontos | META | Nota |
|---|---|---|---|---|---|---|---|---|---|
| médio (QA) | sim | 0 / 2 / 5 | 29,2 / 29,4 / 29,3 (21) | **100%** | 100% / 99,6% / 99,8% | 1,1 | 74 | 86-88% | 98-99% |
| médio | não | 0 / 2 / 5 | 32,1 / 32,2 / 32,3 | 100% | 99,7-99,8% | 1,1 | 82-83 | 95% | 99% |
| distraído (0,42+0,36 s, sigma 11, 15% lapso) | sim | 0 / 5 | 17,7 / 16,0 (mín. 9) | 100% / 99,7% | 94% | 3,4 / 3,0 | 28 / 23 | 0,7% / 0,2% | 63% / 56% |
| afobado (clica a cada 0,15 s num aparador qualquer, sem mirar) | sim | 0 | 8,5 | 35% | n/a | 25 | 9,4 | 0% | **38%** |

Bate com o design (§2.6: 29,3 acertos, 99,8%). Clicar a esmo (nota 38% a 41%) rende menos que o distraído (52% a 63%).
**Na tela de verdade** (`tests/qa_p2d_fluxo.gd`, cliques de mouse sintéticos na janela 1280x720): robô médio `cheio` fez **28 acertos, 64 pontos, META e AQUECIDO**;
**190 cliques em posições aleatórias em 30 s = 0 ponto, 13 "de raspão", nota 0,25** (o piso). O aparador da aula (peito) é o 1º, parado 2,0 s na 1ª vida.

### 2. Convites (`tests/qa_p2d_convites.gd`, roda igual na main e no branch; 10 h de sala ignorando tudo)
| Item | main | branch |
|---|---|---|
| Convites por hora (sem arte, Boxe, JJ, Muay Thai; com e sem AQUECIDO guardado) | 14,90 (149) | **14,90 (149)** nas 8 linhas |
| Instante de cada convite (300, 540, 780, ...) | | **idêntico** em todas as linhas, 40 primeiros |
| Sequência de tipos, sem arte / Boxe / JJ (com e sem AQUECIDO) | | **idêntica à main** |
| `convite_sortear` puro: 3 listas sem "pads" x 3 últimos x 3 seguidos x 2 AQUECIDO x 20.000 u (1.080.000 sorteios) | hash 554432167, Demo 610.078 / Choque 469.922 | **hash 554432167, mesmas contagens** |
| Muay Thai, sequência com "pads" trocado por "spar" | | **igual à main** (40 convites, com e sem AQUECIDO): a vaga que sai é a mesma |
| Muay Thai, divisão da vaga de treino (40 convites) | só Choque | 10 Choque + 10 Aparador + 20 Demonstração (metade da vaga); com AQUECIDO guardado: 7 + 6 + 27 |
| 1º convite das campanhas 1..8, Boxe | spar,demo,spar,demo,spar,spar,spar,spar | igual |
| 1º convite das campanhas 1..8, Muay Thai | spar,demo,spar,demo,spar,spar,spar,spar | pads,demo,spar,demo,pads,pads,pads,spar (mesmas vagas) |
Nunca 3 da mesma vaga seguidos. O relógio não mudou, por construção.

### 3. Foto
`tools/refatoracao/foto.gd` na cópia limpa de `origin/main` (git archive no scratchpad, removida) e no branch, saves isolados: md5 `e80cfd5422de0c3b9eba214689643c7f` nos dois. **Idêntica.**

### 4. Teto e AQUECIDO
- `SIM_P2D_TETO=1 polimento2d_sim.py teto` (python do Blender, 24 jogadores, 4/s e 3/s, CENTRO 1/0, 5 variantes): **pior trecho do Muay Thai = 8,1%** (Canela 4/s, CENTRO 1, `tudo_max`, Sabão); o
  resto da tabela do Muay Thai fica em 7,7% ou menos. As outras 4 combinações têm sorteio idêntico à main (provado no item 2), então seu pior segue o da P2c (8,4%). **Todos <= 10%.**
  O simulador trata o Aparador como Choque no máximo; conferi no jogo (`tests/qa_p2d_premio.gd`, 21/21) que isso é verdade: treino do Choque máximo = treino do Aparador máximo (60,0000 = 60,0000) e mesma divisão de atributos (30/21/9).
- AQUECIDO no jogo: Aparador vence -> novo (`warm` true); Choque vencendo com ele guardado -> `aquecido_ja`, `warm` continua um só, bônus 1,03 (não 1,06); Aparador de novo -> já guardado; 3 vitórias seguidas, bônus ainda 1,03;
  `gastar_aquecido` zera. Choque depois Aparador sem luta: só o 1º dá novo. SAIR com meta batida leva o AQUECIDO; SAIR sem meta não; escada completa dá `sem_luta`; pontos 2.000.000.000 = nota 1, treino finito; `treino_concluir` idempotente.
  Na tela de verdade: `warm_novo` (143 pontos) -> aquecido novo; `warm_ja` (começa com warm) -> `aquecido_ja`, sem acumular.

### 5. `ui_audit --estados todos --estrito` (`--position 1950,40 --max-fps 30`, `--import` antes, APPDATA temporário)
**ESTADOS 814 | PROBLEMAS 0**; estrito 0 achados em todas as regras; **PLACAR IGNORE total 12 (12 com motivo, 0 sem)**. Sem `ignore` novo da P2d. Só os avisos conhecidos ("save sem o discípulo") no stderr.
Capturas vistas (as 19 `p2d_*`):
- **`p2d_rodado`: NÃO é bug, é o momento da captura.** Reproduzi no fluxo real (`fluxo_rodado_rodado_t0..t5`, 120 ms de intervalo): na 3ª canela a perna do lutador **bate no aparador de baixo** (t0 e t1: perna esticada na coxa do Osmar, anel e "+4" em cima, Osmar inclina para trás, "opa! me tirou do chão." e o letreiro grande). O que a captura do verificador mostra é uns 0,6 s depois: o lutador já voltou à guarda e **o próximo aparador (peito, porque a sequência do estado é chest,low,low,low e dá a volta) já subiu**, daí o anel no peito, enquanto o "+3" e o letreiro ainda flutuam. O "+N" fica em cima do tronco/braço do Osmar (x~370, y~230) nos dois casos: legível, mas encosta (B1).
- **Alvo do alto perto do HUD** (`p2d_alvo_high`, `p2d_sequencia_10`): centro (334,124), anel esticado vai até y~92, faixa do HUD acaba em y 40: 52 px de folga. Nada encosta; "SOCO! +3" sobe até y~55 e fica limpo. OK. Layout medido no manifest: centros a >= 70 px, folga entre círculos >= 24 px (regra 16), borda >= 57 px.
- **Textos cortados:** nenhum. Janelas de prêmio (`aquecido`, `ja`, `zero`) centradas, "AQUECIDO JÁ GUARDADO" com ícone apagado cabe; título "O APARADOR SOBREVIVEU" cabe; balão do convite com 3 linhas ("fecha a porta. vem. / aparador antes de ir / embora?") cabe no balão com o ícone e o IR.
- `p2d_raspao`: "PEGOU NA FITA" cruza a cabeça do Osmar e fica empilhado sobre o "JOELHADA!" e o "+1" do acerto anterior que ainda esmaecem (B2).

### 6. Jogo de verdade (`tests/qa_p2d_fluxo.gd`, balão "pads" -> IR -> partida -> prêmio -> VOLTAR; mouse sintético; 10 cenários; todos exit 0, 0 falhas, nenhum SCRIPT ERROR)
| Cenário | Resultado |
|---|---|
| `cheio` (robô médio, 31,6 s reais) | 28 acertos, 1 fora, 64 pontos, META, AQUECIDO novo, 1 partida contada, volta à sala, relógio da sala volta a andar |
| `fora` | clique longe com o peito levantado: 0 ponto, foras 1, alvo caiu; o próximo só sobe 0,90 s depois (0,70 x 1,25 da 1ª vez); clicar num aparador não levantado = fora; clique sem aparador levantado ignorado |
| `esmo` (clique em lugar aleatório a cada quadro, 190 cliques) | 0 acertos, 13 foras (o piso de 0,70 s limita), 0 ponto, nota 0,25, partida acaba e fecha normal |
| `sair` (SAIR com 6 acertos) | `saiu`, prêmio com os pontos feitos, 1 partida contada |
| `zero` (SAIR sem jogar) | prêmio "zero", sem erro |
| `fim_golpe` (clica no instante em que o tempo acaba) | o fim chega, prêmio coerente, sem erro |
| `rodado` (3 canelas com uma "alta" no meio) | 1 CHUTE RODADO, marcas zeram; golpe no aparador de baixo (ver item 5) |
| `ouro` | 2 ouros (+3 cada), "isso!" e "OURO!" na tela |
| `warm_novo` / `warm_ja` | AQUECIDO novo / "já guardado", sem acumular |

### 7. Saves (`tests/qa_p2d_saves.gd`, 231/231)
- **Save "da P2c"** (Muay Thai, `open`/`last` = spar/demo, `streak` 1 ou 2, sem `minigames_played`), 5 variações: FAMA, arte, `open`, `last`, `streak` e `offered` iguais; spar,spar (streak 2) -> próximo é Demonstração; demo,demo (streak 2) -> próximo é da vaga de treino (pads); recarregar mantém o convite.
- **Saves sujos com "pads"**, 20 casos: `open` "pads" no Boxe (vira ""), `last` "pads" no Boxe, `open` "pads" com/sem AQUECIDO, "PADS", array, dict, número, `streak` 1e30, `open_since` fora, `minigames_played.pads` = número, negativo, texto, 1e30, array, null, fracionário, lista, e tudo junto: `open`/`last` sempre válidos, `open="pads"` só com Muay Thai, `streak` 0..2, `minigames_played` limpo, convite chega e o IR funciona, e quem não é Muay Thai nunca vê "pads".

### 8. Arte
- **Golpes nas 5 luvas, corpo igual:** conferi pixel a pixel (`assets/sprites/disciple/fight_player_pads_*`): `jab`, `elbow`, `knee`, `low`, `spin` e as versões `_graze` (menos o rodado), cada uma com sem-luva + `glove_l1..l4`. Em todas, **mesmo tamanho** e **silhueta idêntica** (0 pixels de diferença no alfa); só mudam os pixels da luva (~600 a 1.950 por folha, y 20 a 58). Corpo igual.
- **Cotovelo novo só no minigame:** `elbow` aparece apenas em `data/minigames.json` e nas folhas `fight_player_pads_elbow*`; **0 ocorrências em `data/moves.json`**, nada em `scripts/` nem `ui/`. Não entra na luta.
- **Folhas `fighter_flyer_*` apagadas sem quebrar nada:** 14 PNGs removidos no commit af60d34; todos os 7.498 PNGs citados no `manifest.json` existem no disco (`chk_manifest.py`, 0 faltando); nenhuma referência em `scripts/ ui/ scenes/ data/` (só a migração `flyers` -> `demo` e ferramentas/documentos de arte antigos). `run_tests` e `ui_audit` verdes.

### 9. `tools/run_tests.ps1` duas vezes seguidas, APPDATA temporário
Rodada 1: **TODOS OS TESTES PASSARAM** (57 grupos). Rodada 2: **TODOS OS TESTES PASSARAM** (57 grupos, 7.436/7.436 asserts), 0 FAIL, 0 SCRIPT ERROR; `test_polimento2d` 147/147. Sem a flakiness do `test_caixote_chegada` da P2c.

## Bugs
| # | Gravidade | Responsável | O quê / como reproduzir |
|---|---|---|---|
| B1 | Baixa | UI/UX | O "+N" do acerto (principalmente na canela e no rodado) cai em cima do tronco/braço do Osmar. Reproduzir: `qa_p2d_fluxo.gd -- rodado`, `fluxo_rodado_rodado_t1.png` ("+4" em (370,235) sobre a cintura dele). Legível pelo contorno; sugestão: levar o "+N" da baixa/rodado para a esquerda (`DX_TEXTO` em `ui/tela_aparador.gd` só trata `mid`). A captura `p2d_rodado` do verificador é tirada tarde demais (depois do chute, com o aparador seguinte já levantado) e parece mostrar o chute no peito: capturar no quadro de contato (ou em ~0,2 s depois do clique) para o estado provar o que diz. |
| B2 | Baixa | UI/UX | Raspão logo depois de um acerto empilha 3 textos: o rótulo do raspão ("PEGOU NA FITA") cruza a cabeça do Osmar e fica por cima do nome e do "+1" do acerto anterior ainda esmaecendo (`p2d_raspao.png`). Sugestão: apagar na hora os flutuantes do golpe anterior quando entra um raspão, ou subir o rótulo do raspão uma linha. |
| B3 | Baixa | Diretor de Arte | `assets/sprites/manifest.json` (`minigame_layout._nota`, linha ~209670) ainda cita `minigame/flyers_bg`, que não existe mais. Só texto de nota, nada quebra. |

## Observações e riscos
- A frase `pads_tip` é pequena e baixa (y 343); entende-se, mas é o ponto mais fraco do critério 1 (o anel pulsando no 1º aparador é o que faz a ficha cair). Se o dono achar a frase discreta, subir um pouco/ampliar é decisão de UI/UX.
- O Aparador paga mais treino que o Choque do Muay Thai ao jogador médio (nota 98% contra ~85%, META em 86% das 1ªs partidas), decisão D4 já aprovada pelo dono. O teto usa nota máxima nos dois, então não muda o 8,1%.
- O robô do QA com mira sigma 8 px é um jogador atento; mouse em trackpad ou mira pior (distraído, sigma 11) faz 16-18 acertos e 0% de META: ainda cumpre o critério (>= 10) mas não ganha AQUECIDO, que é o esperado.
- Clicar a esmo rende o piso do prêmio (nota 0,25) e some do ranking de quem mira; a regra "fora = 0 ponto e o aparador cai" (D5) funciona na tela real.
- O `foto.gd` só cobre quem ignora os convites; o que muda para quem joga está na tabela do design §9 e foi conferido nos itens 2 e 4.

## Arquivos de teste deixados (em `tests/`)
`qa_p2d_primeira.gd` (critério 1, lógica real), `qa_p2d_convites.gd` (critério 2, roda na main e no branch), `qa_p2d_premio.gd` (prêmio e AQUECIDO), `qa_p2d_saves.gd` (saves), `qa_p2d_fluxo.gd` (fluxo real com janela; cenários no cabeçalho).
Só o `qa_p2d_saves.gd` e o `qa_p2d_premio.gd` são autocontidos e poderiam entrar no `run_tests`; os demais dependem de janela ou da main.
