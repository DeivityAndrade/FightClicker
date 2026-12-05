# Polimento 2c: QA da Demonstração na praça

QA, 2026-12-05. Branch `polimento-2c` (worktree `fase-8b`), sobre `origin/main` (PR #75). Nada de `scripts/`, `scenes/`, `ui/`, `data/` foi alterado.
Save real do dono: 1790 arquivos, hash antes = hash depois (0 diferenças). Janelas no 2º monitor com `--max-fps 30`; nenhum Godot ficou aberto.

## Veredito
**Pronto para o Diretor revisar, com ressalvas.** Nenhum bug bloqueante: save antigo e sujo abre sem perder nada, foto idêntica à main,
teto 8,4% (limite 10%), `ui_audit --estrito` 0 problemas, fluxo real jogável. Ficam 1 risco de aceite (critério 1, depende do dono),
1 ferramenta do Designer quebrada e retoques visuais pequenos.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende só com a frase e acerta a 1ª tábua | **OK com ressalva** (ver abaixo; precisa da confirmação do dono, como o escopo já prevê) |
| 2 | FAMA/min a ±10% da Panfletagem; pista no mesmo ponto | **OK** (um perfil fora, o "distraído") |
| 3 | `foto.gd` idêntica à main | **OK** |
| 4 | 3 saves antigos abrem sem perder nada | **OK** |
| 5 | Teto <= 10% (24 jogadores); `ui_audit --estrito` = 0 | **OK** |

### 1. "Sem ler o design"
Olhando só `demo_tip` ("SEGURE PARA CARREGAR. SOLTE NA FAIXA.") e a captura da contagem (`f7a2_demo_comeco`): entendo. A barra escura tem
uma única faixa verde, o ponteiro fica embaixo, o lutador está ao lado da pilha. "Faixa" = o verde, sem ambiguidade. Não diz com o quê segurar
(mouse ou espaço), mas o clique no mundo inteiro vale. A frase some no primeiro aperto.

Prova por script (`tests/qa_p2c_primeira.gd`, `DemoLogica` real, 20.000 jogadores por linha, reação 0,25 s, erro uniforme de +-0,08 na barra, 1ª tábua z=[0,55 ; 0,85]):

| Jeito de jogar | 1ª vez da vida (fill 2,44 s) | partidas seguintes (fill 1,95 s) |
|---|---|---|
| A: mira no centro e solta 0,25 s depois de vê-lo chegar (atraso puro) | **76,6%** (23,4% tarde) | **58,6%** (41,4% tarde) |
| B: solta 0,25 s depois de o ponteiro ENTRAR no verde | 100% | 100% |
| C: compensa a reação e mira no centro (robô do Designer) | 100% | 100% |

Os 97,7% do Designer valem para quem antecipa (C). Quem só reage ao que vê e mira no centro (A) erra a 1ª tábua em quase 1 de cada 4 na 1ª vez.
O erro custa só 1,2 s e a 1ª tábua repete a mesma faixa, então ninguém trava, mas o critério "acerta a 1ª tabua na 1ª tentativa" não é garantido.
Ver B2.

### 2. FAMA e pista
`tools/sim/polimento2c_sim.py` **não roda no repositório** (B1). Rodei numa cópia em que só devolvi o bloco `flyers` ao JSON (para o simulador comparar). FAMA por partida de 30 s, média dos 6 níveis, razão Demonstração / Panfletagem:

| perfil | razão |
|---|---|
| parado | 1,00 |
| afobado | 0,99 |
| **distraído** | **1,26** (fora dos 10%) |
| médio | 1,03 |
| bom | 1,00 |
| perfeito | 1,02 |

Médio, bom, perfeito e quem não joga ficam dentro de +-10%. O "distraído" ganha 26% mais (acerta ~5,6 contra ~4,3 da Panfletagem): Demonstração perdoa mais.
Quem joga de verdade fica no meio do espectro; não é bloqueio, mas o Designer deve saber.
Pista: a condição (`_rumor_devido`, recorte visível, campanha 2+, uma vez na vida) é idêntica à da main. Fluxo real, campanha 2: vulto e balão do Osmar na 1ª Demonstração, marco `black_cat_rumor_heard` gravado no IR. **Diferença de ponto:** na main a Panfletagem era sempre o 2º convite (540 s de sala); agora a 1ª Demonstração é a 1ª, 2ª ou 3ª (52% / 40% / 9%, nunca depois da 3ª pela regra dos 3 iguais), até ~780 s de sala. Risco baixo, mas não é "exatamente o mesmo ponto".

### 3. Foto
`tools/refatoracao/foto.gd` na cópia limpa de `origin/main` (git archive em pasta do scratchpad, removida no fim) e no branch, saves isolados:
`foto_main.txt` = `foto_new.txt`, md5 `e80cfd5422de0c3b9eba214689643c7f`, 621.229 bytes. Idêntica.

### 4. Saves antigos e sujos
`faz_saves_antigos.gd` rodou **no código da main** e gerou 3 saves (campanha, nível, FAMA e pista reais), depois abertos no branch com `tests/qa_p2c_saves.gd`:
| save | conteúdo | resultado |
|---|---|---|
| qa_old_1 | sem nível, balão da Panfletagem aberto, FAMA 0 | open `flyers`->`demo`, last `demo`; FAMA, campanha, arte iguais |
| qa_old_2 | nível 3, FAMA 18, salvo no IR (a meio), last `flyers` | last `demo`, nível 3, FAMA 18 |
| qa_old_3 | campanha 2, FAMA 2, pista já ouvida, balão aberto | pista preservada, não repete o boato, open `demo` |

Em cada um: joga a Demonstração, FAMA soma, 1 partida contada, salva, recarrega (FAMA e partidas voltam), 10 min de sala sem erro.
Saves sujos (34 casos, JSON editado no disco): `open`/`last` com número, array, dict, null, "DEMO", "flyers"; `streak` negativo, 1e30, texto, null, bool, fracionário, array; `offered` negativo, 1e30, texto, fracionário, dict; `minigames_played` negativo, texto, 1e30, fracionário, string, array, null, `{"flyers":4,"demo":3}` (vira `{"demo":3}`), `{}`, valores null/array; `training_invite` string/array/null; tudo junto.
Resultado: 327/327 PASS, nenhum SCRIPT ERROR, depois de cada um o convite chega, o IR funciona e o save regrava.

### 5. Teto e ui_audit
- Teto (24 jogadores, corrida da 8b4 com sorteio no lugar da alternância, `SIM_P2C_TETO=1`): **pior trecho 8,4%** (Jiu-jitsu Por cima 3/s, centro, tudo_max). Também rodei numa cópia (ver B1).
- `ui_audit --estados todos --estrito --position 1950,40 --max-fps 30` com APPDATA temporário: **795 estados, 0 problemas, estrito 0 achados, PLACAR IGNORE total 12 (12 com motivo, 0 sem)**. Só avisos conhecidos de "save sem o discípulo" no stderr.
- Capturas `f7a2_demo_*` e `f7a2_balao_*_demo` vistas (ver §8).

### 6. Sorteio (`conta_convites.gd`, 10 h de sala ignorando tudo, main x branch)
| item | main | branch |
|---|---|---|
| convites por hora | 14,90 | **14,90** (149 em 10 h) |
| sequência com arte | spar,flyers,spar,flyers... | spar,demo,demo,spar,demo,spar,demo,spar,spar,demo,demo... |
| nunca o mesmo 3 vezes | n/a | OK (14 convites, e 20 com AQUECIDO) |
| 1º convite da campanha 1..8 | sempre spar | spar,demo,spar,demo,spar,spar,spar,spar (sorteado) |
| reabrir o jogo dá o mesmo | n/a | OK (`test_polimento2c`, e semente por campanha+offered) |
| AQUECIDO guardado | sempre flyers | demo,demo,**spar**,demo,demo,spar... |
Nota: com AQUECIDO guardado o Choque ainda sai a cada 3º, porque a regra "nunca 3 iguais" vence a regra "quem dá AQUECIDO sai" (é o caso S8 do design). Está de acordo com o design, mas contradiz a frase literal do escopo; vale o Diretor ver.

### 7. Jogo de verdade (`tests/qa_p2c_fluxo.gd`, janela no 2º monitor, balão -> IR -> partida -> prêmio -> VOLTAR)
| cenário | resultado |
|---|---|
| cheio (robô joga 31,8 s reais) | OK: 4 acertos, 7 cedo, FAMA 0->3, 1 partida contada, volta à sala, relógio da sala volta a andar |
| sair (SAIR depois de 2 acertos) | OK: `saiu`, FAMA 0->2, premio com os 2 acertos |
| segurar o espaço até o fim | OK: 8 TARDE automáticos, 0 acerto, FAMA 1, sem travar |
| martelo (~25 cliques seguidos) | OK: 25 CEDO, sem erro |
| fim no meio da quebra | OK: o fim chega, prêmio coerente (4 acertos) |
| vulto (campanha 2) | OK: vulto e balão presentes, marco gravado no IR |
(O robô errou 7 "cedo" porque compensa demais a reação; não é bug do jogo.) Nenhum SCRIPT ERROR em nenhum cenário.

### 8. Visual
- Nada cobre o lutador, a pilha ou a barra. Pilha ao lado do lutador, barra entre ele e o público.
- Árvore da praça nova: boa, copa cheia, tronco legível; o balão cobre a base dela (ver abaixo).
- Janelas de prêmio e rótulos sem corte; título "A PRAÇA INTEIRA OLHOU" cabe na faixa.
- **Vulto:** o sprite é discreto (moletom cinza escuro com capuz, entre dois outros). Mas fica **óbvio demais** pelo conjunto: legenda "NO FUNDO, UM VULTO DE CAPUZ" a partida inteira (30 s) + fala do Osmar dizendo "aquele de capuz". Ele também não está "no fundo": está na fileira do meio. A legenda cruza o poste da direita (x~915, y~343).
- **Balão do Osmar na partida da pista** (4,5 s): cobre cabeça e tronco de **1** pessoa (homem de short azul) e a base da árvore; o rabinho aponta para um homem sem capuz, contradizendo a fala. O texto flutuante "AGORA SIM!" fica atrás do balão. Não cobre mais de uma cabeça.
- Janela de prêmio repete a informação: "N QUEBRADOS" e "N DE 11".
- "AGORA, TELHA." na captura `f7a2_demo_tijolo` com 7 acertos: é artefato do ui_audit (timer de 0,7 s dispara depois dos acertos adiantados); no fluxo real a faixa vem na hora certa (timer por troca de material). Não é bug.

### 9. Lixo
Código/UI/testes: só restam comentários e a migração intencional (`_migrar_tipo` "flyers"->"demo"). Sobras reais, ver B6: texto da `_doc` do `data/minigames.json` (linha 3), `docs/codigo/mapa.md` (linhas 77 e ~251 desatualizadas), assets órfãos e manifest.

### 10. `tools/run_tests.ps1` (APPDATA temporário)
Rodada 1: TODOS PASSARAM (56 grupos). Rodada 2: **1 grupo falhou**: `test_caixote_chegada.gd` deu 22/22 PASS, mas imprimiu `ERROR: 1 resources still in use at exit`, que o script trata como falha. **Não é da P2c**: o mesmo teste, sozinho, falha assim em 4 de 8 execuções no branch e em 3 de 8 na `origin/main` (flaky de saída do Godot, B7). Rodada 3: TODOS PASSARAM. Não consegui as 2 verdes seguidas por causa dessa flakiness.

## Bugs
| # | Gravidade | Responsável | O quê / como reproduzir |
|---|---|---|---|
| B1 | Média | Designer | `python -I tools/sim/polimento2c_sim.py` (e `... demo`) quebra: `KeyError: 'flyers'` em `fase7a2_sim.py:243` (`MG["flyers"]`), porque o bloco saiu do JSON. As seções `primeira`, `sorteio`, `casos` funcionam. O simulador precisa guardar as constantes da Panfletagem dentro dele para a comparação de FAMA. |
| B2 | Média (aceite 1) | Designer | 1ª tábua acertada só por 76,6% (1ª vez) e 58,6% (depois) de quem mira no centro com reação de 0,25 s; 100% para quem solta logo depois de o ponteiro entrar no verde. Sugestões: faixa da 1ª tábua mais larga (0,30 -> ~0,40) ou ponteiro mais lento na 1ª, ou frase "SOLTE QUANDO ENTRAR NO VERDE". Reproduzir: `godot --headless --path . --script res://tests/qa_p2c_primeira.gd`. Confirmar com o dono. |
| B3 | Baixa | UI/UX | Balão do Osmar da pista cobre a cabeça e o tronco de 1 pessoa e a base da árvore; rabinho aponta para quem não tem capuz; "AGORA SIM!" fica atrás do balão (`ui/tela_demo.gd` `_ao_info`, balão em (605,263)). |
| B4 | Baixa | Diretor de Arte / UI/UX | Vulto óbvio demais: legenda permanente de 30 s além do balão; fora do "fundo"; legenda cruza o poste. Sugestão: legenda só junto com o balão (4,5 s) ou nenhuma, e vulto uma fileira mais para trás. |
| B5 | Baixa | UI/UX | Janela de prêmio da Demonstração repete a contagem (`demo_result_line` e `demo_count`). Ficar com uma das duas. |
| B6 | Baixa | Programador (+ Artista para os assets) | Sobras: `data/minigames.json` linha 3 ainda descreve a Panfletagem; `docs/codigo/mapa.md` linha 77 (`"flyers"`, convite sem `streak`/`offered`); assets sem uso no código: `flyers_bg.png`, `ped_*_flyer.png` (4, mais `.import`), `icon_flyers_16`, `icon_flyer`, `ui_flyer_fly`, `fighter_flyer_idle_disc` e as entradas do `assets/sprites/manifest.json`. (`ped_*_walk` e o comentário em `ui/tela_ronda.gd:203` seguem em uso pela Ronda: não mexer.) |
| B7 | Baixa, **pré-existente** | Programador | `test_caixote_chegada.gd` é flaky: `ERROR: 1 resources still in use at exit` em ~40% das execuções, também na `origin/main`; faz `run_tests.ps1` falhar ao acaso. Liberar o recurso (caixote/sprite) antes do `quit`. |

## Riscos
- Critério 1 só se fecha com o teste do dono (B2).
- Sorteio com AQUECIDO guardado ainda dá o Choque 1 vez em 3 (regra do design), contra a frase do escopo.
- "Distraído" ganha 26% mais FAMA que na Panfletagem; o resto fica a +-3%.
- A pista pode chegar até o 3º convite (~780 s) em vez de sempre o 2º (540 s).
- Testes novos deixados em `tests/` (`qa_p2c_saves.gd`, `qa_p2c_fluxo.gd`, `qa_p2c_primeira.gd`); os dois primeiros dependem de saves feitos na main (`user://test/qa_old_N`), então não entram no `run_tests`.

---

## Reteste (correções do Diretor, commits 8868c10, 71b6ea8, 26d24a7)

**Veredito final: APROVADO pelo QA.** Os pontos B2 a B5 e B7 foram resolvidos. Nenhum bug novo. Save real intacto (1790 arquivos, 0 diferenças de hash), nenhum Godot aberto.

| # | Verificação | Resultado |
|---|---|---|
| 1 | `tests/qa_p2c_primeira.gd` (DemoLogica real, 20.000 jogadores, reação 0,25 s, erro +-0,08) | **OK**. Faixa da 1ª tábua [0,48 ; 0,92]. Quem mira no centro com atraso puro acerta **100%** na 1ª vez (fill 2,44 s) e **100%** nas partidas seguintes (fill 1,95 s); antes eram 76,6% e 58,6%. As variantes B e C também dão 100%. B2 fechado |
| 2 | Capturas `p2c_cap4\f7a2_demo_vulto.png` e `erro_cedo` | **OK** (detalhes abaixo) |
| 3 | Falas "UUUH..." e "SÓ FEZ COCEGA NA TÁBUA" nos postes | **Não atrapalha** |
| 4 | `tools/run_tests.ps1` 2 vezes seguidas, APPDATA temporário | **OK**: rodada 4 e rodada 5, "TODOS OS TESTES PASSARAM", 56 grupos cada, 0 FAIL, 0 SCRIPT ERROR. B7 (flaky do `test_caixote_chegada`) resolvido |
| 5 | Fluxo real com a pista (`tests/qa_p2c_fluxo.gd`, cenários `vulto` e `cheio`, janela no 2º monitor, `--max-fps 30`) | **OK**: balão -> IR -> partida com vulto e balão do Osmar -> prêmio -> VOLTAR -> sala ativa e relógio andando. Marco `black_cat_rumor_heard` gravado no IR. `cheio`: 4 acertos, FAMA 0 -> 3. 0 falhas, sem erro de script |

**Item 2, vulto.**
- Num olhar de 1 s **não dá para apontá-lo**: só uma cabeça escura de capuz aparece entre o homem de camisa verde e o senhor de cabelo grisalho, junto do poste da direita. É discreto, como o Designer queria. Sem a legenda, o 1 s não entrega nada.
- Lendo a fala ("tem alguém lá no fundo... não vi chegar. nem sair.") ele é achado em poucos segundos: a procura vai para o fundo e para a direita, e o capuz com a máscara laranja aparece. Ficou bom: nem escondido demais, nem óbvio demais. B4 fechado.
- Ninguém cobre a barra, o lutador ou a pilha, em nenhuma das duas capturas.
- O balão do Osmar mudou para o canto de cima, à direita (x~1075-1270, y~420-506). Não cobre cabeça de ninguém; cobre só a base do tronco da árvore. B3 fechado. Sobra um detalhe mínimo: o rabinho do balão aponta para o homem do canto direito, e não para o vulto. Isso não atrapalha e a fala não cita o capuz.

**Item 3.** As duas falas cruzam o poste (a "COCEGA" passa pelo poste da esquerda e o "UUUH..." encosta no da direita). Ampliei as duas: o contorno preto grosso do texto separa as letras do verde do poste e tudo continua legível de primeira. É só ruído visual leve, não é bug.

**Outras correções conferidas.** O prêmio mostra só "N QUEBRADOS" (B5, captura real do fluxo: "4 QUEBRADOS" e "+3 FAMA"). A legenda sobre o vulto saiu.

**Não conferi neste reteste** (fora do pedido): B6 (assets e docs da Panfletagem apagados) e o `ui_audit --estrito` completo. Rodei só as capturas já geradas pelo Programador.
