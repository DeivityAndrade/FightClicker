# 9c1 Templo na Montanha: textos (Roteirista)

Base: `fase9c1-design.md` (§2.2, §3, §5, §6, decisões do dono), `fase9c-escopo.md`, §47 de `docs/arte/direcao-visual.md` e a amostra `fase9c1_templo_tarde_x2.png`.
Regras: balões em minúsculas, até 26 letras por linha, até 2 linhas, sem "à" nem "º". Telas em MAIÚSCULAS. Nenhuma fala antiga muda. Nenhum JSON foi editado: o Programador aplica.

## 0. A ideia que amarra tudo
As histórias do Osmar são todas **literais, só que com um detalhe que desinfla o herói**. O templo é a prova, e cada objeto entrega o detalhe que ele nunca contou:

| Ele disse (jogo hoje) | O objeto mostra |
|---|---|
| "cimento num saco de batata" | o cimento era o do **telhado** do lugar |
| "caí em três países" | dois nocautes e **uma escada de hotel** |
| "apanhei de um poste" | havia **outro poste**, de madeira, e o placar é 212 a 0 |
| "só apanhar e aprender" | antes, **900 degraus** |

O lugar em si é o primeiro gancho: "templo" é como o povo chama um **mirante que o prefeito não terminou** (pilares sem parede, viga nova, nada de telhado). Isso explica a arquitetura da amostra (ruína aberta, sem fundo) e rende a piada do cimento. O Osmar não sobe há **30 anos**, o mesmo prazo do "trinta anos esperando alguém derrubar ele" (`lg_osmar_vitoria`): subiu pela última vez antes de apanhar do Poste do Cais. Nada de mestre, nada de animal, nada de luta.

## 1. Os 4 objetos do templo (lista final)

### Escolhidos
| # | id (novo) | Objeto | Fala de origem (exata) | Hover (letras) |
|---|---|---|---|---|
| 1 | `obj_cement_sack` | saco de batata duro como pedra, pendurado no arco | `cl_compra_3`, `data/dialogos.json`: "no meu tempo era cimento\nnum saco de batata." | **O CIMENTO DO TELHADO. ESTÁ AQUI DENTRO.** (39) |
| 2 | `obj_suitcase` | mala velha com 3 adesivos, no nicho da ruína | `cl_primeira_derrota`, `data/dialogos.json`: "todo mundo cai primeiro.\neu caí em três países." | **TRÊS PAÍSES: DOIS NOCAUTES E UMA ESCADA** (39) |
| 3 | `obj_post_score` | poste de madeira com placa de placar | `cl_derrota_2`, `data/dialogos.json`: "eu apanhei de um poste." | **OUTRO POSTE. PLACAR: POSTE 212, OSMAR 0** (39) |
| 4 | `obj_step_sign` | placa pintada no último degrau da escada | `cl_arte_4`, `data/dialogos.json`: "no meu tempo era só\napanhar e aprender." | **DEGRAU 900: AGORA PODE APANHAR.** (31) |

**O que cada um revela de novo e engraçado**
1. **Saco de cimento.** O saco de batata tem um carimbo pequeno de "PREFEITURA". O cimento é o que sobrou da obra do mirante: "sumiu o prefeito" (Osmar, na chegada) e o cimento junto. Paga a piada do "cimento num saco de batata": ele não só treinava duro, ele desviou a obra. O leitor junta sozinho com a fala de chegada.
2. **Mala.** Dois adesivos de bandeira e um terceiro que é um triângulo amarelo de "cuidado, degrau" com um bonequinho caindo. "Caí em três países" era verdade: a terceira queda foi numa escada de hotel. Humaniza e desinfla sem desmentir.
3. **Poste.** Aqui está a virada que paga a piada mais velha do jogo. Desde a 6a, "eu apanhei de um poste" parecia exagero; na 9b o poste virou o Bento ("esse é o poste, eu não menti"). Agora aparece **um poste de verdade**, com placar. O Osmar apanhou de dois postes na vida. O "0" está repintado várias vezes. Eco da placa "0 DIAS SEM CAIR" do Bento.
4. **Placa dos 900 degraus.** "Só apanhar e aprender" omitia o método: primeiro a escada inteira, depois o soco. Liga com o gerador (os 900 degraus de quem sobe) e com o joelho dele na chegada.

### Descartados (e por quê)
| Candidato | Motivo |
|---|---|
| mapa com 3 alfinetes | o templo não tem parede de fundo; a mala já tem nicho pronto na amostra e rende uma piada melhor (o adesivo da escada) |
| marcas de altura no pilar (a dele e uma bem mais alta) | só funciona se o Bento tiver estado ali, o que reescreve o passado dele e a 9b fechou o "poste". Fica de ideia para a Fase 10 |
| "OSMAR" riscado no parapeito | sem fala de origem própria e sem piada: só diz "ele esteve aqui", e o jogador já sabe. Pode ficar como decoração, sem hover |
| degrau gasto | o mais sutil (o Designer já o punha como o primeiro a cortar). A placa do degrau 900 diz o mesmo com graça. O degrau afundado pode ficar como pura decoração da escada |

### Ajuste nos dados (para o Programador e o Designer)
- `obj_three_pins` passa a `obj_suitcase`; `obj_post_marks` passa a `obj_post_score` e **muda a fala de origem de `cl_arte_3` para `cl_derrota_2`**; `obj_worn_step` passa a `obj_step_sign`. Sprites e pontos seguem o mesmo padrão (`temple_obj_<id>`, `temple_obj_<id>_spot`, `temple_obj_<id>_hover`).
- Se `tests/data/fase9c1_casos.json` (exportado por `fase9c1_sim.py exportar`) lista ids e `source_line`, o Designer reexporta; os ids antigos não existem mais.
- As 4 falas de origem existem hoje em `data/dialogos.json` (linhas 102, 81, 112, 159) e nenhuma é alterada.

## 2. Gente que sobe a serra
Gente comum, sem mestre e sem bicho. Cada um é reconhecível por um objeto e por uma frase. O leitor vê o nome e a piada em 2 segundos.

| Papel | Nome | Quem é | A piada |
|---|---|---|---|
| Gerador (a 1ª unidade) | **Dona Neusa Prado**, 71 | aposentada, a mais rápida da serra | Subiu primeiro e **esperou você**, de braços cruzados (a pose do Osmar). Jura que a escada "era mais curta antes". |
| Reforço 1 | **Seu Arlindo**, 64 | carteiro aposentado, entregou carta na serra por 30 anos | Anuncia "faltam só uns 40" a cada degrau, desde o 100. |
| Reforço 2 | **Jussara**, 38 | cabeleireira | Serve café na fila do portão e corta a franja de todo mundo. Ninguém pediu. |
| Reforço 3 | **Cléber**, 41 | gerente de contas | Sobe no escuro para chegar antes do grupo do trabalho; o sinal acaba no degrau 300. |
| Reforço 4 | **Baltazar**, 58 | ex-pugilista do cais | Apanhou do Poste do Cais e conta como medalha. Veio por uma noite, faz três anos. |

Eles se ecoam: o Arlindo mente sobre a escada, a Neusa a faz parecer curta, o Cléber foge de tudo que não seja a escada, o Baltazar e o Osmar são o clube dos que apanharam de poste. O Baltazar lutou no cais do Bento, mas **não conhece o Bento pessoalmente** (só perdeu para ele numa preliminar); nada de ligação nova.

### Textos para `data/temple.json`
| Campo | Texto |
|---|---|
| `generators[0].name` | Gente que sobe a serra (mantido) |
| `generators[0].short_name` | SUBIDORES (mantido) |
| `generators[0].description` | A Dona Neusa subiu primeiro. E esperou você. (43) |
| `generators[0].appears_as` | Gente comum de casaco e mochila, subindo a escada de pedra e treinando no terraço |
| `climb_up_1.name` / `.description` | Corrimão do Seu Arlindo / Carteiro aposentado. Faltam sempre só 40. (41) |
| `climb_up_2.name` / `.description` | Café da Jussara no portão / Serve café e corta franja. Ninguém pediu. (41) |
| `climb_up_3.name` / `.description` | Lanterna do Cléber / Sobe no escuro. O sinal acaba no degrau 300. (44) |
| `climb_up_4.name` / `.description` | Alojamento do Baltazar / Veio por uma noite. Faz três anos. (34) |
| `effect_text` dos 4 | SUBIDORES RENDEM x2 (mantido) |
| `location_data.name` / `short_name` | Templo na Montanha / TEMPLO (mantidos) |
| `location_data.ambience` | Pedra velha, vento de graça e uma vista que ninguém cobra. |
| `location_data.move_description` | Sobe a serra. Mais treino, mais gente e as provas das histórias do Osmar. |
| `apparatus_upgrades[*]` (6) | os rascunhos do JSON ficam: nomes e linhas já têm o tom (ex.: "Não tem botão. Tem degrau.") |

## 3. Falas

### 3.1 Chegada do Osmar (`cl_primeiro_templo`, 1ª vez, 3 balões, pulável)
Gatilho `temple_arrival`, condições `location: temple` e `milestone_present: [temple_arrival]`, como o `cl_primeiro_complexo`. Cerca de 12 s de leitura.

| Balão | Texto | Letras (L1 / L2) |
|---|---|---|
| 1 | `faz trinta anos. a vista\nnão mudou. o joelho, sim.` | 24 / 25 |
| 2 | `chamam de templo. era um\nmirante. sumiu o prefeito.` | 24 / 26 |
| 3 | `se achar coisa minha por\naí, finge que não viu.` | 24 / 22 |

O balão 3 é o gancho: manda o jogador passar o mouse nos objetos.

### 3.2 Volta ao templo (grupo `templo_volta`, 1 balão cada, `repeat: rest`, `after_line: cl_primeiro_templo`)
| id | Texto | Letras |
|---|---|---|
| `templo_volta_1` | `novecentos degraus.\no joelho contou junto.` | 19 / 23 |
| `templo_volta_2` | `o poste tá em 212 a zero.\nhoje a gente empata.` | 25 / 20 |
| `templo_volta_3` | `a dona neusa já subiu?\nsempre chega antes de mim.` | 22 / 26 |
| `templo_volta_4` (reserva, se o Designer aceitar 4) | `seu arlindo disse que\nfaltam só quarenta.` | 21 / 19 |

### 3.3 Anúncio na janela do cinturão mundial (1ª vitória sobre o Bento)
| Chave | Texto |
|---|---|
| `temple_unlocked_title` | TEMPLO NA MONTANHA LIBERADO (27) |
| `temple_unlocked_line` | O OSMAR SABE O CAMINHO. SÓ NUNCA CONTOU (39) |

Alternativa se a janela aguentar mais largura: "SÃO 900 DEGRAUS. O OSMAR JÁ AVISOU O JOELHO" (43). Mantive a primeira porque deixa a pergunta no ar e a fala da chegada responde.

### 3.4 Aviso para saves antigos
| Chave | Texto |
|---|---|
| `temple_notice_title` | TEMPLO NA MONTANHA LIBERADO |
| `temple_notice_line` | VENÇA O POSTE DE NOVO E A ESCOLA SOBE A SERRA (45) |
| `temple_notice_line_now` | O BOTÃO MUDAR JÁ ESTÁ NO COMPLEXO (33) |

### 3.5 Dica de 2ª arte contra o Bento
| Chave | Texto |
|---|---|
| `bento_tip_line` | CONTRA O POSTE, AJUDA MAIS: {ARTE} (35 mais a arte) |
| `bento_tip_line_weak` | NENHUM PLANO B MUDA MUITO. O QUE PESA É O TREINO (mantido, é honesto) |
| `bento_tip_choice_tag` | CONTRA O POSTE (mantido) |

`{ARTE}` em maiúsculas (BOXE, JIU-JITSU, MUAY THAI). A linha curta troca "o plano B que mais ajuda" por "ajuda mais": mesma informação, cabe na prévia sem quebrar.

### 3.6 As demais chaves do rascunho (`ui_texts.json`)
| Chave | Final | Mudou? |
|---|---|---|
| `move_title_temple` | TEMPLO NA MONTANHA | não |
| `move_effect_temple` | TREINO x{mult} / GENTE SUBINDO A SERRA | não |
| `move_no_fights_temple` | SEM LUTA NOVA. SÓ A ESCADA (26) | sim, com graça e na mesma largura de "SEM LUTA NOVA NO PICO AZUL" |
| `move_arrived_temple` | 900 DEGRAUS. BEM-VINDO! (23) | sim, no tamanho de "BEM-VINDO AO PICO AZUL!" |
| `hud_next_move_temple` | SUBA PARA O TEMPLO | não |
| `temple_obj_cement_sack_hover` | O CIMENTO DO TELHADO. ESTÁ AQUI DENTRO. | sim |
| `temple_obj_suitcase_hover` (era `three_pins`) | TRÊS PAÍSES: DOIS NOCAUTES E UMA ESCADA | sim |
| `temple_obj_post_score_hover` (era `post_marks`) | OUTRO POSTE. PLACAR: POSTE 212, OSMAR 0 | sim |
| `temple_obj_step_sign_hover` (era `worn_step`) | DEGRAU 900: AGORA PODE APANHAR. | sim |
| `temple_unlocked_*`, `temple_notice_*`, `bento_tip_*` | ver 3.3, 3.4 e 3.5 | |

As chaves `temple_obj_three_pins_hover`, `temple_obj_post_marks_hover` e `temple_obj_worn_step_hover` saem do `ui_texts.json` (não há outro uso).

## 4. Nota para a arte (o que precisa aparecer para a piada funcionar)
Os objetos são pequenos: a piada tem de ler em 2x e não pode depender de ler texto em 1x.

1. **Saco de cimento (já na amostra, pendurado no arco).** Pano de saco de batata, **rígido, sem barriga**, como pedra pendurada; a viga um pouco curva em cima. A palavra "BATATA" desbotada no meio e, **embaixo, um carimbo laranja pequeno de "PREFEITURA"**. O carimbo é a piada: precisa de uma cor própria para chamar o olho. Pó cinza escorrido na costura de baixo.
2. **Mala (no nicho do arco, onde a amostra tem a caixa colorida).** Mala dura, marrom, cantos rachados e uma tira de fita cinza num canto. **3 adesivos legíveis e de cores diferentes**: duas bandeiras inventadas (listras e estrela, sem copiar país real) e, na 3ª posição, um **triângulo amarelo de "cuidado, degrau"** com um boneco de palito caindo. É o único adesivo que não é bandeira. A etiqueta pendurada na alça é só volume.
3. **Poste (novo, solto no terraço, longe do HUD e do Osmar, perto da mureta esquerda).** Madeira escura, mais alto que o Osmar, fibra lascada na altura do queixo (onde ele bateu), corda de pegada desfiada no peito. **Tábua pregada na altura dos olhos com o placar pintado à mão: "212 x 0"**, números grandes. O "0" é grosso e repintado várias vezes. Dois nomes pequenos em cima são opcionais (POSTE e OSMAR); os números é que têm de ler.
4. **Placa do degrau 900 (último degrau da escada de pedra, onde a amostra já tem os degraus escuros ao lado da mureta direita).** Tábua curta apoiada ou pregada, branca com letras pretas: **"900" grande** e uma linha pequena embaixo ("AGORA PODE APANHAR"). Se só o "900" ler em 1x, está certo. O degrau afundado no meio pode aparecer como decoração, sem hover.
5. **Gente da serra (gerador, 1 / 5 / 12 / 25 unidades).** Cada figura recorrente precisa de um sinal de silhueta: **Dona Neusa** (casaco rosa-claro, garrafa térmica na mão, braços cruzados, sempre a 1ª, perto do topo da escada); **Seu Arlindo** (boné azul de carteiro, bolsa a tiracolo, dedo levantado); **Jussara** (tesoura no cinto, cabelo bem feito, garrafa); **Cléber** (camisa social com tênis, lanterna de cabeça, celular na mão); **Baltazar** (boina, nariz torto, mochila com travesseiro amarrado). Os demais da multidão: casacos e mochilas variados, sem repetir a mesma pose. Nenhuma túnica, nenhum animal.
