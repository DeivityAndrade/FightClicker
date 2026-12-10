# Fase 10b — Gato Preto mundial: o chefe (propostas para o dono escolher)

Designer de Jogo, 2026-12-10. Branch `fase-10b` (a partir da main `7a971085`, com a 10a integrada). Base: `fase10-escopo.md` (§2 régua de
personagem, §4.2 10b, critérios 4–6), `fase10a-revisao.md` (o que a 10b herda), `fase10a-design.md` (§4, §5, §13 B3), `fase10a-propostas.md`
(formato), `docs/codigo/mapa.md` (motor `scripts/luta.gd`). Nada foi gravado em `data/` nem em código: é só proposta. Nomes são provisórios
(o Roteirista refina depois da escolha).

## Como ler
- O dono escolhe **1 de 3** para o chefe da chave mundial (`night_w3`, o "???" que já está reservado).
- **A proposta A é o chefe com 2 fases na mesma luta** (ideia do dono). B e C são de 1 fase, bem diferentes entre si e da A.
- Todas passam na régua (§2 do escopo): ideia em 2 s, jeito de lutar ligado à ideia, ligação com a história, momento que não muda a luta,
  frase de ficha, nada copiado, arte no padrão do Bento. Sem sangue. Vulto sem rosto e sem nome em todas.
- Todas cabem na **pista do chefe que o Capivarão já fala** no jogo: `tem uma luz no céu / que não é de poste.` Cada proposta diz que luz é essa.
- O Capitão Naufrágio não aparece (guardado para a 10c).
- Não há números finais aqui. "Jeito de lutar" descreve o que o jogador vê; os números saem do simulador no design.

## O que vale para as 3 (herança da 10a)
| Regra | Para o chefe |
|---|---|
| Calibre | chefe do **templo avançado (acima de ~50T)**; **30–50% na prévia** para quem acabou de chegar; desafio raro **≤ 20%** por tentativa; cada combinação medida com o vetor próprio |
| Lição do B3 | a passiva e o momento aparecem em **eventos que toda luta tem** (entrada, 1º ataque dele, 1º golpe do jogador). Nunca "só se a luta passar de X s". Quem chega forte e vence rápido **também vê o chefe** |
| Regras da noite | opcional, relógio parado, `_rng_ronda`, atributos crus (plano B vale), mesma semente = mesmo resultado, prévia honesta, perder só gasta o capuz e dá 1 pista do Capivarão (até 2), gravação única no LUTAR |
| Prêmios | ficha no Dossiê, 3ª página do álbum (normal e rara), troféu normal e raro, título da imprensa, marco no menu, **golpe "da noite"** (só nas noites) |
| Acima dos dois | o chefe é **"de fora da cidade e do mundo comum"**: o Magno e o Nonato vieram até aqui; o chefe é o motivo de eles terem vindo |

---

## PROPOSTA A — CORNÉLIO, "O COELHO QUE TIRA O MÁGICO DA CARTOLA" (2 fases)

### Quem é
- **Ideia (2 s):** o **coelho cinza** que ficou sentado na beira do ringue durante a chave inteira, de braços cruzados e cara de tédio, **é o
  verdadeiro mágico**. O Magno sempre foi o número dele. O truque nunca foi tirar o coelho da cartola: **é o coelho que tira o mágico**.
- **Por que é supervilão mundial acima dos dois:** o Circo Lua Torta é dele. É o ilusionista mais famoso do planeta: foi **ele** que fez a ponte
  da Europa sumir (o Magno só levou a fama). Ele **nunca fala**: responde com cartas que tira da cartola. Ele viu o vulto vencer o Magno e o
  Nonato da beira do ringue. Agora quer o número final.
- **Ligação com a história:** a piada da 10a ("ninguém explica o coelho") vira a resposta. O Roteirista da 10a disse que o coelho era "metade
  da graça"; aqui ele é a graça inteira. O jogador que reparou nele desde o 1º degrau ganha a recompensa.
- **Frase de ficha:** "O QUE FAZ: TIRA MÁGICOS DA CARTOLA HÁ 40 TEMPORADAS. MANIA: NUNCA EXPLICA O TRUQUE. NEM O PRÓPRIO."
- **Nome / apelido / anônimo:** CORNÉLIO / O COELHO DA LUA TORTA / O DA CARTOLA DE VERDADE.
- **Fala (em carta, não em balão):** entrada da fase 2: carta `agora é a minha vez.`; derrota dele: carta `bravo.` (e ele aplaude devagar).
- **A luz no céu (pista do Capivarão):** a **Lua Torta**, a lua falsa do circo, uma lanterna enorme de papel e arame que o coelho pendura sobre
  cada cidade onde se apresenta. Ela fica escondida pela lona até a fase 2.

### Como a luta funciona (as 2 fases)
1. **Fase 1, o Magno "com tudo":** o mesmo Magno, agora de casaca dourada (o coelho ajudando por trás). Mesma passiva da 10a (`adv_sumico`,
   cartola treme, SUMIU!), força subida para o templo. É o "aquecimento" que o jogador já conhece.
2. **Virada (relógio parado, letreiro):** o Magno cai. O coelho **se levanta pela primeira vez na chave inteira**, pega a cartola do chão, e
   **guarda o Magno dentro dela** (o truque ao contrário). Puxa uma corda: a lona do circo inteira sobe (ver "momento").
3. **Fase 2, o Cornélio:** a vida do jogador **continua de onde parou** (estilo Dark Souls: o que você gastou no Magno pesa). O coelho tem
   barra de vida nova.
- **Mesma semente:** a luta é decidida **inteira no LUTAR**, com 1 semente só: o sorteio da fase 2 continua o da fase 1. Fechar no meio não muda
  nada (gravação única, como hoje).
- **Prévia honesta que soma as duas:** a prévia roda a luta inteira (fase 1 + fase 2) nas 200 sementes e mostra **um número só**, com a linha
  "2 FASES". Na 1ª vez a fase 2 aparece como "???" (o número já conta com ela: honesto, mas a surpresa fica). Depois de ver o coelho, a prévia
  abre em 2 linhas: "FASE 1: x% · FASE 2: y% · TOTAL: z%".
- **Perder na fase 1 ou na fase 2 é a mesma derrota** (gasta o capuz, REVANCHE, pista). Quem perde na fase 1 vê o coelho **se levantar e
  sentar de novo** com a carta `ainda não.` (todo mundo vê o coelho reagir, B3).

### A passiva e como aparece em TODA luta
- **Fase 1 (Magno):** a mesma da 10a, já provada pelo B3 (lençol na entrada e sumiço no 1º ataque dele em 100% das lutas).
- **Fase 2 (Cornélio), "JÁ VI ISSO":** ele assistiu tudo. **Trava o jeito principal do jogador** (a trava de jeito que o motor já tem, a do Bento,
  **sem a guarda**). Quem tem plano B escapa dela, como contra o Bento.
  - **Em toda fase 2:** ao entrar, ele **tira da cartola uma carta com o desenho do golpe principal do vulto** (o ícone da arte do jogador) e
    mostra para a plateia. 100% das fases 2 têm.
  - **Na luta:** cada golpe que a trava segura mostra a carta e o sinal **JÁ VI!** (o mesmo caminho do SUMIU!/ATRAVESSOU).
  - **Quem vence também vê:** como toda vitória passa pela fase 2, **todo vencedor vê o coelho lutar**. Isso resolve o R5 da 10a (o Magno
    "pulado" por quem chega forte): aqui o Magno rápido só adianta o coelho.
- **Pistas da revanche (Capivarão):** 1) `o coelho pisca\nantes de puxar a carta.` → a trava afrouxa; 2) `o baralho dele\ntem carta repetida.` →
  afrouxa mais. Só à noite, prévia honesta.
- **Desafio raro:** **VENÇA AS 2 FASES COM 40% DA VIDA** (a vida que sobra do Magno conta: é raro de verdade).

### O momento visual de impacto
- **A lona voa.** Com o Magno guardado na cartola, o coelho puxa a corda do mastro e **a lona inteira do circo sobe como o lençol do Magno**,
  em câmera lenta, e vai embora no vento da noite. Por baixo dela aparece **o céu aberto da cidade** e, pendurada lá no alto, a **Lua Torta**
  acendendo (amarela, torta, enorme). Os refletores do circo viram todos para o coelho. É o lençol da 10a **em escala de céu**.
- **Na derrota dele:** a Lua Torta se apaga, o coelho tira da cartola **a lua de verdade** e devolve ao céu (ela estava guardada; ninguém tinha
  reparado que faltava). Ele aplaude o vulto devagar. Depois tira o Magno da cartola, zonzo, e os dois saem de mãos dadas.
- **Duração:** virada ≤ 5 s na 1ª vez, ≤ 2 s depois (pulável). Não muda a luta.

### A arena (com profundidade e lógica)
- **Fase 1: o Circo Lua Torta da 10a** (já pronto): picadeiro-ringue, trapézio parado, cortina, cadeira do coelho.
- **Fase 2: o mesmo circo sem a lona.** O chão do picadeiro e as cordas continuam iguais (o jogador sabe que é o mesmo lugar). O que muda é o
  que envolve:
  - **Frente:** a cadeira vazia do coelho e as primeiras fileiras da arquibancada de madeira.
  - **Meio:** o ringue-picadeiro, com os **2 mastros da tenda** de pé e as cordas soltas subindo para o céu.
  - **Fundo:** o **terreno baldio** onde o circo está montado: trailers do circo com janelinhas acesas, o caminhão com o nome pintado, o
    trapézio agora pendurado só nos mastros.
  - **Longe:** telhados da cidade, a caixa-d'água do bairro, o viaduto, a lona voando pequena no céu e a **Lua Torta** presa num **cacho de
    balões de lona amarrado no caminhão** (é assim que o circo a pendura em cada cidade: tem corda, tem nó, tem lógica).
- Nada solto: tudo o que se vê é do circo ou da cidade em volta dele.

### Risco técnico — **ALTO (o maior dos 3)**
- **Motor:** hoje cada luta começa com as 2 vidas cheias. A fase 2 precisa de **"vida inicial do jogador"** como entrada do motor, nas 6 funções
  de rodar a luta (`_rodar_base`, `_rodar_arte`, `_rodar_shin`, `_rodar_contra`, `_rodar_cima` e `_rodar_clinch`). É uma
  mudança pequena por função, mas mexe no coração do jogo: a foto (`foto.gd`) tem que provar que nada muda nas outras lutas.
- **Prévia:** 2 lutas por semente (fase 1 + fase 2): o custo dobra (400 rodadas em vez de 200). Já roda em segundo plano; é aceitável.
- **Tela:** 2 barras de vida do adversário, troca de sprite com relógio parado, letreiro da fase 2, eventos da luta em 2 blocos, "motivo da
  derrota" que diz em qual fase caiu.
- **Casos exatos:** o dobro (fase 1 e fase 2) no `tests/data/fase10b_casos.json`.
- **Arte:** folha completa nova só do coelho (de pé, lutando; o sentado já existe) + a arena sem lona + a lona voando + 2 luas. O Magno da
  fase 1 é o da 10a com casaca nova (só troca de cor).
- **Plano B se o motor apertar:** a fase 2 começa com a **vida cheia** de novo. Aí a chance total é só "fase 1 × fase 2", **sem mexer no
  motor** (honesta por conta). Perde a tensão do Dark Souls, mas mantém o visual e a surpresa. Recomendo tentar a vida que continua e cair
  para este plano só se a foto não fechar.

### Prêmios (sugestão)
- **Página do álbum:** "A NOITE EM QUE A LUA ERA DE PAPEL", desenhada pelo **vendedor de espetinho** (o mesmo do Magno, que agora entendeu tudo).
  A piada: ele desenhou o coelho de cartola **e o vulto dentro da cartola** (errado).
- **Golpe da noite:** **"O LENÇOL"**: o vulto se cobre com a capa e aparece do outro lado (o truque que ele viu duas vezes).

---

## PROPOSTA B — O VISITANTE, "O HOMEM QUE VEIO DE CIMA FANTASIADO DE HOMEM"

### Quem é
- **Ideia (2 s):** um **disco voador** pousa no campinho de várzea e desce dele **um "homem" com uma fantasia de borracha de terráqueo**
  muito mal feita: máscara de gente com o bigode de cabeça para baixo, 3 dedos na luva, zíper nas costas, **antena furando o chapéu**. Ele
  acha que está disfarçado. Ninguém tem coragem de contar.
- **Por que é supervilão mundial acima dos dois:** ele veio de longe **de verdade**. Recebeu a lenda do vulto pelo rádio (a notícia passou do
  oceano e **saiu do planeta**) e veio desafiar "o campeão da noite da Terra". Já lutou com campeões de outros lugares que ninguém conhece.
- **Ligação com a história:** é o **espelho do Capivarão**: os dois estão presos numa fantasia com zíper. O Capivarão é o único que olha para
  ele e entende na hora. E ele pousa no **campo do Brejo F.C.**, o time onde o Capivarão era mascote.
- **Frase de ficha:** "O QUE FAZ: VEIO DE MUITO LONGE PARA UMA LUTA SÓ. MANIA: CUMPRIMENTA TODO MUNDO COM A MÃO ERRADA."
- **Nome / apelido / anônimo:** O VISITANTE / O DO DISCO NO CAMPINHO / O HOMEM DA FANTASIA.
- **Fala (balão, letras certinhas demais):** entrada: `saudações, terráqueo\ncomum como eu.`; derrota: `vou contar\nlá em cima.`
- **A luz no céu (pista do Capivarão):** o **disco voador**, parado sobre o campinho, com a luz de baixo acesa.

### A passiva e como aparece em TODA luta
- **"BORRACHA":** a fantasia é de borracha grossa.
  - **No 1º round, o soco quica** (a guarda que o motor já tem, por rounds, como o Nonato; número cinza e sinal **BOING!**). Todo jogador bate
    no 1º round, então **100% das lutas** mostram a borracha.
  - **Não dá para agarrar borracha:** trava parcial nos **jeitos de agarrar** (JJ Finalização, JJ Por cima, MT Clinch). Quem agarra vê
    **ESCORREGOU!**. Os jeitos de bater (Boxe e Canela) não sofrem a trava. É o 1º chefe da noite em que **o plano B de bater importa**
    para quem é de agarrar (bom ensaio para a arte do Gato Preto na 10c e para os torneios).
- **Visível sempre, além da passiva:** no 1º golpe que ele leva, a **máscara escorrega de lado** e mostra um pedaço de pele verde brilhando
  embaixo (ele arruma rápido). Só tela, em toda luta.
- **Pistas da revanche:** 1) `o zíper dele\né igual ao meu.` → a borracha cede mais cedo; 2) `ele molha a fantasia\npra não esquentar.` →
  a trava de agarrar afrouxa.
- **Desafio raro:** **VENÇA SEM A MÁSCARA CAIR** = vença com 70% da vida (luta limpa; a máscara cai se ele apanhar muito, e ele não quer
  ser visto).

### O momento visual de impacto
- **O bairro apaga em onda.** Na entrada, os postes da rua se apagam **um por um**, da caixa-d'água até o campinho, como se alguém passasse a
  mão. Os refletores velhos do campo, quebrados há anos, **acendem sozinhos** em verde. Então o disco desce em silêncio, a luz de baixo pinta
  um **círculo perfeito na grama** (vira o ringue), e ele desce pela escadinha do disco, ajeitando a gravata.
- **Na derrota dele:** ele sobe a escadinha devagar, acena com a mão errada, o disco sobe e **os postes voltam a acender em onda**, na ordem
  contrária. A última luz que acende é a da janela da Dona Neide.
- Entrada ≤ 4 s, pulável, ≤ 1,5 s depois da 1ª vez. Não muda a luta.

### A arena (com profundidade e lógica)
- **Campo do Brejo F.C., à noite:**
  - **Frente:** o **alambrado** do campo (tela de arame com buraco remendado) e um banco de reserva de madeira.
  - **Meio:** o **círculo central** do campo, onde a luz do disco queimou a grama em um anel perfeito. Ele vira o ringue: cordas amarradas
    nas **traves de dois gols portáteis** e em estacas (alguém do bairro improvisou, como no Ringue da Lua).
  - **Fundo:** a **arquibancada de madeira** de 3 degraus com gente do bairro de pijama olhando, o placar de pintura à mão
    ("BREJO 0 x 0 ???"), os refletores verdes em postes de ferro.
  - **Longe:** as casas do morro com janelas apagadas, a caixa-d'água e, em cima de tudo, o **disco** parado com a luz descendo.
- Lógica: o campo é o único lugar plano e vazio do bairro onde cabe um disco. Tudo o que está lá é de um campo de várzea.

### Risco técnico — **BAIXO a MÉDIO**
- **Motor:** nada novo. Guarda por rounds (do Nonato) + trava parcial por jeito (a do Açougueiro/Magno). Plano B já existe.
- **Tela:** onda de postes apagando (camadas com luz, já existe acender luz por luz no Ginásio do Nonato) e o círculo de luz.
- **Arte:** folha completa do Visitante com quadros da máscara escorregando, o disco, a arena nova com 4 camadas.
- **Risco de história (o maior desta proposta):** um disco voador é **muito absurdo**. Pode roubar a força do chefe final da 10c (o capítulo
  final tem que ser o mais absurdo da noite). O Diretor precisa aprovar que o Naufrágio, depois disso, ainda pareça "mais".
- **Originalidade:** "ser de fora numa fantasia de gente" é um tema comum; aqui é **fantasia de borracha de loja, com zíper**, ligada ao
  Capivarão. Nenhum visual de alienígena conhecido (sem cabeça grande cinza de olho preto, sem roupa preta de agente). O Diretor revisa.

### Prêmios (sugestão)
- **Página do álbum:** "O JOGO QUE NINGUÉM APITOU", desenhada pelo **garoto do pão**. A piada: ele desenhou o disco **como uma bola de
  futebol gigante** e anotou o placar "VULTO 1 x 0 DISCO".
- **Golpe da noite:** **"APAGA-POSTE"**: o vulto passa e a luz em volta apaga por um instante (a lição de quem veio de cima).

---

## PROPOSTA C — VALTER COMETA, "O CAÇADOR DE CAPUZES"

### Quem é
- **Ideia (2 s):** um aviador de **mochila a jato**, capacete de couro com óculos, jaqueta de piloto cheia de remendos de 31 países e um
  **cinto onde estão pendurados 31 capuzes** de 31 lendas da noite de 31 cidades. Ele quer o 32º. Ele chega **voando, como um cometa**.
- **Por que é supervilão mundial acima dos dois:** é o **único que veio pelo vulto**, não pela fama: ele **caça lendas noturnas** pelo mundo
  e leva o capuz de cada uma. O Magno e o Nonato vieram lutar; o Cometa veio **acabar** com a lenda. É o vilão "de verdade" no sentido de
  quadrinho (plano, troféus, monólogo curto), tratado com seriedade.
- **Ligação com a história:** o capuz é o símbolo do jogo (o capuz no prego, 1 capuz = 1 noite, a viseira do Ringue). Um homem que coleciona
  capuzes é a ameaça mais direta à lenda. As páginas do álbum mostram a cidade com medo de perder o "seu" vulto.
- **Frase de ficha:** "O QUE FAZ: JÁ LEVOU O CAPUZ DE 31 LENDAS EM 31 CIDADES. MANIA: CHEGA ANTES DO CONVITE E VAI EMBORA ANTES DO AMANHECER."
- **Nome / apelido / anônimo:** VALTER COMETA / O CAÇADOR DE CAPUZES / O HOMEM DO RASTRO.
- **Fala:** entrada: `trinta e dois.\nnúmero redondo.`; derrota: `fica com o seu.\neu volto a pé.`
- **A luz no céu (pista do Capivarão):** o **rastro da mochila a jato**, uma risca de luz laranja que cruza o céu da cidade como estrela cadente.

### A passiva e como aparece em TODA luta
- **"SEM SOMBRA":** a mochila dele joga luz forte o tempo todo. O vulto **perde a sombra** e esquiva menos: **−X% de agilidade do vulto na
  luta** (a mesma conta simples que a pista do Magno usa, só que no outro lado: o vetor muda antes da luta, prévia honesta, sem peça nova no
  motor).
  - **Em toda luta:** o vulto **não tem sombra no chão** do início ao fim (a sombra de todo lutador some quando ele liga a mochila). 100%.
  - **No 1º ataque dele (toda luta):** ele **mergulha do alto** com o jato aceso (o golpe vem de cima, só animação do evento que o motor já
    gera; acerto, crítico ou erro como o evento diz). Sinal **MERGULHO!**.
  - Cada esquiva do vulto que falha mostra **SEM SOMBRA** (o sinal da passiva).
- **Pistas da revanche:** 1) `o jato dele\npisca quando esquenta.` → o corte de agilidade cai pela metade; 2) `ele tem medo\nde altura. juro.` →
  o corte some quase todo.
- **Desafio raro:** **VENÇA SEM PERDER O CAPUZ** = vença antes do 3º round (ele tenta arrancar o capuz quando a luta cansa).

### O momento visual de impacto
- **O cometa riscando o céu.** Na entrada, uma risca laranja cruza o céu de ponta a ponta, **dá uma volta inteira em torno da torre** deixando
  um anel de fumaça brilhante, e desce em espiral. Ele pousa no meio do ringue, a laje treme, os 31 capuzes balançam no cinto. Ele abre a
  jaqueta e mostra **um gancho vazio** no cinto, com uma plaquinha: "32".
- **Na derrota dele:** a mochila engasga, ele tira o cinto devagar e **solta os 31 capuzes ao vento**. Eles voam sobre a cidade como
  pipas (cada um volta para a sua cidade, a página do álbum mostra isso). Ele desce pela escada da torre, a pé.
- Entrada ≤ 4 s, pulável, ≤ 1,5 s depois da 1ª vez. Não muda a luta.

### A arena (com profundidade e lógica)
- **Topo da torre da rádio velha da cidade:**
  - **Frente:** a **grade de ferro** da plataforma, com a placa enferrujada "RÁDIO 9 — PROIBIDO SUBIR".
  - **Meio:** a **plataforma de manutenção** da torre, chão de chapa de ferro com rebite, cordas do ringue presas nos **pés da antena**
    (a estrutura de treliça que sobe e sai da tela). A escada de marinheiro chega **por dentro da torre** até um alçapão no chão (é por onde o
    vulto subiu e por onde o Cometa sai no fim: a escada tem começo e fim).
  - **Fundo:** a antena subindo com as **luzes vermelhas de aviso para avião** piscando de 2 em 2 segundos (é a luz que toda torre tem, e
    ela dá ritmo à arena). Fios descendo até o chão.
  - **Longe:** a cidade inteira vista de cima, em 3 camadas (bairro, centro, as montanhas do templo bem no fundo), e o **anel de fumaça
    laranja** que o Cometa deixou, desfazendo-se devagar no céu.
- Lógica: a torre é o ponto mais alto da cidade, o único lugar onde quem chega voando pousa e de onde se vê tudo. O vulto sobe pela escada
  interna; nada flutua.

### Risco técnico — **BAIXO**
- **Motor:** nada novo. O corte de agilidade do vulto é feito no vetor antes da luta (a mesma conta do `agility_cut` do Magno). A prévia já
  usa o vetor que vai lutar.
- **Tela:** sombra do lutador desligada (1 interruptor), o mergulho no 1º ataque (troca de posição curta, como o "reaparecer" do Magno), a luz
  vermelha da antena (1 camada piscando), o rastro no céu.
- **Arte:** folha completa do Cometa (mochila com chama animada, cinto com 31 capuzes de cores e formas diferentes), arena nova.
- **Risco de jogo:** cortar a agilidade do vulto pesa mais em quem depende dela (Boxe Mão rápida, como no Magno). O design mede cada
  combinação e, se uma ficar abaixo de 30%, ajusta o corte por jeito.
- **Originalidade:** "homem com mochila a jato" e "caçador de troféus" são arquétipos comuns. Nenhum nome, uniforme ou capacete conhecido:
  jaqueta de remendos, capacete de couro de aviador antigo, cinto de capuzes (ideia nossa).

### Prêmios (sugestão)
- **Página do álbum:** "A NOITE DOS 31 CAPUZES", desenhada pela **Dona Gilda** (4º andar, vista boa da torre). A piada: ela desenhou os 31 capuzes
  voando, todos com cara de gato.
- **Golpe da noite:** **"MERGULHO DO TELHADO"**: o vulto cai de cima no adversário (o golpe que ele aprendeu apanhando).

---

# Comparação rápida
| | A — Cornélio (2 fases) | B — O Visitante | C — Valter Cometa |
|---|---|---|---|
| Em 1 linha | O coelho da plateia era o mágico de verdade: guarda o Magno na cartola e luta | Ser de fora numa fantasia de borracha de gente, pousado no campinho | Aviador de mochila a jato que caça os capuzes das lendas do mundo |
| Luz no céu | a Lua Torta (lua falsa do circo) | o disco voador | o rastro do jato |
| Passiva | fase 1: sumiço do Magno; fase 2: "JÁ VI ISSO" (trava o jeito principal, plano B escapa) | "BORRACHA": guarda no 1º round + trava nos jeitos de agarrar | "SEM SOMBRA": vulto com menos agilidade, mergulho no 1º ataque |
| Visível em toda luta | lençol na entrada; carta com o golpe do vulto na fase 2; todo vencedor vê o coelho | BOING! no 1º round; máscara escorrega no 1º golpe | vulto sem sombra; MERGULHO! no 1º ataque dele |
| Momento | a lona do circo voa e aparece a Lua Torta; a lua de verdade volta da cartola | o bairro apaga em onda e o disco desce | o cometa dá a volta na torre; 31 capuzes soltos ao vento |
| Arena | Circo Lua Torta (fase 1, já pronto) → o mesmo circo sem lona, céu aberto | campo de várzea do Brejo F.C. | topo da torre da rádio velha |
| Tom | absurdo sério, surpresa, recompensa quem reparou no coelho | o mais absurdo e o mais engraçado | o mais "supervilão de quadrinho", direto, um pouco sombrio |
| Risco técnico | **alto** (vida do jogador passa de uma fase à outra no motor; 2 barras; prévia dobrada) | baixo a médio | baixo |
| Risco de história | usa o Magno de novo (mas com sentido) | pode tirar a força do chefe final da 10c | nenhum grande |
| Arte nova | coelho de pé + arena sem lona + lona e luas | Visitante + disco + arena | Cometa + arena |

# Recomendação do Designer
**Proposta A, o Cornélio com 2 fases.**
- É a ideia do dono e é a que mais dá o "nossa": a lona do circo subindo e a Lua Torta acendendo é o lençol da 10a em escala de céu.
- **Fecha a chave como uma história só:** o coelho estava lá desde o 1º degrau. Quem reparou ganha o prêmio; quem não reparou leva a surpresa.
- **Resolve os 2 avisos da revisão da 10a:** o B3 (o chefe aparece em toda luta: todo vencedor passa pela fase 2) e o R5 (quem vence o Magno
  rápido agora só chega mais cedo ao coelho).
- **Gasta menos arena:** a fase 1 usa o circo pronto; a fase 2 é o mesmo picadeiro com o céu aberto (e isso é justamente o visual de impacto).
- O preço é o **risco técnico alto** (o motor precisa aceitar "vida inicial do jogador"). Há um plano B honesto e sem mexer no motor (fase 2 com
  vida cheia, chance = fase 1 × fase 2) caso a foto não feche.

**Se o dono preferir 1 fase:** **C, o Cometa**: o vilão mais direto ("ele quer o seu capuz"), arena com a melhor vista da cidade e o menor
risco. **B, o Visitante**, é o mais engraçado, mas recomendo só se o Diretor confirmar que a 10c ainda consegue ficar acima de um disco voador.

## Checagem de originalidade
Busca mental (o Diretor repete) em "Cornélio", "Lua Torta", "Visitante", "Brejo", "Valter Cometa", "Caçador de Capuzes", "Rádio 9": nenhum
nome de herói, vilão, lutador ou filme conhecido. Coelho de mágico, disco voador e aviador de mochila a jato são **arquétipos comuns**, sem
roupa, golpe ou rosto icônico de nenhuma obra. O coelho é cinza, de orelha caída e olho de tédio (o desenho da 10a), sem trejeito de coelho de
desenho animado conhecido. Sem sangue em nenhuma proposta.
