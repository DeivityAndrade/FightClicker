# 9b: campeão mundial, conceito v2 (Diretor de Jogo)

Diretor de Jogo, 2026-12-07. Substitui a §1 de `fase9b-conceito.md` (O Poste / O Mesmo Cara / A Massa: fracos, pareciam lutadores
comuns, abaixo do Lobisomem, do Vampiro e do Açougueiro). As §2 e §3 daquele arquivo (liga, arena, M1–M3, histórias) continuam valendo.
Base: `fase9-escopo.md` §1 e §3.2, `direcao-narrativa.md` §6–7 (Arco 5; "arquétipo do herói do boxe associado a Rocky", sem incluí-lo
literalmente), `data/dialogos.json` (`cl_*`), `fase8b4-textos.md`, `data/league_world.json` (passiva `adv_legend_read` e `moment` já previstos).
Nomes e falas são rascunho: o Roteirista refina. Visual é direção: o Diretor de Arte e o Artista decidem.

## 0. Regras que os 3 seguem
- **Rocky como homenagem pelo contexto (atualizado 2026-12-07, decisão do dono):** vale o que fizemos com o Jason no Açougueiro.
  O jogador reconhece **situações** e sorri; nunca o personagem. Ver a "linha" detalhada na seção do Bento (§1.1).
  - **Pode (contexto):** veio de baixo, bairro operário, apanha e levanta, coração acima da técnica, montagem de treino ao amanhecer,
    subir degraus correndo, socar sacos pesados num armazém frio, ovo cru no café, toalha no ombro, treinador velho e ranzinza no canto.
  - **Não pode (identidade):** nome parecido (Balboa, Rocky, Apollo, Creed, Drago, Mickey e parecidos), apelido "garanhão", rosto do ator,
    chapéu de feltro, jaqueta de couro, roupão com nome de fera, a música ou qualquer melodia de trompete parecida, a escadaria de museu
    (a nossa é do porto), carne pendurada (já é do Açougueiro), frases de filme ("corta aqui", grito de nome da namorada).
- **Tom da 9:** o dia ainda é esporte. Cada um é um senhor real, com ofício real; o exagero está na lenda (números, anos, a história do bar).
- **Maior que o Açougueiro sem sair do tom:** o Açougueiro é o susto da noite, sem plateia. O campeão mundial é a lenda do dia, com o
  mundo inteiro olhando, e **tem uma conta pessoal com a escola** (o Osmar). Presença vem de três coisas que nenhum outro tem:
  idade/tempo de reinado absurdos, uma silhueta de ofício que só ele tem e um "momento" que toma o **estádio inteiro** (telão, luz, chão),
  não só o ringue.
- **Luta só com regra que já existe:** todos usam a `adv_legend_read` que já está no `league_world.json` (lê o **seu jeito principal** e o
  trava; o **plano B passa**). Isso faz da 9b a prova do plano B da 9a. Diferença entre eles = o que somam a isso (guarda do Blindado, só
  números, ou nada). Tudo o que pedir regra nova está marcado com **custo**.
- **Som:** sons novos são da Fase 13. O "momento" é visual; usa os sons que já existem (`crowd`, `bell_start`, `metal_bump`…) ou silêncio.
- **Uma história do Osmar por campeão.** As outras ficam para os objetos do templo (9c).

---

## Conceito 1: Bento Arrimo, "O Poste do Cais" (ESCOLHIDO pelo dono em 2026-12-07)

**Quem é:** estivador do porto, 66 anos. Carregou saco nas costas desde os 14. **Campeão mundial há 31 anos.** Em 41 anos de carreira
**nunca foi ao chão**: perdeu rounds, apanhou de todo mundo, nunca caiu. Ainda pega turno no cais às segundas. "Arrimo" = muro que
segura o barranco e "arrimo de família": é isso que ele é.

**Por que é lenda:** foi ele quem **encerrou a carreira do Osmar**. Osmar, moço e promissor, bateu nele 11 rounds seguidos numa
eliminatória no cais, embaixo de um poste de luz. Bento não deu um passo para trás. No 12º, deu um soco. Osmar acordou dizendo
"apanhei de um poste" e nunca mais lutou: abriu a garagem.

**História que confirma:** `cl_derrota_2` "eu apanhei de um poste." (a fala mais ouvida do jogo, sai em toda derrota). O jogador ouviu
isso 30 vezes como piada; na prévia descobre que era um homem, e que foi o fim da carreira do velho. "O velho não estava mentindo."

**O momento (entrada no estádio):**
1. **Montagem no telão** (3 quadros parados, granulado de fita velha, ~1,5 s cada; a homenagem que o jogador reconhece):
   - **a.** Madrugada no cais: ele sobe correndo a **escada de pedra do porto**, guindastes atrás, o sol nascendo no mar.
   - **b.** Armazém frio: socando **sacos de carga empilhados** (café, cimento), bafo de frio saindo da boca.
   - **c.** Café da manhã na marmita: **quebra ovos crus num copo americano**, careta, bebe.
   - (O 4º quadro, no alto do cais, foi **cortado pelo dono em 2026-12-07**: a montagem fica com 3 quadros.)
2. Corta: a luz do estádio cai. O telão vira a **placa de fábrica de "dias sem acidente"**, amarela e preta: `ESTÁ HÁ 14.976 DIAS SEM CAIR`.
3. Ele entra a pé, sem pressa, **toalha de rosto encardida no ombro** e o **banquinho de canto dele nas costas** (madeira remendada,
   41 anos de uso). Atrás vem o **Seu Hermes**, o treinador dele: 90 anos, baixinho, boné de pano do sindicato dos estivadores,
   balde e esponja na mão. Ranzinza, fala pouco.
4. Bento larga o banquinho **no canto do desafiante**. Depois tira o roupão.
5. **Recompensa ao vencer:** o telão zera a placa, `0 DIAS SEM CAIR`. Esse é o quadro que o jogador vai lembrar.
- Não muda a luta (mesma semente, mesmo resultado). Custo: 3 quadros de telão + placa (cheia e zerada) + 1 pose (largar o banquinho)
  + Seu Hermes (figurante de canto: 1 pose parada e 1 de esponja). Ordem de corte se apertar: montagem 3 → 2 quadros (a e b);
  Seu Hermes vira silhueta parada no canto. **Não se corta:** a placa e o banquinho.

**Derrota e campanhas seguintes (decisões do dono, 2026-12-07):**
- **Oficial:** foi o Bento quem encerrou a carreira do Osmar. Tom de respeito, sem mágoa.
- **Ao perder:** cai **de joelho**, segura a corda, tenta levantar e **levanta** depois da contagem (o veterano que apanha e levanta;
  a luta já acabou, é só pose). Diz a fala de derrota. Seu Hermes joga a toalha **no ombro dele**, não no ringue.
- **Continua campeão** para as campanhas seguintes: cada discípulo novo precisa derrubá-lo de novo.
- **Placa nas campanhas seguintes:** conta os **dias de jogo desde a última vez que a escola o derrubou** (1ª vez: os 14.976 da lenda).
  Para o Designer: guardar o dia da última vitória da escola sobre ele no save (campo pequeno, opcional na v13).

### 1.1 Onde fica a linha (homenagem x cópia)
| Homenagem (pode) | Por que é nossa | Cópia (não pode) |
|---|---|---|
| Correr escada ao amanhecer | escada de **pedra do porto**, guindastes, mar | escadaria de museu, cidade do filme |
| Socar algo pesado no frio | **sacos de carga** no armazém do cais | carne pendurada em frigorífico (e é do Açougueiro) |
| Ovo cru | no **copo americano**, de marmita | – (ovo é contexto, pode) |
| Braços para cima no alto | **cortado** (decisão do dono, 2026-12-07): não há quadro de braços para cima | a pose exata do filme, de frente, saltando |
| Treinador velho no canto | **Seu Hermes**: estivador aposentado, boné de sindicato, balde | rosto, nome ou boina do treinador do filme |
| Toalha no ombro, roupão | roupão de **lona de carga** com FRÁGIL | roupão com apelido de bicho, chapéu de feltro, jaqueta de couro |
| Apanha e levanta | 41 anos sem cair; levanta de joelho segurando a corda | frases do filme, grito do nome da namorada |
| Som | os sons que já existem ou silêncio | a música, ou trompete parecido (sons novos são Fase 13) |
Teste: se tirar o nome "Rocky" da conversa, a cena continua fazendo sentido no **nosso** mundo (cais, sindicato, marmita, Osmar)?
Se sim, é homenagem. Se só faz sentido como citação do filme, é cópia.

**Silhueta/visual (Arte e Artista):**
- **Corpo de carregador:** costas enormes e **curvadas para a frente**, braços longos pendurados quase no joelho, antebraço mais
  grosso que a canela. Lê de longe como "um muro inclinado". Ninguém no jogo tem essa postura.
- **O mais velho do elenco:** cabelo branco rente, pelo grisalho no peito, rosto de costuras (sobrancelhas de cicatriz, nariz chato,
  orelha de couve-flor). Rosto à mostra e calmo: o contrário do Açougueiro.
- **Roupão de lona de carga** com estêncil preto: `FRÁGIL` nas costas e uma seta `ESTE LADO PARA CIMA`. A piada: ele nunca ficou de
  cabeça para baixo. Calção de lona cinza, mãos enfaixadas com fita de lona encardida.
- Cuidado: postura curvada no rig comum pede capricho (regra do dono), não "esticar o padrão".

**Jeito de lutar e trava:** apanha e não cai.
- `adv_legend_read` (lê o seu jeito principal; o plano B passa) **+ guarda do Blindado** (`guard`, 60% do dano) **nos 2 primeiros rounds**.
  O motor já lê `guard.rounds × round_length`: 2 rounds é só número. Combinação guarda + trava já existe (James, Açougueiro).
- Leitura para o jogador: "ele aguenta tudo no começo e sabe o que você vai fazer. Aguenta junto e muda de jeito."
- Por que ele é a lição da 9: o Osmar perdeu porque **bateu de um jeito só a noite inteira**. A escola dele vence com dois.
- Custo: só calibração (perfil RESISTENTE, a resistência mais alta da liga).

**Falas-chave (≤ 26 por linha):**
| Momento | Fala |
|---|---|
| Entrada | trouxe banquinho.\nvai precisar. |
| Vitória dele | segunda eu pego\nno cais. boa luta. |
| Derrota dele | olha só. o chão\né duro mesmo. |
| Osmar na prévia | esse é o poste.\neu não menti, viu? |
| Osmar depois da vitória | trinta anos esperando\nalguém derrubar ele. |
| James na prévia (opcional) | o poste? olha os pés\ndele, não as mãos. |
| Seu Hermes (canto, opcional) | levanta, menino.\nsegunda tem turno. |
| Campanhas seguintes (entrada) | de novo vocês?\ntrouxe o banquinho. |

### 1.2 Brief de arte (Diretor de Arte e Artista de Personagens)
- **Silhueta:** o único corpo curvado para a frente do jogo. Costas largas como muro inclinado, braços longos quase no joelho, antebraço
  mais grosso que a canela, pernas curtas e firmes. Lê como "Bento" em preto chapado, a 64 px. Altura de campeão (não menor que o Aurélio).
- **Rosto (à mostra, calmo):** 66 anos, cabelo branco rente, sobrancelhas de cicatriz, nariz chato, orelha de couve-flor, rugas de sol.
  Expressão de quem vai trabalhar, não de vilão. Nada que lembre o rosto de ator nenhum.
- **Roupa:** roupão de lona de carga cáqui com estêncil preto `FRÁGIL` nas costas e seta `ESTE LADO PARA CIMA`; toalha de rosto encardida
  no ombro; calção de lona cinza; mãos enfaixadas com fita de lona encardida; botina de trabalho velha (não sapatilha de boxe).
  Paleta: cáqui, cinza, preto do estêncil, amarelo de sinalização só na placa.
- **Acessórios:** banquinho de canto de madeira remendada (com prego aparente). Seu Hermes: 90 anos, baixinho, boné de pano do sindicato,
  balde e esponja.
- **Entrada:** montagem no telão (3 quadros, decisão do dono em 2026-12-07: escada do porto ao amanhecer, sacos no armazém frio,
  ovos no copo americano) → placa `ESTÁ HÁ 14.976 DIAS SEM CAIR` → ele entra a pé com banquinho e toalha → larga o banquinho no canto do
  desafiante → tira o roupão.
- **Momento final:** placa zerada `0 DIAS SEM CAIR`; Bento de joelho segurando a corda, levantando; toalha no ombro.
- **Poses mínimas:** parado (curvado), andar com banquinho, largar o banquinho, golpe, apanhar (não recua), joelho na corda/levantar.
- **Cuidado:** postura curvada no rig comum pede capricho (regra do dono), não esticar o padrão. Amostra ao dono antes do elenco
  (critério 12). Conferir a tabela §1.1 antes de entregar.

**Por que é maior que o Açougueiro:** é a única luta do jogo em que a escola cobra uma conta do **fundador**. O Açougueiro assusta;
Bento pesa. E continua pé no chão: um senhor estivador, só que há 14.976 dias sem cair.

---

## Conceito 2: Josué Botelho, "O Botijão"

**Quem é:** entregador de gás do bairro onde o Osmar cresceu. 1,58 m, redondo, sem pescoço. Subiu a mesma ladeira de terra com um
botijão em cada ombro todo dia por 40 anos. Virou campeão mundial aos 41, contra todo prognóstico, e está lá há 22 anos.

**Por que é lenda:** foi o **parceiro de quintal do Osmar**. Os dois penduraram o primeiro saco de batata com cimento numa mangueira.
Osmar era o talentoso; Josué era o que apanhava ("no meu tempo era só apanhar e aprender" era o método dele). Osmar foi lutar fora e
caiu; Josué nunca saiu do bairro, nunca aprendeu técnica e nunca perdeu um título. Coração puro, técnica nenhuma.

**História que confirma:** `cl_compra_3` "no meu tempo era cimento num saco de batata." (+ eco de `cl_arte_4`). Ele **ainda treina no
mesmo saco** e o traz para o estádio. Custo para a 9c: o saco sai da lista de objetos do templo (troca por outro, ver §Comparação).

**O momento:**
1. O telão vira uma **montagem de treino em fita velha** (3–4 quadros parados, granulado): botijão na ladeira, o saco na mangueira,
   ele deitado no chão do quintal rindo, a placa de entrega `GÁS - JOSUÉ`.
2. Ele entra **rolando um botijão de pé, inclinado** (o gesto real de quem entrega gás), encosta no canto e senta em cima.
3. O saco de batata com cimento é pendurado na corda do canto dele.
- Custo: 3–4 quadros de telão (mais caro que o Conceito 1) + 1 pose de rolar o botijão.

**Silhueta/visual:**
- **O menor e mais redondo do jogo:** barril com braços curtos e grossos, panturrilha enorme (ladeira), cabeça direto no ombro.
  Contraste total com o elenco alto e de academia.
- Camisa de entregador azul e laranja com `JOSUÉ` bordado, aberta; luvas velhas de remendo; bigode grosso; sorriso de dente faltando.
- Botijão e saco de batata como acessórios de canto (objetos, não armas).

**Jeito de lutar e trava:** coração acima da técnica.
- `adv_legend_read` **puro** (lê o jeito principal; plano B passa) + a maior resistência da liga. Ele não faz nada bonito: só não acaba.
- Custo opcional (não recomendo agora): "segundo fôlego", guarda que volta no último round. É regra nova no motor + medição de todas as
  combinações. Sem ela, o "coração" fica nos números e nos textos.

**Falas-chave:**
| Momento | Fala |
|---|---|
| Entrada | subi a ladeira hoje.\ntô aquecido. |
| Vitória dele | entrega feita.\nassina aqui. |
| Derrota dele | ô, Osmar. ensinou\ndireitinho, hein. |
| Osmar na prévia | o saco de batata.\nera nosso. eu e ele. |
| Osmar depois da vitória | vou ligar pra ele.\npedir um gás. |

**Por que é maior que o Açougueiro:** é o mais emocional dos três e o mais "veio de baixo". **Risco:** baixinho e engraçado pode ler como
alívio cômico, não como o topo do mundo. Depende muito da entrada e da arte para ter peso.

---

## Conceito 3: Ondino Remanso, "O Balseiro das Três Fronteiras"

**Quem é:** balseiro de um rio onde três países se encontram (países inventados, os das bandeiras do estádio). 71 anos. Rema a mesma
balsa desde menino. Lutava em cima da balsa, nas festas da beira-rio, e nunca perdeu em água nem em terra. Campeão mundial há 38 anos.

**Por que é lenda:** é o mais velho campeão da história e ninguém sabe ao certo de que país ele é. O Osmar, moço, lutou com ele **numa
balsa à deriva**: caiu três vezes, e cada queda foi num país diferente.

**História que confirma:** `cl_primeira_derrota` "todo mundo cai primeiro. eu caí em três países." Ouvida uma vez só, cedo, como consolo.
Na 9b vira literal. É o mais absurdo dos três (bom para "meio do caminho"), mas a fala foi ouvida 1 vez: o "ah, era isso" pega menos.

**O momento:**
1. Três faixas de luz, uma de cada cor de bandeira, cruzam o gramado do estádio e se encontram no canto dele.
2. Ele sobe no ringue passando a perna por cima da corda como quem pisa numa balsa, e **a tela balança 1 segundo**, como água.
- Custo: efeito de luz no cenário da arena + 1 tremor de câmera (já existe tremor de tela no jogo).

**Silhueta/visual:**
- **Envergadura absurda:** braços longos demais, ombros de remador, tronco fino e seco, pernas curtas. Silhueta em "T".
- **Colete salva-vidas laranja** desbotado no lugar do roupão, punhos amarrados com **cabo de amarração** em vez de faixa, pé descalço.
- Barba branca curta, pele de sol, um remo apoiado no canto.

**Jeito de lutar e trava:** alcance e paciência.
- `adv_legend_read` (plano B passa) + perfil EQUILIBRADO.
- Custo alto (não recomendo): "a balsa vira": trava um jeito diferente por round. É regra nova no motor e quebra a prévia honesta de
  "1 linha" (o jogador não sabe o que vem).

**Falas-chave:**
| Momento | Fala |
|---|---|
| Entrada | sobe. a balsa\nnão espera ninguém. |
| Vitória dele | travessia feita.\nsem troco. |
| Derrota dele | afundei. em qual\npaís, hein? |
| Osmar na prévia | três países, uma balsa.\neu não menti. |
| Osmar depois da vitória | caiu num país só.\njá é melhor que eu. |

**Por que é maior que o Açougueiro:** o mais lendário (38 anos, sem pátria, a luta na balsa). **Risco:** colete e remo puxam para o
cômico de praia; e a relação com o Osmar é mais fraca (uma derrota, não o fim da carreira).

---

## Comparação e recomendação
| | 1. Poste do Cais | 2. Botijão | 3. Balseiro |
|---|---|---|---|
| Fala do Osmar | a mais ouvida (toda derrota) | repetível na garagem | 1 vez, cedo |
| Conta com o Osmar | **encerrou a carreira dele** | parceiro de quintal | uma derrota |
| Arquétipo "apanha e não cai" | **total** | coração, montagem | paciência |
| Silhueta única | curvado, velho, roupão FRÁGIL | baixo e redondo | braços em "T", colete |
| Momento | placa DIAS SEM CAIR → **0** | montagem no telão | luz + tela balança |
| Luta | read + guarda 2 rounds (existe) | read puro (existe) | read (existe) |
| Custo de arte | médio | médio-alto | médio |
| Risco | postura curvada no rig | ler como alívio cômico | cômico de praia |

**Recomendo o Conceito 1, Bento Arrimo.** Junta o melhor gancho (a fala que o jogador mais ouviu), a ideia forte do encerramento da
carreira do Osmar, o arquétipo pedido pelo dono na forma mais pura e um momento com recompensa própria (a placa que zera). Luta só com regra
existente. Os outros dois não se perdem: o **Botijão** pode virar um personagem do bairro do Osmar em fase futura, e o **Balseiro** e a
"balsa à deriva" seguem como lenda contada.

**Divisão com a 9c (se o Conceito 1 for aprovado):** o templo segue com o saco de batata com cimento, os três países, o "lutei de todo
jeito" e a foto (3 objetos garantidos, critério 15). O poste sai da lista.

## Decisões do dono (2026-12-07)
- Escolhido: **Conceito 1, Bento Arrimo**.
- Originalidade: homenagem ao Rocky **pelo contexto**, como o Jason no Açougueiro (linha em §1.1).
- Oficial: o Bento encerrou a carreira do Osmar.
- Ao perder: fala de derrota e continua campeão para as campanhas seguintes.
- A placa DIAS SEM CAIR volta, contando desde a última vez que a escola o derrubou.

## Resumo para o Produtor
- Três conceitos novos com o arquétipo Rocky só como sensação: **Bento Arrimo "O Poste do Cais"** (estivador de 66 anos, 41 anos sem cair,
  encerrou a carreira do Osmar), **Josué Botelho "O Botijão"** (entregador de gás, parceiro de quintal do Osmar) e **Ondino Remanso
  "O Balseiro"** (a queda "em três países" vira literal).
- **Recomendo o Bento:** confirma a fala mais ouvida do jogo ("apanhei de um poste"), tem silhueta que ninguém tem e uma entrada em que
  o telão vira placa "HÁ 14.976 DIAS SEM CAIR", que zera quando você vence.
- Luta sem regra nova: lê o seu jeito principal (o plano B passa) + guarda do Blindado nos 2 primeiros rounds.
- Atualizado: o dono escolheu o Bento. Entrou a homenagem ao Rocky pelo contexto (montagem no telão: escada do porto ao amanhecer,
  sacos no armazém frio, ovo cru; toalha no ombro; o velho Seu Hermes no canto), com tabela "pode / não pode" e um brief de arte (§1.2).
