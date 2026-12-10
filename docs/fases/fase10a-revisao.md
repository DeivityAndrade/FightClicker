# Fase 10a — Gato Preto mundial: a chave (revisão do Diretor)

Diretor de Jogo, 2026-12-10. Branch `fase-10`, até `d3c6a92c`, worktree `.claude/worktrees/fase-8b`.
Lido: `fase10-escopo.md` (10a), `fase10a-propostas.md`, `fase10a-design.md` (D1–D8, §13 B3), `fase10a-textos.md`, `fase10a-qa.md`
(reprovado, depois aprovado no reteste §9), `data/ui_texts.json` e `data/ronda.json` (blocos da chave), mockups `fase10a_amostra`,
`fase10a_arena_circo`, `fase10a_capivarao_v3`. Não rodei o jogo: a evidência de jogo é a do QA.

## Veredito: APROVADO
Sem bloqueio. As pendências abaixo são pequenas (texto de documento e polimento) e podem ir junto com a 10b.

## O que ficou bom
- **Visão cumprida:** "o velho não estava mentindo" começa aqui. Mágico com coelho e fantasma de 1961 são absurdos **tratados com seriedade**,
  sem grito: o humor está no coelho que ninguém explica e nas cadeiras vazias que aplaudem.
- **Régua de personagem (§2):** os dois passam nos 7 itens. Ideia em 2 s (cartola + coelho; velho azul translúcido), jeito de lutar ligado à
  ideia (some e volta; brilho que atravessa), ligação com a história (fala nova do Osmar `cl_ginasio_rua9`), momento que não muda a luta,
  frase de ficha boa, nomes originais, arte no padrão do Bento.
- **Visual impactante:** o **Circo Lua Torta** por dentro da lona (picadeiro virado ringue, trapézio parado, cortina, coelho na cadeira) é
  muito mais forte que o terraço do shopping e combina com o Magno. O **Ginásio da Rua 9** acendendo luz por luz é bonito e melancólico.
  O **Capivarão v3** ganhou rosto, boné, canudo e expressões: virou personagem, não boneco.
- **B3 bem resolvido:** lençol na entrada (100% das lutas) e SUMIU! com a cartola tremendo 1 s antes em toda luta na faixa do jogo. O
  jogador agora **vê quem o Magno é**. A pista dele passou a valer de verdade (−20% de agilidade).
- **Regras incrementais preservadas:** opcional, relógio parado, perder só gasta o capuz e **dá pista** (perder vira progresso), nada de
  poder de dia, foto idêntica à main, critério 2 provado, save do dono intacto.
- **Qualidade:** 5 bugs do QA corrigidos, `run_tests` verde, `ui_audit` 0 problemas (13 ignores), lutas reais pela cena principal.

## O que desvia (leve) ou fica de olho
- **Critério 4 (50–80%):** o Magno fica com mediana 79%, mas **Boxe Mão rápida 36%** sem pista. Aceito como desenho (é o "mágico que dá
  trabalho ao boxeador rápido" e 1 pista leva a 77%), mas se o dono reclamar a alavanca já está escrita: 118B.
- **Magno muito fácil para quem chega forte (R5):** a 2x a luta acaba antes do 1º truque. Coerente, mas é o caso de o jogador "pular" o
  personagem. Na 10b, o chefe precisa ter o momento garantido **independente da duração** (lição do B3).
- **A chave é rápida depois de aberta** (0–1 campanha). Bom para ritmo; o "difícil" está no destrave. Não mexer agora.

## Pendências (não bloqueiam; resolver junto com a 10b)
1. **Docs desatualizados:** `fase10a-textos.md` ainda diz arena = "TERRAÇO DO SHOPPING FECHADO" (o jogo já diz CIRCO LUA TORTA);
   `fase10a-design.md` §4.2 ainda fala do relógio às 21h no peito do Nonato. Roteirista e Designer atualizam o texto (só doc).
2. **Comentário velho nos dados:** `data/ronda.json` (`_doc` do momento do Nonato, ~linha 749) cita "relógio marca 21h". Só comentário,
   sem efeito; o Programador limpa quando mexer no arquivo.
3. **R3 (ordem das falas do Capivarão)** quando o jogador abre o Esconderijo pela primeira vez no complexo: polimento.
4. **R4 (capuz do templo discreto):** vale um pulsar como o da cidade. Polimento, ou junto com o capuz do chefe na 10b.
5. **Commits depois do reteste:** o QA aprovou em `b7d469a7`; a revisão vai até `d3c6a92c`. O Produtor confirma que o que entrou no meio
   é só doc/arte já vista pelo QA; se tiver código, rodar `run_tests` e `ui_audit` de novo antes do PR.

## O que a 10b herda
- **Degrau 3 "???"** (`night_w3`) já reservado; pista do chefe do Capivarão pronta (`tem uma luz no céu / que não é de poste.`).
- **Calibre:** chefe para o **templo avançado (acima de ~50T)**, 30–50% na prévia para quem chega; desafio raro ≤ 20%; medir cada
  combinação com o vetor próprio.
- **Lição do B3:** passiva e momento do chefe têm que aparecer em **eventos que toda luta tem** (entrada, 1º ataque), nunca só "se a luta
  passar de X s".
- **Álbum:** 3ª página no mesmo `comic.pages` (a última página da lenda é da 10c).
- **Capuz no complexo/templo** volta só quando houver o chefe a fazer (`chave_mundial_tem_noite`).
- **Candidata para o design da 10b (ideia do dono): chefe com fases na mesma luta.** Exemplo dado: o Magno e depois o coelho. Recomendo que
  o Designer e o Roteirista avaliem isso já na proposta do chefe mundial: uma 2ª fase que entra no meio da luta, com letreiro e troca de
  sprite, **mesma semente e resultado honesto na prévia** (a prévia precisa somar as duas fases). Cuidado: o coelho ser o chefe usaria o
  melhor personagem de fundo da 10a e é uma boa piada ("ninguém explica o coelho"), mas a 10b pede um **supervilão mundial** acima dos
  dois. Levar ao dono como uma das 3 propostas, não como decisão.
- **Naufrágio** continua guardado para a 10c (chefe final), como o dono decidiu.
- **R1 herdado (teto com CENTRO vazio 10,7%)** continua no Polimento; a 10b não pode piorar (o golpe da noite não conta no dia).

## Resumo para o Produtor
- A 10a está **aprovada**: Magno Sumiço e Seu Nonato passam na régua, o Circo Lua Torta, o Ginásio da Rua 9 e o Capivarão v3 deram o
  visual impactante que o dono pede, e o QA aprovou no reteste sem bugs abertos.
- Pendências pequenas: atualizar 2 docs e 1 comentário nos dados que ainda falam do terraço e do relógio do Nonato; confirmar que os commits
  depois do reteste (`b7d469a7` → `d3c6a92c`) não têm código sem teste.
- Ponto de olho: a Mão rápida tem 36% contra o Magno sem pista (aceito; a alavanca 118B existe).
- A 10b herda o degrau "???", o calibre do chefe no templo avançado e a lição do B3; a ideia do dono de **chefe com fases (Magno → coelho)**
  entra como candidata nas propostas do chefe.
