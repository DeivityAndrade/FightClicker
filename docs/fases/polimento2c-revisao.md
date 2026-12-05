# Polimento 2c: revisão do Diretor (Demonstração na praça)

Diretor de Jogo, 2026-12-05. Branch `polimento-2c` (worktree `fase-8b`).
Lidos: `polimento2-escopo.md` (regras gerais e P2c), `polimento2c-design.md` (com as decisões do dono e a revisão pós-QA),
`polimento2c-textos.md`, `polimento2c-qa.md`, as correções B1–B7 e as capturas `f7a2_demo_vulto`, `_acerto`, `_premio`, `_primeira`
e `docs/arte/mockups/polimento2c_arvore.png`.

## Veredito
**Aprovado, com 1 ajuste visual antes de mostrar ao dono: o vulto.**
O minigame cumpre a visão: dá para entender em 2 segundos, o erro é cômico e não pune, a pilha que cresce de tábua para tijolo
dá vontade de continuar, e a Panfletagem saiu sem deixar sobra na tela. Números, save, foto e teto estão fechados.
Falta só o vulto, que hoje está **óbvio demais**. É um ajuste pequeno, sem mexer em número.

## O que ficou bom
- **O verbo se lê sozinho.** Barra alta no centro, uma única faixa verde, frase curta. Na 1ª tábua a faixa grande funciona como aula, sem tutorial.
- **O erro é piada, não castigo.** Só custa 1,2 s e a mesma pilha volta. Isso está de acordo com a regra "nada anti-incremental".
- **O juice do acerto.** "TÁBUA!" grande, tábua partida, fala do público ("OLHA, QUEBROU!"). O clique tem impacto.
- **Praça de dia.** Tem identidade própria (faixa "RAÍZES FIGHT CLUB / AULA GRÁTIS", banco, postes) e é pé no chão, como a fase pede.
- **Árvore refeita.** Muito melhor que a antiga, que parecia um pirulito: copa cheia em tufos, tronco com textura e raiz. Combina com as árvores do fundo.
- **Balão do Osmar (B3).** Fica sobre o tronco da árvore, não cobre ninguém e o rabinho aponta para o Osmar.
- **Prêmio (B5).** "DEMONSTRAÇÃO / 3 QUEBRADOS / +2 FAMA", sem repetir a contagem. Limpo.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende só com a frase e acerta a 1ª tábua | **OK nos testes; falta a confirmação do dono** |
| 2 | FAMA/min a ±10% da Panfletagem; pista no mesmo ponto | **OK** (o distraído fica fora de propósito) |
| 3 | Quem ignora: `foto.gd` idêntica à main | **OK** |
| 4 | 3 saves antigos abrem sem perder nada | **OK** |
| 5 | Teto ≤ 10%; `ui_audit --estrito` = 0 | **OK** (8,4%; 795 estados, 0 problemas, ignore 12) |

### 1. Entender e acertar a 1ª tábua
- Teste do QA "sem ler o design": a frase e a captura bastam. "Faixa" = o verde, sem dúvida.
- Com a faixa da 1ª tábua em 0,44, quem mira no centro e reage em 0,25 s acerta **100%**, na 1ª partida da vida e nas seguintes.
  O novato do Designer acerta 99,9%. A faixa larga vale só para a 1ª tábua; da 2ª em diante cai para 0,26. A partida continua tendo jogo.
- **Falta 1 conferência:** o QA rode de novo `tests/qa_p2c_primeira.gd` no Godot com a faixa de 0,44. Hoje o 100% vem do simulador
  (que reproduziu o resultado antigo do QA, então a chance de diferença é pequena). São poucos minutos.
- **O que pedir ao dono** (save novo de campanha 2 com o recorte visível, para ele ver também o vulto):
  1. "Quando o Osmar chamar para a Demonstração, vá **sem ninguém explicar nada**. Você entendeu o que fazer só com a frase da tela?"
  2. "Você quebrou a **1ª tábua na 1ª tentativa**?"
  3. "Percebeu o **vulto** no público? Achou fácil demais, difícil demais ou na medida?"
  4. "Errar teve graça ou irritou?"
  As perguntas 1 e 2 fecham o critério. A 3 confere o ajuste abaixo.

### 2. FAMA e pista
- FAMA por minuto em relação à Panfletagem: médio 1,03; bom 1,00; perfeito 1,02; parado e afobado 1,00. Fica dentro dos ±10%.
- O distraído ganha +27%. **Aceito:** era quem a Panfletagem castigava por não entender o sinal, que foi a queixa do dono.
  A FAMA não mexe nos dias de campanha.
- Pista: mesma condição e mesmo marco. Na campanha 2, aparece até o 3º convite (91% no mesmo convite de antes ou num anterior;
  no pior caso, 4 min de sala depois). A Ronda abre "1 campanha depois", então nada muda. **Aceito.**

### 3. Foto
Idêntica à main (md5 igual), confirmada de novo depois das correções.

### 4. Saves antigos
Os 3 saves feitos na main abrem com `flyers` virando `demo`, a FAMA, o nível e a pista preservados, e 327/327 casos de save sujo passam.
As correções posteriores não mexeram no save.

### 5. Teto e telas
- Teto **8,4%** (limite 10%), com 1,6 ponto de folga para P2d–P2f.
- `ui_audit --estrito`: 795 estados, 0 problemas, ignore 12 (não subiu).
- `run_tests` verde 2 vezes seguidas; o `test_caixote_chegada` está estável (40/40) (B7).

## O vulto: ainda não está discreto
O que vejo nas capturas:
- Ele está de **corpo inteiro**, sem ninguém na frente, com a cabeça **acima de todo o público**. Parece mais alto que os outros, não mais longe.
- Está **colado na barra de força**, justo onde o olho do jogador fica a partida inteira.
- A legenda "UM VULTO NO FUNDO" fica **logo em cima dele**. Junto com a fala do Osmar, o jogo aponta o vulto duas vezes.

O design diz que ele deve ser discreto e que o jogador tem de achar. Hoje o jogo entrega o vulto pronto. O que fazer:
1. **Esconder o corpo.** Pôr o vulto atrás de duas pessoas da fileira da frente, para aparecerem só o capuz e os ombros.
   Pernas e tronco ficam cobertos. Isso também resolve o "mais alto": só a cabeça aparece entre outras cabeças.
2. **Escala de quem está longe:** ~90% do público, com a cabeça no máximo meia cabeça acima das vizinhas.
3. **Tirar o vulto de perto da barra:** afastar 80–120 px, por exemplo para o vão entre o de camisa verde e o senhor de regata.
   Ele continua "no meio do público", mas fora do centro da tela.
4. **Tirar a legenda "UM VULTO NO FUNDO".** A fala do Osmar ("tem alguém no fundo...") já é a dica. Duas dicas apontando para o
   mesmo lugar acabam com a graça de procurar. Se a UI/UX precisar dela para acessibilidade, ela vai para o rodapé, longe do vulto.
   A chave `black_cat_crowd_tag` pode ficar no JSON, sem uso.

Teste de aceite do ajuste: numa captura de 1 segundo, alguém que não sabe do vulto **não** o aponta de cara; quem leu a fala do
Osmar o acha em poucos segundos.

## Texto da fala (B4): revisão da redação
O UI/UX trocou "aquele de capuz ali no fundo...\nnão vi chegar. nem sair." por "tem alguém\nno fundo...\nnão vi chegar\nnem sair.".
- A troca faz sentido: "aquele de capuz" apontava demais e combinava mal com o vulto escondido.
- O texto novo perdeu a pausa do Roteirista ("não vi chegar. **nem sair.**"), que era o arrepio da frase. Sugestão:
  **"tem alguém\nlá no fundo...\nnão vi chegar.\nnem sair."** (4 linhas, cabe no balão de hoje).
- **O Roteirista dá a palavra final** e atualiza `polimento2c-textos.md` (§7 ainda mostra a fala antiga e a legenda antiga).
  Daqui em diante: texto mudado por outro papel volta para o Roteirista antes do PR.

## S8: Choque com AQUECIDO guardado
**Aceito como está.** "Nunca 3 iguais" vence "quem dá AQUECIDO sai". O AQUECIDO não acumula (é um `bool`), então esse Choque é
só variedade, já medida no teto. Sem essa regra, quem guarda o AQUECIDO veria só Demonstração. A frase velha do escopo
("AQUECIDO → Panfletagem") era a regra da 7a2; a que vale agora é "AQUECIDO não acumula, 1 por luta", e ela está cumprida.

## O que fica para depois
| Item | Para onde |
|---|---|
| Folhas órfãs `fighter_flyer_*` (B6) | **Começo do P2d**, pelo Programador: confirmar 0 usos com grep e apagar junto com a entrada no manifest. Não afeta o jogador e não bloqueia |
| Testes `qa_p2c_saves.gd` e `qa_p2c_fluxo.gd` fora do `run_tests` (dependem de saves da main) | Ficam como scripts de QA. Se um dia virarem regressão, entram com saves fixos em `tests/` |
| Pilha "impossível" | Fase 10 (elenco absurdo) |
| Plateia diferente por local | Fase 13 |
| Ícones dos minigames de arte no balão | P2d–P2f (mesmo molde do `icon_demo_16`) |

## Quem corrige e o quê (antes de mostrar ao dono)
| Quem | O quê |
|---|---|
| **Diretor de Arte** | Vulto: posição atrás de duas pessoas, só capuz e ombros, escala ~90%, longe da barra (itens 1–3 acima) |
| **Designer UI/UX** | Tirar a legenda de cima do vulto (item 4); aplicar a fala que o Roteirista aprovar; `ui_align` e `ui_audit --estrito` = 0 de novo |
| **Roteirista** | Aprovar a redação da fala do Osmar e atualizar `polimento2c-textos.md` |
| **QA** | Rodar de novo `tests/qa_p2c_primeira.gd` com a faixa de 0,44; conferir a captura nova do vulto e o `ui_audit` |

Não precisa de nova revisão minha: se a captura do vulto passar no teste acima e o QA confirmar a 1ª tábua, pode mostrar ao dono.

## Resumo para o Produtor
- P2c **aprovada**, com 1 ajuste antes de mostrar ao dono: o vulto está óbvio demais (corpo inteiro, colado na barra, legenda em cima).
  O Diretor de Arte esconde o corpo atrás do público e afasta o vulto da barra, e a UI/UX tira a legenda.
- Números, save, foto (idêntica), teto (8,4%) e telas (0 problemas) estão fechados. O distraído ganhar mais FAMA é de propósito, e o S8 fica como está.
- O Roteirista revisa a fala nova do Osmar (sugestão: "tem alguém lá no fundo... não vi chegar. nem sair.") e o QA reconfirma a 1ª tábua no Godot.
- Ao dono: jogar uma Demonstração sem explicação e dizer se entendeu pela frase, se quebrou a 1ª tábua de primeira e se achou o vulto na medida.
- As folhas `fighter_flyer_*` ficam para o começo do P2d.
