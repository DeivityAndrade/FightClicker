# Fase 10f1 (DOJO NO FIM DA REALIDADE): textos (Roteirista)

Já aplicados em `data/ui_texts.json` (fim do arquivo, após `world_city_card`) e `data/dialogos.json` (falas do Osmar). Tom: a chegada ao fim da realidade é calma e um pouco poética; humor só no detalhe (a realidade finge que não viu). Osmar em minúsculas. Busca nos textos novos por: nome do 1º lutador, bala, tiro, "primeiro", "mestre", alma, brasa, sombra, eco, feixe, verde = 0 (as ids `cl_primeiro_*` seguem o padrão do jogo e não aparecem na tela).

## 1. Local e MUDAR
| id | Texto |
|---|---|
| `dojo_name` | Dojo no Fim da Realidade |
| `dojo_short_name` | DOJO |
| `dojo_ambience` | Uma sala de madeira em pé numa página em branco. O resto do mundo ficou no esboço. |
| `dojo_move_description` | Passa da serra para o papel. Mais treino, O Compasso e nenhuma luta. |
| `move_title_dojo` | DOJO NO FIM DA REALIDADE |
| `move_effect_dojo` | TREINO x{mult} / O COMPASSO |
| `move_no_fights_dojo` | SEM LUTA. SÓ A PÁGINA EM BRANCO |
| `move_arrived_dojo` | O CHÃO É PAPEL. PISE LEVE. |
| `hud_next_move_dojo` | ATRAVESSE PARA O DOJO |

## 2. O COMPASSO e os reforços
Os ids de texto abaixo são novos (o `dojo.json` ainda não existe): o Programador aponta `name`/`short_name`/`description` do gerador e de cada reforço para eles. `appears_as` é de arte e fica como está no design. `effect_text` dos 4 reforços = `compass_up_effect`.
| id | Texto |
|---|---|
| `dojo_compass_name` | O Compasso |
| `dojo_compass_short_name` | COMPASSO |
| `dojo_compass_description` | Anda na agulha e traça a roda. Você só pisa dentro. |
| `compass_up_1_name` / `_description` | Grafite novo / Ponta nova, traço firme. Roda sem precisar apagar. |
| `compass_up_2_name` / `_description` | Ponta afiada / Fura o papel só um pouquinho. A realidade finge que não viu. |
| `compass_up_3_name` / `_description` | Haste de extensão / A roda cresce até a borda da folha. E passa. |
| `compass_up_4_name` / `_description` | Estojo de veludo / Compasso guardado com estojo se sente importante. |
| `compass_up_effect` | COMPASSO RENDE x2 |

## 3. Sinal do último desafio
| id | Texto | Letras |
|---|---|---|
| `dojo_sign_hover` | ALGUÉM TREINA AQUI. A LASCA É RECENTE. | 38 (limite 44) |

Sem nome, sem gênero, sem coisa da escola, sem pista de quem: só o gasto na palha e a lasca nova no poste.

## 4. Volta da vitória
| id | Texto | Quando |
|---|---|---|
| `dojo_lap_title` | VOLTA DA VITÓRIA | título do bloco |
| `dojo_lap_line` | +{n} DE LEGADO / +{r} POR MIN | linha normal |
| `dojo_lap_hint` | O GROSSO JÁ VEIO. PASSAR O POSTO LEVA {n}. SEM PRESSA | aos 10 min |
| `dojo_lap_done` | VOLTA COMPLETA | aos 40 min |
| `dojo_lap_help` | NO DOJO O LEGADO CRESCE SOZINHO. O GANHO CAI PELA METADE A CADA 5 MIN. PASSE O POSTO QUANDO QUISER. | hover |
| `dojo_lap_end_line` | VOLTA DA VITÓRIA: +{n} | tela de fim |

## 5. Osmar (`data/dialogos.json`)
Gatilhos novos em `triggers`: `dojo_arrival` (prioridade 6, adiável, `campaign_cap` 1) e `dojo_arrival_more` (prioridade 6, adiável), no molde do templo. O marco `dojo_arrival` já está no design (§2.2); o Programador dispara os dois gatilhos na chegada (o `_more` para os balões 2 e 3). 3 balões, pulável, bem abaixo de 15 s.
| id | Texto | Quando |
|---|---|---|
| `cl_primeiro_dojo` | minhas histórias / acabavam na porta daqui. | 1ª chegada da linhagem (fecha o Arco 5) |
| `cl_primeiro_dojo_2` | daqui pra frente / eu também nunca vi. | idem |
| `cl_primeiro_dojo_3` | vai. eu fico olhando / e segurando a porta. | idem |
| `dojo_volta_1` | o papel ainda tá em branco. / bom sinal. | voltas (grupo `dojo_volta`, `repeat: rest`) |
| `dojo_volta_2` | pisa leve. a sala é de / madeira, o chão é folha. | idem |
| `dojo_volta_3` | voltou. guardei o seu / lugar no desenho. | idem |

## 6. Notas
- Nada sobre quem treina ali na fala do Osmar: isso é só do sinal, e o sinal não diz quem.
- A dica da volta ("SEM PRESSA") deixa claro que passar o posto rende mais depois de ~10 min, sem obrigar.
- `secret_dojo_unlocked` (10e2) segue como está.
