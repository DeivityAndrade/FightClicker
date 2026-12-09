# Proposta do dono: começar a campanha na academia (2026-12-07)

Guardado para o futuro. **Não entra na 9a2 nem na 9b.** O Diretor decide a subfase (candidata natural: a 9c, junto com a região
TEMPLO, que é o próximo destino do Legado; ou uma subfase própria logo depois).

## O pedido (palavras do dono, resumidas)
- A partir do **3º local** (centro de treinamento), dá para comprar algo na **árvore** que faz a campanha seguinte **começar no
  2º local (academia)**, já com os itens de lá, em vez de recomeçar sempre na garagem.
- Ao recomeçar, o discípulo traz só **uma parte** do que tinha (exemplo do dono: ~25%) e **alguns itens**.
- Tem que ser **um pouco difícil de conseguir, mas recompensador**. A ideia é quebrar o ciclo "perdeu, pega Legado, começa do zero".

## Pontos para o Designer e o Diretor
- A árvore já tem efeitos de começo: `metronome_start`, `start_generator`, `start_money`. Este seria um efeito novo (`start_location`),
  num nó caro e travado (ex.: só depois de a linhagem chegar ao centro; talvez região TEMPLO ou ELITE).
- O que "~25%" significa precisa ser fechado: treino guardado? dinheiro? geradores e aparelhos? Proposta inicial a medir:
  começar na academia com a mudança já paga, aparelhos da academia no nível 1 e uma fração do treino/s da campanha anterior.
- Cena e falas: a 1ª chegada à academia (cena e Osmar) continua só na 1ª vez; quem começa direto lá não revê a cena.
- Critério de sempre: **foto idêntica** para quem não compra o nó; teto ≤ 10% medido com tudo junto.
- Cuidado para não esvaziar a garagem e a academia: talvez o nó só valha a partir do 3º discípulo, ou custe uma parte do Legado por
  campanha em que for usado.

## Atualização do dono (2026-12-08): degraus
Cada compra adianta o começo em um local: garagem, depois academia, depois centro, depois complexo, e assim por diante. São degraus cada vez mais caros, cada um aberto depois que a linhagem já chegou ao local seguinte. Vai para a 9c2.
