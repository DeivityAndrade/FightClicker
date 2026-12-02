# Três minigames novos: ideias do dono (antes do escopo)

Anotado pelo Produtor em 2026-12-02. O dono não gostou da **Panfletagem** (7a2): "não dá pra entender", "muito difícil".
Ele propôs 3 minigames, um para cada jeito de lutar. Não é para agora; entra numa fase futura, se fizer sentido.
Este arquivo é a base para o Diretor escrever o escopo quando chegar a hora.

## Como os minigames de hoje funcionam (o que os novos herdam)
- O **seu Osmar convida** de vez em quando (balão IR). Ignorar e ir não custam nada; relógio da campanha parado; ~35 s de jogo; SAIR leva o que já fez.
- Tela própria, sempre opcional (regra do dono, 7a).
- Lógica pura separada da tela (`scripts/minigame_*.gd`, sorteio só na criação), números em `data/minigames.json`, simulador em `tools/sim/`.
- **Teto:** somando todos os minigames, no máximo 10% de vantagem para quem joga tudo com nota máxima.
- Prêmios de hoje: Choque = treino da arte + AQUECIDO; Panfletagem = FAMA (e o recorte do vulto mascarado, marco `black_cat_rumor_heard`).

## 1. PONTO FRACO (Boxe e Muay Thai)
**Ideia do dono:** como os pontos que brilham na madeira quando se bate com a picareta: o jogador vê o saco (ou o boneco), aparece
por pouco tempo um ponto para clicar; acertar dá um golpe a mais. ~30 pontos ou mais em 30 s; quanto mais acerta, mais ganha.

**Como fica no jogo**
- Saco no meio da tela (a mesma arte da sala, maior). Aparece uma **marca de alvo** num lugar do saco por ~1 s, depois some.
- Clique na marca = **golpe limpo** (número grande, como o crítico do P1a). Clique fora = golpe comum, pequeno. Sem punição forte: errar só não dá o extra.
- **Sequência:** acertos seguidos aceleram as marcas e aumentam o bônus (fácil de começar, difícil de dominar).
- **Por arte:** Boxe = marcas pequenas e rápidas na altura da cabeça e do tronco; Muay Thai = marcas maiores e mais lentas, com a canela (a 3ª seguida vira o **chute rodado**, ligando com o trunfo CANELA do P1b).
- **Prêmio:** treino nos atributos da arte, ou FAMA se ele substituir a Panfletagem (ver "Decisões").

## 2. PEGADA (Jiu-jitsu)
**Ideia do dono:** como a barra da pescaria em jogos de fazenda: um marcador sobe e desce e o jogador tem de se manter em cima dele.
Puxado para o Jiu-jitsu, como a luta de chão dos jogos de luta. Melhor de 3.

**Como fica no jogo**
- Barra vertical ao lado dos dois lutadores no chão (usa a animação de chão do P1a: raspar, passar, montar, finalizar).
- O **marcador do adversário** foge para cima e para baixo; o jogador **segura o clique para subir a sua faixa e solta para descer**.
- Faixa em cima do marcador = a **barra de posição** enche; fora dela, esvazia. Cheia = troca de posição (guarda → passagem → montada → **finalização**).
- **Melhor de 3:** cada rodada termina na finalização ou quando a barra zera. Adversários mais fortes = marcador mais nervoso, faixa menor.
- **Prêmio:** treino da arte + AQUECIDO (ou bônus próprio de chão), como o Choque.
- Observação: o Choque do Jiu-jitsu já é "segurar e soltar"; a Pegada o **substituiria** para o Jiu-jitsu, em vez de somar mais um.

## 3. KIME (Karatê)
**Ideia do dono:** como a barra do pênalti nos jogos de futebol antigos: um ponteiro vai e volta; no meio há uma área verde, perto dela amarelo,
longe vermelho. O jogador tem de clicar na hora certa.

**Como fica no jogo**
- O tema que casa com o Karatê é **quebrar tábuas (tameshiwari)**: uma pilha de tábuas na frente do lutador e a barra embaixo.
- Verde = quebra a pilha toda; amarelo = quebra parte; vermelho = a mão bate e volta (sem dor exagerada; cômico, no tom do jogo).
- Cada acerto aumenta a pilha e a velocidade do ponteiro. A pilha cresce com a fase: tábua → telha → tijolo → (no Absurdo) coisas impossíveis.
- **Diferença para o Choque do Muay Thai** (que já é "bater no tempo"): aqui é **um clique só por vez, precisão máxima**, não ritmo.
- **Problema:** o jogo não tem Karatê. Hoje as artes são Boxe, Jiu-jitsu e Muay Thai.

## Em que fase cada um pode entrar (proposta do Produtor)
| Minigame | Fase sugerida | Por quê |
|---|---|---|
| Ponto fraco | **Polimento 2**, antes da Fase 13, ou na própria **13** | Substitui a Panfletagem, que o dono não gosta. Só usa coisas que já existem |
| Pegada | junto do Ponto fraco | Usa a animação de chão do P1a; substitui o Choque do Jiu-jitsu |
| Kime | **Fase 9** (segunda arte) | Se o Karatê entrar como 4ª arte, o Kime entra junto, como entrou o Muay Thai na 7b. Sem Karatê, vira minigame aberto a todas as artes na 13 |

## Decisões para o dono (quando chegar a hora)
1. A Panfletagem **sai** e o Ponto fraco entra no lugar dela? O recorte do vulto mascarado (a pista do Gato Preto) teria de ir para outro lugar.
2. O Karatê entra como **4ª arte** na Fase 9 (com aparelho, golpes e região na árvore), ou o Kime fica só como minigame?
3. A Pegada substitui o Choque do Jiu-jitsu, ou os dois ficam?

## Cuidados
- Identidade original: as mecânicas são genéricas; nomes, arte e telas são nossos, sem copiar nada dos jogos citados.
- Teto de 10% medido de novo com os 3 juntos.
- Ritmo: no máximo um convite a cada ~4 min de sala, como hoje; mais minigames não podem significar mais interrupção.
- Cada minigame com tutorial de 1 tela ("clique nos alvos", "segure para subir"), porque o problema da Panfletagem foi não dar para entender.
