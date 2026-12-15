# Fase 10e1 (O VIGIA, 3º inscrito do torneio): textos (Roteirista)

Já aplicados em `data/ui_texts.json` (após `secret_10d_close_line`). Mesmo formato e tom da 10d2: tela em MAIÚSCULAS, sério, a graça é a juíza tratar a sombra como assunto de regulamento. Medidas: aviso de luta ≤ 18, razão de derrota ≤ 40, linha de passiva ≤ 110. Sem dono do torneio, sem sangue, sem "em breve". Regra "luta clara": quem lê a prévia, o aviso e a fala da luta entende "lanterna acesa = golpe duplo; sombra deitada = bata".

## 1. Nomes e chegada
| id | Texto | Col. |
|---|---|---|
| `secret_mestre_name` | O VIGIA | 7 |
| `secret_mestre_nick` | O DA SOMBRA QUE BATE | 20 |
| `secret_mestre_anon` | O INSCRITO Nº 14 | 16 |
| `secret_mestre_ficha` | PROFISSÃO: VIGIA. SOMBRA: APRENDEU. | 35 |
| `secret_mestre_next_line` | PRÓXIMO INSCRITO… DIA {n} | 26 |
| `secret_mestre_entrance_anon` | O INSCRITO Nº 14 / PROFISSÃO: VIGIA | 16 / 18 |
| `secret_mestre_entrance` | O VIGIA / A SOMBRA APRENDEU | 7 / 18 |
| `secret_mestre_judge_line` | FICHA: UM INSCRITO. / NO LOCAL: DOIS. ANOTADO. | 19 / 21 |
| `opp_mestre_fight_line` | LANTERNA ACESA: ESQUIVE A SOMBRA E BATA | 39 |

A piada da ficha: consta um inscrito, são dois.

## 2. Passiva: A SOMBRA REPETE
| id | Texto | Col. |
|---|---|---|
| `opp_passive_adv_mestre_name` | A SOMBRA REPETE | 15 |
| `opp_passive_adv_mestre_line` | LANTERNA ACESA: O GOLPE VEM DUAS VEZES. ESQUIVE A SOMBRA E RESPONDA. POR CIMA E CLINCH TRAVAM. | 94 |
| `opp_passive_adv_mestre_jeito` | POR CIMA E CLINCH | 17 |
| `previa_mestre_strip_1` | LANTERNA | 8 |
| `previa_mestre_strip_2` | ECO | 3 |
| `previa_mestre_strip_3` | BATA! | 5 |

## 3. Avisos na luta
| id | Texto | Col. | Quando |
|---|---|---|---|
| `fight_mestre_shadow` | A SOMBRA REPETE! | 16 | 1ª lanterna de cada luta |
| `fight_mestre_open` | BATA! | 5 | 2 janelas por luta (igual ao rótulo 3 da tirinha) |
| `opp_block_mestre_td` | NÃO MONTA! | 10 | trava de Por cima |
| `opp_block_mestre_clinch` | SÃO DOIS! | 9 | trava de Clinch |

## 4. Derrota (≤ 40) e dicas
| id | Texto | Col. |
|---|---|---|
| `reason_opp_adv_mestre_lock` | ELE TRAVOU SEU JEITO: SEM PLANO B | 33 |
| `reason_opp_adv_mestre_window` | A SOMBRA DEITOU E VOCÊ NÃO BATEU | 32 |
| `reason_opp_adv_mestre_echo` | A SOMBRA BATEU MAIS QUE ELE | 27 |
| `reason_opp_adv_mestre_shadow` | A SOMBRA PEGOU VOCÊ NO FIM | 26 |
| `tip_opp_adv_mestre` (lista de 3) | LANTERNA ACESA: VEM 2 GOLPES. ESQUIVE A SOMBRA E BATA // O DEFENSIVO AGUENTA O ECO. BATA QUANDO A SOMBRA DEITAR // POR CIMA E CLINCH NÃO PASSAM DELE. TENTE OUTRO PLANO B | 53 / 54 / 55 |

A dica 3 cobre o caso `lock` (o design tem uma dica só; o Programador mostra a 3ª só quando o motivo for `lock`, ou a lista inteira, como preferir).

## 5. Desafio raro
| id | Texto | Col. |
|---|---|---|
| `secret_mestre_ch` | SEM GOLPE FORTE, NEM DA SOMBRA | 30 |
| `secret_mestre_ch_tip` | ESQUIVE O FORTE E O ECO. O JAB PODE | 35 |

## 6. Dossiê, prêmio e fecho
| id | Texto |
|---|---|
| `secret_mestre_rap` | O QUE FAZ: BATE FORTE E A SOMBRA REPETE. MANIA: FECHA OS OLHOS QUANDO ELA DEITA. |
| `secret_mestre_headline` | VIGIA SE INSCREVE E A SOMBRA ASSINA JUNTO |
| `secret_mestre_witness` | "CONSTA UM. SÃO DOIS. A SOMBRA ASSINOU TAMBÉM." - A JUÍZA, COM A FICHA NA MÃO |
| `secret_mestre_clipping` | VIGIA FAZ A RONDA DO HANGAR E A SOMBRA FAZ DE NOVO |
| `secret_mestre_prize_title` | VIGIA VENCIDO |
| `secret_mestre_prize_line` | NOCAUTE REGULAR. SOMBRA, TAMBÉM. |
| `trophy_mestre_name` | LANTERNA DO VIGIA DOURADA |
| `trophy_mestre_rare_name` | LANTERNA ASSINADA |
| `secret_mestre_trophy_rare` | TROFÉU RARO: LANTERNA ASSINADA (id extra, como o da PRENSA) |
| `secret_mestre_menu_mark` | UMA LANTERNA NA PRATELEIRA |
| `press_title_mestre` | QUEM APAGOU O VIGIA |
| `secret_10e1_close_line` | LISTA CONFERIDA. NINGUÉM MAIS CONSTA. |

O fecho retoma o "não consta" do torneio sem anunciar dono, final ou "em breve".

## 7. Não feito
`secret_mestre_judge_line` já serve a vinheta; a fala de Osmar do fecho (`cl_torneio_secreto_fim`) não foi mexida (fora do pedido). O Programador precisa criar o 3º item em `data/league_secret.json` apontando para estes ids (não mexi nesse arquivo).

## 8. Originalidade
Nomes (O VIGIA, A SOMBRA REPETE, Lanterna do Vigia) são do estúdio; busca por personagens conhecidos: 0.
