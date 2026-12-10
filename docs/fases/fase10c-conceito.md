# Fase 10c — Gato Preto: capítulo final (conceito para o dono)

Designer de Jogo, 2026-12-10. Branch `fase-10c` (da main `d2089896`, com a 10a e a 10b). Base: `fase10-escopo.md` (§3, §4.3, P2, critérios
7–10 e 20), `fase10b-revisao.md` (o que a 10c herda), `fase10a-propostas.md` (proposta 2C), `fase10b-design.md`, `fase9a-design.md` (plano B),
`fase9b-design.md` (Bento e mundiais), `docs/codigo/mapa.md`.
**Aqui não há design numérico fechado.** Há as ideias, os alvos de número e as decisões. Os números saem do simulador no design de cada subfase.
Nomes e falas são provisórios: o Roteirista refina. **[ROT]** = texto; **[ART]** = Diretor de Arte / Artista.

## 0. A 10c em uma frase
O capitão que navegou pelo asfalto chega à cidade com um mapa de 1800 em que **a avenida ainda era rio**. Na luta, **o rio volta**: a avenida
alaga, o navio desencalha e **sai navegando pela cidade com o ringue no convés**. Quando ele cai, o vulto faz **O LENÇOL com a vela do navio**
e some na frente da cidade inteira. É o fim da lenda. O gesto vira **a arte do Gato Preto**, a primeira peça da noite com poder de dia.

---

## 1. A arte do Gato Preto

### 1.1 O que já está decidido (escopo P2, aprovado)
- À noite é o jeito de lutar do vulto. De dia pode ser escolhida como **2ª arte (plano B)**, no sistema da 9a. Não vira arte principal: sem
  aparelho, sem sala, sem clique e sem minigame próprio.
- Passiva própria, diferente das 6 de hoje e **mais fraca que uma passiva principal**.
- A 10b deu o **gesto** (O LENÇOL, só visual). A 10c dá o **poder**.

### 1.2 A passiva nova: **O LENÇOL** (nome provisório [ROT])
As 6 passivas de hoje **acumulam algo por conta própria**: embalo (Mão rápida), carga (Contragolpista), pegada (Finalização), queda (Por cima),
marcas (Canela), clinch (Clinch). A do vulto é a única que **depende do adversário**: ela cresce com o que ele faz.

| Parte | Como funciona | O que o jogador vê |
|---|---|---|
| Gatilho | a cada **N golpes que o adversário acerta** no vulto (alvo: N = 4) | um contador de pano no HUD da passiva (4 pontinhos que enchem) |
| Efeito | o vulto **joga o lençol**: o adversário fica **coberto ~1,2 s** (não ataca e não esquiva) e o vulto acerta livre por baixo | o pano cobre o adversário; letreiro curto **DEBAIXO DO PANO!** |
| "Jeito" (o que fecha a luta) | se o adversário está abaixo de X% da vida quando o pano cai, há chance de **derrubar debaixo do pano** (K.O.) | o pano cai, sobra o adversário sentado no chão |

- **Por que é diferente:** é **reativa** e **de virada**. Vale mais contra quem bate muito e rápido (o pano enche depressa) e pouco contra o
  lutador lento que acerta pouco. Assim ela **depende do adversário**, e isso é o que impede que vire "a certa" (critério 9).
- **No plano B:** o "jeito" (chance de K.O. debaixo do pano e o teto dela) entra ×0,6, e ×0,8 com a LINHAGEM cheia, como as outras 3.
  O tempo coberto e o contador ficam inteiros (a regra da 9a: o plano B luta do jeito dele, mas fecha a luta pior).
- **Custo no motor:** é um **7º laço** no `scripts/luta.gd` (como `_rodar_shin`, `_rodar_contra`...), com prévia, sinais, motivo da derrota e
  casos exatos. É a parte mais arriscada da 10c, por isso tem subfase própria (§4).

### 1.3 As 3 opções de como ela entra

| | **A. Plano B do capuz** (recomendo) | B. Carta na manga em toda luta | C. Só à noite |
|---|---|---|---|
| De dia | 3ª escolha na fileira **2ª ARTE (PLANO B)** da chegada à academia, ao lado das artes dos mentores. Entra **só quando travam o seu jeito** e só se for melhor (regra da 9a) | O LENÇOL **1 vez por luta, em toda luta do dia**, para qualquer arte (ex.: evita 1 K.O.) | nada |
| À noite | o vulto **sempre** tem O LENÇOL como plano B (sem escolher): "o capuz luta do jeito dele" | igual ao dia | passiva própria do vulto em toda noite |
| Risco no teto | **pequeno**: só entra contra quem trava (Bento, os 3 mundiais, James preparado, regionais que travam, torneios da 10d) | **alto**: mexe em toda luta do dia, de toda combinação | zero |
| Risco de virar "a certa" | médio (é a única 2ª arte que **toda** combinação pode pegar): controlado pela força e pelo "depende do adversário" | não se aplica (todo mundo tem) | zero |
| Cumpre o escopo? | sim, é a P2 aprovada | não (o escopo diz "só plano B") | não (é a alternativa (a) recusada na P2) |

**Recomendo A.** É o que o dono já aprovou na P2, reaproveita o sistema da 9a (prévia honesta por construção: "PLANO B: O LENÇOL") e o risco
fica onde já sabemos medir.

### 1.4 Como a opção A se encaixa no que existe
| Sistema | Com O LENÇOL como 2ª arte |
|---|---|
| Quem ensina (de dia) | **"ENSINA: O CAPUZ"**: em vez do retrato de um mentor, o capuz no prego, sem rosto. Nada revela quem é o vulto [ROT/ART] |
| Destrave | Naufrágio vencido na linhagem **e** o nó `lin_mentor` (o mesmo da 2ª arte). Fica para sempre na linhagem, como as outras |
| Nós da LINHAGEM | `plan_b_bonus` vale igual (×0,6 → 0,7 → 0,8) |
| Nós de arte, clique, aparelho, trunfo, Choque | continuam **da arte principal** (regra 9a) |
| Meta da 2ª passiva (7b2) | vitória no plano B não conta (regra 9a) |
| Minigames do Osmar | O LENÇOL não tem minigame: com ele de 2ª arte, o sorteio é **idêntico ao de quem não tem 2ª arte** (P2f). É uma troca honesta: quem escolhe o capuz abre mão da variedade de minigame |
| Quem trava os dois jeitos (Soberano, Açougueiro) | **ganham entrada também no tipo novo** (só dados): continuam "travando os dois jeitos" e o plano B continua sem entrar. Sem isso, O LENÇOL seria o **único** plano B contra os 2 chefes mais duros e viraria a escolha óbvia (ver D3) |
| Bento, Cadeado, Pião, Maré, Cornélio | não têm entrada no tipo novo: O LENÇOL escapa como qualquer plano B (é o que a 9b quis: "o outro jeito ele não leu") |
| Noite | o vulto usa O LENÇOL como plano B em toda noite depois do prêmio, contra quem trava o jeito dele. A 2ª arte do dia **não** vai para a noite (à noite quem luta é o capuz). Os golpes próprios do vulto (capa, pano) aparecem quando ela está em uso; o golpe final O LENÇOL (10b) continua em toda vitória |

### 1.5 O que precisa ser remedido (e por que o risco é menor do que parece)
- **Cornélio:** quem ganha O LENÇOL **já venceu o Cornélio** (o Naufrágio pede o Cornélio). Então a luta normal dele não muda para ninguém: só o
  **desafio raro** (40% da vida) de quem ainda não fez. Alvo: raro com O LENÇOL ≤ 20%, como já é com as outras 2ªs artes.
- **Desafios raros pendentes da noite** (Ringue e chave): o mesmo teste, ≤ 20% no ponto de calibre.
- **Dia:** critério 9 (nenhuma 2ª arte > 50% das escolhas do robô; tempo até o Bento ≤ 28% entre combinações, a 4/s). Com 3 escolhas por
  combinação, a meta prática é O LENÇOL ser o melhor em **no máximo 3 das 6 combinações**.
- **Teto:** `teto` com 24 jogadores e tudo junto ≤ 10%. Hoje 8,4–8,7% (CENTRO cheio). Espero **+0 a +0,5 ponto** (o plano B só tira derrotas nas
  lutas que travam). Medir também o caso R1 (CENTRO vazio, hoje 10,7–10,8%) e **informar**, sem corrigir (continua no Polimento).
- **Ordem de corte se passar:** 1) a força do "jeito" (×0,6 → ×0,5); 2) N do pano (4 → 5); 3) nunca o destrave.
- **Os torneios secretos (10d)** são medidos já com ela, como pede o escopo.

---

## 2. O Capitão Naufrágio, chefe final da lenda

### 2.1 Quem ele é (proposta 2C, guardada pelo dono, com a régua subida)
- **Ideia em 2 s:** um capitão de navio velho que **navega pelo asfalto**, com o navio inteiro atravessado na avenida atrás dele.
- **Por que veio (lógica):** ele tem um **mapa de 1800** em que a avenida principal da cidade **ainda era um rio** (muitas avenidas de cidade
  grande são rios canalizados por baixo: isso é verdade e dá lógica ao absurdo). Ele saiu do porto, a 38 km, e veio "pelo rio" atrás do vulto,
  porque o jornal com a notícia chegou "por navio". O **rastro** dele está no asfalto: um sulco reto vindo do horizonte, cones tombados, uma placa
  torta `ZONA PORTUÁRIA 38 KM`. Ninguém tem coragem de avisar que não tem mar.
- **Ligação com a história:** o Osmar já viveu aqui a vida toda. Fala nova (nenhuma antiga muda) no dia seguinte à 1ª derrota ou vitória:
  "essa avenida já foi rio. meu pai pescava aí." **[ROT]** procura antes se já existe uma fala antiga do Osmar sobre rio, enchente ou mar.
- **Detalhe que fica na cabeça:** no ombro dele, um **pombo de praça** que ele chama de papagaio. A bandeira dele é **uma âncora com um ponto de
  interrogação** ("onde é o porto?"). Nada de caveira com ossos nem roupa de pirata famoso: chapéu de três pontas rasgado, casaco de capitão
  remendado, tapa-olho **com um olho desenhado por cima**, barba em duas tranças, âncora de 40 kg na corrente.
- **Frase de ficha (já aprovada na 2C):** "O QUE FAZ: ATRACOU O NAVIO NA AVENIDA E AINDA NÃO ACHOU O PORTO. MANIA: PERGUNTA QUAL É O RUMO A QUEM
  ESTÁ PARADO."
- **Navega pelo semáforo:** verde = "segue", vermelho = "lança âncora". É a piada de fundo da arena (§2.4).

### 2.2 A passiva: **A MARÉ** (aparece em toda luta)
- **Regra legível:** os ataques dele vêm em **ondas de 3**. Cada ataque **sobe a maré** um degrau (a água da arena sobe junto). O 3º é a
  **ONDA**: golpe pesado, avisado ~1 s antes (ele levanta a âncora), que bate muito. Depois da ONDA vem a **MARÉ BAIXA**: ~1,5 s em que ele fica
  aberto (o vulto bate mais) enquanto puxa a âncora de volta. E recomeça.
- **A lição é a tática**, não o plano B (não repete o Cornélio): DEFENSIVO aguenta a ONDA; CONTRA-ATAQUE esquiva a ONDA e pune na maré baixa;
  AGRESSIVO troca pancada e aposta na maré baixa. A prévia mostra qual tática respeita melhor a maré. Ele **não lê nem trava** o seu jeito.
- **Em 100% das lutas (lição do B3 e do R5):**
  1. **Entrada** (relógio parado): a avenida alaga e o navio desencalha (o momento do §2.3). Toda luta tem.
  2. **1º ataque dele:** a água sobe um degrau e aparece **MARÉ SOBE!** (o mesmo caminho do SUMIU!/JÁ VI!). Medir: ≥ 95% das lutas.
  3. **R5 (quem chega forte e derruba antes de ele atacar):** a queda dele **levanta uma onda** que lava o convés. O sinal aparece mesmo assim.
  4. Nenhum gatilho do tipo "só se a luta passar de X s".
- **Uma fase só.** As 2 fases ficam guardadas como ferramenta (a 10b provou o motor). O tamanho aqui vem do cenário, não de outra barra de vida.
- **Pistas do Capivarão (2, só à noite)** [ROT]: 1) `ele conta as ondas\nnos dedos.` → a ONDA bate menos; 2) `depois da terceira\nele fica olhando o mapa.` → a
  maré baixa dura mais.
- **Desafio raro** (proposta): **VENÇA SEM SER PEGO POR NENHUMA ONDA** (toda ONDA bloqueada ou esquivada). Ligado à passiva, depende de tática e
  treino. Alvo ≤ 20%. Alternativa: vencer com 50% da vida.

### 2.3 O momento visual: **A AVENIDA VIRA RIO**
A régua da 10b é "a lona voa e a Lua Torta acende" (escala de circo e de céu). O Naufrágio sobe para **escala de cidade inteira e de água**:

| Momento | Relógio | O que acontece | Muda a luta? |
|---|---|---|---|
| Entrada (1ª vez ≤ 6 s, depois ≤ 2 s, pulável) | parado | o semáforo da avenida fica verde. **Todos os bueiros da avenida cospem água** ao mesmo tempo, em fileira até o horizonte. A água sobe pelo meio-fio, cobre as faixas e chega na quilha. O navio **range, se solta do asfalto e flutua**. As amarras (presas em postes) estouram uma a uma. O capitão grita `rio à vista!`. **O navio começa a navegar pela avenida**, com o ringue no convés | não |
| Durante a luta | anda | o fundo **corre devagar**: os prédios passam, a lua se reflete na água, gente nas janelas de pijama assistindo. Passam (em loop) a padaria, o boteco do Seu Amadeu e **a garagem da escola**, com o Osmar na janela, de caneca, sem se mexer. **O viaduto passa por cima**: o capitão grita `abaixa o mastro!` e o mastro dobra (só fundo) | não |
| Cada ataque dele | anda | a água no convés sobe 1 degrau; na ONDA, uma onda de verdade passa pela avenida e bate no casco | não (é o sinal da passiva) |
| Vitória do vulto | parado | a última ONDA não vem: o capitão cai sentado. O vulto sobe no mastro, **solta a vela inteira** e ela cai sobre o navio como um lençol gigante. Ela se levanta: **o vulto sumiu**. A água desce pelos bueiros de uma vez (glub). O navio **assenta de novo no asfalto, estacionado na frente da padaria** (a página 2C dizia: "o vulto apontando o rumo da padaria"). O capitão, sentado, pergunta `isso aqui é terra firme?` | não |
| Derrota do vulto | parado | o navio dá meia-volta na avenida alagada e volta a encalhar onde estava. O pombo pousa no chapéu | não |

- **Por que é maior que a lona:** a lona era o circo indo embora. Aqui **a cidade toda vira mar** e o ringue **sai do lugar**. O jogador vê a
  própria cidade (padaria, boteco, garagem) passando por baixo da luta.
- **Por que tem lógica:** o rio é o rio canalizado de verdade; a água sai dos bueiros; o navio flutua porque tem água; a vela vira o lençol
  porque é o maior pano que existe ali; o navio para onde a água acaba. Nada flutua solto.
- **Mesma semente, mesmo resultado:** tudo é tela.

### 2.4 A arena: **o convés na Avenida do Rio** [ART]
Ringue montado **no convés do navio**. As cordas do ringue são **cabos do navio amarrados nos mastros e no cabrestante** (tem nó, tem lógica).

| Camada | Parado (antes do rio) | Navegando (durante a luta) |
|---|---|---|
| **Frente** | a amurada de madeira, barris, rolo de corda, a **âncora na corrente** descendo pelo casco até um bueiro do asfalto | a mesma amurada, com respingo de água |
| **Meio** | o convés-ringue (tábuas gastas), mastro principal com a vela **enrolada**, lanterna de navio, o timão, o pombo no corrimão | igual, inclinando de leve com a maré |
| **Fundo** | a avenida: semáforo piscando, ônibus parado com o motorista olhando, faixa de pedestre que passa **por baixo do casco**, o **sulco no asfalto** vindo do horizonte, a placa `ZONA PORTUÁRIA 38 KM` | a avenida alagada: prédios com janelas acesas passando em loop (padaria, boteco, garagem), o viaduto passando por cima |
| **Longe** | a cidade de noite, a lua, a caixa-d'água do bairro | a lua refletida na água, a mesma cidade (anda mais devagar que o fundo: profundidade) |

- **Custo de arte (corte, se apertar):** o loop navegando pode ter 3 fachadas em vez de 5; a água do convés pode ser 3 degraus desenhados em vez de
  animados. **Não se corta:** os bueiros cuspindo, o navio desencalhando, a vela caindo, o rosto do capitão e a garagem com o Osmar.
- **Folha do capitão** no padrão das melhores (Bento, Açougueiro): guarda, ataque, **ONDA** (âncora levantada e batendo), dano, K.O. sentado,
  maré baixa (puxando a âncora). O pombo tem 3 quadros (pousado, assustado, voando).

### 2.5 O calibre (alvos; números no design)
| Ponto | Alvo |
|---|---|
| Onde | complexo e templo (a chave mundial), calibrado para quem está **mais adiantado no templo** que o ponto do Cornélio |
| Destrave | **Cornélio vencido + lenda máxima** (`legend_min` acima de 150; alvo: abre **1 a 2 campanhas** depois do Cornélio, para o capítulo final não virar espera) |
| Força | perfil **PESADO** (força e resistência altas, agilidade baixa: o capitão é lento, a ONDA é que é perigosa). Alvo: soma ~**1,8 a 2×** a do Cornélio, para um vulto perto do **p85–p90** das noites do templo |
| Prévia (critério 7 = régua do 4) | **30–50%** em todas as 6 combinações no ponto de calibre, **com a melhor tática**; a diferença entre a melhor e a pior tática deve ser visível (≥ 15 pontos) para a lição da maré valer |
| Desafio raro | ≤ 20% no ponto de calibre |
| Prévia honesta | **500 sementes** (lição da 10b: 200 erram até 7–8 pontos no chefe); real a ±5 pontos em 1.000 lutas |
| Perder | pequeno, como toda a noite: gasta o capuz, REVANCHE, 1 pista (até 2). Não mexe em carreira, Legado, FAMA, dias, AQUECIDO |
| Lutas | 8 a 20 s; ninguém imbatível: para cada combinação, 1 tática ≥ 50% no treino mediano do degrau |

---

## 3. Onde fica o Naufrágio e como a lenda fecha

### 3.1 Antes ou depois da arte
| | **Naufrágio primeiro, a arte é o prêmio** (recomendo) | A arte primeiro, o Naufrágio é a prova final |
|---|---|---|
| Como | vence o Naufrágio → a vela vira lençol → ganha a arte | a arte chega ao vencer o Cornélio; o Naufrágio é a 1ª luta com ela |
| História | a lenda termina e o vulto **ganha o jeito dele** no último gesto. Fecha redondo | o jogador mostra a arte nova no chefe final |
| Escopo | igual ao aprovado ("arte = prêmio do chefe final") | muda o aprovado e o prêmio da 10b, que já está na main |
| Calibre | o Naufrágio é medido **sem** a arte (como tudo antes dele); a arte é medida depois, uma vez | o Naufrágio teria de ser medido com a arte à noite para todo mundo, e a arte viraria obrigatória para o chefe |
- **Recomendo o Naufrágio primeiro.** A arte nasce no último quadro da lenda; nada aprovado muda.

### 3.2 Onde ele aparece
- **Cartão próprio no Esconderijo, depois do Cornélio:** "CAPÍTULO FINAL", com o navio desenhado no quadro de cortiça. Não é um 4º degrau da chave
  (a chave mundial fechou com o Cornélio).
- O capuz volta no complexo e no templo **enquanto o Naufrágio estiver por vencer ou com o desafio pendente** (a mesma regra `chave_mundial_tem_noite`).
- Pista de onde (Capivarão, já aprovada na 2C): `tem um navio no meio da avenida.\nninguém sabe como chegou.`

### 3.3 Como fecha a lenda: **a última página do álbum**
- **Página do Naufrágio** (`comic_w4`): "O NAVIO NA AVENIDA", do **Seu Amadeu** (o boteco passa no fundo da luta). Erro dele: desenhou o navio
  **dentro do boteco**. Rara (com o desafio): a mesma, com o rio colorido a lápis.
- **Última página** (`comic_final`), aparece junto com a do Naufrágio na 1ª vitória: **"A CIDADE DESENHOU"**. Uma página feita **a várias mãos**:
  cada quadrinho por uma testemunha que já existe (Dona Neide, garoto do pão, Seu Amadeu, vendedor de espetinho, Seu Tião, Dona Gilda) e um
  canto do **Capivarão** (traço torto, "desenhei com a luva"). Cada um desenhou o vulto **de um jeito diferente**: alto, baixo, gordo, com
  orelhas de gato, como uma sombra. O último quadro: **o navio parado na frente da padaria, de manhã cedo, e a vela pendurada no mastro como um
  lençol no varal**. Ninguém está nele.
- **Legenda** [ROT] (sugestão): "NINGUÉM SABE QUEM ELE É. TODO MUNDO SABE ONDE ELE MORA: AQUI."
- **Nada revela quem é o vulto** (Fase 11). Os 6 desenhos diferentes são justamente a prova de que ninguém sabe.
- **Fecho do álbum:** a capa (`comic_world_cover`) ganha o carimbo **FIM DA LENDA** [ART] e o Capivarão diz uma última fala, por exemplo
  `acabou o álbum.\nvou comprar outro.` [ROT].

### 3.4 Prêmios (só visual e lore, além da arte)
| Quando | Prêmio |
|---|---|
| 1ª vitória | ficha no Dossiê, páginas `comic_w4` e `comic_final`, troféu na prateleira (**a âncora com o ponto de interrogação**, miniatura), título da imprensa [ROT] (ex.: "O VULTO QUE AFUNDOU UM NAVIO EM TERRA FIRME"), marco no menu (**o mastro com a vela de varal** atrás da parede de cartazes), **a arte do Gato Preto** |
| Desafio | troféu raro (âncora dourada), página rara, estilo de personalização (ex.: capuz com barra de vela, `top_color`) |

---

## 4. Divisão: recomendo **10c1 e 10c2**

| Parte | O que traz | Por quê nesta ordem |
|---|---|---|
| **10c1 — O Naufrágio** | cartão CAPÍTULO FINAL, destrave, o capitão (folha completa), a passiva A MARÉ, o momento A AVENIDA VIRA RIO, a arena do convés (parado e navegando), pistas, desafio, páginas `comic_w4` e `comic_final`, troféus, título, marco do menu, fala do Osmar | é o espetáculo: o dono vê o maior momento logo, com risco técnico **baixo** (1 fase, a passiva usa caminhos que já existem). Fecha a lenda e fica jogável sozinha |
| **10c2 — A arte do Gato Preto** | o 7º laço do motor (O LENÇOL), a 3ª escolha de 2ª arte ("ENSINA: O CAPUZ"), a regra da noite, entradas novas no Soberano e no Açougueiro, remedições (Cornélio raro, raros pendentes, critério 9, teto), animações do vulto com o pano | é a parte **mais arriscada** (motor, equilíbrio, teto). Ganha subfase própria, como a 9a1, e é medida uma vez só, depois do chefe |
- **Ligação entre as duas:** na 10c1 o prêmio da arte **ainda não aparece** (nada de "em breve"). Quando a 10c2 entra, quem já venceu o Naufrágio
  ganha a arte na hora (ela é **derivada** do `won`, nada gravado à parte) e vê uma vez o aviso "O CAPUZ APRENDEU UM JEITO" [ROT].
- **Paralelo permitido:** o conceito e a amostra do capitão e da arena (10c1) podem andar enquanto o Designer mede a arte; e o conceito da 10d
  (urso, arena secreta, o Visitante) pode andar durante a 10c. Os números da 10d só fecham depois da 10c2.
- **Se o dono preferir uma 10c só:** dá, mas o QA e a revisão ficam grandes, e um problema no motor da arte seguraria o chefe pronto.

---

## 5. Save (continua v13, só campos opcionais)
- 10c1: `permanent.black_cat.world.night_final` (ou nome do Programador) `{won, lost, first_win_campaign, challenge, clues}`, como os da chave.
  Páginas, troféu, título, marco e estilo são derivados.
- 10c2: `career.second_art` aceita o id novo (validação: sem o Naufrágio vencido = removida com aviso, como hoje). Nada mais.
- Sem o conteúdo novo: nenhum campo aparece; `foto.gd` idêntica à main (critério 10).

## 6. Riscos
| Risco | Proteção |
|---|---|
| O LENÇOL virar "a 2ª arte certa" (ela serve a todas as combinações) | depende do adversário (vale contra quem bate muito); Soberano e Açougueiro continuam travando tudo; critério 9 medido; 1º corte = força do jeito |
| Teto | só entra contra quem trava; medir com 24 jogadores; informar o R1 |
| Cenário que anda pesar na tela | o loop é de camadas (já usamos camadas nas arenas); o UI/UX mede FPS com `--max-fps 30` |
| Absurdo virar bobo | o capitão é sério: ele acredita no mapa. O humor está no pombo, no semáforo e no Osmar na janela. Amostra ao dono antes da folha |
| Originalidade | sem nome, bandeira, roupa ou golpe de pirata conhecido; bandeira própria (âncora com ?); busca por nomes = 0 |
| Adiantar a 11 | a última página fecha a **lenda da cidade**, não a história do vulto; nada de rosto, nome ou John |

---

## 7. Decisões para o dono

| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| D1 | Como a arte entra | **A. Plano B do capuz:** 3ª escolha de 2ª arte de dia (só quando travam o seu jeito) e o plano B automático do vulto à noite | B. 1 uso em toda luta do dia (risco alto no teto, fora do escopo); C. só à noite (risco zero, sem uso de dia) |
| D2 | A passiva da arte | **O LENÇOL:** a cada 4 golpes que ele acerta, o pano cobre o adversário ~1,2 s; "jeito" = K.O. debaixo do pano. Reativa: vale contra quem bate muito | uma esquiva com contra-ataque (fica parecida demais com o Contragolpista) |
| D3 | Soberano e Açougueiro contra O LENÇOL | **Continuam travando tudo** (ganham entrada no tipo novo; nada muda nessas lutas) | O LENÇOL escapa deles ("o jeito que ninguém leu"): mais fantasia, mas vira a escolha óbvia para o campeão nacional |
| D4 | Minigame com O LENÇOL de 2ª arte | **Sorteio igual ao de quem não tem 2ª arte** (sem minigame novo) | um minigame próprio do capuz (é arte principal disfarçada; fora do escopo) |
| D5 | O chefe final | **Capitão Naufrágio**, com o mapa de 1800 (a avenida era rio), o pombo-papagaio e a bandeira da âncora com "?" | o mesmo, sem o pombo (menos arte) |
| D6 | A passiva dele | **A MARÉ:** ondas de 3 ataques, a 3ª é a ONDA avisada, depois a maré baixa; a lição é a **tática** | travar um jeito (repete o Cornélio e o Bento) |
| D7 | O momento | **A AVENIDA VIRA RIO:** bueiros cospem água, o navio desencalha e navega com o ringue no convés; na vitória, a vela vira o lençol e o navio para na frente da padaria | a cidade alaga, mas o navio fica parado (mais barato, bem menos impacto) |
| D8 | A arena | **O convés na Avenida do Rio**, parada na entrada e **navegando** durante a luta (padaria, boteco e a garagem com o Osmar passando) | só o convés parado na avenida alagada |
| D9 | Calibre | **Pesado, ~1,8–2× o Cornélio, 30–50% com a melhor tática, raro ≤ 20%, prévia com 500 sementes**; destrave Cornélio + lenda máxima, 1–2 campanhas depois | mais perto do Cornélio (~1,4×): capítulo final mais curto, menos "absurdo" |
| D10 | Antes ou depois da arte | **Naufrágio primeiro; a arte é o prêmio** (o que o escopo aprovou) | a arte vem do Cornélio e o Naufrágio é a prova dela |
| D11 | Última página | **"A CIDADE DESENHOU":** cada testemunha desenha o vulto de um jeito; o último quadro é a vela no varal; carimbo FIM DA LENDA na capa do álbum | só a página do Naufrágio, sem página coletiva |
| D12 | Desafio raro | **Vencer sem ser pego por nenhuma ONDA** | vencer com 50% da vida |
| D13 | Divisão | **10c1 (Naufrágio) → 10c2 (arte)** | 10c inteira de uma vez; ou arte primeiro (motor escondido, sem nada para o dono jogar) |

## Resumo
- **10c1 — O Naufrágio:** o capitão com mapa de 1800 navega a avenida que já foi rio. Passiva **A MARÉ** (ondas de 3; a 3ª é a ONDA; depois a maré
  baixa; a lição é a tática), visível em 100% das lutas. Momento **A AVENIDA VIRA RIO**: a cidade alaga, o navio sai navegando com o ringue no
  convés, e na vitória a **vela vira o lençol** e o navio estaciona na frente da padaria. Calibre: pesado, ~1,8–2× o Cornélio, 30–50%, raro ≤ 20%,
  prévia de 500 sementes. Fecha a lenda com a página coletiva **"A CIDADE DESENHOU"**, sem revelar o vulto.
- **10c2 — A arte do Gato Preto:** passiva nova **O LENÇOL** (reativa: a cada 4 golpes que leva, cobre o adversário; o jeito é o K.O. debaixo do
  pano). De dia é a 3ª escolha de **2ª arte (plano B)**, "ENSINA: O CAPUZ"; à noite é o plano B automático do vulto. Sem minigame, sem aparelho.
  Soberano e Açougueiro continuam travando tudo. Remedir: Cornélio raro, critério 9, teto (espero +0 a +0,5 ponto); 1º corte = força do jeito.
- 13 decisões (D1–D13), todas com recomendação. As principais: D1 (como a arte entra), D3 (quem trava O LENÇOL), D7/D8 (o momento e a arena que
  anda) e D13 (dividir em 10c1 → 10c2).
