# Polimento 1, P1d: textos (Roteirista)

Fonte: `polimento1-p1d-design.md` §1, §2, §3, §5, §7.2. O Programador copia daqui. Nenhum JSON foi editado.
Formato: `name` em Caixa normal (como hoje), `description` com 1 linha e graça, `effect_text` em CAIXA ALTA.

## Medidas dos textos atuais (para a largura)
| Tipo | Maior atual | Caracteres | Meta dos novos |
|---|---|---|---|
| name de nó | "Memória muscular" / "Empresário local" | 16 | até 16 |
| description de nó | "O saco comprido já tem a marca da sua perna." | 44 | até 45 |
| effect_text de nó | "MUAY THAI: MARCA A PERNA {pct}% MAIS RÁPIDO" | 43 (típicos 35-40) | até 38 |
| name de loja/equipe | "Pêndulo afinado" / "Vizinho da casa 12" / "Grito da equipe" | 18 | até 20 |
| description de loja/equipe | "Treina de camisa social. Sabe de tudo, ajuda em nada." | 54 | até 46 |
| texto de dossiê | "PRECISA DO CINTURÃO DO VALE" | 27 | até 27 |

Placeholders: `{n}` = o `value` do efeito, sem mudança. Onde o número mostrado não é o `value` cru (perk_bonus, multiplicadores,
dinheiro), o texto vai **fixo** (sem placeholder) para não depender de conta no código. `${n}` usa o formatador de dinheiro de hoje
(se ele abrevia, sai "$2K"; está certo).

## 1. Nós novos da árvore (`data/skill_tree.json`)
| id | name | description | effect_text |
|---|---|---|---|
| `body_second_wind` | Segundo fôlego | A luva dourada rende mais. Você também. | FRENESI DURA +{n} S |
| `career_agent` | Agente de bairro | Cartão impresso e paletó emprestado. | PATROCÍNIO CHEGA {n} CINTURÃO ANTES |
| `gar_mutirao` | Dia de mutirão | Todo mundo trouxe um primo. E um isopor. | VIZINHO E TIO RENDEM x2 |
| `camp_bank` | Vaquinha da rua | O bairro fez vaquinha. Dá para a luva. | COMEÇA A CAMPANHA COM $800 |
| `gym_sparring_crew` | Fila do sparring | Cinco de luva esperando na porta. | CHEGA NA ACADEMIA COM {n} PARCEIROS |
| `box_tempo` | Pera no compasso | Soco, pera, soco. Dá para cantar. | BOXE: RITMO DA PERA VAI A x1,85 |
| `bjj_mount` | Montada firme | De cima, ele só vê o teto. | JIU-JITSU: PEGADA DO BONECO x1,9 |
| `mt_spin` | Chute giratório | Gira, chuta, e o saco gira junto. | MUAY THAI: CHUTE RODADO VAI A x16 |
| `ctr_metro_6` | Relojoeiro | O homem da loja afina o pêndulo para você. | LOJA VENDE O METRÔNOMO {n} |
| `ctr_metro_7` | Mola de aço | Mais um aperto de parafuso. Só mais um. | LOJA VENDE O METRÔNOMO {n} |
| `ctr_metro_8` | Engrenagem fina | Cada tique cabe num fio de cabelo. | LOJA VENDE O METRÔNOMO {n} |
| `cat_lantern` | Lanterna do gato | A cada noite, um envelope na porta. | CADA NOITE DA RONDA PAGA $2.000 |

Notas: `body_second_wind`/`career_agent` vão em `skill_tree.json`; `ctr_metro_*` em `center.json`; `cat_lantern` em `ronda.json`.
Em `career_agent`, "{n} CINTURÃO ANTES" fica certo com value 1; se um dia for 2, trocar por "CINTURÕES".
Os 3 do centro dizem "METRÔNOMO {n}" com `{n}` = o valor do `metronome_cap` (6, 7, 8).

## 2. Loja (dinheiro) (`data/shop.json`)
| id | name | description | effect_text |
|---|---|---|---|
| `school_gear` | Material da escolinha | Cones, coletes e uma bola murcha. Vira Legado. | +25 LEGADO NO FIM |
| `crew_click_2` | Megafone | Agora o bairro inteiro ouve o seu clique. | GRITO +0,5 S POR CLIQUE |
| `metronome_l6` | Pêndulo de aço | Não balança. Corta o ar. | (usa `shop_metronome_effect`: 1 SOCO A CADA 0,36 S) |
| `metronome_l7` | Pêndulo suíço | Importado, silencioso e caro. Muito caro. | (idem, 0,33 S) |
| `metronome_l8` | Pêndulo quântico | Está em dois tempos ao mesmo tempo. | (idem, 0,3 S) |

- "Material da escolinha" tem 21 caracteres (limite 20). Se não couber no cartão da loja, usar **"Kit da escolinha"** (16).
- Os nomes do Metrônomo 6-8 seguem o padrão "Pêndulo ___" dos níveis 1-5 (lento, firme, afinado, veloz, mestre).
- Atenção: `crew_click.appears_as` hoje é "MEGAFONE NA PRATELEIRA" (é a descrição visual do Grito). O Megafone novo é item próprio;
  quem fizer a arte pode renomear o `appears_as` do Grito para "CAIXA DE SOM NA PRATELEIRA" para não confundir (opcional, só texto).

## 3. Equipe (`data/generators.json`)
| id | name | description | effect_text |
|---|---|---|---|
| `gym_sparring` | Parceiro de sparring | Bate de volta e ainda agradece. | (usa `shop_generator_effect`: +{n}/S) |
| `crew_up_neighbor` | Vizinhos de colete | Ganharam colete. Agora se acham time. | VIZINHO RENDE x2 |
| `crew_up_uncle` | Tios de chuteira | Chuteira nova, joelho velho. Rende o dobro. | TIO RENDE x2 |
| `crew_up_students` | Turma da manhã | Chega antes do sol e sai depois do café. | ALUNOS RENDEM x2 |
| `crew_up_students_2` | Turma da noite | Vem depois do trabalho. Vem com raiva. | ALUNOS x2 (x4 COM A MANHÃ) |
| `school_class` | Aula na escolinha | Você ensina. Eles ficam. O Legado cresce. | +15 LEGADO NO FIM |

`appears_as` do Parceiro (para o Artista): "Rapaz de regata e luva de sparring, no aparelho lateral".

## 4. Textos de UI (`data/ui_texts.json`)
| chave | texto | atual / observação |
|---|---|---|
| `dossier_missing_legend_min` | `PRECISA DE {n} DE LENDA` | 23 caracteres (maior atual: 27). Não confunde com `dossier_missing_legend` ("PRECISA DA LENDA {n}", que é o nível 1-5) |
| `legacy_nodes_label` | `ÁRVORE: {n} NÓS` | atual "LEGADO: {n} NÓS" (15 e 15 caracteres, mesma largura); aprovo a proposta do Designer |

Sugestões para os rótulos da §7.1 (só se o Programador ainda não tiver chave): `school_gear_legacy` "+25 LEGADO NO FIM",
`school_class_legacy` "+15 LEGADO NO FIM", contadores "{n} COMPRADOS" e "{n} AULAS".
