# Minigames por arte: ideias do dono (antes do escopo)

Anotado pelo Produtor em 2026-12-02 (2ª versão, depois de o dono redistribuir as ideias).
O dono não gostou da **Panfletagem** (7a2): "não dá pra entender", "muito difícil". Ele propôs minigames novos, um por arte.
Não é para agora: entra numa fase futura, se fizer sentido. Base para o Diretor escrever o escopo quando chegar a hora.

## A ideia central: cada arte tem um verbo
| Arte | Minigame | Verbo | De onde veio a ideia do dono |
|---|---|---|---|
| **Boxe** | **Na Medida** | **tempo**: clicar no instante certo | a barra do pênalti dos jogos de futebol antigos |
| **Muay Thai** | **Aparador** | **mira**: clicar no alvo que aparece | os pontos que brilham na madeira quando se bate com a picareta |
| **Jiu-jitsu** | **Pegada** | **controle**: segurar e soltar para ficar em cima | a barra da pescaria dos jogos de fazenda |

Cada um conta, sem texto, o que a arte é: o boxeador **lê e espera a brecha**, o thai **bate onde o treinador manda**, o
jiu-jiteiro **não deixa o outro escapar**. Os três substituem o **Choque** de hoje (um por arte, no lugar das variantes).

## O que todos herdam do jogo de hoje
- O **seu Osmar convida** (balão IR). Ignorar e ir não custam nada; relógio da campanha parado; ~30 s de jogo; SAIR leva o que já fez.
- Tela própria, sempre opcional. 1 tela de instrução com uma frase ("clique quando a seta estiver no verde"). O erro da Panfletagem foi não dar para entender.
- Prêmio: treino nos atributos da arte + **AQUECIDO** na próxima luta (como o Choque). Teto de 10% somando tudo.
- O **parceiro de treino cresce com a campanha**: garagem = um vizinho; academia = alunos; regional/nacional = sparrings melhores; Absurdo = parceiros impossíveis. Mesma mecânica, mais difícil e mais engraçado.
- Lógica pura separada da tela (`scripts/minigame_*.gd`), números em `data/minigames.json`, simulador, `ui_audit`.

---

## 1. NA MEDIDA (Boxe): sparring no tempo certo
**Ideia do dono:** a barra vai e vem; verde no meio, amarelo perto, vermelho longe. Acertou o tempo = soco mais forte, numa luta contra outro personagem.

**Tela:** os dois lutadores de lado, como na luta, com a barra de vida do parceiro em cima e a **barra de tempo** embaixo.
- O ponteiro vai e volta. A **área verde é a brecha na guarda** do parceiro e muda de lugar e de tamanho a cada troca: ele abre a guarda num lado, depois no outro.
- **Verde = cruzado em cheio:** número grande, o parceiro balança, tremida de tela. **Amarelo = jab:** dano pequeno. **Vermelho = ele bloqueia e devolve:** você perde um pouco de fôlego.
- **3 verdes seguidos** carregam o **DIRETO**: o próximo verde é um golpe que derruba (knockdown, contagem cômica do Osmar).
- O parceiro também **finta**: às vezes o verde pisca e muda de lugar no meio do caminho. Quem clica no susto cai no vermelho. É a "leitura" do boxe.
- **Fim:** derrubou = nota máxima; acabou o tempo = nota pelos pontos. Melhor de 3 trocas de 10 s, ou 30 s corridos (o Designer escolhe).
- **Liga com o jogo:** o trunfo RITMO da pera (P1b) é o "tempo" na sala; o Na Medida é o tempo na luta. Combina.

## 2. APARADOR (Muay Thai): onde o treinador mandar
**Ideia do dono:** o ponto que aparece por pouco tempo; clicou nele = golpe a mais. Uns 30 ou mais em 30 s; quanto mais acerta, mais ganha.

**Tela:** o seu Osmar (ou o parceiro da vez) segura os **aparadores** de Muay Thai e os levanta em lugares diferentes. Cada aparador levantado é um alvo que dura ~1 s.
- O **lugar diz o golpe:** alto = soco, meio = cotovelo, baixo = **chute de canela**, aparador grande no peito = **joelhada**. Cada golpe tem a sua animação (os golpes do Muay Thai da 7b já existem).
- Clique no alvo = golpe limpo, número grande. Clique fora = golpe comum, pequeno. Errar só não dá o extra.
- **Sequência:** acertos seguidos aceleram os aparadores e sobem o bônus. **3 chutes de canela seguidos = CHUTE RODADO**, igual ao trunfo CANELA da sala (P1b).
- **Alvo de ouro** raro: vale 3 e faz o Osmar soltar um "ISSO!".
- Mais autêntico que um saco: no Muay Thai de verdade o treinador segura os aparadores e "chama" os golpes.

## 3. PEGADA (Jiu-jitsu): não deixa escapar
**Ideia do dono:** a barra da pescaria; um marcador sobe e desce e o jogador tem de se manter em cima dele. Melhor de 3.

**Tela:** os dois lutadores **no chão** (a animação do P1a: raspar, passar, montar, finalizar) e uma **barra vertical** ao lado.
- O **marcador do parceiro** foge para cima e para baixo. Você **segura o clique para subir a sua faixa e solta para descer**.
- Faixa em cima do marcador = a **barra de posição** enche; fora, esvazia. Cheia = sobe de posição: **guarda → passagem → montada → finalização**. A animação de chão acompanha.
- Esvaziou de vez = ele **raspa** você e você volta uma posição.
- **Melhor de 3**: cada rodada termina na finalização (você ganha) ou quando ele escapa de vez (ele ganha). Parceiro mais forte = marcador mais nervoso e faixa menor.
- Hoje o Choque do Jiu-jitsu já é "segurar e soltar"; a Pegada é a versão boa disso.

---

## E a Panfletagem e o Karatê?
**A Panfletagem dava FAMA e a 1ª pista do Gato Preto** (o recorte do vulto mascarado). Se ela sair, as duas coisas precisam de lugar novo.
Proposta: um 4º convite, sem arte, a **DEMONSTRAÇÃO NA PRAÇA**. A escola **quebra tábuas na rua** para chamar alunos, que é a imagem que o dono
tinha para o Karatê. Dá FAMA como a Panfletagem e mantém a pista: o vulto mascarado aparece no meio do público.
- Verbo próprio, diferente dos três: **segurar para carregar a força e soltar** no ponto. A pilha cresce a cada acerto: tábua → telha → tijolo → (no Absurdo) coisas impossíveis.
- Se o dono preferir, a Demonstração fica de fora e a FAMA e a pista vão para a nota máxima dos minigames de arte ("alguém filmou e postou").

**O Karatê** deixa de ser necessário: a barra de tempo foi para o Boxe e as tábuas para a Demonstração. Se um dia entrar uma 4ª arte (Fase 9, "segunda arte"), ela ganha o seu verbo próprio.

## Em que fase (proposta do Produtor)
| O quê | Fase | Por quê |
|---|---|---|
| Na Medida, Aparador, Pegada | **Polimento 2**, entre a 8b e a 9, ou na **Fase 13** | Usa só o que já existe (artes, golpes, animação de chão, convite). Quanto antes, menos tempo o jogador passa com a Panfletagem |
| Demonstração na praça | junto, no lugar da Panfletagem | Mantém a FAMA e a pista do Gato Preto |
| Parceiros absurdos | Fase 10 | Entram com o elenco absurdo |

Ordem dentro da fase: **Aparador** primeiro (o mais simples e o mais "clicker"), depois **Na Medida**, depois **Pegada** (a mais difícil de acertar a sensação).

## Decisões do dono (2026-12-02)
- **Os três são adicionais.** O Choque continua; nada é substituído por eles. (Onde o texto acima diz "substituem o Choque", vale isto.)
- **Fase:** o dono deixou com o Produtor ("na melhor parte"). **Decidido: Polimento 2, logo depois da 8b e antes da 9.** Motivos:
  - a Panfletagem ruim fica menos tempo no jogo;
  - tudo de que eles precisam já existe (artes, golpes, chão do JJ, convite);
  - o teto de 10% é remedido uma vez, antes da 9 mudar a curva com a segunda arte;
  - a 8b já está desenhada e não deve ser interrompida.
- **A Demonstração na praça substitui a Panfletagem** (dono aprovou, 2026-12-02). Ela herda a FAMA e a pista do vulto mascarado
  (marco `black_cat_rumor_heard`). O save antigo com a Panfletagem em andamento precisa abrir sem perder nada.

**Consequência de serem adicionais:** com Choque + minigame da arte + Panfletagem/Demonstração, o Osmar passa a ter mais tipos de convite.
O intervalo entre convites continua o mesmo (~4 min de sala); os minigames se alternam, e não aumenta a interrupção.

## Cuidados
- Identidade original: as mecânicas são genéricas; nomes, arte, parceiros e telas são nossos, sem copiar os jogos citados.
- Teto de 10% medido de novo com tudo junto.
- Ritmo: no máximo um convite a cada ~4 min de sala, como hoje. Mais minigames não podem significar mais interrupção.
- Sem sangue nem dor exagerada: o vermelho é cômico (a mão bate e volta, o parceiro ri).
- Acessibilidade: velocidade do ponteiro e do marcador nos dados, com uma primeira vez mais lenta.
