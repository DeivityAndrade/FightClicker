# Polimento 2e: QA do Na Medida (Boxe)

QA, 2026-12-06. Branch `polimento-2e` (worktree `fase-8b`), commit `20412cd`, base `origin/main` (aac1de6: só merges a mais, sem código diferente). Nada de `scripts/`, `scenes/`, `ui/`, `data/` foi alterado por mim.
Save real do dono: pasta com 2.035 arquivos, MD5 de cada arquivo antes = depois (0 diferenças). Todas as rodadas usaram `APPDATA` temporário. Janelas no 2º monitor (`--position 1950,40 --max-fps 30 --audio-driver Dummy`); nenhum Godot ficou aberto; a cópia da main (git archive) ficou só no scratchpad.

## Veredito
**APROVADO. Pronto para o Diretor revisar.** Nenhum bug bloqueante nem médio. Critérios 1 a 5 cumpridos com medição própria. Ficam 4 retoques baixos (Roteirista, Diretor de Arte, UI/UX); nenhum reprova.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em <= 5 s; robô médio >= 10 acertos na 1ª partida | **OK** (robô faz 19 a 23 acertos; aula 100%; 1º golpe ~2,9 s depois de abrir a tela) |
| 2 | Convites/h iguais à main; nada novo fora do Boxe; nunca 3 iguais | **OK** (14,90/h; instantes e vagas idênticos à main; não-Boxe idêntico) |
| 3 | `foto.gd` idêntica à main | **OK** (md5 `e80cfd5422de0c3b9eba214689643c7f` nos dois) |
| 4 | Teto <= 10%; AQUECIDO não acumula; "JÁ GUARDADO" também no Choque (D8) | **OK** (conferido no jogo; o teto do simulador é do Designer, 6,4% no Boxe, pior geral 8,4%) |
| 5 | `ui_audit --estados todos --estrito` = 0, ignore 12 | **OK** (836 estados, PROBLEMAS 0, estrito 0 achados, IGNORE 12 com motivo / 0 sem) |

## 1. Testes automáticos
- `tools/run_tests.ps1` (APPDATA temporário): **TODOS OS TESTES PASSARAM**, 56 grupos, 0 FAIL, 0 SCRIPT ERROR; `test_polimento2e` 202/202; cena torta do verificador reprova todas as regras; guarda do save real "não mudou".
- Cena principal `--quit-after 300`: exit 0, 0 erros.
- `tests/qa_p2e_casos.gd` (lógica real, tabela do design §7): T1 (fim no passo 1.750, 3 brechas), T2 (ponteiro), C2 a C6, F1 a F4 (finta no 742, reaparece no 760, 743 = "fintou", 741 = bloqueio, 825 = verde), D1 (**98 pontos, 28/32/38, 28 verdes, 7 DIRETOS**), extremos (`passo(1e9)`, INF, NAN, negativo, SAIR na contagem, bater depois do fim, nível 99 e -3), 96 brechas com centros a >= 0,25 do anterior, verde+amarelo+c2 sempre dentro da barra (6 níveis x 3 trocas), mesma semente = mesmas brechas, 1ª vida com todas as brechas fintando = no máximo 1. **0 erros.**
- `tests/qa_p2e_dados.gd`: tirar qualquer campo de `medida` (26 de 34 desligam o bloco; `block_penalty` ausente = 0; `_doc*` e `strikes` não importam); 22 valores estragados (goal -5/0/texto/null, rounds 0/100, round_s -1/1e30, centros invertidos, direto_marks 0, levels [], round_cfg [], etc.): ou desliga ou vira valor seguro, e a partida roda até o fim. **0 erros.**

## 2. Robô de jogo (lógica real, `tests/qa_p2e_primeira.gd`, 1.000 partidas por linha)
Modelo do design §2.7: vê a brecha, reage em 0,25 s, planeja o clique para a próxima passada do ponteiro no centro do verde, erro normal sigma 0,04 s; cancela se lê a finta a tempo.
| Perfil | 1ª vez | Nível | Acertos (mín.) | >= 10 | Aula no verde | 1º golpe | Pontos (máx.) | META | Nota |
|---|---|---|---|---|---|---|---|---|---|
| **QA** | sim | 0 / 2 / 5 | 19,4 / 21,0 / 23,4 (17) | **100%** | **100%** | 0,84 / 0,76 / 0,67 s | 65 / 69 / 66 | 98 / 99 / 93% | 100% |
| QA | não | 0 / 5 | 21,9 / 26,0 | 100% | 100% | 0,67 / 0,54 s | 72 / 65 | 100 / 83% | 100 / 99% |
| médio | sim | 0 / 5 | 18,1 / 22,0 | 100% | 100% | 0,89 / 0,73 s | 60 / 58 | 72 / 57% | 99 / 97% |
| distraído | sim | 0 / 5 | 15,9 / 19,3 | 100% | 100% | 1,00 / 0,81 s | 47 / 39 | 4 / 1% | 85 / 76% |
| **meio** (clica toda vez que o ponteiro passa em 0,5) | sim | 0 / 2 / 5 | 9,2 / 8,9 / 8,7 | 44 / 36 / 31% | 0% | n/a | **2,6 / 1,3 / 0,7 (máx. 13)** | **0%** | 28 / 27 / 26% |
| meio | não | 0 / 5 | 11,8 / 11,4 | | | | 3,0 / 0,9 | 0% | 29 / 26% |
| afobado (0,15 s) | sim | 0 / 5 | 23,9 / 18,1 | | | | 8,0 / 1,9 (máx. 40) | 0% | 35 / 27% |
| aleatório (0,2-1,0 s) | sim | 0 / 5 | 10,9 / 7,9 | | | | 1,7 / 0,9 (máx. 12) | 0% | 27 / 26% |
- Bate com o design §2.6/§2.7 (QA 19,3/21,0/23,4 acertos; meio 27% -> 26%; afobado 33% -> 26%). **Nenhum clicador sem olhar bateu a meta (58) em nenhuma das ~25.000 partidas; o pico foi 40 pontos (afobado, nível 0, 1ª vez).**
- **Vermelho tira 1 com piso 0:** em toda partida de todos os perfis conferi, a cada clique, `pontos` nunca negativo; vermelho/finta tira `min(1, pontos)`; `ultimo_golpe.pts` é -1 só quando tirou, 0 quando não havia ponto; marcas zeram; verde +2, jab +1, **DIRETO +8 com a troca continuando** (fase `jogando`, momento `queda`). 0 violações.
- **Finta na 1ª partida: no máximo 1** (1ª vez: média 0,5-0,8, máximo 1, 0 partidas com mais de 1, nos 5 perfis que olham).
- **Martelar** (`tests/qa_p2e_martelo.gd`, 500 partidas, clique a cada 0,033 a 0,6 s): 1ª vez, nível 0 rende 7 a 13 pontos / nota 34-42% (piso 25%); nível 5 rende 2 pontos / 27%; **META 0% em todas as 24 linhas**. Pequeno ganho sobre o piso no nível 0 da 1ª partida, que é a "aula" larga e lenta: aceitável.

## 3. Fluxo real (`tests/qa_p2e_fluxo.gd`, balão -> IR -> partida -> prêmio -> VOLTAR, mouse sintético em 1280x720)
| Cenário | Resultado |
|---|---|
| `cheio` (robô QA, clique em posição aleatória da tela) | 19 acertos (17 verdes, 2 jabs), 3 DIRETOS, 1 finta lida, 54 pontos, aula acertada; 34,6 s reais; partida contada 1 vez; FAMA igual; volta à sala, relógio da sala andando |
| `esmo` (512 cliques em 35 s) | 28 pontos, nota 61%, 0 META (o 1º minuto da vida é largo e lento; o martelo do item 2 mostra que é a cauda: média 8-13, máx. 40) |
| `sair` (SAIR com 18 pontos aos 9 s) | `saiu`, prêmio leva os 18 pontos, 1 partida contada |
| `aquecido` (SAIR com 62 pontos) | AQUECIDO novo, `warm` true |
| `ja` (`warm` já true, 62 pontos) | `aquecido_ja`, sem novo, **janela mostra "AQUECIDO JÁ GUARDADO"**, `warm` continua um só |
| `zero` (SAIR na contagem) | 0 pontos, nota 0,25, sem AQUECIDO, "O PARCEIRO NEM SUOU", partida contada |
| `choque_ja` (Choque do Boxe vence com `warm`) | `aquecido_ja`, **janela do Choque mostra "AQUECIDO JÁ GUARDADO"** (D8 cumprido) |
Todos exit 0, nenhum SCRIPT ERROR. A tela só chama `bater()` (qualquer lugar fora do SAIR) e o resultado depende só do ponteiro: confirmado com cliques em posições aleatórias.

## 4. Convites e sorteio (`tests/qa_p2e_convites.gd`, roda igual na main e no branch; 10 h de sala ignorando tudo)
| Item | Resultado |
|---|---|
| Convites por hora (sem arte, Boxe, JJ, Muay Thai; com e sem AQUECIDO guardado) | **14,90 (149) nas 8 linhas**, main e branch |
| Instante de cada convite (40 primeiros) | **idêntico** main x branch em todas as 8 linhas |
| Sequência de tipos: sem arte, JJ, Muay Thai | **idêntica byte a byte** à main |
| Sequência do Boxe, trocando "medida" por "spar" | **idêntica** à main: a vaga que sai é a mesma; "medida" ocupa 40 de 78 vagas de treino (51%), 23 de 49 com AQUECIDO guardado |
| `convite_sortear` puro (1.080.000 sorteios, listas sem medida) | **hash 554432167 nos dois**, mesmas contagens |
| M1 a M10 do design §7.3 | 10/10 |
| Corrida de 300.000 convites do Boxe com AQUECIDO sorteado | **maior corrida da mesma vaga = 2**; Choque 67.325, Na Medida 67.370, Demonstração 165.305; nunca 3 iguais |
| Quem não é do Boxe | 0 "medida" em 10 h de sala (sem arte, JJ, Muay Thai) |

## 5. Saves (`tests/qa_p2e_saves.gd`, 231/231)
Save "da main" (Boxe, `last`/`open` spar ou demo, `streak` 1 ou 2, sem `minigames_played`): abre, FAMA/arte/`open`/`last`/`streak`/`offered` iguais; spar,spar (streak 2) -> próximo é Demonstração; demo,demo (streak 2) -> próximo é da vaga de treino (Choque ou Na Medida); recarregar mantém o convite. 20 saves sujos com "medida" (open em JJ/Muay Thai/sem arte vira vazio, "MEDIDA", array, número, `streak` 1e30, `minigames_played.medida` negativo/texto/1e30/null/array/fracionário/lista, tudo junto): `open`/`last` sempre válidos, `open = "medida"` só no Boxe, `streak` 0..2, `minigames_played` limpo, convite chega, IR funciona, recarrega sem erro. Versão do save continua 13.

## 6. Foto (`tools/refatoracao/foto.gd`)
Na cópia limpa de `origin/main` e no branch, saves isolados: **md5 `e80cfd5422de0c3b9eba214689643c7f` nos dois** (621.229 bytes). Idêntica.

## 7. Verificador de alinhamento (`ui_audit --estados todos --estrito`, `--import` antes, janela 1280x720 no 2º monitor)
**ESTADOS 836 | PROBLEMAS 0**; ESTRITO 0 achados em todas as regras; **PLACAR IGNORE total 12 (12 com motivo, 0 sem)**, nenhum `ignore` novo da P2e. Só os avisos conhecidos ("save sem o discípulo") no stderr; 0 SCRIPT ERROR.
Capturas vistas (as 22 `p2e_*`, mais as do fluxo real):
- `p2e_contagem` / fluxo `contagem`: PREPARAR no alto, a frase "CLIQUE QUANDO O PONTEIRO ESTIVER NO VERDE." em placa de 2 linhas no centro, aula larga (verde 0,45-0,75) parada, ponteiro na ponta esquerda, Osmar fora das cordas. Lê-se de uma vez.
- `p2e_carregado` (olhado com cuidado): 3 luvas vermelhas acesas, selo dourado "DIRETO CARREGADO", "2 DE 58". Certo.
- `p2e_direto` / `p2e_contagem_osmar`: letreiro DIRETO!, "+8", parceiro sentado de olhos girando (e estrelinhas no 2º quadro), Osmar agachado com 1 e 2 dedos e o balão "um..." / "dois...". Nada cobre os rostos; o "+8" encosta no cotovelo do Osmar mas lê limpo.
- `p2e_bloqueio` / `p2e_caiu_finta`: tapinha na testa, "BLOQUEOU" / "CAIU NA FINTA" com o **"-1" pequeno em cinza-avermelhado** logo abaixo (só quando tirou).
- `p2e_verde_borda_esq` / `_dir` / `_estreito`: o amarelo encosta na ponta sem cortar, sobra um toco de vermelho; verde estreito do nível 5 / troca 3 desenhado inteiro, com textura.
- `p2e_finta`: verde branco listrado piscando, "FINTA!" em amarelo. `p2e_acerto_corpo`, `_rosto`, `_jab`, `p2e_intervalo` ("RESPIRA"), balões na garagem e na academia (com o ícone e IR), `p2e_primeira`: sem corte nem sobreposição.
- Prêmios (`aquecido`, `ja`, `zero`, `sair`, `choque_ja`): janelas centradas, "AQUECIDO JÁ GUARDADO" com ícone apagado cabe, números das fileiras alinhados, VOLTAR no meio.

## 8. Os dois pontos que o Produtor já conhecia
| Ponto | Avaliação |
|---|---|
| `spar_partner_box_block_tap` com `hit_frame` 0 no manifest e o tapinha no quadro 3; a tela usa a constante `TAP_FRAME := 3` (`ui/tela_medida.gd:14,610`) | **Baixa (dado, não de jogo).** Funciona: na captura do bloqueio a luva está na testa e o lutador passa a bufar no instante certo (3/12 s = 0,25 s). É só o manifest mentindo e a tela com um número solto; se o artista mudar o ritmo da folha a tela não acompanha. Corrigir: `hit_frame` 3 no manifest (Diretor de Arte) e a tela ler `_hit_t(...)` em vez da constante (UI/UX). Junto, as `note` de `fight_player_medida_puff` ainda dizem "pausa de 0,9 s" (hoje 0,6 s, D5) |
| Prêmio da meta repete "NA MEDIDA" no título, no subtítulo e na linha de resultado | **Baixa (texto).** Confirmado nas capturas (`p2e_premio_aquecido`/`_ja`): título "NA MEDIDA", subtítulo "NA MEDIDA", linha "PONTOS 62, NA MEDIDA 19, DIRETOS 0". O 3º é o nome do acerto (verdes), o que confunde com o título. Sugestão: título da meta de outra frase (ex.: "NA MEDIDA" só no subtítulo) ou a linha como "{n} PONTOS, {v} NA MEDIDA" -> "{v} CERTEIROS". Responsável: Roteirista |

## Bugs
| # | Gravidade | Responsável | O quê / como reproduzir |
|---|---|---|---|
| B1 | Baixa | Roteirista (UI/UX aplica) | "NA MEDIDA" três vezes no prêmio da meta (`data/ui_texts.json:716,718`, `medida_reward_title_meta` e `medida_result_line`). Reproduzir: `qa_p2e_fluxo.gd -- aquecido`, ver `fluxo_aquecido_premio.png`. Título "TROCAS EM DIA" (sem meta) e "O PARCEIRO NEM SUOU" (zero) estão bons |
| B2 | Baixa | Diretor de Arte (manifest) + UI/UX (constante) | `hit_frame` 0 x quadro 3 do `block_tap` (item 8); notas do manifest ainda citam "0,9 s" depois do D5 (`assets/sprites/manifest.json` ~linhas 209626, 209804, 209982, 210160, 210338) |
| B3 | Baixa | UI/UX | O selo "DIRETO CARREGADO" fica sempre escrito no canto direito da barra, só escurecido quando não há 3 marcas (ver `p2e_contagem`, `p2e_direto`, `fluxo_cheio_contagem.png`). Quem não distingue contraste lê "carregado" com 0 marcas. O design diz "acende com DIRETO CARREGADO": melhor esconder o texto (ou trocar por "DIRETO" apagado) até carregar. Não afeta o jogo |
| B4 | Baixa | UI/UX | Nas capturas `p2e_caiu_finta` e `p2e_bloqueio` o parceiro está na mesma pose (tapinha); a "risada" do "caiu na finta" só acontece depois e o verificador não a mostra. Dica: um estado `p2e_caiu_finta_ri` no quadro seguinte para provar a pose `laugh` |

## Riscos e observações
- **1ª partida da vida é generosa de propósito** (ponteiro 25% mais lento, aula larga): o médio bate a meta em 72% no nível 0 e 57% no nível 5 já na 1ª vez; nas seguintes o design prevê 64% -> 21%. Não conferi o médio das partidas seguintes (o robô do QA fez 83-100%, que é um jogador atento).
- Martelar rende pouco, mas rende um tiquinho acima do piso na 1ª partida (nota 35-42%, nunca META). Se o dono achar que premia quem não joga, a alavanca é a pausa do vermelho (0,6 s), não a meta.
- O `acertos()` (verde + jab) não serve de medida de habilidade: o afobado faz 24 "acertos" e 8 pontos. Os pontos e a nota é que contam; a tela mostra pontos.
- Teto de 10%: não rodei o simulador do Designer (python); conferi no jogo que o Na Medida paga como o Choque (mesma conta `_treino_e_aquecido`, mesmo `max_seconds` 20, nota 0,25 a 1) e que o AQUECIDO é o mesmo `bool`. O Choque e o Na Medida dividem a vaga, então o número de AQUECIDOs por hora não sobe.
- O `--import` gera arquivos `.uid` e muda `.import` no worktree (ruído do Godot, não código); o `git status` mostra `scripts/minigame_panfleto.gd.uid` apagado, que é a limpeza da Panfletagem de antes.
- `data/minigames.json` com valor fora da faixa vira valor padrão e o bloco continua (não desliga o Na Medida): comportamento dos outros minigames, só aviso.

## Arquivos de teste deixados (em `tests/`)
`qa_p2e_casos.gd` (tabela §7 + extremos), `qa_p2e_primeira.gd` (robôs, critério 1 e "clicar sem olhar"), `qa_p2e_martelo.gd` (martelar em vários ritmos), `qa_p2e_dados.gd` (JSON ruim), `qa_p2e_convites.gd` (roda na main e no branch; sorteio, ritmo, corrida), `qa_p2e_saves.gd` (231 asserts, autocontido, poderia entrar no `run_tests`), `qa_p2e_fluxo.gd` (fluxo real com janela; cenários no cabeçalho).
