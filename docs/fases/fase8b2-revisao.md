# Fase 8b2 (Complexo Pico Azul): revisão do Diretor

Diretor de Jogo, 2026-12-04. Base: `fase8b-escopo.md` §3.2 e critérios 7–10, `fase8b2-design.md` (D1–D9, aceitas pelo Produtor por
delegação do dono), `fase8b2-textos.md`, `fase8b2-qa.md` (commit `d9d6c73`, APROVADO), pendências de `fase8b1-revisao.md`, mockups
`fase8b2_complexo_cheia_jiujitsu_x2.png` e `fase8b2_comissao.png` e as capturas `f8b2_*`.

## Veredito
**APROVADO COM CONDIÇÕES.** Os critérios 7–10 estão cumpridos e nada da 8b3 foi adiantado. As condições são só de tela.

### Condições (antes de mostrar ao dono)
1. **Título do cartão MUDAR** ("COMPLEXO PICO AZUL" comido pela faixa vermelha, `f8b2_mudar_pronto`): já com o UI/UX.
2. **Cartaz assinado do James fica quase todo atrás do painel EQUIPE** (`f8b2_cartaz_assinado`: só se vê "BLIND" e "EU CON"). É o
   prêmio que fecha o Arco 4; tem de estar inteiro à vista. Mover o ponto `elite_james_poster_spot` para a parede livre (entre o
   espelho e a TV, ou acima da bancada). A placa "PICO AZUL" do mockup também some atrás do painel: mover junto, se couber.
3. Depois das duas: `ui_audit --estrito` em 0 nos `f8b2_*` e o QA olha as 2 capturas de novo.

## O que ficou bom
- **O complexo tem cara de degrau** sem perder a Raízes: concreto, vidro com a cidade, lambri, tatame azul, gente de jaleco. Dá para
  distinguir do centro (tijolo e azul) num relance.
- **Comissão técnica** é a renda passiva crescendo de forma visível, que é o que o jogo promete: compra no 1º minuto, 5 reforços até
  os 10 min, tempo morto p90 ≤ 3:17 (meta 10 min). O clique segue forte (68–296% da renda).
- **Respeito do James** no tom certo: 5 balões curtos, pulável, 17,5 s, sem cena nova; ele respeita e continua querendo ganhar.
  O cartaz "EU CONFIRMO" é um bom fecho de arco.
- **Legado com destino** sem acabar a árvore de uma vez: ELITE fecha 4–7 campanhas depois, 4 nós justos para as 6 combinações.
- **Nada muda antes:** foto igual à main exceto o mapa da árvore (nós escondidos), arquivos antigos intocados.
- Pendências da 8b1 fechadas: "PRÓXIMA VERSÃO" virou "A VAGA NO COMPLEXO ESPERA VOCÊ"; `honesta` e `saida` remedidas com a amostra
  do design; teto com 24 jogadores (8,1%); D1 caiu (16% → 8%).

## Decisões pedidas
| Assunto | Decisão | Por quê |
|---|---|---|
| Comissão exagerada (×2 nos reforços, Treino/s ×16–93 em 10 min) | **Fica como está** | Vem depois da última luta: não mexe em prévia, luta nem teto. É a "volta da vitória" e o "número subindo" que o incremental pede. **Vigia para a 9:** a liga mundial é calibrada já com a Comissão cheia; se ficar fácil demais, o primeiro corte é reforço ×2 → ×1,5 (não o preço). |
| Tempo até o campeão cai à metade com ELITE cheia (~18–22 min) | **Aceito** | É o prêmio do fim do Arco 4: cada volta fica mais rápida e nada vira imbatível. Fica abaixo do limite de tédio e não abre diferença entre as 6 (cai para 8%). A parede nova é a liga mundial (9), não encolher a ELITE. |
| Risco para a 8b3 (atributos crus do Ringue com discípulo forte do complexo) | **Decido agora: o capuz não aparece no complexo** | "No complexo não há luta nova" vale também para a noite. Custo zero, sem medida nova, e o atributo que cresce na estadia morre ao passar o posto. O Ringue fica com quem está no ponto da campanha antes de mudar. Quem tem cinturão nacional na linhagem joga o Ringue nas campanhas seguintes, antes da mudança. A ELITE (que vale para as próximas campanhas) entra no teto do critério 13, que a 8b3 mede com 24 jogadores. |
| `complexo_volta_*` deve persistir? | **Não. Fica no padrão do centro** | É fala de sabor, repetível; perder uma às vezes não custa nada e mudar o padrão só aqui criaria exceção. A que não pode sumir é a `cl_primeiro_complexo` (única), e o QA confirmou que ela toca. |
| Teto 9,4% na amostra de 8 | **Aceito** | Com 24 jogadores deu 8,1%; os 1,3 ponto são ruído de amostra, como o Muralha da 8b1. A 8b3 mede sempre com 24. |

## O que desvia da visão (pequeno)
- Cartaz e placa atrás do painel (condição 2).
- O mockup tinha o pôster "LIGA NACIONAL CAMPEÃO" e a estante de cinturões na parede; a captura não mostra. Não reprova; se o UI/UX
  mexer no cartaz, vale conferir se esses enfeites têm lugar visível. Prateleira de troféu nova fica para a 8b4 (troféus do Ringue).

## Vai para a 8b3
- **Regra fixa:** o capuz e o Esconderijo não aparecem no local `elite` (decisão acima). Teste com save no complexo.
- `teto` do critério 13 com **24 jogadores**, tudo junto (Ronda 1, 2a, Ringue, GATO PRETO e ELITE cheias).
- D9 da 8b1: reavaliar o `legend_min` do Apagão junto com o destrave do Ringue (lenda 6).
- D2 desta fase (Legado volta a sobrar ~37 mil depois da ELITE): **não** se resolve na 8b3 (Ringue é só visual e lore). Fica para a 9.
- O2 da 8b1 (`qa_f8a1_ident.gd` sem `--out=`): continua com o Programador, 1 linha.
- QA da 8b3, se tiver tempo sobrando: rodar o `estadia` com a amostra cheia (8 × 20) para reconferir ELITE fecha 4–7 e respeito 1–3.

## O que o dono deve testar (português simples)
1. Num save que acabou de vencer o campeão nacional, no centro, aparece o cartão **MUDAR** para o Complexo Pico Azul por $100 mil.
   Num save sem o cinturão nacional, o cartão não aparece.
2. Mude. O Osmar faz 1 comentário sobre o elevador. Olhe a sala nova: vidro com a cidade, treino x8.
3. Na aba EQUIPE, chame a **Comissão técnica** e compre os reforços (Prancheta, Fisio...). Veja o treino por segundo disparar em poucos
   minutos. Compre a 6ª melhoria de um aparelho.
4. Passe o posto. Abra a árvore: aparece a região **ELITE** com 4 nós novos. Os nós antigos estão iguais.
5. Num discípulo seguinte, vença o **James** na liga nacional: ele fala 5 balões de respeito (pode pular). Lute com ele de novo noutra
   campanha: as falas agora são respeitosas, sem deboche.
6. Volte ao complexo e passe o mouse no **cartaz assinado** do James na parede.
7. Pergunta para ele: a Comissão subindo tão rápido ficou gostosa ou exagerada? E o James, convenceu como fim do arco?

## Resumo para o Produtor
- 8b2 **aprovada com condições**: só 2 ajustes de tela (título do MUDAR, já em curso; cartaz do James atrás do painel, mover).
- Comissão ×2 e campeão na metade do tempo ficam: é a volta da vitória, sem efeito em luta; a 9 calibra já com isso.
- Decidido para a 8b3: **o capuz não aparece no complexo**; teto sempre com 24 jogadores; `complexo_volta` segue o padrão do centro.
- Destaques: complexo com cara de degrau, renda que dispara de forma visível, respeito do James curto e no tom.
