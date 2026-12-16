# Fase 10f2 — QA

QA, 2026-12-16. Worktree `fase-10f`, commits `b1c4cb96..761c6efa`. Save real do dono: copiado antes e conferido depois (`cmp`: `save.json`, `save.json.bak`, `opcoes.cfg` idênticos).
Testes com save próprio (`user://test/`, APPDATA falso nas cenas). Nenhum processo Godot meu ficou rodando (conferido com `tasklist`).

## Veredito
**Pronto para o Diretor revisar.** Nenhum bug que bloqueie. 1 bug baixo (B1), 1 teste instável com causa achada (B2), riscos R1-R4.

## Critérios
| # | Critério | Resultado | Evidência |
|---|---|---|---|
| 10 | Sem os nós, `foto.gd` igual à 10f1 | **OK** | `foto.gd` na `fase-10f` x na `477d5fdf` (10f1 final): só diferem as linhas `arvore_mapa` e `arvore_mapa_info` (9 de cada), e só por: região `dojo` (fechada), 4 nós `hidden` e `doj_margin` entrando em `neighbors` do `tpl_bell`. Nenhuma outra chave mudou |
| 11 | DOJO só depois da 1ª mudança; nada antigo muda; save sem `dojo_reached` | **OK** | `test_fase10f2` verde; `qa_10f2_extra`: sem `dojo_reached` nenhum dos 4 compra (Legado intacto); `dojo_reached` com tipo errado (`"true"`, 1, 1.0, `[true]`, null) não abre a região; `dojo_reached` sem o dono vencido é descartado e o nó comprado é mantido (estado `owned`); cópia do save real do dono abre sem nada do dojo, 4 nós `hidden`, LUTAR! |
| 12 | Volta com fim; nenhum Legado sem limite | **OK** | nenhum nó tem `legacy_bonus`/`fame_bonus` (`data/dojo.json`); botão em destaque aos 600 s (ver A1) |
| 13 | Medição F5 entregue | **OK (documento)** | design §6; não refeito por mim (40 min de simulador) |
| 14 | `teto` 24 jogadores <= 10% | **Não reexecutado** | design §7 (pior 6,1%); simulador de ~12 min por combinação, aceito do Designer |
| 15 | `run_tests` verde | **OK** | `powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1`: **TODOS OS TESTES PASSARAM**, 10.115 PASS, 0 FAIL, guarda do save real OK. Inclui `test_fase10f2` (97) e `test_fase10f2_motor` |
| 16 | `ui_audit --estrito` 0 problemas | **OK nos estados da fase; `todos` incompleto** | os 12 estados `f10f2_*`: `ESTADOS 12 \| PROBLEMAS 0`, ESTRITO 0 achados, placar `ignore` 4 (meta <= 15). A rodada `--estados todos` rodou ~1.010 capturas sem nenhum problema e sem `ERRO`, mas foi **interrompida por mim** (passava das ~1.500 em ritmo de ~8/min, chegando lenta nos estados `f10*`); os estados de antes da 10f não mudaram de arquivo, só o `ui_audit.gd` ganhou 1 linha de preload |
| A1 | PASSAR O POSTO no dojo | **OK** | ver abaixo |
| A2 | Rasgo longe do "R" | **OK** | 6 estados `f10f2_rasgo_1..6` sem problema; olhei `rasgo_1` e `rasgo_6`: o raio fica fora do "R", do alvo e do HUD (os números flutuantes de atributo passam por cima do "R", mas são dos cliques da montagem, não do rasgo) |
| A4 | Motor dentro de 2x do simulador | **OK** | tabela abaixo |

### A1 em detalhe (`tests/qa_10f2_janela.gd`, jogo de verdade, 1280x720, 2º monitor): 0 falhas
- Fora do dojo (templo): LUTAR! e ícone do canto visíveis, botão grande escondido.
- Dojo calmo (30 s): PASSAR O POSTO grande habilitado, LUTAR! e ícone escondidos.
- Destaque x calmo **se distingue na captura**: 100% dos pixels do botão diferem (média RGB calmo 0,42/0,26/0,26 -> aviso 0,66/0,57/0,52); nas capturas `f10f2_posto_calmo` (asfalto escuro) e `f10f2_posto_aviso` (vermelho "pronto", respira) a diferença é óbvia.
- Janela aberta: botão apagado; clique abre a confirmação e **um clique nunca passa o posto** (ainda no dojo); VOLTAR reabilita; PASSAR confirma e vai para o fim.
- Espaço (tecla) não abre a confirmação.
- Janela aberta em 599,95 s: o relógio do dojo **fica parado com a janela aberta** (599,95 -> 600,02 em 2 s), então atravessa os 600 s com o botão apagado e, ao fechar, ele reabilita já em destaque. Sem estado preso.
- Nova carreira depois de passar o posto: LUTAR! e ícone voltam (já no 1º quadro), botão grande some.
- `qa_10f2_extra`: `acao_principal()` nas bordas s = -5, 0, 599,999, 600, 600,0001, 2399,99, 2400, 1e30 e NaN: sempre "retire" com destaque/`done` certos. Recarregar do disco no dojo (s=640) volta PASSAR O POSTO em destaque.

### A4: tabela do motor (impressa pelo `test_fase10f2_motor`)
| Combinação | Renda sem a mão (motor x sim, razão) | 1 clique | Renda total 4/s | 1º COMPASSO conta / jogado (sim) | Clique/renda |
|---|---|---|---|---|---|
| boxing@1 | 1,88e10 x 1,88e10 (1,00) | 3,76e10 x 3,76e10 (1,00) | 1,99e11 x 1,99e11 (1,00) | 23,5 s / 23,8 s (23,5 s) | 200% x 200% |
| boxing@2 | 1,88e10 (1,00) | 3,76e10 (1,00) | 1,99e11 (1,00) | 0 s / 0 s (0 s) | 200% |
| bjj@1 | 3,90e10 x 5,37e10 (**0,73**) | 4,87e10 (1,00) | 2,73e11 x 2,87e11 (0,95) | 36,3 / 36,0 s (34,5 s) | 125% x 91% |
| bjj@2 | 3,48e10 x 4,78e10 (**0,73**) | 4,34e10 (1,00) | 2,43e11 x 2,56e11 (0,95) | dentro | 91% |
| muay_thai@1 | 1,99e10 (1,00) | 3,96e10 x 5,93e10 (**0,67**) | 2,10e11 x 3,05e11 (**0,69**) | dentro | 200% x 299% |
| muay_thai@2 | 1,99e10 (1,00) | 3,96e10 x 5,93e10 (**0,67**) | 2,10e11 x 3,05e11 (**0,69**) | dentro | 200% x 299% |
Todas passam (limite 2x); a montagem confere (`mult_local`, bônus, hall).

## Bugs
| # | Gravidade | Quem corrige | Descrição |
|---|---|---|---|
| B1 | **Baixa** (só defensivo) | Programador | `dojo.gd:211` `acao_principal()`: com `no_dojo()` verdadeiro e `dojo_estado` vazio devolve `mode: "fight"`, ou seja, o LUTAR! morto dentro do dojo. Reprodução: `gs.dojo_estado = {}` num save no dojo (`qa_10f2_extra`, "local=dojo e sem dojo_estado"). Não alcançável pelo jogo normal (o carregador `validar_carreira` recria `{base, s:0}` e `zerar()` só roda fora do dojo). Sugestão: decidir só por `no_dojo()` e usar `s = 0` se faltar o estado |
| B2 | **Baixa** (teste, não jogo) | Programador | `test_fase6a` instável, ver abaixo. Falha em ~2-4% das execuções |

### B2: causa do `test_fase6a` ("caixa: toca", 3 em vez de 4)
Reproduzido com `tests/qa_10f2_flaky6a.gd` (repete `_teste_comentarios_espacamento` 250 vezes): **10 de 250 rodadas falham** (também falham "90 s depois: luva", 1 em vez de 2, e "com balão na tela nada entra"). Com o relógio de sala parada neutralizado (`gs._parado = -1e9` no `_pronto`): **0 de 250**.
Causa: o teste avança o tempo com `_tickar` **sem nunca clicar**, então a sala fica "parada" por 30-90 s de jogo. Nesse tempo o jogo dispara o **gesto idle** (`escola_falas.gd:442-446`, repetição sorteada por `_rng_fala.randf_range(30, 60)`, e `_rng_fala.randomize()` em `game_state.gd:412`) e o comentário `idle` (aos 45 s, `:447`). Se o gatilho do teste cai no quadro em que há gesto, a fala vai para a vaga (`:277`, "o gesto antes da fala") ou o balão/intervalo está ocupado, e a contagem fica 1 abaixo. O helper `_esperar` do próprio teste já faz clique de mentira por esse motivo; `_tickar` não faz. Conserto: em `_pronto` (`test_fase6a.gd:20`) fixar `gs._rng_fala.seed` e `gs._parado = -1.0e9`, ou clicar a cada 5 s no `_tickar`. Não é bug do jogo.

## Riscos
- **R1 (balanço, baixo)**: o motor sai **~30% abaixo** do simulador em duas coisas: Jiu-jítsu (renda sem a mão 0,73x) e Muay Thai (clique 0,67x, total 0,69x). Dentro de 2x, mas é sempre para baixo e consistente: provavelmente um multiplicador da arte (aparelho da arte/passiva) que o simulador conta e o motor não, ou o contrário. Se alguém apertar a tolerância para 1,5x o teste cai. Vale o Designer olhar.
- **R2**: o `ui_audit --estados todos` leva horas (>1.500 estados, ~8-25 por minuto). Neste QA só rodei completo até ~1.010 estados e os 12 da fase isoladamente. Sugiro o Diretor aceitar como está ou pedir a rodada completa à noite.
- **R3**: o `teto` (critério 14) e a medição F5 (13) são números do simulador; não os refiz.
- **R4 (UI, observação)**: o destaque do botão e o relógio de 1 s: o botão relê a ação principal a cada 1 s e em `atualizar()`; na prática não vi atraso (nova carreira trocou no 1º quadro).

## Arquivos do QA
`tests/qa_10f2_extra.gd` (headless, 70 checagens: 69 OK, a única falha é o B1), `tests/qa_10f2_janela.gd` (cena, 0 falhas), `tests/qa_10f2_flaky6a.gd` (causa do B2). Capturas: `scratchpad\audit_10f2\*.png` e `scratchpad\janela10f2\*.png`.
