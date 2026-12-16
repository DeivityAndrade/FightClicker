# Fase 11 — Até onde chegamos (escopo)

Diretor de Jogo, 2026-12-16. Worktree `fase-11` (main `a614504c`). É a fase final da história.
Li: `PROMPT.md` §3 (rival, mentor, linhagem, diálogos puláveis) e §5.6 (lutas, derrota que não frustra); `docs/roadmap.md` (Fases 11–13);
`docs/direcao-narrativa.md` (Arco 6, §9 cutscenes, §10 pós-jogo, §11 ideias substituídas); `fase10f-escopo.md`; `fase10f1-design.md` §6 (sinal);
`fase10f2-revisao.md` (O que a Fase 11 precisa saber); `docs/cutscenes/reencontro-final.md` (v2), `prancha-6b.md` (cena 2 e decisões 5–8 do dono),
`cenas-curtas.md` §4, `ideia-do-dono.md`, `gesto-assinatura.md`; `docs/estado-atual.md`.
O jogo não foi rodado para este escopo. **O dono só testa no fim**, então cada decisão daqui se responde sem jogar.

## 1. Em uma frase
No dojo, quem treina na esteirinha aparece: é o **John Bullet, mais velho**, e a escola inteira luta com ele; vencer fecha a história com a
foto no mural e os créditos, e o jogo continua.

**Sensação:** "é ele!" no reencontro (reconhece pelo gesto antes do rosto), luta séria e limpa, e no fim um nó na garganta, calmo, sem fogos.
**Tom:** depois de todo o absurdo da Fase 10, o fim é o mais pé no chão possível: uma lâmpada, uma porta que emperra, dois toques de luva.

## 2. O que já existe e não muda (aprovado não mexe)
- **John Bullet** (1º lutador), voz `first`, gesto de dois toques, luva velha, porta que emperra no ombro, `duck_under`: tudo das 6a–6b.
- **Storyboard do Reencontro v2** (R1–R10, 21,6 s) com as escolhas A do dono (corte 2x no gesto, falsa entrada exagerada, só "John Bullet"
  pequeno na faixa preta, John grisalho com barba por fazer e o mesmo corpo). Falas "então vocês chegaram." / "quero ver o que aprenderam.".
- **Sinal no dojo:** esteirinha de palha com dois pés marcados, poste com a amarração desfiada e a lasca nova, hover "ALGUÉM TREINA AQUI. A
  LASCA É RECENTE.". A arte do sinal **não muda**; a Fase 11 só dá o sentido "de trás para frente".
- **Dojo "Página em branco"**, PASSAR O POSTO (calmo / destaque), volta da vitória, região DOJO. Nada disso muda de número.

## 3. Divisão em subfases (F1)
| Parte | O que traz | Quem pesa mais | Fecha jogável? |
|---|---|---|---|
| **11a — O reencontro e a luta** | gatilho no dojo, John mais velho, prévia com silhueta, cena Reencontro, a luta, derrota clara, versão curta | Diretor de Cutscenes, Artista de Personagens, Designer | sim: chegar ao dojo, enfrentar o John, perder e tentar de novo, vencer (vitória ainda com o letreiro normal) |
| **11b — O fim** | cena Vitória final, foto no mural, créditos, depois dos créditos, revanche, cartaz do menu | Diretor de Cutscenes, Diretor de Arte, Roteirista, UI/UX | sim: a história fecha e o jogo segue |

**Ordem dentro da 11a (luta clara):** storyboard adaptado ao palco (F3) → **amostra ao dono** (John mais velho + palco + 1 quadro do
reencontro) → folha completa → números. A 11b repete o molde: storyboard da Vitória final + amostra da foto → arte final.
Os números (Designer) e o storyboard podem andar em paralelo; a arte final só depois da amostra aprovada.

## 4. O que entra
### 4.1 11a — O reencontro e a luta
**Gatilho (F2)**
- No dojo, o botão grande ganha o modo novo `final` (`acao_principal()` já aceita modo novo sem mexer na tela): **ÚLTIMA LUTA**, desde a
  chegada até a escola vencer o John pela 1ª vez. PASSAR O POSTO continua no dojo, num botão menor ao lado, com a mesma confirmação.
- Depois da 1ª vitória da escola, o botão grande volta a ser PASSAR O POSTO como hoje (aprovado na 10f2).
- A luta só existe **no dojo** (F4). Perder não custa nada: volta para o dojo e pode tentar de novo na mesma estadia, quantas vezes quiser.
- **Trava de coerência:** se o lutador da campanha for o próprio John (Carreira 1), a última luta não aparece. O Programador prova que isso
  não acontece (teste), mesmo que hoje seja impossível chegar ao dojo na Carreira 1.

**Antes da revelação**
- Prévia e bloco PRÓXIMA LUTA: **silhueta** e o título **QUEM TREINA AQUI** no lugar do nome (F7). Números da prévia honestos.
- Nenhum texto novo cita nome, bala, tiro, "primeiro" ou "mestre" antes do marco `cena_reencontro_final`.

**A cena Reencontro**
- O storyboard v2, adaptado ao palco escolhido em F3. Se for o dojo: holofotes **brancos** varrendo a página em branco (R1), sobra a
  lâmpada da garagem pendurada no nada (R2), a porta de enrolar em traço de lápis na borda da página (R3–R6), e no R7 **ele para sobre os
  pés marcados da esteirinha**: é aí que o sinal se paga, sem trocar a arte dele.
- Pulável a qualquer momento (0,3 s até o R10). Marco gravado no começo. Tentativas seguintes: versão curta de ≤ 1,5 s.

**A luta (luta clara)**
- Uma luta só, 3 rounds, motor de sempre, escolha tática de sempre (F8). John tem **um traço que se lê na hora** e está ligado ao gesto:
  os dois toques de luva avisam o golpe forte dele. O Designer escolhe o efeito; a regra é "quem viu o gesto 1 vez entende".
- **Derrota clara:** a tela de fim mostra quanto faltou e **uma linha** do que pesou (no padrão das derrotas que já existem) + 1 fala curta
  do John, pulável. Nada de "por que perdi?".
- **Força (F5):** vencível na **1ª estadia no dojo**, depois de alguns minutos de treino lá (meta abaixo). Base: renda na chegada
  2–6×10¹¹/s, `mult_local` ×64 a ×112, clique 0,9–3× a renda sem a mão.

**Arte (visual impactante)**
- **John mais velho** (pedido já escrito em `reencontro-final.md`): mesmo corpo, grisalho, barba por fazer, sem símbolo da escola;
  parado, `duck_under`, `walk`, `look_emblem`, guarda com `smile`, gesto lento e curto, conjunto de luta, retrato 32×32 e silhueta.
  No capricho do Bento e do Credor; nada "feito às coxas".
- **Cara própria do final:** traço de grafite/lápis + a **luz amarela da lâmpada da garagem**, a única luz quente da página em branco.
  Proibido: feixe verde (Visitante), sombra preta (Mestre), brasa ou partículas douradas (Credor), qualquer imagem de bala, tiro ou sangue
  (o "Bullet" é só o nome).

### 4.2 11b — O fim
- **Cena Vitória final** (storyboard novo do Diretor de Cutscenes, 15–20 s, pulável), a partir do que já está anotado: mão estendida, a
  troca "essa eu não te ensinei." / "você ensinou quem me ensinou.", corte para a escola, a foto dos dois no mural, o quadro abre para as fotos
  das gerações deste save, som de alguém treinando, e na última imagem o discípulo faz o gesto pela 1ª vez. Só na 1ª vitória da escola.
- **Créditos** (F10): curtos, puláveis, sobre a linhagem real do save (as fotos das gerações).
- **Depois dos créditos (F9):** o jogo **continua** na mesma campanha, no dojo. Ficam para sempre: a foto no mural (perto da foto da garagem),
  o título **ATÉ ONDE CHEGAMOS** na linhagem e um cartaz novo na parede do menu. Nenhum prêmio de poder.
- **Revanche (F6):** em toda estadia no dojo depois da 1ª vitória, o John treina na esteirinha (laço calmo, gesto de vez em quando). Clicar
  nele abre a revanche: versão curta, mesma luta, **sem Legado nem prêmio de poder**. Só conta no histórico ("vitórias sobre o John").

## 5. Fica de fora
| Item | Onde |
|---|---|
| Modo infinito, torre, revanche fora da campanha, recompensas cosméticas de luta | 12 |
| Região nova na árvore / destino novo para o Legado que sobra | 12 (a região DOJO ainda dura ~4–5 campanhas depois da final) |
| Degrau 3 ("começar mais à frente"), buraco dos 55% que não chegam ao dojo | 13 (P8, P9 da 10f2) |
| Música, som do rasgo, configurações | 13 |
| Pendências P1–P12 da 10f2 (ícone do lápis etc.) | 13 |
| John em outros locais (garagem, academia) depois do fim | — (só se o dono pedir) |
| Chefe com várias fases no John | — (F8; a ideia continua guardada para outro chefe) |
| Steam, conquistas | 14 |

## 6. Save
- v13, só campos opcionais: marcos `cena_reencontro_final` e `cena_vitoria_final`, vitórias sobre o John, título na linhagem. Se precisar de
  v14: migração com teste.
- A cópia do save do dono abre sem erro e **sem nada novo** enquanto a campanha não estiver no dojo.

## 7. Critérios de aceite
### 11a
1. **Nada muda antes:** `foto.gd` de uma campanha que não chega ao dojo **idêntica à main**.
2. **Gatilho:** no dojo, ÚLTIMA LUTA é o botão grande desde a chegada até a 1ª vitória; da prévia à luta em ≤ 2 cliques; PASSAR O POSTO
   continua acessível em 1 clique com a confirmação de sempre. Fora do dojo, nada aparece. Com o John como lutador, nada aparece (teste).
3. **Sem pista antes:** antes do marco, busca nos textos e telas da prévia pelo nome, bala, tiro, "primeiro", "mestre" = 0; retrato = silhueta.
4. **Reencontro:** toca 1 vez por save, pulável em qualquer quadro (0,3 s até a luta), não muda nenhum número; depois, versão curta ≤ 1,5 s.
   Depois do marco, retrato e nome verdadeiros em todo lugar.
5. **Luta clara:** o Diretor e o dono aprovam o storyboard e a amostra **antes** da folha completa. Na luta, o golpe forte do John vem
   **sempre** depois dos dois toques (teste no motor). Na derrota, aparece quanto faltou + 1 linha do motivo.
6. **Força (meta do Designer, medida no motor e no simulador):** na 1ª chegada ao dojo, ≤ 20% vencem no minuto 0; mediana para vencer
   **8–15 min de dojo**, p90 ≤ 25 min; as artes (e as combinações com 2ª arte) ficam a ±15% umas das outras na mediana.
7. **Teto:** `teto` com 24 jogadores e a luta final como trecho novo **≤ 10%**.
8. **Arte:** John mais velho reconhecível pela silhueta ao lado do John da 6a (o Diretor compara as duas folhas); nada de verde, sombra preta,
   brasa/dourado, bala, tiro ou sangue.
### 11b
9. **Vitória final:** toca 1 vez por save (na 1ª vitória da escola), pulável; a foto fica no mural e no histórico mesmo se pular.
10. **Créditos:** puláveis; mostram as gerações reais do save; terminam de volta no dojo, com a campanha viva e o PASSAR O POSTO em destaque.
11. **O jogo continua:** depois dos créditos dá para treinar, passar o posto e começar outra campanha; nada some do save.
12. **Revanche:** só no dojo, depois da 1ª vitória; versão curta; **0 de Legado e 0 de poder** (teste: Legado e atributos iguais antes e depois).
13. **Menu:** cartaz novo só com `cena_vitoria_final`.
### As duas
14. `tools/run_tests.ps1` verde, save de teste próprio, janelas em `--position 1950,40 --max-fps 30`, `--headless` sempre que der.
15. `ui_audit --estados todos --estrito` com **0 problemas**, `ignore` ≤ 15; estados próprios: ÚLTIMA LUTA no dojo, prévia com silhueta,
    prévia revelada, derrota, créditos, mural com a foto, John na esteirinha, menu com o cartaz.

## 8. Riscos
- **Contradição da luva (pergunta aberta).** O dono escolheu "a mesma luva velha" para o John mais velho (escolha 8), mas a luva velha é
  "o par dele", passado a cada discípulo na sucessão. Proposta: o John usa **um par igual, também remendado** (mesma arte, remendo em outro
  lugar), e o R8 ganha força porque ele olha o símbolo **e** o par que deu. O Diretor de Cutscenes confirma no storyboard; vai para o dono.
- **Palco x arena aprovada.** A sala de concreto foi aprovada em 2026-11-11, antes de existir o dojo. Mudar o palco é decisão do dono (F3).
- **Chegar ao dojo ainda é longo.** 55% das campanhas do centro não chegam. A 11 não resolve isso (é da 13); por isso a luta tem de ser
  vencível na mesma estadia e a derrota não pode mandar o jogador "de volta ao começo".
- **Fim que vira fazenda.** Revanche com prêmio = farm. Proteção: revanche sem Legado nem poder (critério 12).
- **"Bullet" puxa tiro.** Nenhuma imagem de bala, nem em piada. O nome aparece só no R7 e no HUD.
- **Repetir o dono do torneio.** Ele já teve transformação em 2 fases. O John não transforma; a surpresa é o reencontro (F8).
- **Custo de arte:** John mais velho completo + palco + 2 cenas + foto + cartaz. Ordem de corte: cartaz do menu reaproveita a foto; John na
  esteirinha usa o parado + gesto curto. **Não se corta:** o John mais velho no capricho, o R4–R7 e a foto no mural.

## 9. Decisões para o dono
| # | Decisão | Recomendo | Alternativa |
|---|---|---|---|
| F1 | Dividir a fase | **11a** (reencontro e luta) → **11b** (vitória, foto, créditos, revanche) | uma fase só (mais lenta para fechar) |
| F2 | Onde a luta final começa | **No dojo, botão grande ÚLTIMA LUTA** desde a chegada até a 1ª vitória; PASSAR O POSTO vira botão menor ao lado | só aparecer quando a volta da vitória der o aviso (~10 min de dojo) |
| F3 | Palco da luta | **O próprio dojo**: a lâmpada da garagem e a porta de enrolar (em traço de lápis) entram na página em branco; o John para **nos pés marcados da esteirinha** (o sinal se paga) | a sala de concreto aprovada em 2026-11-11, separada do dojo (o sinal fica sem ligação visual) |
| F4 | Liberada quando | **Em toda estadia no dojo**, qualquer campanha; perder = tenta de novo na hora, sem custo | liberada em qualquer local depois da 1ª chegada (não faz sentido de força e adianta a 12) |
| F5 | Quão forte é o John | **Vencível na 1ª estadia**: mediana 8–15 min de dojo, ≤ 20% vencem na chegada | exigir mais de uma campanha (refaz ~28 min; frustra) |
| F6 | Revanche | **Sim, só no dojo**, clicando no John que passa a treinar na esteirinha; versão curta, sem Legado nem poder | botão REVANCHE sem o John no cenário / sem revanche até a 12 |
| F7 | Quem é e como aparece antes | **John Bullet mais velho** (decidido em 2026-11-13/14). Antes da cena: silhueta e o título **QUEM TREINA AQUI** (ecoa o sinal, sem nome) | "???" no lugar do título (mais seco, não liga ao sinal) |
| F8 | Chefe com fases? | **Não**: uma luta com 1 traço legível (os dois toques avisam o golpe forte) | duas fases (repete o dono do torneio e lê pior) |
| F9 | Depois dos créditos | **O jogo continua** no dojo; foto no mural, título ATÉ ONDE CHEGAMOS, cartaz no menu; sem prêmio de poder e sem região nova; o Legado que sobra espera a 12 | créditos → campanha encerrada (anti-incremental) / pequena região FINAL na árvore (adianta a 12, pesa no teto) |
| F10 | Créditos | **Curtos e puláveis**, sobre as fotos das gerações do save | créditos fixos tipo filme (iguais para todos) |

**Pergunta aberta para o dono (créditos):** que nomes entram (o seu, "feito com Godot", a equipe)? E a luva do John: aceita o par igual e
remendado (§8)?

## Resumo para o Produtor
- A Fase 11 fecha a história: no dojo, quem treina na esteirinha é o **John Bullet mais velho**. Reencontro (storyboard já aprovado),
  luta clara com um traço só (os dois toques avisam o golpe forte), vitória com a foto no mural e créditos. **O jogo continua depois.**
- Divido em **11a** (reencontro e luta) e **11b** (fim, créditos e revanche). Storyboard e amostra ao dono antes de qualquer folha completa.
- As decisões mais importantes: **F2** (ÚLTIMA LUTA como botão grande no dojo), **F3** (luta no próprio dojo, com a lâmpada e a porta da
  garagem; ele pisa nos pés marcados) e **F5** (vencível na mesma estadia, sem refazer a campanha).
- Revanche só no dojo e sem prêmio; nenhuma região nova na árvore (o Legado que sobra é da Fase 12). Duas perguntas: nomes dos créditos e a luva do John.

## Aprovação do dono (2026-12-16)
O dono aprovou F1–F10 como recomendado ("aprovo"). Luva do John mais velho: um par igual, também remendado (aprovado).
Ainda em aberto: os nomes dos créditos (perguntar ao dono antes da 11b).
Nomes dos créditos (respondido pelo dono em 2026-12-16):
- Deivity Andrade: fez tudo (criação, direção, produção).
- Henrique Correa: testes.
- Matheus Cardoso: algumas movimentações de personagem e testes.
Arte do John mais velho: o dono aprovou a amostra v2 (docs/arte/mockups/fase11_john_amostra_v2.png, gerador make_amostra_fase11_john_v2.gd) em 2026-12-16 ("gostei assim"). A folha completa segue a v2 sem mudar o que foi aprovado.
Palco da luta final: o dono aprovou a amostra (docs/arte/mockups/fase11_arena_dojo_amostra.png, gerador make_amostra_fase11_arena_dojo.gd) em 2026-12-16 ("aprovo"). A arte final segue a amostra sem mudar o aprovado.
