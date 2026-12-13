# Fase 10d1 (convite, arena secreta e o urso): textos (Roteirista)

Proposta para `data/ui_texts.json` e `data/dialogos.json`. **Gravados** em `data/ui_texts.json` (depois de `night_final_art_notice`, bloco `_doc_10d1`) e `data/dialogos.json` (`cl_torneio_secreto`, depois de `cl_ginasio_rua9`). Tela em MAIÚSCULAS; falas de personagem em minúsculas (como as do Osmar). Medidas: aviso ≤ 18 colunas, linha de passiva ≤ 110. A coluna "Col." é a largura máxima já com o número no lugar de `{n}`/`{d}`. Nada do Naufrágio, do ciborgue, do mestre nem do dono do torneio (nem em sinal). Nenhuma fala antiga muda.

## 1. Nomes
| id | Texto | Col. |
|---|---|---|
| `secret_tourney_name` | TORNEIO DO NÃO CONSTA | 21 |
| `secret_tourney_short` | NÃO CONSTA | 10 |
| `secret_arena_name` | HANGAR DO DIRIGÍVEL PARADO | 26 |
| `secret_arena_line` | NINGUÉM VOOU. O RINGUE FICOU. | 29 |
| `secret_arena_rules_hover` | PLACA: PROIBIDO DECOLAR DURANTE A LUTA | 38 |
| `secret_urso_name` | ARMANDO PARDO | 13 |
| `secret_urso_nick` | O DO BANCO QUEBRADO | 19 |
| `secret_urso_anon` | O INSCRITO Nº 12 | 16 |
| `secret_urso_ficha` | PROFISSÃO: URSO. PESO: NÃO CONSTA. | 33 |

Por quê: "não consta" é a frase de balcão que o regulamento usa para tudo que não pode existir; vira o nome sem explicar. A arena (escolha do dono) é **O HANGAR DO DIRIGÍVEL**, perto do templo, na serra. Lógica em 2 s: o dirigível nunca decolou, o hangar sobrou, e o maior salão da serra virou ringue (torcida em caixotes, gente sentada na gôndola). A piada é a placa: o regulamento ainda proíbe decolar durante a luta. O urso cabe em pé sob o arco; o ciborgue da 10d2 pode cair pelos buracos do teto (só para a Arte saber; nada disso aparece em texto agora). O nome em tela é **HANGAR DO DIRIGÍVEL PARADO** (o "parado" é a graça: ele nunca saiu do chão). "Pardo" é o sobrenome e a espécie ao mesmo tempo. A ficha (`secret_urso_ficha`) é a frase que fica na cabeça.

## 2. O convite no templo
**Objeto:** um **envelope amarelado enfiado na alça da mala do Osmar** (a mala já existe no templo, `temple_obj_suitcase_hover`: "TRÊS PAÍSES: DOIS NOCAUTES E UMA ESCADA"). Não cria objeto novo no cenário: aparece preso na mala. É a "coisa minha" do Osmar (ver origem, §3).

| id | Texto | Col. | Onde |
|---|---|---|---|
| `secret_invite_hover` | ENVELOPE NA MALA. SELO DE 30 ANOS | 33 | hover do envelope |
| `secret_invite_title` | CONVITE: TORNEIO DO NÃO CONSTA | 30 | título do cartão (padrão `league_world_invite_title`) |
| `secret_invite_line` | A VAGA DO OSMAR AINDA VALE. LUTA NO HANGAR, DIA {n} | 51 | linha do cartão; `{n}` = dia da luta no calendário |
| `secret_next` | PRÓXIMA LUTA SECRETA: {d} DIAS | 30 | calendário (padrão `league_world_next`); 1 dia reaproveita `hud_fight_date_one` |

**Texto do papel** (ao abrir o envelope, 6 linhas, até 30 colunas, em ordem):
| id | Texto | Col. |
|---|---|---|
| `secret_invite_p1` | INSCRIÇÃO Nº 3, EM NOME DE: | 27 |
| `secret_invite_p2` | OSMAR (TRANSFERÍVEL) | 20 |
| `secret_invite_p3` | LOCAL: HANGAR DO DIRIGÍVEL | 26 |
| `secret_invite_p4` | DATA: DIA {n} | 13 |
| `secret_invite_p5` | TRAGA LUVAS E DOCUMENTO. | 24 |
| `secret_invite_p6` | OBS: O TORNEIO NÃO CONSTA. | 26 |

A **data** está em três lugares com o mesmo `{n}`: linha do cartão, linha 4 do papel e o calendário. O papel é assinado por ninguém (sem "secretaria", sem dono).

## 3. A fala do Osmar (pulável, 1 balão, ≤ 15 s)
| id | Quando | Fala | Col. |
|---|---|---|---|
| `cl_torneio_secreto` | 1ª vez que o envelope aparece no templo | um dos nocautes da mala,\nfoi um urso. de verdade. | 24 / 24 |

- Falante `coach`, balão preso ao personagem, sem cena. Sugestão de dados: `trigger` novo `secret_invite_seen`, `repeat: once`, `priority` 9, `conditions.milestone_present: ["secret_invite_seen"]` (mesmo desenho de `cl_ginasio_rua9`; o Programador dispara o gatilho e grava o marco quando o envelope aparecer).
- **Falas antigas que ela confirma (nenhuma foi tocada):**
  - `cl_primeira_derrota`: "todo mundo cai primeiro. / eu caí em três países."
  - `temple_obj_suitcase_hover`: "TRÊS PAÍSES: DOIS NOCAUTES E UMA ESCADA" (a mala já tinha os nocautes; agora um deles ganha nome)
  - `cl_primeiro_templo_3`: "se achar coisa minha por aí, / finge que não viu." (o envelope é a "coisa dele")
- Ela **não** diz o 2º nocaute: assim a 10d2 pode fechar a conta sem que a 10d1 anuncie nada.

## 4. O urso: passiva PATA E PELO
Convenção de ids da 10c1 (`opp_passive_adv_<x>_*`, `reason_opp_adv_<x>`, `tip_opp_adv_<x>`), com `<x>` = `urso`.

| id | Texto | Col. |
|---|---|---|
| `opp_passive_adv_urso_name` | PATA E PELO | 11 |
| `opp_passive_adv_urso_line` | DE 4 ELE SE GUARDA. EM PÉ, AVISA E BATE A PATADA. O PELO GROSSO SEGURA MÃO RÁPIDA E CANELA | 90 |
| `opp_passive_adv_urso_jeito` | MÃO RÁPIDA E CANELA | 19 |
| `opp_urso_fight_line` | EM PÉ: A PATADA VEM. QUANDO DESCE, BATA | 40 |

**Avisos curtos na luta** (letreiro grande, ≤ 18 colunas):
| id | Texto | Col. | Quando |
|---|---|---|---|
| `fight_urso_guard` | GUARDA BAIXA | 12 | de 4 patas (opcional, só se a UI quiser rótulo fixo) |
| `fight_urso_stand` | EM PÉ! | 6 | levantou: aviso, ≥ 0,8 s antes da patada |
| `fight_urso_paw` | PATADA! | 7 | o golpe pesado |
| `fight_urso_claw` | ARRANHÃO! | 9 | o golpe rápido e leve |

**Razões de derrota** (≤ 40) e **dicas** (lista de 2, como `tip_opp_adv_borracha`):
| id | Texto | Col. | Caso |
|---|---|---|---|
| `reason_opp_adv_urso_paw` | A PATADA PEGOU: ELE AVISOU EM PÉ | 32 | caiu na patada |
| `reason_opp_adv_urso_fur` | O PELO GROSSO SEGUROU O GOLPE LEVE | 34 | bateu leve (Mão rápida/Canela) e o pelo segurou |
| `reason_opp_adv_urso_down` | ELE DESCEU E VOCÊ NÃO BATEU | 27 | não puniu a janela depois da patada |
| `reason_opp_adv_urso_claws` | OS ARRANHÕES SOMARAM MAIS QUE A PATADA | 39 | morreu de arranhão |
| `tip_opp_adv_urso` (lista) | EM PÉ, ELE AVISA: AGUENTE OU ESQUIVE. BATA FORTE QUANDO DESCER // MÃO RÁPIDA E CANELA NÃO PASSAM DO PELO. TENTE OUTRO PLANO B | 62 / 59 | dica |

A dica 1 reforça a lição da tática (a patada sempre avisa, sem finta); a 2 explica a trava sem culpar o jogador.

## 5. Letreiro de entrada e vinheta
| id | Texto | Col. | Quando |
|---|---|---|---|
| `secret_urso_entrance_anon` | O INSCRITO Nº 12 / PROFISSÃO: URSO | 16 / 15 | 1ª vez, antes de o nome ser conhecido |
| `secret_urso_entrance` | ARMANDO PARDO / PEGA O BANCO E SENTA | 13 / 22 | depois |
| `secret_urso_bench_line` | BANCO DANIFICADO. ANOTADO. | 26 | o juiz, quando o banco quebra (vinheta; só na 1ª vez completa) |

Sem fala do urso (a voz é o ruído grave do `linguagem.md`). A piada é o juiz anotar.

## 6. Dossiê
| id | Texto |
|---|---|
| `secret_urso_rap` | O QUE FAZ: ANDA DE QUATRO E SÓ LEVANTA PARA BATER. MANIA: ASSINA A FICHA SEM BORRAR. |
| `secret_urso_headline` | URSO SE INSCREVE E PASSA NA CONFERÊNCIA DE FICHA |
| `secret_urso_witness` | "ASSINOU MELHOR QUE EU. CONFERI DUAS VEZES." - O JUIZ, COM O REGULAMENTO NA MÃO |
| `secret_urso_clipping` | URSO SENTA NO BANCO E LEVA O BANCO JUNTO |

## 7. Prêmio (só visual e lore)
| id | Texto | Col. | Onde |
|---|---|---|---|
| `secret_urso_prize_title` | URSO VENCIDO | 12 | janela de prêmio |
| `secret_urso_prize_line` | NOCAUTE REGULAR. BANCO IRREGULAR. | 33 | linha da janela (o juiz da vez) |
| `trophy_urso_name` | PERNA DE BANCO DOURADA | 22 | troféu |
| `trophy_urso_rare_name` | PERNA DE BANCO ASSINADA | 23 | troféu raro (se o Designer quiser o desafio raro) |
| `secret_urso_trophy_rare` | TROFÉU RARO: PERNA DE BANCO ASSINADA | 36 | aviso do raro |
| `secret_urso_menu_mark` | UMA PERNA DE BANCO NA PRATELEIRA | 32 | marco da escola |
| `press_title_urso` | QUEM DERRUBOU O ARMANDO PARDO | 29 | manchete |
| `secret_urso_ch` | SEM PATADA E COM 90% DE VIDA | 28 | desafio raro: vencer sem nenhuma patada acertar e terminar com ≥ 90% da vida (padrão `world_ch_final`) |
| `secret_urso_ch_tip` | ESQUIVE TODA PATADA. ELE SEMPRE AVISA | 37 | dica do desafio raro |

Visual do urso aprovado (v2): **sem calção**; só o brinco amarelo de inscrito na orelha e uma fita velha no punho. Nenhum texto menciona calção.

## 8. O urso treinando no templo (E9)
| id | Texto | Col. |
|---|---|---|
| `temple_obj_urso_hover` | ARMANDO TREINA NO CANTO. NINGUÉM PEDIU. | 39 |

Só visual, hover igual aos outros objetos do templo (`temple_obj_*_hover`). Aparece depois da 1ª vitória; não pega clique que atrapalhe o saco.

## 9. Opções de nome (para o dono)
**Urso:** (1) **ARMANDO PARDO**, (2) SEU CLEMENTE, (3) NORBERTO. Escolha: **ARMANDO PARDO**. "Baltazar" foi descartado: já existe um "Alojamento do Baltazar" em `data/temple.json`.
**Torneio:** (1) **TORNEIO DO NÃO CONSTA**, (2) A COPA DO FUNDO, (3) O ABERTO DA QUARTA SEM SOL. Escolha: **TORNEIO DO NÃO CONSTA** (serve também às lutas da 10e sem rótulo novo; "A COPA DO FUNDO" perdeu o sentido sem a cisterna).

**Hangar (nome em tela):** (1) **HANGAR DO DIRIGÍVEL PARADO**, (2) HANGAR DO BALÃO GRANDE, (3) HANGAR DA SERRA ALTA. Escolha: **HANGAR DO DIRIGÍVEL PARADO**. O nome curto em lugares apertados é "O HANGAR".

## 10. Para o Programador
- Ligar ao ativar: `secret_*`, `opp_passive_adv_urso_*`, `fight_urso_*`, `reason_opp_adv_urso_*`, `tip_opp_adv_urso`, `secret_invite_*`, `temple_obj_urso_hover`, troféus e marcos. Gatilho/marco `secret_invite_seen` para a fala `cl_torneio_secreto`.
- Linha da passiva tem 90 colunas (limite 110): cabe nos padrões do LENÇOL e do Canela. Se o Designer mudar o tempo do aviso, escrever o número no texto só se vier dos dados.
- Nada de relógio nem horário nos textos.

## 11. Originalidade
Nomes (Armando Pardo, Torneio do Não Consta, Hangar do Dirigível Parado, Pata e Pelo) são do estúdio; "não consta" e "patada" são expressões comuns do português. Busca por nomes de jogos ou personagens conhecidos nos textos: 0.
