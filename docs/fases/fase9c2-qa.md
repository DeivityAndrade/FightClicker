# Fase 9c2 (Região TEMPLO e começar mais à frente): QA

QA, 2026-12-09. Branch `fase-9c2`, ponta `e0fb675c`. Todos os comandos com `APPDATA` temporário (scratchpad); o save do dono só foi lido como **cópia** (md5 do save real igual antes e depois: `9CFEA653...`). Janelas com `--position 1950,40 --max-fps 30`. Simuladores com Python do Blender `-I`.

## Veredito: APROVADO no reteste (d1c6eaa2). A 1ª rodada (e0fb675c) estava REPROVADA pela B1, agora corrigida; o texto abaixo é o da 1ª rodada, o reteste está no fim.

(1ª rodada: 1 bloqueador de lógica, 1 ressalva de teto)
O degrau 2 (começar no CENTRO) deixa o jogador **preso** na 5ª luta (B1). O degrau 1 (academia), a região TEMPLO, os saves, a fala do Osmar, `foto.gd`, `run_tests` e o verificador estão bons.

## Resultados dos comandos
| Verificação | Resultado |
|---|---|
| `tools/run_tests.ps1` inteiro | **TODOS OS TESTES PASSARAM** (8.525 linhas PASS, 0 FAIL), inclui `test_fase9c2` (184 PASS) |
| `ui_audit --estados todos --estrito` (rodada completa) | **963 estados, PROBLEMAS 0**; estrito 0 achados (TXT_CONTRASTE=0, FOLGA_VIZINHO=0...); **PLACAR IGNORE 12** (meta ≤ 15; 12 com motivo). 15 capturas `f9c2_*` olhadas (mapa TEMPLO fechado/aberto/completo, cartões, degraus, início na academia/centro com a fala): nada torto nem cortado |
| `foto.gd` branch × main (cópia `git archive main` importada à parte) | só mudam as linhas `arvore_mapa` e `arvore_mapa_info` (18 pares, 0 outras linhas). Resto idêntico |
| `tests/qa_9c2_extra.gd` (novo) | 196/200 PASS; as 4 falhas são todas a B1 (centro) |
| `tests/qa_9c2_trava.gd` (novo, só a B1) | FALHA de propósito até a correção (2 FAIL) |

## Critérios de aceite (escopo §6, 9c2)
| # | Critério | Resultado |
|---|---|---|
| 9 | Sem os nós novos, foto igual à da 9c1 | **OK** (ver acima) |
| 10 | TEMPLO só depois da 1ª mudança; nenhum nó antigo muda | **OK**. Sem `temple_reached`: região existe fechada, `tpl_gate` escondido, `pode_comprar_no`/`comprar_no` recusam. Com a flag: compra os 3 (25k+30k+40k descontados), `tpl_bell` exige `tpl_gate`, sem Legado recusa e não gasta. Os custos/efeitos de **todos** os nós do `skill_tree.json` antigo batem com o jogo (0 diferenças). Não remedi as "4–7 campanhas de Legado" (simulador do Designer) |
| 11 | Degraus: abrem só com a linhagem no centro/complexo; campanha seguinte abre lá; **escada igual**; cena não repete | **PARCIAL**: degrau 1 OK; degrau 2 **FALHOU** (B1: escada trava) |
| 12 | Recompensador / tempo morto | não remedi (simulador do Designer: 55–71% e 57–64%; fora do que foi pedido ao QA) |
| 13 | Vigia 3/s | não remedi (nada mudou antes do 1º mundial por construção; a região TEMPLO só abre depois) |
| 14 | Teto ≤ 10% | **OK com ressalva R1**: CENTRO cheio 3/s 8,7%; CENTRO vazio 3/s 10,8% |
| 15 | `run_tests` verde | **OK** |
| 16 | `ui_audit` 0 problemas, ignore ≤ 15 | **OK** (0; 12) |

## O que foi conferido (pedido do Produtor)
**Degraus comprados durante a campanha: só valem na próxima. OK.** Com a campanha viva na garagem, `comprar_no` dos 2 degraus funciona, o local continua `garage`, `start_nivel` 0, o nó fica fora de `nos_ativos_ids`, o save não ganha `career.start_level`, recarregar mantém garagem e 2 degraus. `aposentar` + `nova_carreira` nasce no centro (nível 2); 30 campanhas seguidas, sempre no centro, força finita, dinheiro não herdado.

**Limite de 2. OK.** `skill_nodes` com ids repetidos (`ctr_start_gym` x3, `elt_start_center` x2): `degraus_comprados()` = 2, `nivel_de_inicio` 2, nunca complexo nem templo. Só o 2º nó comprado soma 1 = academia (D6).

**A campanha nasce certa. OK nos dois degraus.**
- Academia: local `gym`, `mult_local` igual ao de quem chegou pelo MUDAR, saco/esteira/corda montados no nível 1, aparelho da arte **não** montado, 5 Parceiros com o nó Fila do sparring (0 sem ele, igual ao MUDAR), força = 50% do James (sem registro), dinheiro 0, sem cena, sem marco novo, saco com 4 melhorias.
- Centro: local `center` sem nenhum cinturão, aparelhos no nível 2, aparelho da arte (boxe) montado, força = 25% do Soberano, saco com 5 melhorias, Alunos disponíveis.
- Cartão: "COMEÇA NA ACADEMIA" / "COMEÇA NO CENTRO"; garagem sem `start_level`.

**A escada de lutas não muda. FALHOU no degrau 2 (B1).** Mesmos 18 adversários, mesma ordem e mesmos atributos nas 3 campanhas (conferido por dado). Caminhando de verdade com atributos enormes: garagem e academia dão exatamente a mesma sequência (`opp_warmup … opp_mun_champ`); o centro para depois do `opp_tank`.

**Save. OK.**
- Cópia do save real do dono (v13, 5 carreiras, centro alcançado): abre sem `start_attrs`, sem `start_level`, 0 degraus, sem avisos; região TEMPLO existe fechada e os 5 nós escondidos; 50 s de jogo + `salvar()`: nada novo no arquivo.
- `start_level` 2 com 1 degrau comprado: rebaixado para 1 (academia), com aviso; com 0 degraus: 0 (volta a local válido, sem cinturão de graça). Valores `99, -3, 1e30, 2.5, "2", null, true, [2], {}`: sempre entre 0 e 2, jogo segue.
- `start_attrs` inválido (negativo, tamanho 2 e 4, texto, nulo, local inexistente, dicionário no lugar, não-dicionário, string, número, "nan", booleanos): entrada removida, campanha nova com atributos finitos. `1e300` e `1,7e308` aceitos e finitos (não viram inf/NaN no jogo).
- Centro sem cinturão (nível 2): continua no centro após 5 ticks, após 2 recargas do disco, após 300 s de jogo, sem aviso. Nível 1 com `location: center` volta para a academia; `location: elite` volta para o centro; `temple` nunca; sem o campo `start_level` volta para a academia (regra antiga mantida).

**Fala do Osmar. OK** (save real do dono, copia, com os nós adicionados): marco `cena_primeira_academia` presente e **continua** (nenhum marco novo); academia: `cl_comeco_academia` aos 5 s (assim que a arte é escolhida), 1 vez; centro: `cl_comeco_centro` aos 5 s, 1 vez. Depois só vem o comentário da arte (`cl_arte_2`) aos 65 s: **intervalo de 60,0 s** respeitado. Nenhum `cl_primeira_academia`/`cl_primeiro_centro` repetido. Na 2ª campanha adiantada a fala **não repete** (`repeat once`). Ressalva R2 (baixa).

**Região TEMPLO. OK** (ver critério 10).

**Teto a 3 cliques/s, 8 jogadores, 6 combinações** (`SIM_NF=8 SIM_CPS=3 fase9c2_sim.py teto`, "pior trecho"):
| Combinação | CENTRO cheio | CENTRO vazio |
|---|---|---|
| Boxe Mão rápida | 5,6% | **10,5%** |
| Boxe Contragolpista | 7,1% | 6,9% |
| JJ Finalização | 8,5% | 6,8% |
| JJ Por cima | **8,7%** (pior) | 6,5% |
| MT Canela | 5,7% | **10,8%** (pior; `tudo_piso`, trecho Sabão) |
| MT Clinch | 6,9% | 5,6% |
Referência: a **9c1** (`fase9c1_sim.py teto`, mesma régua, CENTRO vazio, 3/s) já dava **10,7%** (JJ Finalização, `tudo_max`, `opp_reg_2`). Ou seja, o estouro de 10% com CENTRO vazio **não é da 9c2** (muda de combinação, o valor é o mesmo dentro do ruído de 8 jogadores). Com o CENTRO cheio, que é o estado real de quem compra o degrau 1 (ele exige `ctr_metro_8`), está dentro.

## Bugs
| # | Gravidade | Descrição | Responsável |
|---|---|---|---|
| **B1** | **ALTA (bloqueia a fase)** | **Campanha que começa no CENTRO (degrau 2) fica presa depois do 4º adversário.** `carreira.gd:50` `_local_permite(opp)` só aceita adversário cuja `location` é a garagem ou o local atual. `opp_gym_1` e `opp_gym_2` (e os demais da liga regional) têm `location: "gym"`. No centro: `estado_escada() = "move"`, `proximo_adversario()` vazio, `pode_lutar() = false`, e o MUDAR leva ao complexo (`estado_mudanca() = "locked"`, pede o Soberano). Só resta aposentar, perdendo a campanha. O degrau 1 (academia) não sofre disso | Programador (regra de local da escada); Designer decide se a luta no centro usa a arena/cenário do centro ou da academia |
| R1 | Baixa/ressalva | Teto com CENTRO vazio a 3/s: 10,8% (MT Canela) e 10,5% (Boxe Mão rápida), no trecho Sabão (`opp_reg_3`). Antigo (9c1 deu 10,7%), margem de ruído, estado raro (precisa de todo o resto da árvore sem o CENTRO). Com CENTRO cheio 8,7% | Designer (aceitar ou apertar 1 ponto) |
| R2 | Baixa | Se uma linhagem chegou ao centro **sem** o marco `cena_primeira_academia` (save de depuração), o Osmar não está desenhado na academia e a fala `cl_comeco_academia` se perde sem erro. Normal: a cena roda na 1ª chegada, o marco sempre existe | Info |
| R3 | Info | Dicas do mapa em fonte de pixel: a vírgula de "A foto, torta." (Crachá do centro) lê como ponto ("A FOTO. TORTA."). Não é erro de código | Roteirista (opcional: trocar por "A foto está torta.") |

### Como reproduzir a B1
1. `godot --headless --path . --script res://tests/qa_9c2_trava.gd` (com `APPDATA` temporário).
2. Passos manuais: linhagem com `ctr_start_gym` e `elt_start_center` comprados → NOVA CAMPANHA (nasce no centro) → vencer Dudu, Muralha, Kid, James... os 4 da garagem → o próximo é o Tonhão do Tatame (`opp_gym_1`, `location gym`) → botão LUTAR some / "MUDE PARA A ACADEMIA" e o MUDAR do centro está travado.
3. Saída esperada do teste depois da correção: `estado_escada() == "fight"` e a escada inteira igual à da garagem (`qa_9c2_extra.gd`, 0 FAIL).
4. Prova de que o resto aguenta: com `location gym` trocada para `center` só em memória (função `_com_remendo_de_teste`), a escada do centro anda inteira (`opp_warmup … opp_nac_champ`, MUDAR ao complexo pronto, `opp_mun_1 … opp_mun_champ`, fim). Falta só a regra de local.
5. Atenção ao corrigir: o registro da âncora (`registrar_ancora`) e os cinturões (James → regional) precisam continuar certos no centro; reconferir `qa_9c2_extra.gd` (cinturão regional e nacional iguais, `start_attrs` gravado).

## Riscos
- O simulador do Designer (e portanto os números de "recompensador" do degrau 2: Soberano em 57–64%) assume que a escada anda no centro. Depois da correção da B1, vale reconferir que a luta regional feita no centro não muda o placar/liga (arena e falas da liga regional são "da academia").
- Critérios 12 e 13 não foram remedidos pelo QA (dependem de ~horas de simulação); o teto foi remedido como pedido.

## Arquivos
- `tests/qa_9c2_extra.gd` (rodar com `-- --real=<cópia do save>`): 200 checagens.
- `tests/qa_9c2_trava.gd`: só a B1.

## Reteste (commit d1c6eaa2: correção da B1 e do R3)
Mesmas regras (APPDATA temporário, janela em 1950,40 a 30 fps, nada em segundo plano).
| Verificação | Resultado |
|---|---|
| B1: campanha que nasce no centro | **CORRIGIDA**. `_local_permite` agora aceita adversário de local que a campanha adiantada pulou (`start_nivel > 0` e `local_ate`). `qa_9c2_trava.gd`: depois do `opp_tank` o centro fica em `estado_escada = fight`; o centro anda a escada inteira (`opp_warmup ... opp_mun_champ`), 32/32 PASS. Quem não comprou degrau não ganha a regra (`start_nivel` 0) |
| Arena | **OK**. `arena_da_luta` é pelo local do adversário/liga, não do jogador: `opp_gym_1`, `opp_reg_1`, `opp_james` e `opp_nac_1` têm no centro a mesma arena da campanha da garagem |
| Âncora e cinturões no centro | **OK**. Cinturão regional depois do James, `start_attrs.gym` gravado; cinturão nacional e `start_attrs.center` gravado; continua no centro (MUDAR é do jogador) e o complexo libera |
| `qa_9c2_extra.gd --real=` | **200/200 PASS** (antes 196) |
| `foto.gd` x main | só linhas `arvore_mapa` e `arvore_mapa_info` diferem (0 outras) |
| `run_tests.ps1` inteiro | **TODOS OS TESTES PASSARAM** (8.525 PASS, 0 FAIL) |
| `ui_audit` nos 15 estados `f9c2_*` (texto do Crachá mudou) | 15 estados, PROBLEMAS 0, estrito 0 |
| R3 (vírgula do Crachá) | texto agora "A foto já torta.": resolvido |
Pendências sem mudança: R1 (teto 10,8% com CENTRO vazio a 3/s, igual à 9c1, ressalva do Designer) e R2 (info). Risco que ficou: o simulador do Designer não foi refeito; a regra de luta no centro agora bate com o que ele supunha.
