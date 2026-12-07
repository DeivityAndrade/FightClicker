# 9b: conceito da liga mundial e do campeão mundial

Dono: Roteirista. Só texto e ideia; não toquei em `data/` nem em código. Os "jeitos travados" abaixo são **sugestões** de cada personagem; quem decide é o Designer.
Tom: o mundial é a ponte. O dia ainda é esporte (estádio, TV), mas o campeão já parece saído de história de bar. Sem urso, sem monge, sem ciborgue (Fase 10).
Padrão dos textos existentes (`league_national.json`): nome, apelido "O ...", descrição de 1 linha, `entry` e `loses_line`.

## 1. O campeão mundial (3 propostas)

Regra comum: ele não é o James (o rival fica fora da liga) nem o Açougueiro (Câmara Fria). Cada proposta confirma **uma história que o Osmar já contou de verdade** (ver §3), para o jogador dizer "ah, era isso".

### Proposta A: Ladislau Prumo, "O Poste" (RECOMENDADA)
- **Confirma:** "eu apanhei de um poste." (`cl_derrota_2`, a fala mais ouvida do jogo, porque sai em derrota repetível).
- **De onde veio:** de uma cidade portuária que ninguém acha no mapa. Anda sempre de pé, parado, a vida inteira. Há 30 anos é campeão mundial sem dar um passo para trás.
- **Jeito de lutar / o que trava (sugestão):** não sai do lugar e não se mexe quando você bate. Trava **Contragolpista** (não há erro dele para esperar). Para o plano B importar, 1 tática sempre sobra.
- **Visual (3 linhas):**
  1. Muito alto e muito reto, quase um cabo: silhueta de coluna, ombros estreitos, nenhum balanço.
  2. Camiseta cinza-chumbo e calção sem marca; só uma fita amarela de sinalização amarrada na cintura.
  3. "Momento": ao entrar, a luz do estádio cai e só um facho fica sobre ele, como lâmpada de rua que pisca uma vez. Não muda a luta.
- **2 falas:** entrada: "Não precisa gritar. Eu já estava aqui." / derrota: "Primeira vez que me derrubam. A calçada não conta."
- **Osmar na prévia (1 fala):** "esse é o poste.\neu não menti. eu só era novo."
- **Absurdo mas crível:** o Osmar, jovem, levou uma surra no escuro de um homem tão parado e tão alto que confundiu com poste. É piada de bar, e é um senhor muito alto e muito firme, de verdade. Rig próprio (alto e fino) dá silhueta única ao Diretor de Arte.

### Proposta B: Genésio Escala, "O Mesmo Cara"
- **Confirma:** "eu caí em três países." (`cl_primeira_derrota`): em todos eles, foi o mesmo homem.
- **De onde veio:** de lugar nenhum; está em toda liga, em todo país, sempre "de passagem". Carrega uma mala de adesivos de bandeiras que não existem.
- **Jeito de lutar / o que trava (sugestão):** cada round usa o "estilo da casa" de um país. Trava **um jeito diferente por round** (a mudança precisaria de regra nova do Designer; se for caro, trava só **Clinch**).
- **Visual (3 linhas):**
  1. Magro, bronzeado de viagem, sorriso de quem já viu você antes.
  2. Casaco de couro cheio de remendos de bandeiras inventadas e uma mala velha encostada na corda.
  3. "Momento": carimbo de passaporte (SAÍDA/ENTRADA) estampa na tela quando ele entra.
- **2 falas:** entrada: "Osmar mandou outro? Tô de passagem." / derrota: "Carimbo novo no passaporte. Vocês."
- **Osmar na prévia:** "três países. era sempre\no mesmo cara. sempre."
- **Absurdo mas crível:** um veterano de circuito que pega todas as ligas do mundo; o absurdo é só ele aparecer em todo lugar.

### Proposta C: Cirilo Traço, "A Massa"
- **Confirma:** "no meu tempo era cimento num saco de batata." (`cl_compra_3`): o saco era dele; foi quem inventou o treino.
- **De onde veio:** de obra. Carregou cimento por 20 anos e virou campeão por acidente. O Osmar ajudou a carregar um saco no começo.
- **Jeito de lutar / o que trava (sugestão):** o soco dele "pega": quem demora, endurece (a luta trava). Trava **Por cima** (ele não deixa ser derrubado, vira concreto no chão).
- **Visual (3 linhas):**
  1. Largo, mãos enormes cobertas de pó branco, bigode de gesso.
  2. Macacão de obra cortado como calção, capacete amarelo pendurado na cintura, luvas de lona.
  3. "Momento": uma nuvem de pó de cimento sobe do chão ao entrar e o ringue fica cinza por 1 segundo.
- **2 falas:** entrada: "Demora e eu endureço. Anda." / derrota: "Todo concreto trinca. Só demora."
- **Osmar na prévia:** "o saco de batata era dele.\ninventou o treino. ficou duro."
- **Absurdo mas crível:** alguém que treinou com peso de obra e virou campeão. O absurdo é o pó e o "endurece".

**Recomendo A (o Poste).** Motivos: a frase é a mais ouvida do Osmar, a silhueta é a mais fácil de ler no pixel art (alto e reto contra o corpo comum de todos os outros) e a piada se explica sozinha. B é a mais engraçada, mas pede regra nova de luta. C parece o "tanque" que o Seu Muralha e o Jequitibá já fazem. B fica para a 9c ou 10 como história de templo (carimbos).

## 2. Liga, arena e adversários mundiais

### Liga e arena
| Item | Nome | Nota |
|---|---|---|
| Liga | **LIGA MUNDIAL** | Curto, paralelo a LIGA NACIONAL. Linha de convite: "O MUNDO INTEIRO VAI ASSISTIR. SEM PRESSÃO." |
| Arena (recomendada) | **ESTÁDIO DAS MIL BANDEIRAS** | Bandeiras inventadas, mundo todo na arquibancada. Texto de arena: "TEM TELÃO E TEM TRADUTOR." |
| Alternativas | ESTÁDIO DO MUNDO TODO; ARENA PORTO FRANCO | |
| TV | **MUNDOVISÃO** | Se o telão precisar de nome na arte. |
| Cinturão | **CINTURÃO MUNDIAL** | Frase de fim: "TEMPLO NA MONTANHA LIBERADO" (do escopo). |

### Adversários antes do campeão (3 + 1 reserva, cada um com jeito diferente)
Nacional já trava Contragolpista (Lince) e Canela (Jequitibá). Aqui cada um trava outro jeito, para o plano B importar.

| # | Nome | Apelido | Quem é (1 linha) | Trava (sugestão) | Entrada |
|---|---|---|---|---|---|
| M1 | Cássio Trinco | O Cadeado | Prende o pulso antes do soco sair. | Mão rápida | "Solta a mão. Vamos ver quem abre primeiro." |
| M2 | Marisol Maré | A Maré | Vai e volta: quando você chega, ela já saiu. | Clinch | "Chega perto. Eu volto." |
| M3 | Bartolomeu Eixo | O Pião | Gira tanto que você erra o lado. | Por cima | "Qual é a frente? Boa pergunta." |
| M4 (reserva, se couber) | Ofélia Rebite | A Costureira | Prende o braço e fecha o assunto. | Finalização | "Fico quietinha. Costuro rápido." |

Se for só 3 antes do campeão: M1, M2, M3. M4 é para se o Designer quiser o 4º.
Dica de ordem de dificuldade: Cadeado (boxe), Maré (muay thai), Pião (jiu-jitsu) varia as 3 artes; o campeão Prumo trava o Contragolpista de novo (boxe), mas de forma diferente (nada para esperar).

## 3. Histórias do Osmar: o que já foi contado

Já estão no jogo (`data/dialogos.json` e `fase6a-textos.md`, que as chama de "semente do Arco 5"):
| História | Onde | Estado |
|---|---|---|
| "eu apanhei de um poste." | `cl_derrota_2` (repetível, derrota) | **ideal para a 9b** (Proposta A) |
| "eu caí em três países." | `cl_primeira_derrota` (única) | candidata (Proposta B) ou 9c |
| "no meu tempo era cimento num saco de batata." | `cl_compra_3` (garagem) | candidata (Proposta C) ou 9c (objeto: um saco furado) |
| "eu lutei de todo jeito." / "no meu tempo era só apanhar e aprender." | `cl_arte_3` / `cl_arte_4` | 9c (mural das artes) |
| "o kid caiu? então guardei um chute pra você." | `cl_muay_thai` (7b1) | já virou o Muay Thai; não reaproveitar |
| Foto: "Osmar, bem antes das histórias." | objeto `old_photo` | 9c (a foto pode ganhar um par no templo) |
| 9a2: os mentores não contam história própria | `fase9a2-textos.md` | livre |

**Recomendação de divisão (sem estragar a 9c):**
- **9b** confirma **só 1** história, a que o campeão carrega. Com a Proposta A: o **poste**.
- **9c (templo)** fica com as outras: o **saco de batata com cimento** (objeto), os **três países** (carimbos/etiquetas de mala), o **lutei de todo jeito** (mural) e a **foto bem antes das histórias**. Já dá os 3 objetos exigidos pelo critério 15.
- **Fora da 9b e da 9c:** "guardei um chute" já foi gasto; **urso, monge e mestres impossíveis** ficam para a Fase 10 (o Osmar ainda não os mencionou, e não vale contar na 9b para não adiantar).
- Cuidado de tom: na 9b o Osmar ri ("eu não menti"); na 9c ele fica quieto diante dos objetos. Duas reações diferentes para a mesma semente.
- Fala do James na prévia (opcional, escopo §3.2): "Vi o poste. Eu teria estudado melhor." Uma linha, respeito sem virar parceiro.
