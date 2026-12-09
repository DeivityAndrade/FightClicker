# Fase 9c — Templo na montanha: escopo

Diretor de Jogo, 2026-12-08. Base: `PROMPT.md` §3 e §5; `fase9-escopo.md` (§3.3, critérios 13–15); `fase9b-revisao.md` (o que ficou para a 9c);
`fase9b-design.md` §6 e §8.4; `docs/visao.md` (local 5); `docs/direcao-narrativa.md` (Arco 5); `docs/propostas/comecar-na-academia.md`.
O jogo não foi rodado.

## 1. Objetivo e sensação
- **Objetivo:** depois do cinturão mundial, a escola sobe para o **templo na montanha** (local 5). Lá o treino cresce mais um degrau, aparece
  um gerador novo e o jogador encontra **objetos que batem com as histórias do Osmar**. A árvore ganha a região **TEMPLO**, novo destino do Legado,
  e um nó caro que faz a campanha **começar na academia**.
- **Sensação:** "o velho não estava mentindo". E, nas campanhas seguintes: "não preciso mais começar do zero na garagem".
- **Tom:** lendário, mas ainda pé no chão. Lugar antigo, frio, silencioso, com marcas de gente que treinou ali antes. Nada de mestre
  milenar, urso ou luta secreta (isso é a Fase 10).

## 2. Divisão: 9c1 e 9c2
A 9c junta cenário novo, economia nova, narrativa ambiental, região da árvore e uma regra nova de começo de campanha. É demais para uma
subfase só, e o cenário pesa na arte enquanto a árvore pesa nos números. Divido como foi feito na 9a.

| Parte | O que traz | Quem pesa mais | Depende de |
|---|---|---|---|
| **9c1 — Chegar ao templo** | anúncio do templo, MUDAR, cenário, multiplicador, aparelhos, gerador novo, objetos do Arco 5, fala de chegada, teto com prêmios mundiais, dica de 2ª arte contra o Bento | Diretor de Arte, Roteirista, UI/UX | 9b (feita) |
| **9c2 — Região TEMPLO e começar na academia** | região TEMPLO (3–4 nós), nó caro "começar na academia", vigia do Boxe Contragolpista e do JJ Finalização a 3 cliques/s | Designer, Programador | 9c1 aprovada |

### Por que o "começar na academia" entra na 9c2
- É um **nó da árvore pago com Legado**, e a 9c2 é justamente a subfase que mexe no destino do Legado. O Designer mede as duas coisas
  juntas (custo, campanhas para fechar, `teto`) em uma passada só, em vez de medir a economia duas vezes.
- **Não entra na 9c1** porque não tem nada a ver com o templo e mexe no começo de todas as campanhas. Misturar com o cenário novo deixaria
  a 9c1 grande e difícil de testar.
- **Não ganha subfase própria** porque é 1 nó e 1 efeito novo (`start_location`), no padrão dos efeitos de começo que já existem
  (`start_money`, `start_generator`). Não precisa de tela nova.
- **Onde fica o nó (pergunta P3):** recomendo **pendurado na região CENTRO**, aberto quando a linhagem já chegou ao centro, como o dono
  pediu ("a partir do 3º local"). Se ficasse dentro da região TEMPLO, só abriria depois do 5º local, bem mais tarde do que o dono quer.
  É um nó **novo**: nenhum nó antigo muda.
- **Se o dono quiser o nó antes:** a parte "começar na academia" da 9c2 pode andar em paralelo com a arte da 9c1, porque usa arquivos
  diferentes. O `teto` final continua sendo medido com tudo junto.

## 3. O que entra
### 3.1 9c1 — Chegar ao templo
- **Anúncio (pendência da 9b):** a tela do cinturão mundial volta a dizer **"TEMPLO NA MONTANHA LIBERADO"** na 1ª vez, no lugar de
  "VOCÊ ESTÁ NO TOPO DA LIGA". Sai o texto "A MUDANÇA CHEGA NA PRÓXIMA VERSÃO". Quem já tem o cinturão mundial num save antigo vê o
  aviso 1 vez ao abrir o jogo, no padrão dos avisos que o jogo já tem.
- **Mudança:** com o cinturão mundial e dinheiro, aparece o botão **MUDAR** no complexo, no padrão do centro e do complexo. Os dados
  ficam em `data/locations.json` (local `temple`) e num arquivo próprio do templo, se precisar.
- **No templo:**
  - multiplicador de treino acima do complexo (número do Designer);
  - aparelhos da arte em versão do templo (mesmo papel, outra cara), com o aparelho assinatura de cada arte;
  - **1 gerador novo**, só no templo, com nome do Roteirista. Pode ser gente (ex.: veteranos que sobem para treinar), mas **não** pode ser
    mestre lendário nem animal: isso é a Fase 10.
- **Arco 5, as histórias do velho:** pelo menos **3 objetos** no cenário que batem com histórias que o Osmar já contou (ex.: uma marca na pedra,
  uma foto, um objeto que ele descreveu numa fala antiga). Cada um com hover de **1 linha**. O Roteirista lista as falas antigas do Osmar que
  servem de origem; nenhuma fala antiga muda.
- **Chegada:** 1 fala do Osmar na 1ª chegada (caixa de diálogo, pulável, ≤ 15 s), sem cena nova.
- **Lutas:** nenhuma luta nova. Quem está no templo continua lutando a liga mundial na arena mundial.
- **Pendências da 9b que entram aqui:**
  - **`teto` com os prêmios e o ciclo mundiais**, medido **antes** de somar o gerador do templo (hoje 9,4% sem os prêmios, folga 0,6).
    Se já passar de 10% sem o templo, o Designer corrige primeiro na liga mundial (reforço ×2 → ×1,5, corte já combinado na 8b2).
  - **Dica de qual 2ª arte serve contra o Bento:** o Designer confere se a prévia do Bento ("PLANO B: ...") e a fala do mentor apontam a 2ª arte que
    funciona (ex.: MT Canela → Finalização). Só texto e prévia; **nenhum número muda**.
  - Placa "1 DIA" (B1), se não tiver entrado no PR da 9b.
- **Arte:** amostra do templo ao dono **antes** do cenário completo, como no Apagão, no Açougueiro e no Bento. Templo próprio da escola,
  nada de cenário de filme de kung fu ou de outro jogo.

### 3.2 9c2 — Região TEMPLO e começar na academia
- **Região TEMPLO:** 3–4 nós, aberta só depois da 1ª mudança para o templo. Destino do Legado que sobra depois da LINHAGEM e da ELITE
  (~27–32 mil por campanha, média, segundo a 9b). Efeitos no padrão dos que já existem; nada de mecânica que tira coisa do jogador.
- **Nó "começar na academia":** nó novo, caro, aberto quando a linhagem já chegou ao centro (ver P3).
  - Comprado, a campanha seguinte **começa na academia**: mudança já paga, alguns itens da academia e uma parte (~25%) do que o discípulo
    anterior tinha. O que é "parte" e "itens" o dono decide (P4); o Designer fecha os números.
  - **As lutas não mudam:** a escada de lutas da garagem continua a mesma, na mesma ordem; só o lugar e o começo mudam (P5). Nada de
    pular cinturão.
  - A cena da 1ª chegada à academia e as falas do Osmar continuam só na 1ª vez. A garagem continua sendo o começo do 1º discípulo.
  - "Um pouco difícil de conseguir": custo de **2–3 campanhas de Legado** do momento em que ele abre. "Recompensador": a campanha com o
    nó chega ao cinturão do Vale em **≤ 75%** do tempo de uma sem o nó (mediana).
- **Vigia herdada da 9b:** com o Legado do TEMPLO e o nó novo, remedir a 3 cliques/s o **Boxe Contragolpista** (hoje p75 = 10 campanhas) e o
  **JJ Finalização**. Não podem piorar.

## 4. Fica de fora
| Item | Onde entra |
|---|---|
| Lutas no templo, torneios secretos, mestres lendários, urso, ciborgue, dojo no fim da realidade (local 6) | Fase 10 |
| Gato Preto mundial (chave e chefe) | 9d e 9e (em paralelo, já decidido) |
| Começar no centro ou no complexo (outros degraus do mesmo nó) | só se o dono pedir depois de jogar a 9c2 |
| Pular lutas ou cinturões ao começar na academia | — (não entra: adiantaria a campanha) |
| Cena nova de chegada ao templo (storyboard) | — (só fala; cena só se o dono pedir) |
| Música e sons próprios do templo | Fase 13 |
| Mudar número da liga mundial ou do Bento | — (só se o `teto` obrigar; corte já combinado) |
| Tela de configurações | Fase 13 (decisão D7 do dono) |

## 5. Save
- Campos opcionais na v13: local `temple`, falas e objetos vistos, aviso do templo visto, nós novos (a árvore já é genérica).
- Se o "começar na academia" precisar guardar algo do discípulo anterior (para os ~25%), é campo opcional com valor padrão. Se precisar de
  v14, migração com teste.
- A cópia do save do dono abre sem erro e sem nada novo até o cinturão mundial (9c1) e até comprar o nó (9c2).

## 6. Critérios de aceite
### 9c1
1. **Nada muda antes:** sem cinturão mundial na linhagem, `foto.gd` idêntica à da main.
2. **Anúncio:** ao vencer o Bento pela 1ª vez, a tela mostra "TEMPLO NA MONTANHA LIBERADO"; save antigo com cinturão mundial mostra o aviso 1 vez.
3. **Mudança:** com o cinturão mundial e o dinheiro, MUDAR leva ao templo em ≤ 3 cliques; sem o cinturão, o botão não aparece. No templo,
   multiplicador, aparelhos e gerador novo ficam visíveis na 1ª tela.
4. **Renda visível:** em ≤ 5 min no templo, o jogador compra o 1º gerador novo; 1 clique ≥ 25% da renda/s no fim da campanha; tempo morto
   no templo ≤ 10 min (p90).
5. **Arco 5:** pelo menos 3 objetos batem com falas antigas do Osmar (o Roteirista cita a fala de origem de cada um); hover de 1 linha, sem texto cortado.
6. **Bento:** para cada combinação, a prévia do Bento ou a fala do mentor aponta a 2ª arte que funciona; prévia x real continua a ±5 pontos
   (nenhum número mudou).
7. **Teto:** `teto` com 24 jogadores, prêmios mundiais e gerador do templo ≤ 10%.
8. O dono aprova a amostra de arte do templo antes do cenário completo.
### 9c2
9. **Quem não compra = igual:** sem os nós novos, `foto.gd` idêntica à da 9c1.
10. **Região TEMPLO** só aparece depois da 1ª mudança; LINHAGEM + ELITE + TEMPLO dão destino ao Legado por mais **4–7 campanhas**; nenhum nó antigo muda.
11. **Começar na academia:** o nó só aparece com a linhagem já no centro; custa 2–3 campanhas de Legado do momento; comprado, a campanha seguinte
    abre na academia com o que o dono aprovou; a escada de lutas é a mesma (mesmos adversários, mesma ordem); a cena da academia não repete.
12. **Recompensador:** com o nó, mediana do tempo até o cinturão do Vale ≤ 75% da campanha sem o nó; o tempo morto continua ≤ 10 min.
13. **Vigia 3/s:** Boxe Contragolpista e JJ Finalização não pioram (p75 do Contragolpista ≤ 10 campanhas); diferença entre combinações no robô
    padrão ≤ 28% (o aceito na 9b).
14. **Teto:** `teto` com tudo junto (templo, região TEMPLO, nó da academia) ≤ 10%.
### As duas
15. `tools/run_tests.ps1` verde, com save de teste, janelas em `--position 1950,40`, `--headless` sempre que der.
16. `ui_audit --estados todos --estrito` com **0 problemas**; placar de `ignore` ≤ 15.

## 7. Riscos
- **Teto curto (folga 0,6):** os prêmios mundiais podem já comer a folga antes do gerador do templo. Ordem de corte: reforço mundial ×2 → ×1,5;
  depois multiplicador do templo menor; por último, gerador do templo mais fraco. Não se corta: os objetos do Arco 5.
- **"Começar na academia" esvaziar o começo:** se for forte demais, a garagem e a academia viram corredor. Proteção: lutas iguais, custo alto,
  critério 12 com teto de ganho (o Designer mede também que não fique **abaixo de 50%** do tempo, para não virar atalho).
- **Templo virar clichê:** risco alto de cair em filme de kung fu. Proteção: amostra ao dono e objetos ligados às histórias do Osmar, não a mestres.
- **Adiantar a Fase 10:** nada de luta, mestre, animal ou torneio no templo.
- **Custo de arte:** cenário completo + aparelhos + gerador. Ordem de corte: aparelhos reaproveitam o desenho do complexo com outra pele;
  gerador com menos poses. Não se corta: o cenário e os 3 objetos.

## 8. Perguntas para o dono
| # | Pergunta | Recomendo | Alternativa |
|---|---|---|---|
| P1 | Dividir em 9c1 (templo) e 9c2 (árvore + começar na academia)? | **Sim**, nessa ordem | tudo numa 9c só (maior, mais lenta para testar) |
| P2 | O que é o templo? | **Um lugar das histórias do Osmar**, antigo e abandonado no alto da serra, que a escola reforma e ocupa. Amostra de arte antes | um templo que já existe, com gente morando (puxa mestres, que são da Fase 10) |
| P3 | Onde fica o nó "começar na academia"? | **Nó novo pendurado na região CENTRO**, aberto quando a linhagem chegou ao centro (como você pediu) | dentro da região TEMPLO (só abre depois do 5º local, bem mais tarde) |
| P4 | O que são os "~25%" e os "alguns itens"? | **Mudança paga + aparelhos da academia no nível 1 + 25% dos atributos com que o discípulo anterior chegou à academia** | só o lugar e os itens, sem atributos (mais simples, menos recompensador) |
| P5 | As lutas da garagem continuam? | **Sim**, mesma escada de lutas, só o lugar muda | pular para a liga da academia (adianta a campanha; não recomendo) |
| P6 | Depois de comprado, vale sempre ou o jogador escolhe? | **Vale sempre** (mais simples) | escolha no início de cada campanha (garagem ou academia) |

## Resumo para o dono
- A 9c é o templo na montanha, o 5º lugar da escola, e foi dividida em duas partes pequenas.
- **9c1:** depois do cinturão mundial, a tela volta a dizer "TEMPLO NA MONTANHA LIBERADO", você muda para o templo, treina mais e ganha um gerador novo.
- No templo há pelo menos 3 objetos que confirmam histórias que o Osmar contou; o mouse em cima mostra 1 linha.
- **9c2:** a árvore ganha a região TEMPLO e o nó caro que faz a campanha **começar na academia**, como você pediu.
- O nó fica perto do CENTRO, para abrir a partir do 3º local; as lutas continuam as mesmas, só o começo fica mais rápido.
- Preciso de 6 respostas suas (P1–P6), cada uma já com a minha recomendação.

## Decisões do dono (2026-12-08)
- Dividir em 9c1 e 9c2: sim.
- **O templo tem que ser bem diferente de tudo o que veio antes, com uma vista muito bonita.** Quando o jogador chegar, a reação tem que ser "uau, que incrível". A arte do templo é a prioridade de capricho da 9c1.
- No resto (P2 a P6), valem as recomendações do Diretor.
- **Começar mais à frente, em degraus (dono, 2026-12-08):** o nó "começar na academia" vira uma escada de nós. Cada compra adianta o local de início em um passo: academia (2º), depois centro (3º), depois complexo (4º), e assim por diante. Cada degrau fica mais caro que o anterior e só abre depois que a linhagem já chegou ao local seguinte. O Designer da 9c2 define o custo, o % que fica e os itens de cada degrau, e se o último local tem um limite.
