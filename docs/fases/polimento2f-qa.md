# Polimento 2f: QA da Pegada (Jiu-jitsu)

QA, 2026-12-06. Branch `polimento-2f` (worktree `fase-8b`), commit `ea94ee1`, base `origin/main` (e7d15b3, P2e já integrada). Nada de `scripts/`, `scenes/`, `ui/`, `data/` foi alterado por mim (`git status` só mostra os `tests/qa_p2f_*.gd` novos e o ruído de `.import`/`.uid`).
Save real do dono: `save.json`, `save.json.bak` e `opcoes.cfg` com a data de novembro, intactos. Todas as rodadas usaram `APPDATA` temporário; só dois arquivos de log do Godot caíram na pasta real (uma abertura sem o `APPDATA` trocado). Janelas no 2º monitor (`--position 1950,40 --max-fps 30 --audio-driver Dummy`); nenhum Godot ficou aberto.

## Veredito
**APROVADO COM RESSALVAS. Pronto para o Diretor revisar.** Critérios 1 a 5 e os dois extras (médio vence >= 1 rodada em 2 de 3 partidas; partida <= 45 s) cumpridos com medição própria. Nenhum bug bloqueante. Um bug **médio** de arte (o nó da faixa parece uma caveira, B1) e retoques baixos; B1 não derruba nenhum critério do escopo, mas eu o corrigiria antes de mostrar ao dono.

## Critérios de aceite (P2f = 1 a 5 do P2d trocando para Jiu-jitsu, mais os extras)
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em <= 5 s; faz a coisa na 1ª partida | **OK** (robô do QA: 1ª subida 1,25 s depois do VAI = ~3,3 s depois de a tela abrir, 100% das partidas; vence >= 1 rodada em 100% e a partida em 100%, níveis 0, 2 e 5; frase do PREPARAR com a aula desenhada, visto em `p2f_contagem`) |
| 2 | Convites/h iguais à main; nada novo fora do JJ; nunca 3 iguais | **OK** (14,90/h nas 8 linhas; instantes e vagas idênticos à main; maior corrida da mesma vaga = 2 em 300.000 convites) |
| 3 | `foto.gd` idêntica à main para quem ignora convites | **OK** (md5 `e80cfd5422de0c3b9eba214689643c7f` nos dois, 621.229 bytes) |
| 4 | Teto <= 10%; AQUECIDO não acumula; "JÁ GUARDADO" | **OK** no jogo (a Pegada usa a mesma conta do Choque; `aquecido_ja` aparece na janela). O teto do simulador é do Designer (JJ 8,4%); não rodei o simulador |
| 5 | `ui_audit --estados todos --estrito` = 0, ignore 12 | **OK** (861 estados, PROBLEMAS 0, ESTRITO 0 achados, PLACAR IGNORE 12 com motivo / 0 sem; 0 SCRIPT ERROR) |
| Extra | Médio vence >= 1 rodada em >= 2 de 3 partidas | **OK** (ver §2: 98,8 / 97,0 / 91,8 / 87,5 / 80,5 / **71,3%** nos níveis 0 a 5; 1ª partida 100 / 98,8%). O Kid fica só 4 pontos acima dos 67% |
| Extra | Partida inteira <= 45 s | **OK** (máximo medido em ~120.000 partidas: **41,0 s**, por construção 2 + 3x12 + 2x1,5; 0 violações) |

## 1. Testes automáticos
- `tools/run_tests.ps1` (APPDATA temporário): **TODOS OS TESTES PASSARAM**, 59 grupos, 0 FAIL, 0 SCRIPT ERROR; `test_polimento2f` 206/206; cena torta do verificador reprova todas as regras; guarda do save real "não mudou".
- Cena principal `--quit-after 300`: exit 0, 0 erros.
- `tests/qa_p2f_casos.gd` (lógica real, tabela do design §7): **T1** (1º raspou no passo 142, depois a cada 72, TEMPO da rodada 1 no 699, rodada 2 jogando a partir do 774, fim em 1.375 passos, 0 a 2, 16 raspadas, nota 0,25), **T2** (pé/velocidade/encaixe/barra nos passos 99, 100, 105, 110, 129, 130, 140), **C1** (raspou 142/214/286, escapada 399), **C2**, **C3** (raspou no 153), **R1** (subiu 161/248/584/671, finalizou 373/758, 2 a 0, 6 pontos, nota 1, t 11,68, dentro 7,98), **R2** (finalizou 539/937, t 15,26), **R3** (335/652, t 9,56), contas de apoio de `centro_de`, notas 0 a 6, extremos (`passo(1e9/INF/NAN/-3/0/1e-9/1e5)`, nível 99 e -3, `segurar()` na contagem ignorado, SAIR na contagem, depois do fim nada muda), 300 partidas com cliques e deltas aleatórios (faixa sempre em [0, 1-h], barra em [0,1], encaixe em [0,1], faixa no pé no intervalo), raspada na passagem e na guarda. **0 erros.**
  - Única divergência de texto: o design (C2) diz "15 raspadas". Isso vale para "apertou uma vez no passo 100 e nunca mais" (é o que `test_polimento2f` faz). **Segurar de verdade** (a tela reaplica `segurar(true)` quando a rodada volta) dá **16**. Não é bug; é só o doc (B5).
- `tests/qa_p2f_paridade.gd` + simulador do Designer: o mesmo robô determinístico (reação 0,25 s, sem ruído) com a mesma sequência de movimentos, 60 partidas (níveis 0 e 5): **0 diferenças** entre `PegadaLogica` (GDScript) e a classe `Pegada` de `tools/sim/polimento2f_sim.py` (placar, raspadas, pontos, tempo). O simulador do Designer é, portanto, referência fiel.
- `tests/qa_p2f_dados.gd`: tirar qualquer campo do bloco `pegada` (26 de 31 desligam a Pegada; os 5 `_doc*` não importam) e 56 valores estragados (goal, rounds, wins_needed, round_s, fill_s, drain_s, up_acc, v_max, moves_drawn, pos_speed, positions, levels, aula, first_time, reward...): ou desliga ou vira valor seguro, e a partida roda até o fim (inclusive com o botão sempre apertado). **0 erros.** Observação em B6.

## 2. Robôs na lógica real (`tests/qa_p2f_robos.gd`, 400 partidas por linha; perfis do §2.6, robô portado do simulador)
| Perfil | 1ª vez | Nível | Rodadas | Vence >= 1 | META | Raspadas | Pontos | Nota | Duração (máx.) | 1ª subida (máx.) | Aula |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **QA** | sim | 0 / 2 / 5 | 2,00 / 2,00 / 2,00 | **100 / 100 / 100%** | 100 / 100 / 100% | 0,0-0,1 | 6,0 | 100% | 14,6 / 15,1 / 16,3 s (33,0) | **1,25 s (1,88)** | **100%** |
| QA | não | 0 / 5 | 2,00 / 1,85 | 100 / 97,5% | 100 / 87,5% | 0,1 / 0,8 | 6,0 / 6,4 | 100 / 99% | 16,4 / 24,3 s (40,2) | 1,25 s | 100% |
| bom | não | 0 / 5 | 2,00 / 1,96 | 100 / 98,8% | 100 / 97% | 0,1 / 0,5 | 6,0 / 6,3 | 100% | 16,0 / 20,5 s | 1,3 s | 100% |
| **médio** | sim | 0 / 5 | 2,00 / 1,92 | **100 / 98,8%** | 99,5 / 92,8% | 0,3 / 0,7 | 6,1 / 6,4 | 100% | 18,2 / 23,3 s (40,8) | 1,5 / 1,6 s | 100% |
| **médio** | não | 0 / 1 / 2 / 3 / 4 / 5 | 1,89 / 1,83 / 1,68 / 1,52 / 1,34 / 1,10 | **98,8 / 97,0 / 91,8 / 87,5 / 80,5 / 71,3%** | 89,8 / 85,8 / 76,3 / 64,3 / 53,0 / **38,3%** | 0,7-1,7 | 6,5-5,7 | 100-90% | 24-31 s (41,0) | 1,5-1,6 s | 100% |
| novato | não | 0 / 5 | 0,11 / 0,00 | 10,5 / 0,3% | 0 / 0% | 2,8 / 4,4 | 2,6 / 1,2 | 57 / 40% | 28,6 / 27,5 s | 3,5 / 4,1 s | 91 / 72% |
| distraído | não | 0 / 5 | 0,00 | 0 / 0% | 0 / 0% | 5,6 / 7,4 | 0,7 / 0,4 | 34 / 30% | 27,5 s | 6,8 / 5,5 s | 39 / 28% |
- Bate com o design §2.6/§2.7 (médio 98 / 96 / 93 / 90 / 79 / 70; META 92 -> 36%). **Observação do método:** minha primeira versão do robô usava `round()` do GDScript (12,5 -> 13) em vez do `round()` do Python (12,5 -> 12) para a reação de 0,25 s; isso fazia o médio parecer pior (52% no Kid). O teste de paridade acima isolou a causa: a lógica está certa, o erro era do robô. Registrado no cabeçalho do script.
- **Quem não olha fica no piso** (`parado`, `segurar`, `afobado` 7/s, `aleatório` 0,1-1,0 s; níveis 0, 2, 5; 1ª vez e seguintes; 200+ partidas por célula): **0 rodadas e 0 partidas vencidas em todas as células**; 15 a 16 raspadas, nota 25-28%.
- **Ritmo fixo** (64 ritmos, 0,08 a 0,8 s apertado x 0,08 a 0,8 s solto, ~8.500 partidas por nível): vence >= 1 rodada em **0,01-0,02%** das partidas, pior ritmo 0,8-1,5%, **máximo de 1 rodada numa partida, 0 partidas vencidas (META)**. O design previa média 0,2% e pior ritmo 8% no Dudu; medi menos, nunca mais.
- **Raspada:** em todas as partidas de todos os perfis conferi a cada evento `raspou`: `posicao` = max(0, anterior - 1), `momento == "raspou"`, `fase` continua `jogando`, mesma rodada, barra de volta a 0,40. **0 violações.** Na guarda fica na guarda, sem perder ponto nem rodada (caso próprio em `qa_p2f_casos`).

## 3. Fluxo real com mouse (`tests/qa_p2f_fluxo.gd`, balão -> IR -> partida -> prêmio -> VOLTAR, 1280x720, botão apertado/solto de verdade, em posições aleatórias da tela)
| Cenário | Resultado |
|---|---|
| `segurado` (aperta e **nunca solta**) | A rodada 1 acaba no relógio (dele), o intervalo passa, a rodada 2 volta com `segurando = true` (a tela reaplica) e **a faixa sobe** (y 0,0 -> > 0,05 com o botão ainda apertado). SAIR leva o resultado |
| `cheio` (robô de mouse, aperta/solta ~90 vezes) | Subiu 7 posições, 1 finalização, 1 raspada, nota 1,00; ganhou 1 rodada por partida (2 de 2 rodadas jogadas: 1 x 2). Prêmio abre, partida contada 1 vez, FAMA não muda, VOLTAR devolve a sala e o relógio anda. **Isto prova a entrada, não o balanceamento:** o robô de mouse (30 fps, tempo de parede, uma troca por quadro) é bem mais fraco que o robô lógico de 20 ms que dá 100% |
| `sair` (SAIR com a faixa em jogo) | `saiu`, prêmio leva os pontos feitos, 1 partida contada |
| `aquecido` (2 a 0, 6 pontos) | AQUECIDO novo, `warm` true, janela "MANGA NA MÃO" + "AQUECIDO PARA A PRÓXIMA LUTA" |
| `virada` (2 a 1, melhor [3,1,3]) | Venceu, 7 pontos, nota 1,00, AQUECIDO novo |
| `ja` (`warm` já true) | `aquecido_ja`, **"AQUECIDO JÁ GUARDADO"** na janela, `warm` continua um só |
| `zero` (0 a 2) | 0 pontos, nota 0,25, sem AQUECIDO, título "ESCORREGADIO DEMAIS" |
| `choque_ja_jj` (Choque do JJ vence com `warm`) | `aquecido_ja`, janela do Choque mostra "JÁ GUARDADO": o Choque do JJ continua funcionando |
| `ignorar` | relógio da sala anda, nada abre sozinho |
Todos exit 0, nenhum SCRIPT ERROR. A tela só chama `segurar()` (qualquer lugar fora do SAIR); o resultado depende só da faixa.

## 4. Convites e sorteio (`tests/qa_p2f_convites.gd`, roda igual na main e no branch; 10 h de sala ignorando tudo)
| Item | Resultado |
|---|---|
| Convites por hora (sem arte, Boxe, JJ, Muay Thai; com e sem AQUECIDO guardado) | **14,90 (149) nas 8 linhas**, main e branch |
| Instante de cada convite (40 primeiros) | **idêntico** main x branch nas 8 linhas |
| Sequência de tipos (normalizando `pegada` -> `spar`, a mesma vaga) | **idêntica à main** nas 8 linhas; no JJ "pegada" ocupa 40 de 78 vagas de treino (51%), 23 de 49 com AQUECIDO guardado |
| `convite_sortear` fora do JJ (1.200.000 sorteios, listas sem pegada, Boxe/MT/sem arte) | **hash 1413889163 nos dois** |
| G1 a G10 do design §4.3 | 10/10 |
| JJ: 200.000 sorteios com `pegada` x o mesmo sorteio da lista da main (`pegada` -> `spar`) | **a vaga sorteada é sempre a mesma** |
| JJ: 300.000 convites com AQUECIDO sorteado | **maior corrida da mesma vaga = 2**; Choque 67.325, Pegada 67.370, Demonstração 165.305; nunca 3 iguais |
| Quem não é do JJ | 0 "pegada" em 10 h de sala (sem arte, Boxe, Muay Thai) |

## 5. Saves (`tests/qa_p2f_saves.gd`, 251/251)
Save "da main" (JJ, `last`/`open` spar ou demo, `streak` 1 ou 2, sem `minigames_played`): abre, FAMA/arte/`open`/`last`/`streak`/`offered` iguais; spar,spar (streak 2) -> Demonstração; demo,demo (streak 2) -> vaga de treino; recarregar mantém o convite. 22 saves sujos com "pegada" (open/last em Boxe, Muay Thai, sem arte; "PEGADA" maiúsculo, array, dicionário, número; `streak` 1e30; `minigames_played.pegada` negativo, texto, 1e30, null, array, fracionário, lista; tudo junto): `open`/`last` sempre válidos, `open = "pegada"` só no JJ, `streak` 0..2, `minigames_played` limpo, o convite chega, IR e prêmio funcionam, recarrega sem erro. Versão do save continua 13.

## 6. Foto (`tools/refatoracao/foto.gd`)
Cópia limpa de `origin/main` (git archive no scratchpad) e branch, saves isolados: **md5 `e80cfd5422de0c3b9eba214689643c7f` nos dois**. Idêntica.

## 7. Verificador de alinhamento (`ui_audit --estados todos --estrito`, `--import` antes, 1280x720 no 2º monitor)
**ESTADOS 861 | PROBLEMAS 0**; ESTRITO 0 achados em todas as regras; **PLACAR IGNORE total 12 (12 com motivo, 0 sem)**, nenhum `ignore` novo. 25 capturas `p2f_*` (mais `f7a1_luta_jj_pegada` e `p1b_selo_*_pegada`).
Capturas vistas com cuidado: `p2f_contagem` (PREPARAR, placa de 2 linhas "SEGURE PARA SUBIR, SOLTE PARA DESCER. / SIGA A MANGA.", faixa em volta do encaixe, lê de uma vez), `p2f_encaixou` (borda amarela, barra amarela enchendo), `p2f_faixa_pe` / `_topo` / `_estreita` (nada cortado), `p2f_guarda` / `_passagem` / `_montada`, `p2f_subiu_*` ("MONTOU!" + "+1"), `p2f_finalizou` / `_tapinha` ("FINALIZOU!" + "RESPIRA", Osmar de punho no ar com balão "ISSO! BATEU." sem cobrir ninguém), `p2f_tempo`, `p2f_intervalo`, os 5 prêmios (janelas centradas, ícone do AQUECIDO cabe, VOLTAR no meio). O parceiro e o lutador aparecem inteiros e sem sobreposição estranha em todas as poses de chão.

## 8. Os quatro pontos do Produtor
| # | Ponto | Avaliação |
|---|---|---|
| 1 | Nó da faixa no pé da corda (`p2f_raspou`) parece caveira? | **Sim, parece caveira** (B1). Ampliei a região (4x): cranio branco arredondado com a luz diagonal, duas "bochechas" pretas e um dente-nariz escuro abaixo; é a caveira clássica. Não lê como nó de faixa (que seria uma amarra com duas pontas). Aparece **sempre que o encaixe está longe do centro da faixa** (intervalo, raspou, finalizou, tempo, qualquer momento de erro), porque só nesses momentos a manga azul não cobre o nó. É o desenho do nó, não um estado forçado do verificador |
| 2 | "RASPOU!" pequeno e longe dos corpos | **Confirmado** (B2). Letras ~17 px (a 1280) em cinza escuro sobre a parede, no mesmo ponto do "MONTOU!" (y ~265), enquanto os corpos ficam em y ~480-590 e "FINALIZOU!" tem ~50 px. É o que o design pede ("RASPOU! pequeno"), então não reprova, mas o momento mais engraçado é o texto mais fraco. O texto muda a cada raspada (RASPOU! / OPA, VIROU. / DE NOVO.) |
| 3 | "VAI!" apagado em `p2f_raspou` e `p2f_subiu_montada` | **Só do verificador.** O estado forçado põe `fase = "jogando"` no mesmo quadro e a tela mostra o VAI (0,45 s cheio + 0,25 s de fade). No jogo real não aparece: `fluxo_segurado_raspou.png` e `fluxo_cheio_raspou.png` (raspada de verdade, mouse) estão sem VAI. Só em rodadas 2 e 3 o VAI reaparece no começo da rodada (0,7 s) e pode encostar num raspou a partir de 0,64 s (alfa <= 25%): irrelevante |
| 4 | `pegada_tip` do json x `textos.md` | **Iguais.** `data/ui_texts.json:725` e `docs/fases/polimento2f-textos.md:23` dizem "SEGURE PARA SUBIR, SOLTE PARA DESCER.\nSIGA A MANGA.". A frase do Produtor ("... SUBIR. SOLTE ...") não existe nos docs. O que difere é a **sugestão** do design §11 ("... NÃO DEIXE A MANGA ESCAPAR."), que o Roteirista trocou de propósito; não é bug |

## Bugs
| # | Gravidade | Responsável | O quê / como reproduzir |
|---|---|---|---|
| B1 | **Média** | Diretor de Arte (desenho do nó) + UI/UX (se for texto de posição) | O nó da faixa (`pegada_bar_band`) parece uma caveira sempre que a manga não o cobre. Ver `p2f_raspou`, `p2f_finalizou`, `p2f_tempo`, `p2f_intervalo` no verificador e `fluxo_segurado_raspou.png` (no jogo real, com a faixa no topo). Para um jogo de academia/jiu-jitsu a caveira dá outro recado e aparece o tempo todo. Sugestão: nó de faixa de verdade (duas pontas), ou esconder o nó quando o encaixe não cobre |
| B2 | Baixa | UI/UX (Roteirista opina) | "RASPOU!" pequeno e distante dos corpos (ponto 2). Sugestão: maior, perto do chão ou da cabeça dele, como o "MONTOU!" |
| B3 | Baixa (só ruído) | UI/UX | O verificador mostra "VAI!" nas capturas de estados forçados (`p2f_raspou`, `p2f_subiu_montada`, `p2f_faixa_pe`, `p2f_encaixou`, `p2f_faixa_estreita`...), o que engana quem olha. Basta o estado base do verificador esperar o VAI sumir (~0,75 s) antes de fotografar |
| B5 | Baixa (doc) | Designer | C2 diz "15 raspadas"; segurando de verdade dá 16 (15 só para quem aperta uma vez). Escrever "apertou no 100 e nunca mais" |
| B6 | Baixa (dados) | Programador | `round_s` <= 0 vira 0 (não o padrão) e a partida acaba em ~2 s; `countdown_s = 1e9` vira 120 s de contagem. Só acontece se alguém editar o JSON; igual ao comportamento dos outros blocos (faixa 0-120) |

## Riscos e observações
- **Jogador lento não vence rodada:** novato (reação 0,30 s) 10% de "vence >= 1" no Dudu e 0% no Kid; distraído (0,34 s) 0%. Fica no piso de 30-57% do prêmio e nunca bate a META. É consequência declarada do design ("jogo de acompanhar"), mas é o jogador que mais precisa de AQUECIDO. Se o dono achar duro, a alavanca segura do design é o `dwell` do nível 0.
- **Kid no limite:** o médio do Kid fica em 71% de "vence >= 1" (extra pede 67%); a curva é íngreme na velocidade do encaixe (o design avisa que +0,08 derruba para 26%). Não mexer em `speed` sem repetir o `qa_p2f_robos`.
- **1ª partida da vida é generosa de propósito** (encaixe 25% mais lento, aula parada): médio 100 / 98,8%, novato 41 -> 10% (design).
- **Robô de mouse a 30 fps** do fluxo ganha 1 rodada por partida (subiu 7 posições): o fluxo prova que segurar/soltar de verdade funciona, não mede dificuldade.
- O `--import` gera `.uid` e muda `.import` no worktree (ruído do Godot); o `git status` mostra `scripts/minigame_panfleto.gd.uid` apagado, que é limpeza da Panfletagem de antes.
- Teto de 10%: não rodei o simulador do Designer; conferi no jogo que a Pegada paga como o Choque e que o AQUECIDO é o mesmo `bool`.

## Arquivos de teste deixados (em `tests/`)
`qa_p2f_casos.gd` (tabela §7 + extremos), `qa_p2f_robos.gd` (robôs do §2.6 e "sem olhar", 64 ritmos, duração, raspada; `-- N` = partidas por linha), `qa_p2f_paridade.gd` (GDScript x simulador; lê o JSON gerado por um script Python do QA), `qa_p2f_dados.gd` (JSON ruim), `qa_p2f_convites.gd` (roda na main e no branch), `qa_p2f_saves.gd` (251 asserts, autocontido, poderia entrar no `run_tests`), `qa_p2f_fluxo.gd` (fluxo real com janela; cenários no cabeçalho).
