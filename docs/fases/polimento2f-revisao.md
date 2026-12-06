# Polimento 2f: revisão do Diretor (Pegada, Jiu-jitsu)

Diretor de Jogo, 2026-12-06. Branch `polimento-2f` (worktree `fase-8b`), commit `890725b`.
Li: `polimento2-escopo.md` (P2f e "fica de fora"), `polimento2f-design.md` (com §14, D1–D8 todas pela recomendação), `polimento2f-textos.md`,
`polimento2f-arte.md`, `polimento2f-api.md`, `polimento2f-qa.md` (APROVADO COM RESSALVAS, B1–B6). Vi `polimento2f_no_antes_depois.png`,
`polimento2f_osmar_antes_depois.png` e as capturas `p2f_*` **refeitas depois do `890725b`** (auditoria: 861 estados, PROBLEMAS 0, ignore 12).

## Veredito
**Aprovado para a main.** Nenhum retoque obrigatório. Os retoques do QA (B1, B2, B3, B5, B6) e o braço do Osmar já estão no código e
aparecem nas capturas novas: nó com duas pontas (não lê mais como caveira), "RASPOU!" grande logo acima da dupla, sem "VAI!" nas capturas forçadas.

## O que ficou bom
- **Verbo próprio:** dosar. Segurar sobe, soltar desce, com inércia curta. É o único minigame "de acompanhar": Boxe é tempo, Muay Thai é mira,
  Jiu-jitsu é controle. Combina com o que o JJ é.
- **A cena ensina sozinha:** na contagem a faixa já está em volta da manga parada e a placa diz "SIGA A MANGA". Robô do QA sobe a 1ª posição
  1,25 s depois do VAI, em 100%.
- **Erro cômico e curto (D1):** raspou = você de costas, pernas para o alto, ele rindo por cima, 0,8 s, volta uma posição, sem perder ponto.
  Só o relógio perde a rodada: o médio perde "quase pegando", que é a sensação certa do jiu-jitsu.
- **Momento-assinatura:** FINALIZOU! com os 3 tapinhas e o Osmar de punho no ar ("ISSO! BATEU."). O Osmar de joelhos refeito ficou mais
  natural (mão no joelho, punho alto e limpo); o dono aprovou.
- **Anti "clica em tudo" mais forte de todos:** segurar, soltar, martelar e aleatório fazem **0 rodadas**; 64 ritmos fixos nunca vencem a partida.
  O "encaixe foge da faixa" (D2) resolveu isso no design, não com remendo.
- **Economia intocada:** mesma vaga do Choque (metade das vagas de treino só para quem é do JJ), 14,90 convites/h, `foto.gd` idêntica,
  teto 8,4%, AQUECIDO um `bool` só, save v13 sem campo novo.
- **Prêmio:** "MANGA NA MÃO", nome PEGADA uma vez, contadores com palavra própria (PLACAR, CHAVES, RASPADAS). Janela no meio, nada cortado.

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em ≤ 5 s; faz a coisa na 1ª partida | **Cumpre.** 1ª subida ~3,3 s depois de abrir a tela, 100%; aula sem raspar 100% (QA e médio) |
| 2 | Convites/h iguais à main; nada novo fora do JJ; nunca 3 iguais | **Cumpre.** 14,90/h nas 8 linhas, instantes idênticos, sorteio fora do JJ com o mesmo hash, maior corrida = 2 |
| 3 | Quem ignora: `foto.gd` idêntica | **Cumpre** (md5 igual à main) |
| 4 | Teto ≤ 10%; AQUECIDO não acumula; "JÁ GUARDADO" | **Cumpre** (JJ 8,4% = pior geral; folga 1,6 mantida) |
| 5 | `ui_audit --estados todos --estrito` = 0, sem `ignore` novo | **Cumpre** (861 estados, 0, ignore 12), refeito depois dos retoques |
| + | Médio vence ≥ 1 rodada em 2 de 3 partidas | **Cumpre, no limite no Kid:** 98,8% (Dudu) → 71,3% (Kid); 1ª partida 100 / 98,8% |
| + | Partida ≤ 45 s | **Cumpre por construção** (máx. 41,0 s em ~120.000 partidas) |

## Lições da P2e, uma a uma
| # | Lição | Situação |
|---|---|---|
| 1 | Escala x2 e fundo próprio desde o início | **OK.** Tatame 320×180 ×2, dois corpos inteiros no chão + raspada + Osmar cabem |
| 2 | Aula com marcador parado e faixa sobre ele | **OK.** Manga parada em 0,45 por 2,5 s, faixa em volta já no PREPARAR (`p2f_contagem`) |
| 3 | Frase no centro em placa, margem contra personagens | **OK.** Placa logo abaixo do PREPARAR, ~80 px acima das cabeças, longe do Osmar |
| 4 | Anti-afobado medido antes da arte + extras | **OK.** Medido no design §2.7 e repetido pelo QA com paridade 0 diferenças entre jogo e simulador |
| 5 | Erro cômico e curto | **OK.** 0,8 s, sem ponto, rodada segue; "RASPOU!" agora lê (B2) |
| 6 | Verificador com estado para cada pose pós-momento no 1º PR | **OK.** `p2f_raspou`, `_raspou_levanta`, `_tapinha`, `_tempo`, `_intervalo` já no `ea94ee1` |
| 7 | Ritmo da arte vem do manifest | **OK.** `fps`, `contact_frames`, `hold_last` no manifest; `pass` 3/6 = 0,5 s = `pass_s` |
| 8 | Nome uma vez no prêmio; contadores com palavra própria | **OK** |
| 9 | Indicador só quando vale | **OK.** "ESCAPOU!" só se a manga sai de dentro; "VAI!" fora das capturas forçadas (B3) |
| 10 | Refazer capturas depois de retoque | **OK.** Esta revisão viu capturas do `890725b` |
| 11 | Mesma vaga, sem peso extra; folga do teto | **OK.** `slot: "train"`, teto 8,4%, nenhum corte |

## Riscos pesados
- **Jogador lento (reação ≥ 0,30 s) quase nunca vence rodada** (novato 10% no Dudu, 0% no Kid; distraído 0%). **Aceito, não bloqueia:**
  o minigame é opcional, ele ainda leva 42–57% do prêmio (piso 25%), o Choque do JJ continua na outra metade das vagas e a 1ª partida da vida
  é mais lenta (novato 41% no Dudu). Nada trava a progressão. Se o dono, jogando, sentir duro: a alavanca é o `dwell` (esperas) dos níveis
  baixos, **nunca** `speed`.
- **Kid a 4 pontos dos 67%.** A curva é íngreme na velocidade (+0,08 derruba para 26%). Fica **travado**: qualquer mudança em `speed`,
  `band_h`, `grip_s` ou `dart_chance` da Pegada só entra com `qa_p2f_robos` repetido.

## Retoques
Nenhum obrigatório. Anotados (não bloqueiam):
| # | Quem | O quê |
|---|---|---|
| A1 | Dono (observar no teste) | A ponta vermelha da faixa preta (barra) fica no pé e pode ser lida como "zona ruim" (no Na Medida, vermelho = erro). Se o dono estranhar, a ponta vira de outra cor ou sobe para o topo |
| A2 | UI/UX (geral, não P2f) | Na fonte pequena a vírgula parece ponto ("SUBIR, SOLTE" lê "SUBIR. SOLTE"; "2 A 0, CHAVES"). Vale para o jogo todo: olhar quando mexer na fonte |
| A3 | Programador (opcional) | `qa_p2f_saves.gd` é autocontido: pode entrar no `run_tests` |

## Fica para depois
- Barra de espaço / teclas no lugar do clique (D5): **tela de configurações**, junto com o som.
- Parceiro e figurino por local, parceiros absurdos: **Fase 10** (D6).
- Posições novas de chão: fora do Polimento; só se a Fase 9 trouxer golpes novos de JJ.

---

## Fechamento do Polimento 2 (P2a → P2f)
**O que o Polimento 2 entregou**
- **P2a/P2b:** som, saves do Ringue, testes e limpeza; Açougueiro fechado.
- **P2c:** Demonstração no lugar da Panfletagem.
- **P2d/P2e/P2f:** um minigame por arte, cada um com verbo próprio (Aparador = mirar, Na Medida = tempo, Pegada = controle), na mesma vaga
  do Choque, com sorteio que deixa quem não é da arte jogando exatamente a main.
- **Números de pé do começo ao fim:** 14,90 convites/h, `foto.gd` idêntica em todas as subfases, teto 8,4% (≤ 10%), save v13, ignore 12.
- **Regras do estúdio que nasceram aqui e ficam:** uma escala de pixel por tela; frase de instrução no centro em placa; 1º momento fixo e
  fácil (aula); anti-afobado medido antes da arte; erro cômico e curto; verificador com as poses pós-momento já no 1º PR; ritmo da arte no
  manifest; recapturar depois de retoque.

**O Polimento 2 está fechado** quando a P2f entrar na main.

**O que vai para a Fase 9 (do escopo do Polimento 2 e das revisões)**
- 2ª arte e híbridos; liga mundial; remedir as travas do Açougueiro com um "jeito" a mais; legado sobrando depois da ELITE (D2 da 8b2).
- Golpes novos nas artes (cotovelo do Muay Thai na luta, golpes de Boxe, posições de chão), só se a Fase 9 pedir.
- Uma 4ª arte, se vier, ganha verbo próprio. Karatê não entra.
- **Pergunta para o escopo da Fase 9:** com 2 artes, qual minigame o Osmar chama na vaga de treino? (A folga do teto é 1,6 ponto: cuidado.)
- Fora da Fase 9: tela de configurações (som, teclas, acessibilidade) sem fase marcada (**decidir com o dono**); Fase 10 (parceiros absurdos,
  urso, Gato Preto, pilha absurda da Demonstração); Fase 13 (offline, sons novos, volume por canal, conquistas).

---

## Roteiro de teste para o dono (~10 min)
1. Abrir um save de **Jiu-jitsu** e ficar na sala até o Osmar chamar a **Pegada** (balão com o ícone do punho segurando a faixa). Clicar **IR**.
2. **1ª partida:** no PREPARAR, ler a placa e ver a faixa branca em volta da manga azul. No VAI, segurar o botão esquerdo e soltar para
   seguir a manga. Conferir: a barra fina ao lado fica amarela quando "encaixa", e GUARDA → PASSAGEM → MONTADA → **FINALIZOU!** com os
   tapinhas e o Osmar comemorando.
3. **Errar de propósito:** soltar e deixar a manga fugir até ele **raspar**. Ver a pose de pernas para o alto, "RASPOU!" acima da dupla,
   e que a rodada continua.
4. **2ª partida:** só segurar o botão o tempo todo (ou martelar). Deve perder as rodadas no TEMPO! e levar pouco ("ESCORREGADIO DEMAIS"
   ou "TATAME EM DIA").
5. Vencer uma partida 2 a 0 ou 2 a 1: janela "MANGA NA MÃO" com AQUECIDO; vencer de novo antes de lutar: "AQUECIDO JÁ GUARDADO".
6. Lutar a seguinte e ver o AQUECIDO sendo usado. Com um save de **outra arte**, conferir que a Pegada nunca aparece.
7. Observar: o nó da faixa (não deve parecer caveira), o braço do Osmar, e se a ponta vermelha no pé da barra incomoda (A1).
   Dizer se achou **difícil demais** jogando devagar: aí mexemos nas esperas, não na velocidade.

## Resumo para o Produtor (repassar ao dono)
- A Pegada do Jiu-jitsu está **aprovada para a main**: ensina sozinha, raspar é engraçado e curto, e segurar/martelar sem olhar não ganha rodada.
- Os retoques já entraram: nó da faixa redesenhado (sem caveira), "RASPOU!" maior, braço do Osmar refeito. Verificador com 0 problemas.
- Ponto de atenção: quem reage devagar quase não vence rodada (ainda leva parte do prêmio, nada trava); se você sentir duro, a gente alivia as esperas.
- Com a P2f na main, **o Polimento 2 fecha**: 3 minigames de arte, economia e saves intactos. Próximo: escopo da Fase 9 (2ª arte, híbridos, liga mundial).
