# P2d: textos do Aparador (Muay Thai)

Dono dos textos: Roteirista. Números, chaves de lógica e raios: Designer/Programador.
Tom: pé no chão. Fim de expediente, o seu Osmar com os aparadores gastos no braço, remendados com fita. Nada de herói, nada de dor: o pior que acontece é o orgulho (e o aparador que baixa).

Convenção: rótulos e avisos de tela em MAIÚSCULAS; **balões do Osmar em minúsculas com `\n`**, como `invite_spar` e `invite_demo`. Listas com variação escolhem por índice determinístico, nunca pelo `_rng_fala`.

## 1. Nome
| Chave | Texto |
|---|---|
| `pads_name` | APARADOR |

8 letras, cabe em qualquer botão. Não precisa de versão curta.

## 2. Convite do Osmar (todos dizem o nome)
`invite_pads` (lista, 3 variações; 2 linhas de até ~28 letras, como as dos outros convites):
1. "peguei os aparadores.\nbora bater no aparador?"
2. "o aparador tá no braço.\nvem ver se você acerta?"
3. "fecha a porta, vem.\naparador antes de ir embora?"

Botão: reaproveita `invite_go` (IR). Ícone: `icon_aparador_16`.

## 3. Instrução (uma frase só)
| Chave | Texto |
|---|---|
| `pads_tip` | CLIQUE NO APARADOR ANTES QUE ELE BAIXE. |

Fica como o Designer sugeriu: diz o verbo (clicar), o alvo (aparador) e a pressa (antes que baixe), sem jargão. 39 letras, mesma ordem de tamanho de `spar_tip_muay_thai`.

## 4. HUD durante o jogo
| Chave | Texto |
|---|---|
| `pads_count` | {n} DE {meta} |
| `pads_combo` | SEQUÊNCIA {n} |

Selos de faixa (opcionais, trocam o texto do selo quando a sequência passa de 5 e de 10; se a UI preferir só o número com cor diferente, ignora):
| Chave | Texto | Quando |
|---|---|---|
| `pads_combo_5` | NO EMBALO {n} | sequência 5 a 9 |
| `pads_combo_10` | SEM PARAR {n} | sequência 10 ou mais |

Selo das canelas (○○○): sem texto, só o desenho, como o selo CANELA da sala.

## 5. Acertos por golpe (rótulo pequeno ao lado do "+N")
| Chave | Texto | Alvo |
|---|---|---|
| `pads_hit_high` | SOCO! | alto |
| `pads_hit_mid` | COTOVELO! | meio |
| `pads_hit_chest` | JOELHADA! | peito |
| `pads_hit_low` | CANELA! | baixo |

## 6. CHUTE RODADO e ouro
| Chave | Texto | Onde |
|---|---|---|
| `pads_spin` | CHUTE RODADO! | letreiro grande (mesmo texto do `fight_spin_kick`) |
| `pads_spin_shout` (balão do Osmar) | "opa!\nme tirou do chão." | quando o Osmar quase cai; some junto com o letreiro |
| `pads_gold_label` | OURO! | rótulo pequeno, no lugar do nome do golpe (o "+N" já mostra o valor) |
| `pads_gold_shout` (balão do Osmar) | "isso!" | quando acerta o aparador de ouro |

Observação: "isso!" em minúsculas por ser balão. O Designer sugeriu "ISSO!" em maiúsculas; troquei só pela convenção, e o dono pode reverter se quiser.

## 7. Raspão e erro (cômico, sem dor)
Clicou fora com o aparador levantado: o golpe sai de raspão, o Osmar baixa o aparador e balança a cabeça. Rótulo pequeno cinza (`pads_miss`, lista de 3, índice determinístico pelo número de foras):
- "DE RASPÃO"
- "PEGOU NA FITA"
- "O APARADOR FUGIU"

Balão do Osmar (opcional, raro, a UI decide a frequência; sem texto de dor):
`pads_miss_shout` (lista):
- "quase."
- "mira primeiro, bate depois."
- "de raspão não conta."

Aparador que baixou sem ninguém acertar: **nenhum texto** (como o Designer definiu).

## 8. Tela de fim
| Chave | Texto |
|---|---|
| `pads_reward_title` | APARADOR EM DIA |
| `pads_reward_title_meta` (bateu a meta) | APARADOR LIMPO |
| `pads_reward_title_zero` (0 acertos) | O APARADOR SOBREVIVEU |
| `pads_result_line` | {n} PONTOS, {a} ACERTOS |
| `pads_warm_kept` | AQUECIDO JÁ GUARDADO |

Reaproveitados, sem chave nova: `spar_reward_attr` ("+{n} {atributo}"), `spar_warm_gain` ("AQUECIDO PARA A PRÓXIMA LUTA", quando a meta é batida e ele ainda não estava guardado), `spar_warm_none` ("SEM LUTA MARCADA", escada completa), `mini_exit` (SAIR).

Atenção, Programador: hoje **não existe** texto de "já guardado" no Choque (`janela_premio_treino.gd` só usa `spar_warm_gain` e `spar_warm_none`). A chave `pads_warm_kept` é nova; se quiser que o Choque mostre a mesma linha, usar a mesma chave com o nome `warm_kept` em vez de duplicar. Decisão de código, não de texto. Ícone: o mesmo `icon_warm_16`, cor apagada (como `spar_warm_none`).

## 9. Lista de chaves novas (para o Programador)
`pads_name`, `invite_pads` (lista), `pads_tip`, `pads_count`, `pads_combo`, `pads_combo_5`, `pads_combo_10`, `pads_hit_high`, `pads_hit_mid`, `pads_hit_chest`, `pads_hit_low`, `pads_spin`, `pads_spin_shout`, `pads_gold_label`, `pads_gold_shout`, `pads_miss` (lista), `pads_miss_shout` (lista), `pads_reward_title`, `pads_reward_title_meta`, `pads_reward_title_zero`, `pads_result_line`, `pads_warm_kept`.

Obrigatórias pelo design (§11): as 13 originais. Opcionais, que a UI pode deixar sem uso: `pads_combo_5`, `pads_combo_10`, `pads_spin_shout`, `pads_gold_label`, `pads_miss_shout`. Não toquei em `data/`.
