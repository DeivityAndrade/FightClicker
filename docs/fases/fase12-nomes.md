# Fase 12 — Nomes e falas (Roteirista, 2026-12-17)

Conferi `data/` (opponents, ligas, ronda, templo, dojo, `nomes_discipulos`, `ui_texts`). Textos em maiúsculas para botão/título e frase
curta em caixa mista para nó da árvore (como `doj_*` e `lin_node_*`). Nada de tiro, bala ou sangue.

**ALERTA:** `PÁGINA SEGUINTE` já existe: é o nó "Página seguinte" do dojo (`doj_day_name`, "Mais um dia na folha antes de lutar").
Usar o mesmo nome no botão da escada confunde com o nó. Por isso o modo infinito ganha outro nome (abaixo).

## 1. Modo infinito (botão no dojo)
O dojo é uma folha em branco, compasso, margem e lápis. O nome deve falar de papel e de subir.
| # | Nome | Nota |
|---|---|---|
| A | **ESCADA DE PAPEL** | degraus de folha; o design e o escopo já dizem "escada" |
| B | FOLHA SEM FIM | bonito, mas não diz que sobe |
| C | CADERNO SEM FIM | choca com o "Caderno de recordes" do hall |
**Recomendo A, ESCADA DE PAPEL.** Cabe no botão, diz o que é (escada) e onde (papel do dojo) e não repete nó existente.
- Unidade: **ANDAR** (igual às torres, o jogador aprende uma palavra só). Título: `ANDAR 12`.
- Andar marcado (de 10 em 10): **ANDAR MARCADO** ("próximo marcado em 4").
- Descrição (1 linha): "Sobe um andar por folha. Ninguém chegou ao fim, só ao fim da folha."
- Botão no dojo: `ESCADA DE PAPEL`. Prévia: `ANDAR {n}`.

## 2. As torres
### Conjunto (cartaz na parede)
| # | Nome | Nota |
|---|---|---|
| A | **TORRE DE CARTAZES** | o provisório funciona: cada andar é um cartaz colado |
| B | PAREDE DE DESAFIOS | genérico |
| C | CARTAZ POR CARTAZ | engraçado, longo demais |
**Recomendo A (manter).** Descrição: "Cartaz colado em cima de cartaz. Cada um é um adversário. Cinco andares."

### As três torres (o botão precisa dizer para quem é; o sabor fica na descrição)
| Torre | Opção 1 | Opção 2 | Opção 3 | Recomendo |
|---|---|---|---|---|
| Bairro | **TORRE DO BAIRRO** | TORRE DA ESQUINA | SOBRADO DO BAIRRO | 1 (leitura na hora; combina com a prévia por local) |
| Circuito | **TORRE DO CIRCUITO** | TORRE DAS ARQUIBANCADAS | TORRE DAS BANDEIRAS | 1 (idem) |
| Chefes | **TORRE DOS CHEFES** | TORRE DA REVANCHA | TORRE DOS PIORES DIAS | 1 (idem; "revanche" fica na descrição) |
Descrições:
- Bairro: "Os que te davam medo na garagem. Cinco seguidos, sem treinar no meio."
- Circuito: "Ginásio, estádio e noite. Quem chegou até aqui conhece o caminho."
- Chefes: "Os cinco que a escola já derrubou. Cada um lembra de você."
- Troféu normal/raro: usar o padrão da Ronda (nome de objeto absurdo, versão "acesa/assinada"). Sugestões: Bairro "TIJOLO COM DEDICATÓRIA" / "TIJOLO ASSINADO"; Circuito "BANDEIRINHA DO PÓDIO" / "BANDEIRINHA ASSINADA"; Chefes "CARTAZ ARRANCADO" / "CARTAZ COM AUTÓGRAFO".

## 3. Tela de prêmios
| # | Nome | Nota |
|---|---|---|
| A | **PRATELEIRA** | é o objeto que aparece na sala; a tela é "ir olhar a prateleira" |
| B | VITRINE | provisório; correto, mas fala de loja |
| C | SALA DE TROFÉUS | longo e pomposo para uma escola de garagem |
**Recomendo A, PRATELEIRA.** Pé no chão, bate com o objeto. Descrição: "O que a escola ganhou e o que ainda falta." Trancado: `AINDA NÃO`.

## 4. Recorde da escola
| # | Nome | Nota |
|---|---|---|
| A | **RECORDE DA ESCOLA** | claro em qualquer tela e no cartaz do menu |
| B | MARCA DA ESCOLA | mais caseiro (já falamos "marca" nas falas de mentor) |
| C | ATÉ ONDE CHEGAMOS | eco da foto final; longo para título |
**Recomendo A como rótulo e C como frase da placa:** título `RECORDE DA ESCOLA`, placa na sala "ATÉ AQUI: ANDAR {n}". Linha de menu: "RECORDE DA ESCOLA: ANDAR {n}".

## 5. Nó repetível de Legado (depois do fim)
| # | Nome | Descrição |
|---|---|---|
| A | **Costume da casa** | "Treinar de novo, todo dia. Rende um tiquinho a mais." |
| B | Calo de família | "A mão fica dura de geração em geração." |
| C | Hora extra da escola | "Mais uma série antes de apagar a luz." |
**Recomendo A, Costume da casa.** Combina com a linhagem sem soar a "poder novo", e o texto do efeito segue o padrão: `TREINO +{n}%`. Nível: "COSTUME DA CASA {n}".

## 6. Nomes dos adversários gerados (primeiro nome + apelido)
Regras: nome final = 1º nome + apelido, em maiúsculas na tela (ex.: ALDO COTOVELO). Cabe em ~16 caracteres (se passar, usa só o apelido).
Conferi e **evitei** todos os nomes e apelidos em uso: opponents, ligas regional/nacional/mundial, Ronda, templo/torneio, John, Osmar e os 43 nomes de
discípulos (`nomes_discipulos.json`). Os apelidos são objetos de bairro, no mesmo tom (o Dudu Alongado e o Zé Bigorna do jogo).

**Primeiros nomes (30):** Aldo, Berenice, Caio, Dalmo, Elias, Fátima, Gérson, Heitor, Iara, Jonas, Kelly, Lauro, Mirtes, Neto, Olavo,
Pietro, Quim, Reinaldo, Sueli, Tadeu, Uri, Valdo, Wesley, Xande, Yuri, Zilda, Abel, Nair, Ênio, Gaspar.

**Apelidos (30):** Cotovelo, Dobradiça, Lasca, Pipoca, Tampa, Sardinha, Cabide, Ferradura, Gaiola, Moringa, Balaio, Tapete, Cantil,
Chaveiro, Espeto, Fuligem, Gaveta, Mexerico, Pandeiro, Ralo, Sirene, Tábua, Vassoura, Zíper, Bule, Calombo, Fivela, Rodízio, Trovão,
Peneira.

Combinações são 900; a semente por andar decide, e o mesmo andar sempre dá o mesmo nome. Dica para o Designer/Programador:
- Evitar repetir o mesmo primeiro nome ou apelido nos 10 andares vizinhos.
- Opcional, a partir do andar 50, um epíteto de 3ª parte ("O ETERNO", "DE NOVO", "DO TETO"), para o absurdo crescer junto: andares 1-20 só
  nome e apelido; depois a graça sobe sozinha (ex.: "LAURO TROVÃO, O ETERNO").
- Andar marcado usa o nome do chefe conhecido, nunca o sorteio.

## 7. Falas (John e Osmar), curtas e puláveis
John fala pouco e em minúsculas, como na cena final. Osmar fala mais, com humor de bairro. Usar uma por ocasião, sem repetir.

**Ao abrir a escada pela 1ª vez**
1. Osmar: "Isso aqui não tem fim. Mas a gente tem paciência."
2. John: "um andar por folha. eu ainda estou no meu."
3. Osmar: "Se cansar, volta. O saco não vai a lugar nenhum."
4. John: "não precisa chegar ao topo. só ao próximo andar."

**Ao bater o recorde da escola**
5. Osmar: "Nunca ninguém daqui chegou tão longe. Vou pregar isso na parede."
6. John: "passou o meu andar. ótimo."
7. Osmar: "Marquei a lápis. Se bater de novo, eu apago."
8. John: "daqui pra frente, quem conta como é é você."

(A 8 retoma a fala-chave do Arco 3; usar só uma vez por escola.)

## 8. Resumo das recomendações
| Item | Recomendado |
|---|---|
| Modo infinito | ESCADA DE PAPEL |
| Conjunto | TORRE DE CARTAZES |
| Torres | TORRE DO BAIRRO / TORRE DO CIRCUITO / TORRE DOS CHEFES |
| Tela de prêmios | PRATELEIRA |
| Recorde | RECORDE DA ESCOLA (placa: ATÉ AQUI: ANDAR {n}) |
| Nó repetível | Costume da casa |
