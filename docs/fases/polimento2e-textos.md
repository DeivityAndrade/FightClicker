# P2e: textos do Na Medida (Boxe)

Dono dos textos: Roteirista. Números, chaves de lógica e raios: Designer/Programador.
Tom: pé no chão. Depois do expediente, ringuezinho de treino, uma lâmpada só. O seu Osmar fora das cordas, o parceiro de sparring (o do Choque) se segurando para não rir. O pior que acontece é o orgulho e um ponto a menos.

Convenção (igual à P2d): rótulos e avisos de tela em MAIÚSCULAS; **balões do Osmar em minúsculas, com `\n`**; listas escolhem por **índice determinístico**, nunca pelo `_rng_fala`. Todos os textos foram contados para 640×360 com a fonte pixel: o mais longo do HUD tem 22 letras.

## 1. Nome
| Chave | Texto |
|---|---|
| `medida_name` | NA MEDIDA |

9 letras com espaço, cabe em qualquer botão e título. Sem versão curta.

## 2. Convite do Osmar (todas dizem o nome)
`invite_medida` (lista de 3; 2 linhas de até ~28 letras, como `invite_pads`). **Ordem:** índice = (número de convites de Na Medida já abertos) mod 3, determinístico, mesma regra dos outros convites:
1. "o parceiro ficou.\nbora uma troca na medida?"
2. "luva no ponto, hein.\nna medida ou nada?"
3. "fecha a porta, vem.\numa trocada na medida?"

Botão: reaproveita `invite_go` (IR). Ícone: `icon_medida_16`.

## 3. Instrução (uma frase só, na placa do centro)
| Chave | Texto |
|---|---|
| `medida_tip` | CLIQUE QUANDO O PONTEIRO ESTIVER NO VERDE. |

42 letras, a mesma ordem de tamanho de `pads_tip` (39). Diz o verbo e o alvo. O "vermelho custa 1 ponto" **não entra na frase** (uma frase só): quem erra o vermelho vê o `-1` e entende na hora, e a aula (1ª troca, verde enorme) quase não deixa errar.

## 4. HUD durante o jogo
| Chave | Texto | Observação |
|---|---|---|
| `medida_round` | TROCA {n}/{t} | `{t}` = `rounds` (3) |
| `medida_break` | RESPIRA | letreiro do intervalo |
| `medida_count` | {n} DE {meta} | igual ao `pads_count` |
| `medida_charged` | DIRETO CARREGADO | selo ao lado das 3 luvinhas; 16 letras |

As luvinhas ●●○ não têm texto.

## 5. Acertos (rótulo pequeno ao lado do "+2", na cabeça do parceiro, nunca sobre o rosto)
| Chave | Texto | Quando |
|---|---|---|
| `medida_hit_body` | NO CORPO! | verde com brecha na metade esquerda (`body_shot`) |
| `medida_hit_head` | GANCHO! | verde com brecha na metade direita (`hook`) |
| `medida_jab` | JAB | amarelo; sem exclamação (acerto pequeno), junto do "+1" pequeno |

## 6. DIRETO e contagem do Osmar
| Chave | Texto | Onde |
|---|---|---|
| `medida_direto` | DIRETO! | letreiro grande; some quando a brecha seguinte sai |
| `medida_count_osmar` | lista de 3 balões | ver abaixo |

`medida_count_osmar` **não é sorteada nem varia por partida: é uma sequência no tempo**, índice 0, 1, 2 na ordem, durante os 1,5 s da queda (cada balão substitui o anterior):
0. "um..." (a 0,00 s da queda)
1. "dois..." (a 0,50 s)
2. "tá, tá, levanta." (a 1,00 s, junto com o parceiro levantando rindo)

Balão novo apaga o anterior; todos somem quando a brecha seguinte sai. O "isso!" do Osmar no DIRETO, se a UI quiser, reaproveita `pads_gold_shout` (sem chave nova).

## 7. Erro: bloqueio e finta (D5: vermelho PERDE 1 PONTO)
O rótulo diz o que **aconteceu**; o ponto perdido aparece **à parte, como número**, igual ao "+2" mas para baixo. Assim o rótulo não repete a regra e o número é lido em 1 segundo.

| Chave | Texto | Quando |
|---|---|---|
| `medida_block` | BLOQUEOU | vermelho: rótulo cinza pequeno ao lado da cabeça do parceiro |
| `medida_penalty` | -{n} | **chave nova, só o número**: `{n}` = 1 (o valor vem do dado `medida.red_points` ou equivalente, não do texto) |
| `medida_feint` | FINTA! | na hora da piscada (aviso, sem número) |
| `medida_feinted` | CAIU NA FINTA | se clicar na piscada (vale como vermelho: **também mostra o `-1`**) |

Como mostrar o -1 (decisão de UI, mas a intenção é esta): o "-1" é um número pequeno **cinza-avermelhado**, sobe do mesmo ponto do "+2" (ao lado da cabeça do parceiro, nunca sobre o rosto), na linha **abaixo** do rótulo `BLOQUEOU` ou `CAIU NA FINTA`. Nunca verde. Nunca grande (o "grande" é só do acerto e do DIRETO). O número do HUD ("{n} DE {meta}") desce 1 no mesmo quadro, sem animação especial. **Piso em 0**: com 0 pontos o vermelho não mostra `-1` (nada a perder), só o rótulo. Fila de textos da P2d: golpe novo apaga os flutuantes do anterior.

Balão do Osmar quando erra (opcional, raro, a UI decide a frequência; sem texto de dor), `medida_block_shout` (lista de 3). **Ordem:** índice = (número de bloqueios da partida) mod 3:
1. "calma. espera abrir."
2. "o ponteiro não corre atrás de você."
3. "olha o verde, não a luva."

## 8. Tela de fim
| Chave | Texto | Quando |
|---|---|---|
| `medida_reward_title` | TROCAS EM DIA | terminou sem bater a meta |
| `medida_reward_title_meta` | PONTEIRO DOMADO | bateu a meta (retoque B1: "NA MEDIDA" já é o subtítulo, não repetir) |
| `medida_reward_title_zero` | O PARCEIRO NEM SUOU | 0 pontos (ou ficou negativo/foi cortado em 0) |
| `medida_result_line` | PONTOS {n}, CERTEIROS {v}, DIRETOS {d} | linha única, 3 números (B1: "CERTEIROS" = verdes; "NA MEDIDA" só no subtítulo) |

A linha de resultado muda a ordem do desenho do Designer ("{n} PONTOS, {v} NA MEDIDA, {d} DIRETOS") para **rótulo antes do número**: assim "DIRETOS 1" não pede plural e o Programador não precisa de regra de singular. Maior caso: "PONTOS 128, CERTEIROS 22, DIRETOS 7" = 35 letras, cabe na largura da janela (a de `pads_result_line` tem 24).

Reaproveitados, sem chave nova: `spar_reward_attr` ("+{n} {atributo}"), `spar_warm_gain` (meta batida, AQUECIDO novo), `spar_warm_none` (escada completa), `mini_exit` (SAIR), `mini_ready`, `mini_go`.

## 9. AQUECIDO JÁ GUARDADO no Choque (D8)
**Reaproveita a chave existente `pads_warm_kept`** ("AQUECIDO JÁ GUARDADO", já em `data/ui_texts.json`, linha 692). Não precisa de texto novo para Na Medida **nem** para o Choque.

O único cuidado é de **nome**: a chave tem prefixo `pads_` e agora serve três telas (Aparador, Na Medida, Choque). Recomendo ao Programador **renomear para `warm_kept`** (uma só chave, 1 linha no json, trocar a referência em `janela_premio_treino.gd`), como a P2d já sugeriu. Se não quiser mexer no Aparador agora, mantém `pads_warm_kept` e usa a mesma para o resto, sem duplicar. O texto é idêntico, só muda o nome. Ícone: `icon_warm_16` na cor apagada, igual ao `spar_warm_none`.

## 10. Lista de chaves novas (para o Programador colocar em `data/ui_texts.json`)
Obrigatórias: `medida_name`, `invite_medida` (lista de 3), `medida_tip`, `medida_round`, `medida_break`, `medida_count`, `medida_charged`, `medida_hit_body`, `medida_hit_head`, `medida_jab`, `medida_block`, `medida_penalty`, `medida_feint`, `medida_feinted`, `medida_direto`, `medida_count_osmar` (lista de 3, sequência), `medida_reward_title`, `medida_reward_title_meta`, `medida_reward_title_zero`, `medida_result_line`.

Opcional (a UI pode deixar sem uso): `medida_block_shout` (lista de 3).

Reaproveitadas: `pads_warm_kept` (ou renomeada `warm_kept`), `spar_reward_attr`, `spar_warm_gain`, `spar_warm_none`, `invite_go`, `mini_exit`, `mini_ready`, `mini_go`, `pads_gold_shout`.

Atenção ao Designer: com a D5 o texto da tela só pede que `medida_penalty` receba o valor do dado (1). Não toquei em `data/`.
