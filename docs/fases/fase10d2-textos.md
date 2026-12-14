# Fase 10d2 (A PRENSA, 2º inscrito do torneio): textos (Roteirista)

Proposta para `data/ui_texts.json` e `data/dialogos.json`. **NÃO gravado** (o QA testa a 10d1; `data/` está fechado). Mesmo formato e tom da 10d1: tela em MAIÚSCULAS; fala de personagem em minúsculas. Medidas da 10d1: aviso de luta (letreiro) ≤ 18 colunas, razão de derrota ≤ 40, linha de passiva ≤ 110, entrada 1ª linha ≤ 16. A coluna "Col." já conta o número no lugar de `{n}`. Marca **[RISCO]** = acima da medida que a 10d1 usou para o mesmo campo, para o `ui_audit` conferir. Tom: sério. A graça é a arena e o juiz tratarem o braço da usina como assunto de regulamento. Nada de mestre, dono do torneio, "em breve" ou silhueta (escopo §4). O braço de metal é o **ESQUERDO**.

## 1. Nomes
| id | Texto | Col. |
|---|---|---|
| `secret_cib_name` | A PRENSA | 8 |
| `secret_cib_nick` | O DO BRAÇO EMPERRADO | 20 |
| `secret_cib_anon` | O INSCRITO Nº 13 | 16 |
| `secret_cib_ficha` | PROFISSÃO: PRENSISTA. BRAÇO: DA USINA. | 38 |

Por quê: "prensa" é o nome do ofício e do braço; o jogador lê em 1 s. O apelido repete o molde do urso ("O DO BANCO QUEBRADO") e ensina a regra. O anônimo é o Nº 13 (o urso foi o 12). A ficha repete a estrutura "PROFISSÃO / segunda frase" e a piada é o braço ser patrimônio da empresa, sem explicar.

## 2. Chegada (janela de vitória do urso e calendário)
| id | Texto | Col. | Onde |
|---|---|---|---|
| `secret_cib_next_line` | PRÓXIMO INSCRITO… DIA {n} | 26 | janela de vitória do urso; `{n}` = dia da luta (hoje + 8) |

O calendário reaproveita `secret_next` ("PRÓXIMA LUTA SECRETA: {d} DIAS") e o nome anônimo `secret_cib_anon` até a 1ª vitória. Sem objeto novo, sem fala do Osmar (a 10d1 já deixou "o 2º nocaute" em aberto, sem nome).

## 3. Entrada e vinheta (§3a de `cenas-curtas.md`)
| id | Texto | Col. | Quando |
|---|---|---|---|
| `secret_cib_entrance_anon` | O INSCRITO Nº 13 / PROFISSÃO: PRENSISTA | 16 / 20 | 1ª vez, antes de o nome ser conhecido |
| `secret_cib_entrance` | A PRENSA / O BRAÇO É DA USINA | 8 / 20 | depois |
| `secret_cib_judge_line` | BRAÇO EMPERRADO. NÃO É FALTA. ANOTADO. | 38 | a juíza, na vinheta, ao ver o tapa no cotovelo (só na versão completa) [RISCO: 38 contra 26 do `secret_urso_bench_line`; se não couber, quebrar em 2 linhas: "BRAÇO EMPERRADO." / "NÃO É FALTA. ANOTADO."] |

Sem fala dele (voz = ruído grave do `linguagem.md`). Ele só bate no cotovelo.

## 4. A passiva: TIQUE E TRAVA
Convenção da 10c1/10d1, `<x>` = `cib`.

| id | Texto | Col. |
|---|---|---|
| `opp_passive_adv_cib_name` | TIQUE E TRAVA | 13 |
| `opp_passive_adv_cib_line` | NÃO CANSA: UM TIQUE A CADA SEGUNDO. O BRAÇO EMPERRA E ELE FICA ABERTO. METAL TRAVA CHAVE E CONTRAGOLPE. | 102 |
| `opp_passive_adv_cib_jeito` | CHAVE E CONTRAGOLPE | 19 |
| `opp_cib_fight_line` | NÃO CANSA. QUANDO O BRAÇO TRAVA, BATA | 37 |

A linha da passiva tem 102 (limite 110; o urso tem 90). Se os dados mostrarem "1 s" e "2x", escrever só se vierem dos dados (regra da 10d1). **[RISCO: 102 está perto do limite 110; se a UI quebrar linha, cortar "E ELE FICA ABERTO".]**

**Avisos curtos na luta** (letreiro, ≤ 18):
| id | Texto | Col. | Quando |
|---|---|---|---|
| `fight_cib_jam` | EMPERROU! | 9 | junto com o gesto (a janela abre em T) |
| `opp_block_cib_sub` | NÃO DOBRA! | 10 | sinal da trava na Finalização (`opp_block`) |
| `opp_block_cib_counter` | TRAVOU! | 7 | sinal da trava no Contragolpista |

Sem aviso do tique: ele é o ritmo de fundo, não evento.

## 5. Motivos de derrota (≤ 40) e dicas
Ordem do design §4 (a 1ª que valer).
| id | Texto | Col. | Caso |
|---|---|---|---|
| `reason_opp_adv_cib_metal` | O METAL NÃO DOBROU: SEU JEITO TRAVOU | 36 | jeito principal travado, sem plano B |
| `reason_opp_adv_cib_jam` | O BRAÇO TRAVOU E VOCÊ NÃO BATEU | 31 | houve emperra e nenhum golpe na janela |
| `reason_opp_adv_cib_tick` | ELE NÃO CANSA. LUTA LONGA É DELE | 32 | foi até o fim do tempo |
| `reason_opp_adv_cib_gears` | O TIQUE PEGOU VOCÊ NO FIM | 25 (B3: sem o nome; os outros motivos e as dicas já só dizem "ele"/"o braço") | o resto |
| `tip_opp_adv_cib` (lista) | ELE NÃO CANSA: ESPERAR NÃO ADIANTA. QUANDO O BRAÇO TRAVA, BATA FORTE // CHAVE E CONTRAGOLPE NÃO PASSAM DO METAL. TENTE OUTRO PLANO B | 62 / 59 [RISCO: a 1ª tem 62; o urso tinha 62 e coube] |

A dica 1 ensina a tática (a lição é bater forte na janela); a 2 explica a trava sem culpar o jogador.

## 6. Desafio raro
| id | Texto | Col. |
|---|---|---|
| `secret_cib_ch` | DERRUBE-O COM O BRAÇO EMPERRADO | 31 |
| `secret_cib_ch_tip` | O GOLPE FINAL TEM QUE SER COM A LUZ VERMELHA | 44 [RISCO: 44; o do urso tem 37. Alternativa: "FINALIZE COM A LUZ VERMELHA ACESA" 33] |

## 7. Dossiê
| id | Texto |
|---|---|
| `secret_cib_rap` | O QUE FAZ: BATE NO COMPASSO E NÃO CANSA. MANIA: BATE NO PRÓPRIO COTOVELO QUANDO O BRAÇO TRAVA. |
| `secret_cib_headline` | PRENSISTA SE INSCREVE COM O BRAÇO DA USINA E A USINA NÃO RECLAMA |
| `secret_cib_witness` | "O BRAÇO É REGULAR. TEM NOTA FISCAL." - A JUÍZA, COM O REGULAMENTO NA MÃO |
| `secret_cib_clipping` | PRENSISTA ENTRA PELO TETO E PEDE DESCULPA AO TELHADO |

## 8. Prêmio (só visual e lore)
| id | Texto | Col. | Onde |
|---|---|---|---|
| `secret_cib_prize_title` | PRENSA VENCIDA | 14 | janela de prêmio |
| `secret_cib_prize_line` | NOCAUTE REGULAR. BRAÇO REGULAR. | 31 | linha da janela (a juíza) |
| `trophy_cib_name` | PARAFUSO DA PRENSA DOURADO | 26 [RISCO: o urso tem 22] |
| `trophy_cib_rare_name` | PARAFUSO DA PRENSA ASSINADO | 27 [RISCO: o urso tem 23; se não couber, "PARAFUSO ASSINADO" 17] |
| `secret_cib_trophy_rare` | TROFÉU RARO: PARAFUSO ASSINADO | 30 | aviso do raro |
| `secret_cib_menu_mark` | UM PARAFUSO NA PRATELEIRA | 25 | marco da escola |
| `press_title_cib` | QUEM TRAVOU A PRENSA | 20 | manchete |

Nota: o prêmio repete o molde do urso ("NOCAUTE REGULAR. BANCO IRREGULAR.") invertendo o fim: o braço, ao contrário do banco, estava em ordem. Quem lê a série entende a graça.

## 9. Fecho da 10d (1ª vitória da linhagem sobre a PRENSA)
| id | Texto | Col. |
|---|---|---|
| `secret_10d_close_line` | LISTA CONFERIDA. NÃO CONSTA MAIS NINGUÉM. | 41 [RISCO: 1 coluna acima do limite de razão (40); se a janela for larga, ok; senão "LISTA CONFERIDA. NÃO CONSTA MAIS NADA." 38] |

Fecha o torneio em tom de balcão, sem prometer nada: "não consta" é a frase do regulamento (do nome do torneio). Não cita mestre, dono, 10e nem "em breve".

## 10. A fala do fecho (Osmar, o mestre)
Corrigido (B4): o falante é `coach` (Osmar), não a juíza. Mesmo tom seco de `cl_torneio_secreto` ("um dos nocautes da mala, foi um urso. de verdade."): ele comenta o torneio deixando-o em aberto (sem "acabou" e sem "só", para não fechar a porta da 10e).
| id | Quando | Fala | Col. |
|---|---|---|---|
| `cl_torneio_secreto_fim` | depois da linha de fecho, 1ª vez | um urso, agora um braço.\nme pergunto quem vem. | 24 / 21 |

Dados inalterados: `trigger` `secret_10d_closed`, `repeat: once`, `priority` 9, `conditions.milestone_present: ["secret_cyborg_won"]`. Máximo do balão: 26 colunas.

## 11. Opções de nome (para o dono)
**Ciborgue:** (1) **A PRENSA** (aprovado com a arte), (2) O OPERÁRIO, (3) SEU BRAÇO. Escolha: **A PRENSA**.
**Passiva:** (1) **TIQUE E TRAVA**, (2) NÃO CANSA, (3) COTOVELO NA MÃO. Escolha: **TIQUE E TRAVA** (o par "tique" = golpe fixo, "trava" = emperra e trava de jeitos).

## 12. Para o Programador
- Ligar ao ativar: `secret_cib_*`, `opp_passive_adv_cib_*`, `fight_cib_jam`, `opp_block_cib_*`, `reason_opp_adv_cib_*`, `tip_opp_adv_cib`, `trophy_cib_*`, `press_title_cib`, `secret_10d_close_line`, fala `cl_torneio_secreto_fim`.
- Nada de relógio nem horário nos textos. Nada de calção/mestre/dono.
- Itens marcados [RISCO] estão listados com a alternativa mais curta.

## 13. Originalidade
Nomes (A PRENSA, Tique e Trava, Parafuso da Prensa, Inscrito Nº 13) são do estúdio; "prensista" e "não consta" são palavras comuns do português. Busca por nomes de jogos ou personagens conhecidos: 0.
