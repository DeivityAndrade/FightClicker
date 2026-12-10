# Fase 10b — Gato Preto mundial: o chefe Cornélio (revisão do Diretor)

Diretor de Jogo, 2026-12-10. Branch `fase-10b`, ponta `2130ef2b` + o B6 ainda não comitado na pasta, worktree `.claude/worktrees/fase-8b`.
Lido: `fase10-escopo.md` (§4.2, critérios 1–6 e 18–22), `fase10b-propostas.md`, `fase10b-design.md` (D1–D10), `fase10b-textos.md`,
`fase10b-qa.md` (reprovado, depois aprovado no reteste §12), `fase10a-revisao.md`. Conferi `data/ronda.json` (`night_w3` ligado, falas do
Capivarão ligadas) e `ui/tela_luta.gd` (`hud_do_adversario_da_fase2`). Não rodei o jogo: a evidência de jogo é a do QA.

## Veredito: APROVADO
Sem bloqueio. O B6 (barra vermelha na virada) já tem correção na pasta e só precisa de conferência rápida do QA antes do PR.

## O que ficou bom
- **Visão cumprida:** a piada da 10a ("ninguém explica o coelho") virou a resposta. É absurdo tratado com seriedade, e o coelho nunca fala:
  só mostra cartas. Quem reparou no coelho desde o 1º degrau ganha a recompensa.
- **Ideia do dono bem feita:** chefe de 2 fases com **a vida que continua** (D1). O Magno pesa (o resultado cai de 77% para 38%), a luta usa
  1 semente só, a prévia soma as 2 fases e o motor ficou igual para as lutas antigas (foto idêntica, 280 lutas exatas iguais).
- **Lições da 10a resolvidas:** B3 (o lençol, o sumiço, a carta e o JÁ VI! aparecem em 100% das lutas, provado em 2.880 lutas e em lutas reais)
  e R5 (quem chega forte vê o Magno sumir na queda e passa sempre pelo coelho).
- **Calibre:** chefe com 31–40% nas 6 combinações no ponto de calibre (critério 4), desafio raro com 2–6%, plano B como resposta clara ao
  "JÁ VI ISSO" (+12 a +56 pontos em 9 das 12). Perder é pequeno e dá pista (T9–T11).
- **Visual impactante:** a lona sobe, a Lua Torta acende e o coelho pula no ringue. A carta virando com a luva, a Lua Torta na parede do menu,
  a cartola na prateleira e a página do álbum (o vulto desenhado dentro da cartola) dão um prêmio bonito e com personalidade.
- **Regras incrementais preservadas:** opcional, relógio parado, nada de poder de dia, O LENÇOL só visual (D7, não mexe no teto), critério 2
  provado, save do dono intacto.
- **Qualidade:** 6 bugs do QA tratados (B1–B5 corrigidos e conferidos), `run_tests` verde, `ui_audit` estrito com 0 problemas (13 ignores),
  165/165 nos testes extras do QA.
- **Pendências da 10a fechadas:** docs e comentário do terraço e do relógio de 21h limpos, falas do Capivarão ligadas.

## O que desvia (leve) ou fica de olho
- **A janela do chefe é curta:** de 42T a 59T a chance vai de 2% para 96%. Isso é coerente com o templo, mas quem demora a pegar o capuz encontra
  um chefe fácil. Não muda nada agora: o momento continua garantido para todos.
- **A prévia com 200 sementes erra até 7–8 pontos em alguns casos.** É ruído de amostra, sem viés (média −0,9). Aceito. Se o dono reparar,
  a alavanca é subir para ~500 sementes só nas lutas de chefe.
- **MT Canela é a combinação mais dura** (31%, e 52% com 2 pistas). O plano B leva a 66–68%. Aceito: é a lição do "JÁ VI ISSO".

## Pendências (antes do PR)
1. **B6:** a correção (`limpar_baixa()` na barra do Cornélio) está na pasta e não foi comitada. O QA confere a captura `f10b_virada_curta`
   (barra amarela e cheia) e roda `run_tests` e `ui_audit` estrito de novo.
2. **Arquivos `.import` dos sons aparecem como mudados** no git (reimportação do Godot). Não comitar junto sem conferir que é só isso.
3. **Polimento (não bloqueia):** o selo "PLANO B!" encosta no alto da carta; a carta parada cobre a placa do circo por ~0,7 s (aceitável).
   R3 e R4 da 10a (ordem das falas do Capivarão e capuz do templo discreto) continuam no Polimento.

## O que a 10c herda
- **O Capitão Naufrágio** continua guardado para o chefe final, como o dono decidiu. **A régua subiu:** a lona voando e a Lua Torta são o novo
  topo de espetáculo. O Naufrágio tem que ser visivelmente **mais absurdo e maior** (escala de mar/céu, não de circo) e não deve repetir o
  truque de 2 fases. As 2 fases ficam como ferramenta para um chefe futuro (o motor já aceita `life0`).
- **O gesto O LENÇOL vira poder na 10c:** a arte do Gato Preto deve nascer dele (a 10b deu o gesto; a 10c dá o poder).
- **Medir de novo o Cornélio com a arte do Gato Preto como 2ª arte:** ela escapa do "JÁ VI ISSO" (é plano B). O chefe não pode virar fácil
  demais por causa dela, e ela não pode ser "a certa" (critério 9).
- **Última página do álbum** fecha a lenda (`comic.pages`); a 3ª página e a rara já existem.
- **Lições:** momento em eventos que toda luta tem; vida que continua é a forma de fazer a fase 1 pesar; janela curta de treino (avisar o jogador
  pela prévia); prévia honesta com sementes suficientes para o chefe final.
- **R1 (teto com CENTRO vazio 10,7%)** continua no Polimento; a 10c é a 1ª com poder de dia e precisa medir o teto com a arte.

## Onde o Visitante pode entrar
- **Recomendo a 10d, no lugar do ciborgue.** Os dois são "de fora do mundo" e ter ambos seria repetido; o Visitante é mais original e mais
  engraçado. A passiva BORRACHA (trava os jeitos de agarrar, quem bate escapa) cumpre a regra da 10d de "cada um trava um jeito diferente" e
  conversa bem com o urso.
- **O risco da proposta B some ali:** depois do chefe final da 10c, os torneios secretos são o lugar onde o absurdo já é a regra; um disco não
  rouba mais a força do Naufrágio.
- **Ajuste:** a 10d tem arena própria (a arena secreta). O campinho do Brejo F.C. não vira arena nova: o disco pode chegar na entrada dele, ou o
  campinho vira o lugar do convite. A ligação com o Capivarão (o zíper) fica como fala, não como cena.
- **Alternativa:** 10e. Mas lá as vagas são o mestre impossível (um método de treino) e o dono do torneio (quem organiza), e o Visitante vem
  desafiar, não organizar. Por isso fico com a 10d. Decisão do dono na abertura da 10d.

## Resumo para o Produtor
- A 10b está **aprovada**: o Cornélio de 2 fases (Magno dourado, depois o coelho) cumpre a ideia do dono, com a vida que passa de uma fase para
  a outra, prévia honesta, o chefe aparecendo em 100% das lutas e o visual da lona voando e da Lua Torta acendendo.
- Antes do PR: o QA confere a correção do B6 (já na pasta, sem commit) e não se comitam os `.import` dos sons sem conferir.
- A 10c herda o Naufrágio com a régua de espetáculo mais alta, o gesto O LENÇOL virando a arte do Gato Preto e a remedição do Cornélio com ela.
- O Visitante tem lugar natural na **10d, no lugar do ciborgue**, decisão do dono quando a 10d abrir.
