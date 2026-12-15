# Fase 10e2 (O DONO DO TORNEIO): textos (Roteirista)

Já aplicados em `data/ui_texts.json` (após `secret_10e1_close_line`). Mesmo formato da 10e1: tela em MAIÚSCULAS. Tom: sério, elegante, frio, sem pressa; ele não grita nem faz piada; a graça é a juíza e o regulamento. Limites: aviso de luta ≤ 18, razão de derrota ≤ 40, linha de passiva ≤ 110. Sem tiro, bala, mira, munição, sangue ou susto; a pistola só aparece parada na mesa.

## Nomes definitivos (destaque)
| O quê | Nome | Por quê |
|---|---|---|
| **Fase 1 (caçador)** | **O COBRADOR** | caçador de recompensas = cobrador de dívida antiga |
| **Fase 2 (demônio)** | **O CREDOR** | o mesmo, agora dono da dívida (HUD na fase 2) |
| **Golpe da fase 1** | **O SAQUE** | o soco do quadril; "sacar" a arma e "sacar" dinheiro |
| **Golpe da fase 2** | **A COBRANÇA** | o agarrão da alma: o credor cobra |
| Regras (prévia) | O SAQUE E A COBRANÇA | 20 col. |
| Título secreto | **RECOMPENSA: PAGA** | |
| Apelido | O DA DÍVIDA ANTIGA | |
| Antes da 1ª vitória | O ORGANIZADOR | como ele se apresenta |

## 1. Nomes e chegada
| id | Texto | Col. |
|---|---|---|
| `secret_dono_name` | O COBRADOR | 10 |
| `secret_dono_name_f2` | O CREDOR | 8 |
| `secret_dono_nick` | O DA DÍVIDA ANTIGA | 18 |
| `secret_dono_anon` | O ORGANIZADOR | 13 |
| `secret_dono_ficha` | NUNCA CONSTOU EM LISTA NENHUMA. | 31 |
| `secret_dono_entrance_anon` | O ORGANIZADOR / PROFISSÃO: COBRANÇA | 13 / 21 |
| `secret_dono_entrance` | O COBRADOR / A DÍVIDA É ANTIGA | 10 / 19 |
| `secret_dono_next_line` | PROCURA-SE. DIA {n} | 17 |
| `secret_dono_wanted_title` | PROCURA-SE | 10 |
| `secret_dono_wanted_reward` | VIVO. A ALMA SE ACERTA NO RINGUE. | 33 |
| `secret_ficha_verso` | EM CASO DE DERROTA, A ALMA FICA COM A ORGANIZAÇÃO. | 50 |
| `secret_dono_judge_line` | SEM ARMAS NO RINGUE. / FICA NA MESA. ANOTADO. | 20 / 22 |
| `secret_dono_verso_line` | VERSO: ALMA SÓ SE GANHA / NO RINGUE. E SE DEVOLVE. | 23 / 24 |
| `opp_dono_fight_line` | COLDRE: BATA FORTE. BRASA: ESQUIVE | 34 |

## 2. Regras e tirinha da prévia
| id | Texto |
|---|---|
| `opp_passive_adv_dono_name` | O SAQUE E A COBRANÇA |
| `opp_passive_adv_dono_line` | MÃO NO COLDRE: BATA FORTE ANTES. MÃO EM BRASA: ESQUIVE, OU ACERTE QUANDO ELE ENGOLE E A ALMA VOLTA. (~100) |
| `previa_dono_strip_1..4` | BATA PRIMEIRO / CORTADO / ESQUIVE / BATA: A ALMA VOLTA |
| `previa_dono_phase1` | PASSA DA 1ª FASE: {n}% |

## 3. Avisos na luta (≤ 18)
| id | Texto | Col. | Quando |
|---|---|---|---|
| `fight_dono_draw` | BATA ANTES DELE! | 16 | 1º aviso do saque |
| `fight_dono_broken` | DUELO CORTADO! | 14 | 2 primeiros cortes |
| `fight_dono_phase2` | 2ª FASE: O CREDOR | 17 | fim da troca |
| `fight_dono_soul` | ELE QUER A ALMA! | 16 | 1º aviso do agarrão |
| `fight_dono_back` | BATA! ELA VOLTA! | 16 | 2 primeiras almas (janela) |

## 4. Derrota (≤ 40) e dicas
| id | Texto | Col. |
|---|---|---|
| `defeat_phase_1` / `defeat_phase_2` | CAIU NA 1ª FASE / CAIU NA 2ª FASE | 15 |
| `reason_opp_adv_dono_draw` | O SAQUE ENTROU | 14 |
| `reason_opp_adv_dono_hunter` | O COBRADOR VENCEU O DUELO | 25 |
| `reason_opp_adv_dono_soul` | ELE FICOU COM A SUA ALMA | 24 |
| `reason_opp_adv_dono_demon` | O CREDOR AGUENTOU MAIS QUE VOCÊ | 31 |
| `defeat_soul_returned` | ALMA DEVOLVIDA: REGULAMENTO | 27 |
| `tip_opp_adv_dono` (lista de 3) | MÃO NO COLDRE: BATA FORTE ANTES DO SAQUE // O AGRESSIVO CORTA O DUELO. O DEFENSIVO AGUENTA O SAQUE // MÃO EM BRASA: ESQUIVE. SE ELE ENGOLIR, BATA E A ALMA VOLTA |

## 5. Desafio raro
| id | Texto |
|---|---|
| `secret_dono_ch` | DERRUBE O CREDOR QUANDO ELE ENGOLE |
| `secret_dono_ch_tip` | O K.O. NO SEGUNDO DE OLHOS FECHADOS |

## 6. Dossiê, prêmio, título e Osmar
| id | Texto |
|---|---|
| `secret_dono_rap` | O QUE FAZ: SACA DO QUADRIL E COBRA EM ALMA. MANIA: ABAIXA A ABA ANTES DE CADA SAQUE. |
| `secret_dono_headline` | COBRADOR ABRE TORNEIO E NÃO CONSTA EM LISTA NENHUMA |
| `secret_dono_witness` | "A ARMA FICA NA MESA. A LETRA MIÚDA FICA COMIGO." - A JUÍZA, COM O VERSO DA FICHA NA MÃO |
| `secret_dono_clipping` | COBRADOR DEIXA A PISTOLA NA MESA E A DÍVIDA NO AR |
| `trophy_dono_name` / `trophy_dono_rare_name` | RELICÁRIO APAGADO / RELICÁRIO ACESO |
| `secret_dono_trophy_rare` | TROFÉU RARO: RELICÁRIO ACESO (id extra, como o da PRENSA e do Vigia) |
| `secret_dono_prize_title` | CREDOR QUITADO |
| `secret_dono_prize_line` | NOCAUTE REGULAR. ALMA DEVOLVIDA. |
| `secret_dono_title` | RECOMPENSA: PAGA |
| `secret_dojo_unlocked` | DOJO NO FIM DA REALIDADE LIBERADO |
| `secret_dono_osmar_line` | devolveram a sua alma. / que letra miúda, garoto. (minúsculas, como o Osmar; sem último desafio, sem John) |
| `press_title_dono` | QUEM PAGOU A RECOMPENSA |
| `secret_dono_menu_mark` | UM RELICÁRIO NA PRATELEIRA |

## 7. Notas
- A piada: o caçador entrega a arma, mas a letra miúda ele guarda. Tudo é regulamento; ele não ri.
- "O Sobretudo" ficou só como nome de trabalho e do `style` (`sobretudo`); não aparece na tela.
- Nenhum texto do dojo além de `secret_dojo_unlocked`. Busca por tiro/bala/cartucho/mira/munição/sangue/grito nos textos novos: 0. Nomes conhecidos: 0.
- Não mexi em `data/league_secret.json` nem em `dialogos.json` (o Programador aponta o 4º item para estes ids).
