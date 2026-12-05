# Polimento 2, P2a + P2b — QA

QA, 2026-12-05. Branch `polimento-2` (worktree `fase-8b`, commit 07714f7 + mudanças não commitadas). O som ficou fora (critério 1 da P2a não vale; OPÇÕES não mudou).

**Veredito: APROVADO para o Diretor revisar, com 1 bug médio-baixo que já existe na main (BUG-1, crash nativo raro no `test_fase8b2`) e 1 bug visual baixo novo (BUG-2).** Nenhum bloqueio da P2a nem da P2b. Recomendo o Programador corrigir o BUG-1 antes de o `run_tests` virar regra de "verde 3 vezes".

## Números medidos
| Item | Resultado |
|---|---|
| `run_tests.ps1` 3x seguidas (APPDATA temporário, em paralelo com ui_audit e outras medidas) | 3/3 verde: 53 arquivos, 7193/7193 checagens cada, 0 FAIL |
| `ui_audit --estados todos --estrito` | 788 estados, **0 problemas**, estrito 0 achados, **placar de ignore 12** (todos com motivo) |
| Reauditoria dos 24 estados `f8b2_*` depois de reimportar | 24 estados, 0 problemas, estrito 0 |
| `foto.gd` (branch x origin/main, worktree isolado) | **idênticas**: `cmp` sem diferença, md5 `e80cfd5422de0c3b9eba214689643c7f`, 621.229 bytes |
| Clinch, `fase8b4_motor.gd` (vetor comum, x1,00) | **28%** (era 22%); sem arte 14, box1 30, box2 37, bjj1 35, bjj2 51, mua1 45: **iguais à 8b4**; desafio 0–2% |
| Clinch, `polimento2b_motor.gd` (vetor de cada arte, x1,00) | Clinch **30%** (desafio 0%; x1,25: 7%; x1,50: 22%). Bate com o Designer |
| Metrônomo, `qa_p2_metro.gd` | 108 níveis legítimos (4 locais x 4 conjuntos de nós) voltam iguais após recarregar; 14 casos de corte (nível +1 vira o máximo à venda); **1.064 saves sujos** sem quebrar, nenhum acima do permitido |
| Estabilidade do `test_fase8b2` isolado | 8 execuções: 1 crash nativo. Ver BUG-1 |

## Critérios de aceite
### P2a (critério 1 fora por decisão do dono)
2. **Saves de teste do Ringue: OK.** `criar_save_ringue.gd` (APPDATA `FightclickerTesteRingueQA`, mesmo código do `.ps1`), lido por `tests/qa_p2_saves.gd`:
   - `--lobo`: Ringue aberto, degrau 1, quadro com "O HOMEM DO CRACHÁ".
   - `--vampiro`: degrau 2, "O HOMEM DE CAPA".
   - `--campeao`: degrau 3, "O HOMEM DA VISEIRA", campeão não vencido.
   - `--desafio`: degrau 4 (chave fechada), campeão vencido sem o desafio (`desafio_feito=false`), "DERMEVAL NOGUEIRA".
   - Cada um: criar em ~1 s, cena principal 400 quadros headless sem erro, capuz com `hood_s` 170 de 180 (aparece em ~10 s de sala). Estimativa do comando ao Ringue: 1 s + ~6 s de abertura + ~10 s = bem abaixo de 1 min. Não abri a janela do `.ps1` porque ele não passa `--audio-driver Dummy` (tocaria som na frente do dono).
   - **Não toca no save real:** rodei o criador com o APPDATA real: `ERRO: APPDATA nao e o de teste (C:\Users\deivi\AppData\Roaming). Abortando.`, saída 1, nada gravado. Depois de tudo, `save.json`, `save.json.bak` e `opcoes.cfg` do dono idênticos ao backup (hash).
   - Ressalva (OBS-4): a guarda do `.ps1` (`Contains("FightclickerTeste")`) nunca dispara, porque o próprio script acabou de definir o APPDATA. Quem protege de verdade é a guarda do `.gd`. Funciona, só não é a que o texto sugere.
3. **`run_tests` verde 3 vezes: OK (3/3), mas com ressalva.** O `test_fase8b2` ainda trava em cerca de 1 de cada 8–12 execuções (BUG-1, que também existe na main), então a regra "3 verdes seguidas" passa só ~70% das vezes. O `test_fase4` não falhou nenhuma vez (a medida agora compara o menor tempo de vitória e de derrota em vez da mediana; o teste ficou menos sensível, mas ainda pega o motivo calculado na hora).
4. **Placar de ignore ≤ 12 e `ui_audit --estrito` = 0: OK.** 12 de 12 com motivo.
5. **`foto.gd` idêntica à main: OK** (nem a tela de OPÇÕES mudou, pois o som saiu).
- **Pendência da 8b2 (cartaz do James, nicho dos cinturões, relógio): OK.** Com o cache de importação atualizado, em `f8b2_complexo_cheio_boxe/jj/mt`, `f8b2_cartaz_assinado` e `f8b2_chegada_falou` o nicho de 3 cinturões aparece ao lado do cartaz "BLINDADO" e o relógio 3:00 está à direita, entre o nicho e o pilar, a ~8 px da aba lateral, sem encostar. Nada se sobrepõe. Atenção ao OBS-3 (cache velho).
- **B3 (Metrônomo): OK.** Ver "Metrônomo" abaixo.

### P2b
1. **Foco de luz e "mais perto": OK com ressalva de leitura (OBS-5).** `mm_A_q5.png`: cone de luz e poça de luz no chão só nele, arena escura, correntes em volta. O Açougueiro vem 30 px para a esquerda (`closer_px` 30, era 18).
2. **A luta, o sorteio e a chance não mudam: OK.** `foto.gd` idêntica; `fase8b4_motor.gd` com as 6 artes iguais à 8b4 (só o Clinch mudou).
3. **Pular o momento: OK.** `tests/qa_p2_momento.gd` (janela no 2º monitor), tempos em segundos desde o começo do momento; `dark_s` 1,2 (quadro 1 em 0,24 s):
   - **Sem pular:** quadro 0 até t=0,20: ele (folha) em x 316 com a folha já desenhada 30 px mais longe (equivale a 346, onde ele estava), jogador em 296. Em t=0,23 (quadro 1) bases viram 316 e 266. Em t=1,93 a folha some e o sprite de luta volta em 316 (= x da folha, sem pulo). Distância entre os dois 50 → 50.
   - **Pular antes do quadro 1 (clique em t=0,10):** ele 346 e jogador 296, exatamente onde estavam; sprite visível; sem folha nem véu. `mm_B_antes.png` x `mm_B_depois.png`: só troca a pose (quadro 0 com a corrente → guarda do idle), os pés ficam no mesmo lugar.
   - **Pular depois do quadro 1 (clique em t=0,50):** 316 e 266 (posição final), sem vão e sem pulo. `mm_C_depois.png`.
   - Folha: `transform[7]` = `idle[0]` (mesmas caixas por banda), sem pulo na saída. Pernas do quadro 0 em x −24..+25 contra −23..+23 do idle (a pose muda, a posição não).
   - O jogador **nunca fica escondido** atrás dele: continua com a mesma sobreposição da luta normal (distância 50 antes e depois). No quadro 5 (escuro) o Açougueiro cobre parte do braço da frente do jogador, mas cabeça, costas e pernas aparecem. O jogador não sai do ringue: x 266, longe do poste da esquerda (a 140 px de folga pelo critério do estado `r4_momento_perto`).
4. **Clinch ≥ 25% e as outras 5 em 30–51%: OK no vetor comum.** Clinch 28%; sem arte 14, box1 30, box2 37, bjj1 35, bjj2 51, mua1 45. Teto não refeito (o Designer mostrou que a trava não entra na conta do teto). `tests/data/fase8b4_casos.json` e `fase8b4_sim.py` já com 0,7.
   - Informação para o Diretor, não é bug desta fase: com o vetor próprio de cada arte, `box2` dá 76% e `bjj1` 15% (o Designer já avisou; fica para a Fase 9).
5. **Folha nova no acabamento do elenco: OK.** Ver "Acabamento visual".

## Metrônomo (B3) — tentando quebrar
`tests/qa_p2_metro.gd` (estende `test_polimento1d`).
- **Legítimo:** garagem/ginásio máximo 5; centro e complexo: 5, 6, 7, 8 conforme os nós `ctr_metro_6/7/8`. Cada nível de 0 até o máximo salvo e recarregado voltou igual (108 casos, 0 perdido). Nível máximo+1 corta para o máximo (14 casos).
- **Sujo:** `metronome_level` em [−5, −1, 0, 0,5, 3,7, 8, 9, 99, 1e30, −1e30, 1e300, "7", "abc", null, true, [], [8], {}, {"a":8}] x `location` em [garage, gym, center, elite, "lixo", 7, null, ""] x `active_nodes` [ausente, [], null, "x", ["ctr_metro_8"], [1,2,null], repetidos]. 1.064 combinações: nenhum SCRIPT ERROR, sempre inteiro entre 0 e 8, nunca acima do que a loja venderia naquele local e com aqueles nós. Mais `state` vazio, `career` nulo/número/lista: abre normal.
- O corte avisa ao jogador ("Save com Metrônomo acima do permitido: nível 8 volta a 5."): aparece em 280 dos casos sujos, sem queixa.

## Acabamento visual das folhas (padrao-personagem)
Olhei idle, jab, ko, victory, transform e chains ampliadas e rodei `tests/qa_p2_pixels.gd` (pixels soltos, quadros vazios, tamanho contra o manifest, toque na borda).
- Tamanhos batem com o manifest (chains 8 quadros 128x136; `transform` 8 quadros). Nenhum quadro vazio.
- Punho nu, rede da touca (quadriculado na cabeça), avental com dobras diferentes por quadro, viseira com a fita presa à cabeça: coerente, mesma paleta e contorno do resto do elenco. As correntes balançam como pêndulo, cada uma na sua fase.
- Pixels soltos (≤ 3 px): 29 na branch contra 8 na main. Os 21 a mais estão **todos no quadro 5 do `transform`**: são a poça de luz no chão em xadrez (propositais, dither). Os 8 originais seguem iguais (corrente do quadro 0–1, ponta do cutelo em `cleaver[6]`, 1 px nos `entrance`), só deslocados 12 px com o `closer_px`. Nada novo a corrigir.
- "Toca a borda" só nas poses deitadas, nas correntes (penduradas do alto, de propósito) e no `fall`: igual à main.
- Observação de arte (baixa): nos quadros 3 e 4 do idle e do victory, a ponta da fita da viseira é um fio de 2 px que, em escala 1x, lembra fio de cabelo. Está ligada à cabeça (não é pixel solto).

## Bugs
- **BUG-1 (Programador, médio-baixo, já existe na main) — `test_fase8b2` quebra com crash nativo.** Sintoma: saída `-1073741819` (0xC0000005) sem mostrar falha; o `run_tests.ps1` conta como grupo falho.
  - Frequência: branch 2 de 25 execuções, main 3 de 25, 1 de 8 na primeira rodada. Sempre no mesmo ponto: `_teste_respeito` linha 305 (`b.aplicar_save(salvo)`), logo depois do aviso "Save sem o discípulo".
  - Causa: `lutar()` inicia o cálculo do motivo em segundo plano (`luta.gd:227`, `WorkerThreadPool`). `aplicar_save` mexe no estado compartilhado e só espera a tarefa no fim (`save_validacao.gd:235`, `_finalizar_motivo`), então corre contra a thread.
  - Prova: `tests/qa_p2_race.gd` (40 x `lutar()` + `aplicar_save()` por processo). Sem esperar: **15 de 15 processos travam**. Com `aguardar_motivo()` antes do `aplicar_save` (argumento `-- --espera`): **0 de 15**.
  - Conserto sugerido: chamar `gs._luta._finalizar_motivo(false)` (esperando) no começo de `aplicar_save` (`scripts/estado/save_validacao.gd:101`), ou o teste chamar `aguardar_motivo()` antes. No jogo real o `aplicar_save` só roda ao abrir (sem luta em andamento), então o risco para o jogador é baixo, mas o `run_tests` fica vermelho sem motivo.
- **BUG-2 (UI/UX, baixo, novo) — o jogador dá um pulo de 30 px com a luz ainda acesa.** Em `_mm_posicionar` (`ui/tela_luta.gd`), no começo do quadro 1 as bases mudam de 296 para 266 no mesmo quadro de tela em que o véu ainda está em alpha 0,00 (t=0,23: posições novas, `veu=0.00`; t=0,27: `veu=0.34`; 0,82 só em t=0,33). Ou seja, 1 a 2 quadros de tela mostram o jogador "teletransportando" para a esquerda, e só depois o escuro cobre. O Açougueiro não aparece pulando (a folha dele fica fixa). Sugestão: mover o jogador quando o véu passar de ~0,6 (por exemplo um `_apos` de 0,06 s) ou deslizar durante o fade.
- **OBS-3 (Programador, ferramenta) — cache de importação velho esconde o nicho.** `tools/run_tests.ps1` só importa o projeto se o cache não existe. No worktree, `elite_bg.png` (10:46 de hoje) estava com a `.ctex` de 04/12: a primeira auditoria completa e as capturas do complexo mostraram o fundo antigo, sem nicho e com o relógio no lugar velho. Depois de `--headless --import` o nicho apareceu. O editor do dono reimporta sozinho, então não afeta o jogo; afeta só quem roda os testes numa pasta nova. Sugestão: `run_tests` e `ui_audit` rodarem `--import` sempre, ou comparar datas. Não refiz as 788 capturas (só os 24 `f8b2_*`, os únicos que usam esse fundo e mudam de leitura; o resto da auditoria mede nós de tela, não o fundo pintado).
- **OBS-4 (Programador, baixo):** a guarda do `jogar_teste_ringue.ps1` é código morto (o script define o APPDATA antes de testá-la); e o `.ps1` não confere o código de saída do criador (se o `.gd` falhar, o jogo abre com o save antigo ou sem save). A proteção real está no `.gd` e funciona.
- **OBS-5 (Diretor/UI/UX):** como o jogador recua os mesmos 30 px, a distância entre os dois fica em 50 antes e depois. O que muda para o olho é o par inteiro deslocado 30 px para a esquerda, mais o foco de luz; "ele fica mais perto" não é literal. Além disso, no quadro 5 a borda esquerda do cone de luz cai exatamente no x do jogador (266), então metade da frente dele fica clareada, embora a intenção seja "a luz só nele". Dá para aceitar como está, mas vale o Diretor olhar `mm_A_q5.png`.
- **OBS-6 (QA):** a primeira abertura headless do save `--lobo` devolveu código −1 em 3 s (as outras três deram 0 em 6 s). Repeti isolado e deu 0. Estava rodando com 3 processos em paralelo; não consegui reproduzir. Se aparecer de novo, provavelmente é a mesma família de crash do BUG-1.

## Riscos
- O número do Clinch (28–30%) está na faixa só com o vetor comum e com o vetor próprio dele; Contragolpista (76%) e Finalização (15%) com o vetor próprio estão fora de 30–51%. Já registrado pelo Designer; remedir na Fase 9.
- O `test_fase4` agora usa o menor tempo (não a mediana). Em máquina muito carregada ainda pode oscilar, mas não oscilou em 3 rodadas + 3 execuções isoladas.

## Arquivos do QA
Testes novos (não tocam no save real; todos exigem APPDATA de teste): `tests/qa_p2_saves.gd`, `tests/qa_p2_metro.gd`, `tests/qa_p2_momento.gd`, `tests/qa_p2_pixels.gd`, `tests/qa_p2_race.gd`.
Capturas e logs (scratchpad da sessão): `...\scratchpad\qa_mm\` (momento), `...\scratchpad\qa_audit_out\` (auditoria completa), `...\scratchpad\qa_audit_f8b2\` (complexo reimportado), `...\scratchpad\rt1.log` a `rt3.log` (run_tests).

alinhamento-ui: 788 estados verificados, 0 problemas, estrito 0, ignore 12.

## Veredito
Pronto para o Diretor revisar. Pendente para o Programador: BUG-1 (crash raro e antigo do `test_fase8b2`) e, para quem mexer na luta, BUG-2 (pulo do jogador com a luz acesa).
