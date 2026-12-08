# Fase 9b: revisão do Diretor (liga mundial, Bento Arrimo, cinturão mundial, placa DIAS SEM CAIR)

Diretor de Jogo, 2026-12-08. Branch `fase-9b` (cf0f8c2..53eadde), worktree `fase-8b`.
Base: `PROMPT.md`, `fase9-escopo.md` (§3.2, critérios 9–12), `fase9b-conceito-v2.md` (Bento, §1.1 homenagem x cópia),
`fase9b-design.md`, `fase9b-textos.md`, `fase9b-api.md`, `fase9b-qa.md`.

## Veredito: **APROVADO**
Nenhum item bloqueia. Pode ir ao dono como está; o B1 ("1 DIAS") é uma correção pequena que pode entrar antes, se a Arte tiver folga (ver abaixo).

## O que ficou bom
- **A liga tem um motivo para existir:** cada mundial fecha uma arte inteira e o Bento lê o seu jeito principal. A 2ª arte da 9a deixa de ser
  enfeite e vira a resposta. É exatamente a lição do conceito: o Osmar perdeu batendo de um jeito só; a escola dele vence com dois.
- **Tudo com regra que já existia:** travas, guarda do Blindado, ramo `read` no mesmo caminho do James. Prévia honesta por construção
  (prévia x real 3,2 pontos, meta 5). Simplicidade, como o PROMPT pede.
- **Nada muda antes do complexo:** foto idêntica à main, `ident` 48/48. Critério 9 cumprido sem ressalva.
- **Ritmo no robô padrão (4/s):** medianas 2–5, lutas 8–19 s, tempo morto p90 ≤ 8:24, clique 90–295% da renda, diferença 26% (≤ 28% aceito).
- **Nunca imbatível:** 80–96% com a melhor tática no treino mediano dos 4; 15% mais fraco já perde. "Faltou pouco", não "impossível".
- **O Bento é o personagem que o jogo pedia:** fecha a piada mais ouvida do jogo ("apanhei de um poste"), cobra a conta do fundador,
  e a placa que zera é uma recompensa visual própria. Arte aprovada pelo dono; homenagem pelo contexto (cais, sindicato, marmita), sem cópia.
- **O momento não mexe na luta** (mesma semente, mesmo resultado), é pulável e encurta para 6,5 s depois da 1ª queda: não cansa nas campanhas seguintes.
- **Save robusto:** v13 com campo opcional; save antigo, campo inválido, `banked` absurdo e índice fora da escada, tudo saneado sem erro (105/105 do QA extra).
- **Tom certo para o meio do caminho:** estádio, mundo inteiro olhando, um senhor de 66 anos real com uma lenda absurda (14.976 dias).

## Decisões sobre o que o QA deixou anotado
| Item | Bloqueia? | Decisão |
|---|---|---|
| **B1 "1 DIAS SEM CAIR"** na placa pintada | **Não** | Cosmético e raro (só com placa em exatamente 1 dia). Mas a placa é "o quadro que o jogador vai lembrar": corrigir. Artista faz a variante `telao_bento_placa_base_um` ("DIA") e UI/UX usa quando `dias == 1`, com `ui_audit` até 0 problemas. Se couber antes de mostrar ao dono, entra neste PR; senão, 1º item da próxima passada de polimento. |
| **33% entre combinações com 3 cliques/s** | **Não** | O critério 10 é medido no robô padrão (4/s), e lá dá 26%. Com 3/s a diferença cresce porque o clique pesa: é coerente com um jogo **ativo**. Ninguém empaca (medianas 3–5). Fica registrado para a 9c: o Boxe Contragolpista a 3/s (p75 = 10 campanhas) e o JJ Finalização são as linhas a vigiar quando o Legado do TEMPLO entrar. |
| **Plano B que não ajuda contra o Bento** (JJ; MT Canela com Mão rápida) | **Não** | A regra cumpre o prometido (o plano B passa, nunca piora, 24/24). O que falta é **o jogador saber qual 2ª arte serve**. JJ fraco na trocação já foi aceito (D6 da 9a). Para a 9c ou polimento: o Designer confere se a prévia do Bento ("PLANO B: ...") e as dicas do mentor apontam a 2ª arte que funciona (ex.: MT Canela → Finalização). Sem mexer em número agora. |
| **Bento ×1,08 não medido** | **Não** | Fica **×1,15 (1,435T)**, o gravado. 5 de 6 combinações na meta; JJ Finalização 5 é o mesmo atraso aceito na 9a. Não reabrir: mexer só se o dono achar o Bento difícil demais ao jogar. |
| **"VOCÊ ESTÁ NO TOPO DA LIGA"** no lugar de "TEMPLO NA MONTANHA LIBERADO" | **Não** | Aceito: não prometer um lugar que ainda não existe é melhor. Desvio do escopo registrado; a **9c** fica com o anúncio do templo (a fala/aviso de "liberado" quando o MUDAR aparecer). |
| **Teto 9,4% medido sem os prêmios mundiais** (folga 0,6) | **Não** | O dinheiro mundial só compra LOJA/Comissão no complexo. Na 9c o `teto` precisa incluir prêmios e ciclo mundiais antes de somar o gerador do templo. |

## O que fica para depois
- **Próxima passada de polimento (ou neste PR, se der):** placa "1 DIA" (B1).
- **9c:** anúncio "TEMPLO NA MONTANHA LIBERADO"; teto com prêmios mundiais; vigiar Boxe Contragolpista e JJ Finalização a 3/s.
- **9c ou polimento:** prévia/dicas apontando a 2ª arte que funciona contra o Bento.
- **Fase 13:** sons próprios do momento (hoje só sons existentes ou silêncio, como combinado).

## Para o dono testar (4 linhas)
1. Com um save que já tem o cinturão nacional, mude para o complexo: o HUD mostra "PRÓXIMA LUTA MUNDIAL" com data, e a prévia avisa qual arte cada mundial fecha.
2. Vença Cadeado, Pião e Maré; contra o que fecha a sua arte, use a 2ª arte (PLANO B) e veja a diferença.
3. Na prévia do Bento ouça o Osmar ("esse é o poste"); na luta, veja a montagem, a placa 14.976 e o banquinho no seu canto (dá para pular segurando).
4. Ao vencer: Bento de joelho na corda, placa "0 DIAS SEM CAIR" e o cinturão mundial; na campanha seguinte a entrada é curta e a placa conta os dias.

## Resumo para o Produtor
- **9b APROVADA**: liga mundial com propósito (cada mundial fecha uma arte; o Bento lê o seu jeito; a 2ª arte vira a resposta), tudo com regras que já existiam.
- Critérios 9–12 cumpridos no robô padrão; nada muda antes do complexo; prévia honesta; Bento difícil mas nunca imbatível.
- Não bloqueiam: "1 DIAS" (corrigir com variante "DIA" da placa, se possível antes de mostrar), 33% a 3/s (coerente com jogo ativo), plano B fraco em JJ/MT Canela (falta dica, não regra), ×1,15 mantido.
- Para a 9c: anúncio do templo, teto com prêmios mundiais e dica de 2ª arte contra o Bento.
