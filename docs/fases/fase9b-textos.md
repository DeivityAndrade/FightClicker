# 9b: textos da liga mundial e do Bento

Dono dos textos: Roteirista. Números e lógica: Designer/Programador. Não toquei em `data/`.
Tom: pé no chão, humor seco. O mundo inteiro olha, mas quem está no ringue é um senhor com ofício.

Convenções (iguais às fases anteriores):
- Rótulos e dicas da interface em MAIÚSCULAS. Falas em minúsculas, com `\n`, **até 26 letras por linha**, só caracteres que a fonte já usa (ã, ç, é, ê, á, í, ó, º, hífen em JIU-JITSU; **nenhum "à"**).
- Falas dos 3 mundiais em frase normal (como os nacionais); Bento, Osmar, James e Hermes em minúsculas (como o mentor).
- Homenagem ao Rocky só por contexto (cais, banquinho, placa, ovo no copo). Conferi a tabela §1.1 do conceito: nenhum nome, frase ou apelido do filme.
- Os nomes aprovados não mudam: Cássio Trinco, Bartolomeu Eixo, Marisol Maré, Bento Arrimo, Seu Hermes, ESTÁDIO DAS MIL BANDEIRAS, MUNDOVISÃO, DIAS SEM CAIR.

## 1. Lutadores (campos de texto do `league_world.json`)
Contagem das linhas entre parênteses.

| Campo | Cássio Trinco (`opp_mun_1`) |
|---|---|
| `description` | O Cadeado. Tranca o boxe: traga outra chave. |
| `entry` | Solta a mão.\nVamos ver quem abre. (12 / 18) |
| `wins_line` | Trancado.\nA chave fica comigo. (9 / 20) |
| `loses_line` | Abriu. Quem te deu\na chave? (18 / 8) |

| Campo | Bartolomeu Eixo (`opp_mun_2`) |
|---|---|
| `description` | O Pião. Gira tanto que a chave erra o braço. |
| `entry` | Qual é a frente?\nBoa pergunta. (16 / 13) |
| `wins_line` | Rodou, rodou\ne você caiu. (12 / 12) |
| `loses_line` | Parei.\nQue tontura. (6 / 11) |

| Campo | Marisol Maré (`opp_mun_3`) |
|---|---|
| `description` | A Maré. Quando a canela chega, ela já saiu. |
| `entry` | Chega perto.\nEu volto. (12 / 8) |
| `wins_line` | A maré sempre\nvolta. (14 / 6) |
| `loses_line` | Baixou. Amanhã\nsobe de novo. (14 / 13) |

| Campo | Bento Arrimo (`opp_mun_champ`) |
|---|---|
| `description` | O Poste do Cais. Há 41 anos sem cair. |
| `entry` | trouxe banquinho.\nvai precisar. (17 / 13) |
| `entry_again` | de novo vocês?\ntrouxe o banquinho. (14 / 20) |
| `wins_line` | segunda eu pego\nno cais. boa luta. (15 / 16) |
| `loses_line` | olha só. o chão\né duro mesmo. (15 / 12) |

Mudanças em relação ao rascunho do JSON: as quatro `description` dos três mundiais passam a dizer qual arte fecham (a prévia fica honesta); as falas dos três ganham quebra de linha; o Pião agora cai com "e você caiu" (piada de troca). As do Bento ficam como estavam: já estão boas e curtas.

## 2. Passivas (nome, linha, jeito)
| Chave | Texto |
|---|---|
| `opp_passive_adv_padlock_name` | CADEADO |
| `opp_passive_adv_padlock_line` | TRANCA O BOXE: O K.O. DE MÃO RÁPIDA E DE CONTRAGOLPE QUASE NÃO SAI |
| `opp_passive_adv_padlock_jeito` | BOXE |
| `opp_passive_adv_spin_name` | PIÃO |
| `opp_passive_adv_spin_line` | GIRA SEM PARAR: A FINALIZAÇÃO E O POR CIMA QUASE NÃO PEGAM |
| `opp_passive_adv_spin_jeito` | JIU-JITSU |
| `opp_passive_adv_tide_name` | MARÉ |
| `opp_passive_adv_tide_line` | VAI E VOLTA: A CANELA E O CLINCH QUASE NÃO PEGAM |
| `opp_passive_adv_tide_jeito` | MUAY THAI |
| `opp_passive_adv_legend_read_name` | 41 ANOS SEM CAIR |
| `opp_passive_adv_legend_read_line` | AGUENTA DOIS ROUNDS E JÁ SABE O SEU JEITO |
| `opp_passive_adv_legend_read_jeito` | O SEU JEITO |
| `opp_passive_adv_legend_read_hits_text` | ELE LÊ O SEU {JEITO}. GUARDA FECHADA ATÉ O 3º ROUND |

## 3. Motivo e dica de derrota (`reason_opp_<id>` / `tip_opp_<id>`)
| Chave | Texto |
|---|---|
| `reason_opp_adv_padlock` | O CADEADO TRANCOU O BOXE: O K.O. NÃO SAIU |
| `tip_opp_adv_padlock` | ["O BOXE ESTÁ TRANCADO. ENSINE UMA 2ª ARTE PARA O PLANO B", "FINALIZAÇÃO E CANELA ABREM O CADEADO"] |
| `reason_opp_adv_spin` | O PIÃO GIROU E VOCÊ SAIU DA CHAVE: NÃO PEGOU |
| `tip_opp_adv_spin` | ["O JIU-JITSU ESTÁ TRANCADO. TENTE MÃO RÁPIDA OU CANELA NO PLANO B", "BOXE E MUAY THAI NÃO PRECISAM DE CHAVE"] |
| `reason_opp_adv_tide` | A MARÉ VOLTOU ANTES DA CANELA CHEGAR |
| `tip_opp_adv_tide` | ["O MUAY THAI ESTÁ TRANCADO. TENTE MÃO RÁPIDA OU FINALIZAÇÃO NO PLANO B", "BOXE E JIU-JITSU NÃO DEPENDEM DE MARÉ"] |
| `reason_opp_adv_legend_read` | O POSTE LEU O SEU JEITO E NÃO CAIU |
| `tip_opp_adv_legend_read` | ["ELE SÓ LEU A SUA 1ª ARTE. O PLANO B ELE NÃO CONHECE", "AGUENTE OS DOIS PRIMEIROS ROUNDS SEM SE DESGASTAR"] |

## 4. Liga, arena e HUD
| Chave | Texto |
|---|---|
| `league_world_name` | LIGA MUNDIAL |
| `league_world_next` | PRÓXIMA LUTA MUNDIAL: {d} DIAS |
| `league_world_invite_title` | CONVITE: LIGA MUNDIAL |
| `league_world_invite_line` | O CAMPEÃO NACIONAL CAIU. O MUNDO QUER VER A RAÍZES |
| `arena_mundial_name` | ESTÁDIO DAS MIL BANDEIRAS |
| `screen_world_name` | MUNDOVISÃO |

`league_world_name` e `screen_world_name` não estavam na lista do §13; incluí porque a liga nacional tem o par e o telão precisa de rótulo. Se não forem usados, o Programador ignora.

## 5. Cinturão mundial
| Chave | Texto |
|---|---|
| `belt_world_title` | CINTURÃO MUNDIAL |
| `belt_world_line` | O POSTE CAIU. O MUNDO CONHECE A RAÍZES |
| `belt_world_unlock` | VOCÊ ESTÁ NO TOPO DA LIGA |
| `belt_world_soon` | A PAREDE DA ACADEMIA GANHOU UM PREGO NOVO |
| `belt_world_lost` | O POSTE FICA COM O CINTURÃO MUNDIAL. VOLTE MAIS FORTE |
| `belt_world_label` | CINTURÃO MUNDIAL |
| `belt_world_again` | O POSTE CAIU DE NOVO. DESTA VEZ, PELA MÃO DO SEU DISCÍPULO |

## 6. Placa
| Chave | Texto |
|---|---|
| `legend_sign_text` | ESTÁ HÁ {N} DIAS SEM CAIR |
| `legend_sign_one` | ESTÁ HÁ 1 DIA SEM CAIR |
| `legend_sign_zero` | 0 DIAS SEM CAIR |

`legend_sign_one` é nova: com a conta de §5 do design, a placa pode mostrar 1 depois de uma queda, e "1 DIAS" estragaria a piada. O Programador usa a chave quando N = 1.

## 7. Falas do Osmar, do James e do Hermes (balões pulláveis)
| Chave | Quem | Quando | Texto |
|---|---|---|---|
| `cl_liga_mundial` | Osmar | chegada da liga mundial (1 vez) | "lá no fim tem um\nvelho que eu conheço." (16 / 21) |
| `lg_osmar_previa` | Osmar | 1ª prévia do Bento (`world_champ_seen`) | "esse é o poste.\neu não menti, viu?" (15 / 18) |
| `lg_osmar_vitoria` | Osmar | 1ª vitória sobre ele (`world_belt_first`) | "trinta anos esperando\nalguém derrubar ele." (21 / 20) |
| `lg_james_previa` | James | prévia, 1 vez, só com respeito | "o poste? olha os pés\ndele, não as mãos." (20 / 18) |
| `lg_hermes` | Seu Hermes | balão de canto na derrota dele | "levanta, menino.\nsegunda tem turno." (16 / 18) |

Contagens com espaços e pontuação: a maior linha tem 21, então nenhuma passa de 26. (As contagens do §1 seguem o mesmo critério.)

## 8. Resumo para o Programador
- **Chaves novas de `ui_texts.json`:** 13 (passivas) + 8 (motivo/dica) + 6 (liga/arena/telão) + 7 (cinturão) + 3 (placa) = 37. Mais as 4 `description`, 4 `entry`, 4 `wins_line`, 4 `loses_line` e `entry_again` do `league_world.json`.
- **Chaves novas de `dialogos.json`:** `cl_liga_mundial`, `lg_osmar_previa`, `lg_osmar_vitoria`, `lg_james_previa`, `lg_hermes`.
- Nada de "à", nada de nome ou frase do filme. Os campos do §1 trocam o rascunho do JSON; os de §2 a §6 vão para `ui_texts.json`; os do §7 para `dialogos.json`.
