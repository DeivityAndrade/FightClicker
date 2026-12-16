# Fase 10f2 (Região DOJO): revisão do Diretor e fechamento da Fase 10

Diretor de Jogo, 2026-12-16. Worktree `fase-10f`, commit `ccef9e24` (B1 e B2 do QA corrigidos; R1 explicado em `a6383416`).
Li: `fase10f-escopo.md`, `fase10f2-design.md` (com D1–D5 aprovadas pelo dono), `fase10f2-textos.md`, `fase10f2-qa.md`, `fase10f1-revisao.md`;
capturas `ui_audit_10f2` (`f10f2_arvore_dojo_4`, `posto_calmo`, `posto_aviso`, `posto_janela`, `rasgo_1..6`) e o mockup `fase10f2_regiao_dojo.png`.
Conferi no código o `acao_principal()` (B1) e a tolerância do `test_fase10f2_motor` (1,5×).

## Veredito
**APROVADA.** Tudo o que mandei da 10f1 para a 10f2 foi feito: A1 (botão), A2 (rasgo), A4 (teste no motor) e a região cobrada sabendo dos ~15% a
mais de Legado. Nenhum bug aberto. `run_tests` verde e `ui_audit` completo com 1.255 estados e 0 problemas (isso resolve o R2 do QA). O que
sobra é acabamento e vai para a 13. A **Fase 10 está fechada**.

## O que ficou bom
- **PASSAR O POSTO no lugar do LUTAR! (A1).** No dojo a pergunta é "fico ou passo o posto?", e agora o botão grande responde isso. A diferença
  entre calmo (escuro) e destaque (creme com a faixa vermelha) se vê na hora, e o destaque chega junto com o aviso "O GROSSO JÁ VEIO… SEM PRESSA"
  do bloco VOLTA DA VITÓRIA. As duas peças falam a mesma coisa ao mesmo tempo. Um clique nunca passa o posto (a confirmação mostra o Legado,
  o cinturão e a Honra). Botão morto sumiu: é o "luta clara" aplicado.
- **Rasgo longe do "R" (A2).** Nas capturas 1 e 6 o raio sai da viga ou da borda da parede e não toca a letra, o alvo nem o HUD. A arte, os 4
  quadros e os 0,8 s não mudaram: "aprovado não mexe" respeitado. O veto do Diretor de Arte ao antigo ponto 6 (atrás da loja) foi a decisão certa.
- **Teste no motor (A4).** Era o ponto fraco da 10f1. Agora as 6 combinações batem 1,00 com o simulador, e a tolerância ficou mais apertada
  (1,5×). A diferença de ~30% que o QA viu era da montagem do teste (tempo de arte zerado), e não do jogo. O balanço do fim está provado no jogo
  de verdade, e não só no robô.
- **Região DOJO.** Com 4 nós de efeitos que já existem, 370 mil de Legado e cerca de 6 campanhas para fechar, ficou dentro da meta de 4 a 7 em
  todas as combinações. Nenhum nó dá Legado e nenhum nó antigo mudou. Quem não compra joga igual (60 de 60 jogadores, e o `foto.gd` igual ao da 10f1).
  A recompensa se vê: com a região cheia, a campanha chega ao dojo ~17% mais rápido.
- **No mapa, a região tem cara própria.** O ladrilho azul quadriculado de caderno, ao lado da pedra do TEMPLO, combina com o mockup e com a
  "página em branco". Os textos (margem, lápis, roda, página) têm o tom calmo certo, com humor só no detalhe.
- **Teto final 6,1%** (era 7,5% na 10c2): a região deixou o fim mais estável, não mais quebrado.

## O que desvia da visão (nada bloqueia)
- **Ícone do `doj_pencil` é a luva vermelha** (`skill_body_jab`, o ícone genérico do clique, usado na árvore toda). Não é a luva velha do
  1º lutador e não aponta para ele, mas a regra da região era "sem luva". Aceito agora; na 13 trocar por um lápis (o ícone combina melhor com
  o nome "Lápis apontado").
- **Comentário do teste diz que o JSON ainda fala em 2×** (`test_fase10f2_motor.gd:19`, "não regerada"). Só documento: na 13, regerar o
  `fase10f2_casos.json` com 1,5× para não confundir quem ler depois.

## Vai para a Fase 13 (Polimento)
| # | O quê | De onde |
|---|---|---|
| P1 | Rasgo novo (antes e depois para o dono: curva com fiapos, aba levantada) + som de papel | 10f1 A6 |
| P2 | Linha VOLTA DA VITÓRIA a ~6 px da HONRA na tela de fim | 10f1 A3 |
| P3 | Ligar os cartões de mudança (`move_card`) de todos os locais de uma vez | 10f1 A5 |
| P4 | COMPASSO apertado entre a TV e os funcionários (arte final, sem mexer na amostra aprovada) | 10f1 A7 |
| P5 | Mural no dojo, só se o dono pedir (avisar que hoje ele fica na tela de passar o posto) | 10f1 A8 |
| P6 | Amarração do poste do sinal nunca com cor de faixa nem etiqueta | 10f1 |
| P7 | Ícone do `doj_pencil`: lápis no lugar da luva | esta revisão |
| P8 | Degrau 3 ("começar mais à frente") e a regra de calendário do Bento. Base: centro → dojo em mediana 27:39 e p90 31:11 | F5 |
| P9 | **O maior buraco do fim:** 55% das campanhas que começam no centro não chegam ao dojo (41% caem na liga nacional) | design §6 |
| P10 | R1 de sempre: CENTRO vazio na Sabão regional ~10,5% | design §7 |
| P11 | Estados `f10f1_*` do verificador com 14 bi/s, que não é o real (2–6×10¹¹/s) | design §5.3 |
| P12 | Regerar `fase10f2_casos.json` com a tolerância de 1,5× | esta revisão |

## Balanço do fechamento da Fase 10
- A Fase 10 levou a escola do **templo ao fim da realidade**, com o urso, a prensa, o Visitante, o Mestre e a Sombra, o dono do torneio
  (caçador que vira demônio de almas), o título "RECOMPENSA: PAGA" e o dojo na página em branco. O absurdo subiu degrau por degrau, e o dojo
  fecha com calma, que é o contraste certo antes do final.
- O incremental continua saudável: o Legado tem destino (LINHAGEM, ELITE, TEMPLO e DOJO) por ~6 campanhas depois da 1ª chegada ao dojo, o
  teto está em 6,1% e nenhum ganho é sem limite.
- A lição que fica é a do Naufrágio: chefe que não se entende na hora é reprovado. Os chefes que vieram depois (o Visitante e o dono do torneio)
  passaram porque tiveram storyboard antes.

## O que a Fase 11 (final) precisa saber
1. **O sinal já está plantado** (esteirinha de palha com os pés marcados, poste com a lasca nova, "ALGUÉM TREINA AQUI. A LASCA É RECENTE.").
   A Fase 11 é que paga isso: o último adversário é o 1º lutador. Até lá, nada no jogo pode dar nome ou pista. Na revelação, o sinal tem de fazer
   sentido "de trás para frente" (os pés na esteira, a lasca), sem trocar a arte aprovada.
2. **Onde a luta final começa.** No dojo o botão grande hoje é PASSAR O POSTO, e não existe luta. A Fase 11 decide o gatilho da luta final sem
   trazer de volta um LUTAR! morto. A API `acao_principal()` já devolve um `mode` e aceita um modo novo (por exemplo, "final") sem mexer na tela.
3. **Chegar ao topo de novo custa caro.** A campanha do centro até o dojo leva ~28 min (p90 31), e mais da metade não chega. Se a final pedir
   "chegar ao dojo e vencer", o jogador refaz isso. O escopo da 11 precisa responder: a luta final fica disponível em toda chegada ao dojo, ou
   fica liberada para sempre depois da 1ª? E dá para revanche sem refazer a campanha? O degrau 3 só é decidido na 13, então a 11 não pode contar com ele.
4. **Força de referência para balancear o final:** na chegada ao dojo a renda é de 2–6×10¹¹/s, o `mult_local` vai de ×64 a ×112 (com a região),
   e o clique vale de 0,9 a 3 vezes a renda sem a mão. O `teto` da Fase 10 não tem trecho depois do dono. A luta final entra como trecho novo e o
   teto tem de ficar ≤ 10%.
5. **Luta clara e storyboard antes.** O último adversário é o chefe mais importante do jogo: storyboard do Diretor de Cutscenes, amostra para o
   dono antes, e leitura na hora no começo e na derrota. Pode usar a ideia do "chefe com fases", desde que cada fase se entenda na hora.
6. **Legado depois do fim.** Umas 6 campanhas depois da 1ª chegada ao dojo, o Legado volta a sobrar. A Fase 11 (ou a 12) decide se o pós-final
   tem destino para ele ou se o jogo "acaba" nos créditos, sem fazenda.
7. **Tom:** o dojo é calmo e sem cores de efeito (nada de feixe verde, sombra preta ou brasa dourada, que já são do Visitante, do Mestre e do
   Credor). O final pode escalar, mas precisa de identidade visual própria.

## Resumo para o Produtor
- **10f2 aprovada, e a Fase 10 está fechada.** No dojo o botão grande virou PASSAR O POSTO: calmo no começo, em destaque quando a volta da
  vitória já rendeu o grosso. O rasgo do crítico saiu de cima do "R" sem mudar a arte aprovada. A região DOJO (4 nós, 370 mil) dura cerca de 6 campanhas.
- O teste no motor provou que o jogo de verdade bate com o simulador (1,00 nas 6 combinações). O teto final é de 6,1%, e as telas estão com 0 problemas em 1.255 estados.
- Para o Polimento (13): rasgo novo com som de papel, ícone de lápis no lugar da luva, o buraco das campanhas do centro (55% não chegam) e o degrau 3.
- Para a Fase 11: o sinal já está plantado. Antes do escopo, decidir onde a luta final começa, se ela fica liberada depois da 1ª chegada e se tem
  revanche sem refazer a campanha inteira.
