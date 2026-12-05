# P2c: textos da Demonstração na praça

Dono dos textos: Roteirista. Números e chaves de lógica: Designer/Programador.
Tom: pé no chão. A escola está quebrando tábua na calçada pra chamar aluno; ninguém ali é herói. A pilha absurda é da Fase 10.

Convenção seguida: rótulos e avisos de tela em MAIÚSCULAS; **balões do Osmar em minúsculas com `\n`**, como os convites de hoje (`invite_spar`, `invite_flyers`). Se o dono quiser tudo em maiúsculas, é só trocar.

## 1. Nome e ícone
| Chave | Texto |
|---|---|
| `demo_name` | DEMONSTRAÇÃO |
| `demo_icon` (sugestão, sem arte nova) | tábua partida em duas, com um traço de impacto. Alternativa: mão aberta em cima de uma pilha de tábuas |

Cabe em botão (13 letras, mesmo tamanho de PANFLETAGEM). Se apertar, `demo_name_short`: "DEMO".

## 2. Convite do Osmar (sorteado; todos dizem o nome)
`invite_demo` (lista, 3 variações):
1. "demonstração na praça.\nvamos quebrar tábua?"
2. "a escola precisa de cara nova.\ndemonstração na praça. bora?"
3. "trouxe as tábuas.\ndemonstração na calçada. vem?"

Botão: reaproveita `invite_go` (IR).

## 3. Instrução (uma frase só)
`demo_tip`: "SEGURE PARA CARREGAR. SOLTE NA FAIXA."

Alternativa, se "faixa" confundir: "SEGURE PARA CARREGAR. SOLTE NO VERDE." (depende da cor do ponto; Designer/UI decidem).

Rótulos de apoio da tela (opcionais, 1 palavra):
- `demo_hold`: "CARREGANDO"
- `demo_ready`: reaproveita `mini_ready` (PREPARAR) e `mini_go` (VAI!).

## 4. Acertos por material
Ao quebrar:
| Chave | Texto |
|---|---|
| `demo_hit_plank` | TÁBUA! |
| `demo_hit_tile` | TELHA! |
| `demo_hit_brick` | TIJOLO! |

Fala do público (aleatória, 1 por acerto, `demo_cheer_plank` / `demo_cheer_tile` / `demo_cheer_brick`, listas):
- Tábua: "OLHA, QUEBROU!", "ESSA ERA DE PINHO", "FÁCIL, EU FAZIA", "ELE NEM PISCOU"
- Telha: "ESSA É TELHA DE VERDADE", "O DONO DA OBRA NÃO VAI GOSTAR", "DUVIDO QUE QUEBRA OUTRA", "AGORA SIM!"
- Tijolo: "TIJOLO?! SÉRIO?!", "NÃO FAZ ISSO EM CASA", "A CALÇADA TREMEU", "QUERO MATRICULAR MEU FILHO"

Subida de material (`demo_next_tile`, `demo_next_brick`, faixa curta entre pilhas):
- "AGORA, TELHA."
- "AGORA, TIJOLO."

## 5. Erros (cômicos, sem dor, sem sangue)
Solto cedo (força fraca): `demo_miss_early` (lista)
- "SÓ FEZ COCEGA NA TÁBUA"
- "A TÁBUA NEM SE MEXEU"
- "BATEU E FICOU PARADO"

Solto tarde (passou do ponto): `demo_miss_late` (lista)
- "BATEU NO AR"
- "A TÁBUA ESCAPOU"
- "ERROU A TÁBUA E ACERTOU O VENTO"

Erro no tijolo (o único que "pesa" um pouco): `demo_miss_brick`
- "O TIJOLO GANHOU DESSA"

Reação do público (`demo_boo`, lista, 1 por erro): "UUUH...", "TEM ALGUÉM FILMANDO?", "VAI, DE NOVO!", "FOI QUASE".
Nada de "AI", mão machucada ou queda. O pior que acontece é o orgulho.

## 6. Tela de fim
| Chave | Texto |
|---|---|
| `demo_reward_title` | PRAÇA CUMPRIDA |
| `demo_count` | {n} DE {goal} (reaproveita o formato de `flyers_count`) |
| `demo_result_line` | {n} QUEBRADOS |
| `demo_reward_fame` | +{n} FAMA |
| `demo_reward_note` (1 linha, sorteável) | "VIRAM A ESCOLA. ALGUNS ANOTARAM O TELEFONE." |

Botão: `mini_exit` (SAIR), já existe.

Variação por resultado (opcional, trocando só o título):
- `demo_reward_title_zero` (nenhuma quebrada): "A PRAÇA ESTAVA VAZIA"; nota: "AO MENOS A TÁBUA SOBREVIVEU."
- `demo_reward_title_brick` (chegou ao tijolo): "A PRAÇA INTEIRA OLHOU"

## 7. Pista do vulto (campanha 2+)
Aparece uma vez na vida do save, na 1ª Demonstração jogada com o recorte do jornal já visível. Grava `black_cat_rumor_heard` (mesmo marco de hoje).

Fala do Osmar (reaproveita a estrutura de `black_cat_rumor`, com chave nova `black_cat_rumor_demo`), versão final, 4 linhas de até 14 letras para caber no balão estreito (~94 px):
"tem alguém\nlá no fundo...\nnão vi chegar.\nnem sair."
(A versão anterior, "aquele de capuz ali no fundo...", apontava demais: dizia "capuz". A pausa das reticências fica depois de "fundo", e o ponto final separa "não vi chegar." de "nem sair." como dois golpes secos.)

Nota: a legenda sobre o público (`black_cat_crowd_tag`, antes "NO FUNDO, UM VULTO DE CAPUZ", depois "UM VULTO NO FUNDO") SAIU da tela. Motivo: a fala do Osmar já é a dica; a legenda repetia a informação e entregava o vulto antes de o jogador ligar os pontos com o recorte. A chave pode ficar sem uso ou ser removida pelo Programador.

Não diz nome, não diz que é o Gato Preto, não olha pra ele. Quem liga os pontos é o jogador, com o recorte do jornal.

## 8. Onde cada texto da Panfletagem morre ou é reaproveitado
| Chave atual | Destino |
|---|---|
| `flyers_name` | MORRE (vira `demo_name`) |
| `invite_flyers` | MORRE (vira `invite_demo`) |
| `invite_go`, `mini_exit`, `mini_ready`, `mini_go`, `mini_back`, `mini_time` | REAPROVEITADOS |
| `flyers_tip` | MORRE (vira `demo_tip`) |
| `flyers_accepted`, `flyers_refused` | MORREM (viram acertos e erros) |
| `flyers_count` | REAPROVEITADO como formato em `demo_count` ("{n} DE {goal}"); chave antiga morre |
| `flyers_reward_title` | MORRE (vira `demo_reward_title`) |
| `flyers_reward_fame` | MORRE em chave, MESMO texto em `demo_reward_fame` |
| `flyers_ignored`, `flyers_took` (falas dos passantes) | MORREM; o público agora reage com `demo_cheer_*` e `demo_boo` |
| `black_cat_rumor` (fala do Osmar na rua de noite) | MORRE na Panfletagem; vira `black_cat_rumor_demo` (a praça é de dia) |
| `black_cat_clipping`, `black_cat_clipping_1` a `_6`, resto do Gato Preto | NÃO MEXE (só o ponto de entrada da pista muda) |

Observação para o Programador: em `data/minigames.json`, o bloco `rumor` tem `where: "flyers_intro"`; passa a apontar para a abertura da Demonstração com `text_key: "black_cat_rumor_demo"`. O marco `black_cat_rumor_heard` não muda de nome, para o save antigo passar sem perda.
