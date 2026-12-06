# P2f: textos da Pegada (Jiu-jitsu)

Dono dos textos: Roteirista. Números e lógica: Designer/Programador. Não toquei em `data/`.
Tom: tatame depois da aula, EVA com emenda, uma lâmpada. O seu Osmar de joelhos, de juiz, o sparring do Choque se segurando para não rir. O pior que acontece é ficar de pernas para o alto.

Convenção (igual à P2d/P2e): rótulos e avisos em MAIÚSCULAS; **balões do Osmar em minúsculas, com `\n`**; listas escolhem por **índice determinístico**, nunca pelo `_rng_fala`. Maior texto do HUD: 22 letras. Chaves já prontas para o json (valores literais abaixo).

## 1. Nome e convite
| Chave | Texto |
|---|---|
| `pegada_name` | PEGADA |

`invite_pegada` (lista de 3; 2 linhas de até ~28 letras). **Ordem:** índice = (nº de convites de Pegada já abertos) mod 3.
1. "tatame livre.\nbora rolar um pouco?"
2. "ninguém na sala.\numa pegada antes de fechar?"
3. "o kimono ainda tá quente.\nvem rolar, vem."

Botão: `invite_go` (IR). Ícone: `icon_pegada_16`.

## 2. Instrução (placa do centro)
| Chave | Texto |
|---|---|
| `pegada_tip` | SEGURE PARA SUBIR, SOLTE PARA DESCER.\nSIGA A MANGA. |

Linha 1: 37 letras; linha 2: 13. Duas linhas curtas, no máximo. O "se a manga escapa, ele raspa" não entra: quem erra vê o RASPOU! e entende.

## 3. HUD
| Chave | Texto | Observação |
|---|---|---|
| `pegada_round` | RODADA {n}/{t} | `{t}` = `rounds` (3) |
| `pegada_break` | RESPIRA | letreiro do intervalo |
| `pegada_pos_0` | GUARDA | degrau da posição |
| `pegada_pos_1` | PASSAGEM | idem |
| `pegada_pos_2` | MONTADA | idem |

## 4. Retorno (rótulos pequenos ao lado, nunca sobre o rosto)
| Chave | Texto | Quando |
|---|---|---|
| `pegada_passed` | PASSOU! | subiu guarda para passagem |
| `pegada_mounted` | MONTOU! | subiu passagem para montada |
| `pegada_finish` | FINALIZOU! | letreiro grande, rodada sua |
| `pegada_time` | TEMPO! | rodada dele |
| `pegada_escape` | ESCAPOU! | só se a manga saiu de dentro da faixa |
| `pegada_osmar_finish` | isso! bateu. | balão do Osmar na finalização (os 3 tapinhas) |

`pegada_swept` (lista de 3, rótulo cinza curto). **Ordem:** índice = (nº da raspada na partida, contando de 0) mod 3:
0. RASPOU!
1. OPA, VIROU.
2. DE NOVO.

## 5. Tela de fim
O nome PEGADA aparece **uma vez**, como subtítulo da janela (`pegada_name`). Os títulos não o repetem.

| Chave | Texto | Quando |
|---|---|---|
| `pegada_reward_title` | TATAME EM DIA | terminou sem bater a meta |
| `pegada_reward_title_meta` | MANGA NA MÃO | venceu a melhor de 3 |
| `pegada_reward_title_zero` | ESCORREGADIO DEMAIS | 0 pontos (ou saiu sem subir) |
| `pegada_result_line` | PLACAR {v} A {d}, CHAVES {f}, RASPADAS {r} | linha única |

Rótulo antes do número, sem a palavra PEGADA e sem plural a tratar ("CHAVES 1", "RASPADAS 0"). `{v}` e `{d}` = rodadas suas e dele; `{f}` = finalizações (chaves de braço). Maior caso: "PLACAR 2 A 1, CHAVES 2, RASPADAS 20" = 35 letras (a da P2e tem 35).

Reaproveitadas, sem chave nova: `spar_reward_attr`, `spar_warm_gain`, `spar_warm_none`, **`warm_kept`** ("AQUECIDO JÁ GUARDADO", já existe no json), `invite_go`, `mini_exit`, `mini_ready`, `mini_go`.

## 6. Lista para o Programador colocar em `data/ui_texts.json`
`pegada_name`, `invite_pegada` (lista de 3), `pegada_tip` (com `\n`), `pegada_round`, `pegada_break`, `pegada_pos_0`, `pegada_pos_1`, `pegada_pos_2`, `pegada_passed`, `pegada_mounted`, `pegada_finish`, `pegada_swept` (lista de 3), `pegada_time`, `pegada_escape`, `pegada_osmar_finish`, `pegada_reward_title`, `pegada_reward_title_meta`, `pegada_reward_title_zero`, `pegada_result_line`.
