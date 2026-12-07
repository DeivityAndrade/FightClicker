# Fase 9a1 - QA (motor de luta + travas novas do Acougueiro)

QA, 2026-12-06. Branch fase-9, commit 2b65e70. Sem tela nova nesta subfase (ui_audit nao se aplica).

**Veredito: REPROVADO por 1 teste vermelho (BUG-1, do Programador) e 1 numero fora da faixa que o design chama de "30%" (BUG-2, do Designer). O motor em si esta correto e nao mexe em nada fora do Acougueiro.**

## Criterios
| Criterio | Resultado | Evidencia |
|---|---|---|
| `tools/run_tests.ps1` completo (APPDATA temporario) | **FALHOU 1 grupo** | 60 arquivos test_*; so `test_fase9a1.gd` falha (36/37, BUG-1). Cena principal 120 frames e cena torta OK; guarda do save real OK |
| Foto identica a origin/main | OK | `foto.gd` nos dois: SHA256 igual (A6B00D1D...), 621229 bytes, `fc /b` sem diferenca |
| Nenhuma luta sem a trava nova muda | OK | `tests/qa_9a1_amostra.gd` nos dois: 27 adversarios (opponents, regional, nacional com cada estudo do James, Ronda) x 7 artes/passivas x 4 forcas x 4 taticas x 20 sementes = 2268 combinacoes. Mudaram 15, **todas** `opp_ringue_campeao` x Contragolpista (boxing2) ou Finalizacao (bjj1). Campeao sem arte, Mao rapida, Por cima, Canela, Clinch: identicos |
| Forca total do Acougueiro | OK | 2,77 / 1,54 / 3,39B (7,7B) igual a main. Diff do `ronda.json`: so as 3 chaves novas do Contragolpista, sub_base/sub_cap e o `_doc_passive` |
| Regeneracao de `tests/data/fase8b4_casos.json` honesta | OK | Mesmas chaves; 50 de 63 casos identicos; 13 mudaram, todos boxing2 ou bjj1 contra o Acougueiro (mudam events/draws/pct/chance_200) |
| Acougueiro x1,0 entre 30% e 51% | **FALHOU (1 de 6)** | ver tabela; Clinch 26,6% |
| Desafio x1,25 <= 10% | OK | maior 9,8% (Mao rapida) |
| Previa bate com a luta | OK | `tests/qa_9a1_fluxo.gd` 44/44: previa (briga_previa) a +-7 pontos da frequencia de 600 lutas, nas 3 taticas das 6 combinacoes; luta real (briga_lutar) roda e premia |
| Saves da main abrem | OK | `tests/qa_9a1_saves.gd` 18/18: saves v13 de lobo/vampiro/campeao/desafio abrem, luta roda (a checagem de versao ao salvar e fraca: usa valor padrao; a versao dos arquivos e 13) |
| Extremos | OK | atributos 0, 1, 1e15 (mistos) em todas as artes e taticas: sem erro e sem NaN |

## Medida no motor real (qa_9a1_acougueiro.gd, sementes 1001+, melhor tatica, vetor do design 5.1)
Em 600 sementes (todas as combinacoes) e 2500 (as marcadas com *). Main = mesma medida na origem.

| Combinacao | Main x1,0 | Branch x1,0 | Faixa 30-51 | Desafio x1,25 |
|---|---|---|---|---|
| sem arte | - | 13,8% | excecao aceita (8b4) | 1,8% |
| Mao rapida | - | 33,0% | OK | 9,8% |
| Contragolpista* | 78,0% | **44,7%** | OK | 3,3% |
| Finalizacao* | 14,8% | **33,2%** | OK | 0,2% |
| Por cima* | 50,3% | 50,3% | OK (encosta no teto; 52,7% em 600) | 8,5% |
| Canela | - | 30,8% | OK (borda) | 3,0% |
| **Clinch*** | 26,6% | **26,6%** | **FORA** | 4,2% |

O Contragolpista e a Finalizacao chegaram onde o design prometia (42% e 35%). O Clinch nao mudou na 9a1 (identico a main).

## Bugs
**BUG-1 (Programador, medio) - `test_fase9a1.gd` vermelho.** `tests/data/fase9a_casos.json` (`rule`) traz os 12 casos do Acougueiro com `plan_b: false` (22 'sim' no total), mas o teste e o codigo da 9a1 dizem que contra o Acougueiro o plano B entra quando a 2a arte e a Finalizacao (sub x1,25 nao e trava ativa): 4 casos divergem. Saida: `FAIL regra de trava: os 180 casos batem com os dados reais (erros 4)` e `36/37 PASS`. Reproduzir: `godot --headless --path . --script res://tests/test_fase9a1.gd`. Tambem contradiz `fase9a1-api.md`, que diz que o json tem 4 `plan_b: true`, e o design 5.1/12 ("qualquer combinacao x Acougueiro = nao"; o `fase9a_sim.py` trata o x1,25 como "inclusive a chave cedida nunca abre"). Falta o Designer decidir a regra (D-nova) e o Programador regenerar o json (ou ajustar o teste). Bloqueia `run_tests`.

**BUG-2 (Designer, medio-baixo) - Clinch fora da faixa.** Contra o Acougueiro, Muay Thai Clinch da 26,6% (2500 sementes, melhor tatica Defensiva), identico em main. O design e o teste da 9a1 dizem 30% (sementes 1..400 dao 30,0%, mas e ruido: o erro de 400 sementes e ~2 pontos). Era o 22% da QA 8b4 (OBS-2) antes do ajuste 0,5 -> 0,7. Nao e regressao da 9a1; o criterio "30-51%" so fecha com Clinch ~0,8 ou aceitando a excecao por escrito. O teste do Programador tem faixa 27-34% so para essa combinacao, o que esconde o problema.

**OBS-3 (Roteirista/UI, baixa, ja previsto na 9a2) - textos velhos.** A previa de quem usa Finalizacao contra o Acougueiro ainda mostra "CADA JEITO SEU PESA PELA METADE" e "ATRAPALHA" (`ui_texts.json` opp_passive_adv_acougueiro_line; `liga_regional.gd:48` e `liga_nacional.gd:147` usam `locks.has(tipo)`, nao "algum mult < 1"), e na luta o sinal de trava (`block_kind`) aparece para a Finalizacao, que agora e cedida (x1,25). Nao e visto antes da 9a2 so se a 9a1 nao for publicada sozinha; o design 14 planeja a chave `_line_open`. O Clinch (x0,7) mostra "metade" tambem.

**OBS-4 (Designer, baixa).** Por cima 50,3-52,7% fica no teto de 51%; ruido.

## Riscos
- A regra de "plano B contra o Acougueiro" esta ambigua entre design, simulador e teste (BUG-1); decidir antes da 9a2.
- A trava passa a valer na passiva inteira para qualquer trava futura (dano, contragolpe...); a 9b deve revisar travas dos adversarios mundiais com isso em mente.
- Arquivos novos de QA: `tests/qa_9a1_amostra.gd` (roda igual em main e branch), `qa_9a1_acougueiro.gd` (`--n=` e `--so=`), `qa_9a1_fluxo.gd`, `qa_9a1_saves.gd`.

## Fora do escopo desta rodada
`ui_audit` (nenhuma tela mudou), teto de economia (`fase9a_sim.py teto`, e da 9a2), save novo (continua v13).
