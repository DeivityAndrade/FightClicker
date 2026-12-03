# Polimento 1: revisão do Diretor (P1a, P1b e P1c)

Diretor de Jogo, 2026-12-02. Branch `polimento-p1b`, commit `34a80ce`. O P1a já está na main (PR #65).
Lido: `polimento1-escopo.md`, `polimento1-p1b-design.md`, `polimento1-p1a-qa.md`, `polimento1-p1b-qa.md`,
pranchas `docs/arte/mockups/polimento1_jj_chao_final.png` e `polimento1_p1b_trunfos.png`.

---

## P1a: números e chão do Jiu-jitsu

**Veredito: aprovado** (já integrado).

**O que bate com a visão**
- Só o crítico estoura grande; o resto fica pequeno. A sala voltou a ser legível e o crítico virou um momento.
- O chão do JJ é a melhor coisa do pacote: guarda, por cima, cem quilos, montada, chave de braço. Saiu com 5 posições
  (o escopo pedia 4); está no estilo e acabamento do jogo, com luvas e materiais do boneco certos. Nenhum soco em quem está caído.
- `foto.gd` idêntica, `ui_audit` 0, caixote coberto pela suíte.

**Fica anotado (não muda agora)**
- Observação 1 do QA (números de 3 atributos se sobrepõem a 7 cliques/s com Metrônomo): respeita o limite e o crítico se destaca.
  Só mexer se o dono reclamar jogando (abrir o espaçamento vertical dos números divididos).
- Observação 2 (timer do contato não cancela ao trocar de foco): inofensivo; quem ligar efeito novo ao `_impacto` tem de lembrar.

---

## P1b: aparelhos das artes e D1

**O que bate com a visão**
- Cada aparelho ganhou um motivo de jogo ligado à arte, e os três são diferentes de verdade: **Ritmo** (Boxe premia quem clica rápido),
  **Pegada** (Jiu-jitsu premia quem fica), **Canela** (Muay Thai dá o pico do chute rodado). É juice de clique, não planilha.
- O trunfo zera ao trocar de foco e enche de novo em no máximo 1 min: escolha, não castigo. Não é decadência que tira o que o
  jogador já tem; é um bônus que se monta na hora. Dentro da regra "nada anti-incremental".
- A tela conta em 1 olhada: selo com tracinhos/barra/marcas, "CHUTE RODADO!" grande, linha do trunfo primeiro no cartão (prancha conferida).
- D1 resolvido na economia, sem tocar em adversário: de 225%/206% para **3%/8%**. Todas as artes vencem o Vale.
- Teto dos minigames 8,1%; suíte verde; `ui_audit` 0; placar de `ignore` 5.

### Decisões das ressalvas do QA

**1. Apagão abre na mediana 7 (faixa 8–11); Boxe a 4/s abre na 5–6. → ACEITO, sem ajuste agora.**
- O critério diz "abrir e ser vencido". A 1ª vitória está na faixa (mediana 8), vence na 1ª noite só 12% e a linha mais lenta é 10.
  O chefe continua sendo um muro de verdade.
- Boxe a 4/s chegar antes é o Boxe fazendo o que promete (quem clica rápido na pera é premiado). Cortar o ritmo agora tira o juice
  justamente de quem clica.
- `bonus_max` 0,5 → 0,4 encolhe também o critério 1 do Boxe a 3/s (já no limite). Não troco um limite por outro.
- P1c (compra no meio da campanha) e P1d (árvore funda, loja, equipe) vão acelerar a curva de novo. Corrigir a abertura agora
  seria corrigir duas vezes.
- **Condição para o P1d:** o `chefe` do P1d tem de trazer a **mediana de abertura para ≥ 8** e nenhuma combinação abrindo antes da 6.
  Alavancas, nesta ordem: (a) se o Boxe a 4/s for o único fora, `data/training.json` → `speed_bag.perk.bonus_max` 0,5 → 0,4;
  (b) se for a curva toda, o limiar de abertura do Apagão (dados da Ronda 2a), não os trunfos.
- O dono pode sentir isso jogando; se ele achar o Boxe rápido demais antes do P1d, a alavanca (a) é de uma linha.

**2. Critério 1 a 3/s no centro (Boxe e Muay Thai sem prova do robô) e JJ +8/+9% na montagem. → ACEITO.**
- A meta do critério 1 está cumprida onde o jogador mora: janelas casadas da academia nas 6 combinações (+17% a +50%) e centro a 4/s nas 3.
- A 3/s no centro o robô compara jogadores em campanhas diferentes (n 5–7, regimes misturados). A mecânica está provada pelos casos exatos
  (`test_polimento1`, `qa_p1b_extra`: ritmo ×1,5, rodado ×12, média ×1,40). Aceito a conta do Designer.
- JJ na montagem: os 10 min logo após comprar incluem pagar as técnicas do boneco do zero. É custo de entrada, não falta de papel; nas
  janelas casadas o JJ é o que mais ganha (+46/+50%).
- **Pedido para o P1d (não bloqueia):** o Designer mede o centro a 3/s com par **do mesmo save** (o mesmo jogador entra no centro e
  dali roda "usa" e "ignora"), para a prova sair do robô e não só da conta.

**3. Fonte pixel mostra "x1.5" com ponto. → ACEITO, sem mudança.**
- A string já sai com vírgula (`_dec` em `scripts/estado/textos.gd`, conferido por teste). O que parece ponto é o desenho da vírgula
  na fonte pixel, e é o mesmo em todo número decimal do jogo (ex.: "6,99K" no HUD). Mexer só no selo deixaria o jogo inconsistente.
- Se um dia o dono pedir a vírgula mais visível, é trabalho de fonte para o jogo inteiro (Diretor de Arte), não do P1b.

**Observações menores do QA (A→B→A no mesmo quadro; `foto.gd` não exercita o trunfo; selo em luta):** registradas, nenhuma muda o jogo.
Para o P1c: tirar a `foto.gd` nova já com o robô usando o aparelho da arte, para a regressão cobrir o trunfo.

### Veredito P1b
**Aprovado. Pode integrar na main.** Nenhum ajuste antes de mostrar ao dono.
Ao mostrar: pedir que ele jogue uma campanha de Boxe clicando rápido na pera e uma de Muay Thai esperando o chute rodado, e diga se
o Boxe ficou rápido demais (alavanca de uma linha pronta).

---

## Resumo para o Produtor
- P1a aprovado (já na main): crítico grande, resto pequeno, e o chão do JJ ficou com 5 posições no capricho do jogo.
- P1b aprovado, pode integrar: cada arte ganhou um trunfo no seu aparelho (Ritmo, Pegada, Canela) e o Jiu-jitsu parou de disparar no centro (diferença de 225% para 3–8%).
- As 3 ressalvas do QA foram aceitas sem ajuste: Apagão é vencido na campanha 8; a prova a 3/s no centro fica para o P1d; o "ponto" é a vírgula da fonte, igual no jogo todo.
- Condição para o P1d: a abertura do Apagão volta para mediana ≥ 8 (alavanca pronta: ritmo da pera 0,5 → 0,4).
- Pedir ao dono para jogar Boxe clicando rápido e dizer se ficou forte demais.

---

## P1c: árvore com zoom e compra no meio da campanha

Diretor de Jogo, 2026-12-02. Branch `polimento-p1c`, commit `b6b6ff2`.
Lido: seções P1c e P1d do escopo, `polimento1-p1c-design.md`, `polimento1-p1c-qa.md`, pranchas `polimento1_p1c_zoom.png` e
`polimento1_p1c_compra.png`.

**Veredito: aprovado com condições.** Pode integrar na main quando a condição 1 abaixo estiver cumprida.

**O que bate com a visão**
- Tira o castigo de quem compra na sala: o nó comprado aos 2 min passa a valer na hora. Esse jogador (o comum) fica igual ao jogador
  ótimo (+15% a +37% mais rápido que hoje). O jogador ótimo não ganha nada (0%): **o teto da curva não sobe**.
- Regra do dono respeitada à risca: só o Legado guardado é gastável; o Legado em jogo só aparece como "EM JOGO" no HUD e na vitória.
- Compra em 2 cliques (selo no botão do mapa + nó), com o selo "VALE AGORA" / "VALE NO PRÓXIMO DISCÍPULO" dizendo o que aconteceu.
  É impacto imediato, não planilha.
- Tempo morto p90 8,0 min, teto 8,1%, save antigo igual, 7 critérios do QA passam, `ui_audit` 0 em 41 estados.

### Decisões

**B1 (mapa vazio no canto no zoom 3x).** O UI/UX já está corrigindo. **Condição 1 para integrar:** as 4 capturas `p1c_borda_*` no
zoom máximo mostram pelo menos um nó, e o `ui_audit` continua 0. Não é preciosismo: no P1d a árvore cresce e o problema piora.

**O1 (Apagão abre na 7, mais cedo na 5, para quem compra na sala). → ACEITO no P1c; a condição do P1d muda de alvo.**
- O P1c não criou nada novo: só levou o jogador comum até onde o ótimo já chegava. Corrigir agora seria corrigir duas vezes (o P1d acelera de novo).
- **Qual jogador vale:** a partir de agora, o **jogador que compra na sala com a regra do P1c** (`sala_p1c`) é o jogador de referência,
  porque é o jeito natural de jogar e o mais rápido dos modos medidos. A condição vale para ele **e** para o ótimo (`fim_meio`); conta o pior dos dois.
- **Condição reescrita para o P1d:** Apagão abre com **mediana ≥ 8** e **p25 ≥ 6**, e **nenhuma combinação com mediana de abertura abaixo de 6**.
  O "mais cedo" de uma linhagem solta (sorte de luta) fica só como registro; hoje o ótimo já tem um 4 e isso não mudou com o P1c.
- **Alavanca, nesta ordem nova:** (b) primeiro, o **limiar de abertura do Apagão** (dados da Ronda 2a), porque no `sala_p1c` quem abre cedo
  é a curva toda (Boxe 4/s e 3/s e Muay Thai 4/s abrem na 6), não só o Boxe rápido. (a) O ritmo da pera 0,5 → 0,4 só se, depois de (b),
  o Boxe 4/s for o único fora. Nunca mexer nos trunfos nem no adversário.
- O Designer mede o `chefe` do P1d nos modos `fim_meio` e `sala_p1c`, nas 6 combinações (o P1c mediu 3).

**Chip "LEGADO: 9 NÓS" da sala. → Muda, mas no P1d, com o Roteirista.**
- O risco é real (o jogador lê "LEGADO" e acha que é saldo), mas é texto de uma linha e não quebra regra nem dinheiro. O P1d já tem Roteirista
  e mexe na árvore e nos textos dela; troca junto e passa pelo `ui_audit` uma vez só.
- Regra para o texto novo: **sem a palavra "LEGADO"** num contador de nós. A palavra "Legado" fica só para saldo (guardado / em jogo).

**`foto.gd` com `info.rodado` e o ganho do clique. → Entra no P1d, como primeira tarefa.**
- Sem isso a foto não vê a Canela (o ganho dela é o chute rodado, não multiplicador), e o P1d mexe na economia que a Canela alimenta.
- Ordem: acrescentar os campos e tirar a foto **no código do P1c, antes de qualquer mudança do P1d**. Essa vira a referência do P1d.

### Condições atualizadas para o P1d
1. Apagão: mediana de abertura ≥ 8, p25 ≥ 6, nenhuma combinação com mediana < 6, no pior entre `fim_meio` e `sala_p1c`, nas 6 combinações.
   Alavanca (b) limiar de abertura primeiro; (a) pera 0,5 → 0,4 só se o Boxe 4/s ficar sozinho fora.
2. Tempo morto: a pior linha já está em 9,4–9,9 min. O P1d mede p90 **por combinação** (não só o geral) e nenhuma passa de 10 min.
   O critério 1 do P1d (algo comprável em até 2 min) é o caminho para dar folga.
3. Prova do centro a 3/s com par do mesmo save (pedido do P1b), agora também no modo `sala_p1c`.
4. `foto.gd` com `info.rodado` e ganho do clique, tirada no P1c antes de começar.
5. Chip da sala sem "LEGADO", texto do Roteirista, `ui_audit` 0.
6. Árvore maior: rever o limite da câmera do B1 com a árvore nova (capturas dos 4 cantos no zoom máximo com nó à vista).

### Ao mostrar ao dono
Pedir que ele jogue uma campanha comprando na sala, no meio (abrir o mapa pelo selo, comprar, ver "VALE AGORA"), e dê zoom até o máximo
e arraste até os cantos.

---

## Resumo para o Produtor (P1c)
- P1c aprovado com condição: integra quando o B1 estiver corrigido (4 cantos no zoom máximo com nó à vista, `ui_audit` 0).
- Quem compra na sala agora anda igual ao jogador ótimo; o teto da curva não subiu. É o que o dono pediu.
- Apagão cedo (O1) aceito; no P1d a régua passa a ser o jogador que compra na sala, e a alavanca primeira é o limiar de abertura do Apagão.
- Chip "LEGADO: 9 NÓS" e a foto com o chute rodado entram no P1d (foto como primeira tarefa, antes de mexer em números).

---

## P1d: mais coisa para comprar

Diretor de Jogo, 2026-12-03. Branch `polimento-p1d`, commit `ab813dd`.
Lido: `polimento1-p1d-design.md` (§6.1 e §8), `polimento1-p1d-textos.md`, `polimento1-p1d-qa.md`, `polimento1-ideias.md` (itens 4, 7 e 9),
as condições do P1c acima, `data/shop.json` e `data/generators.json` (nomes finais) e o verificador do mapa (`estados_p1c.gd`, `estados_p1d.gd`).

**Veredito: APROVADO COM CONDIÇÕES.** As condições são só de texto (abaixo); pode integrar na main quando estiverem feitas e o `ui_audit` der 0.

### Pedido do dono (ideias 4, 7 e 9)
| Pedido | P1d | |
|---|---|---|
| Mais nós, árvore mais funda | 12 nós, +1 nível no fim de cada uma das 10 regiões de ramo; cada fim de ramo muda o jeito de jogar | ok |
| Mais itens na loja | Kit da escolinha (repetível), Megafone, Metrônomo 6–8 | ok |
| Mais coisas na equipe | Parceiro de sparring, 4 reforços, Aula na escolinha (repetível) | ok |
| Auto-clique além do 5, com cuidado | só no centro, 3 passos de ~10% (2,5 → 3,33/s); 1 clique ≥ 50% da renda sem a mão; a equipe (com o Grito) é 40–60% da renda do centro contra 8–18% do Metrônomo | ok |
| "Nada para comprar" | espera por algo novo p90 cai de 17–19 min para **1,2–1,3 min** | ok |

O que mais gostei: o diagnóstico estava certo (faltava **onde gastar**, não poder), e a resposta foi dois ralos que viram Legado em vez de
mais multiplicador. Isso alimenta a sensação incremental sem furar o teto. Também foi bom cortar luvas 5–6 e o Apito dourado por medida.

### Minhas condições do P1c
| # | Condição | Resultado | |
|---|---|---|---|
| 1 | Apagão, pior de `fim_meio` e `sala_p1c`: mediana ≥ 8, p25 ≥ 6, nenhuma combinação < 6 | 8 / 7; pior combinação 7; 96 e 95 de 96 abrem | ok |
| 1b | Limiar de abertura como 1ª alavanca | `legend_min: 100`, uma chave só; pera, trunfos e adversários intocados | ok |
| 2 | Tempo morto p90 por combinação ≤ 10 min | 6,5–9,2 | ok |
| 3 | Centro a 3/s, par do mesmo save, também em `sala_p1c` | 12 de 12 linhas, quem usa ganha +24% a +64% | ok |
| 4 | `foto.gd` com rodado e ganho do clique, tirada antes | 61 de 61 hashes do robô idênticos; só mudou o que devia | ok |
| 5 | Chip sem "LEGADO" | "ÁRVORE: N NÓS" | ok |
| 6 | Limite da câmera revisto com a árvore maior | os 4 cantos do P1c continuam rodando com os limites novos e acham nó; leste e norte com a árvore cheia do P1d; 696 estados, 0 problemas | ok (ver "para depois") |

Ressalva: o QA não rodou o simulador (sem Python na máquina). Aceito porque o jogo bate com os casos exatos exportados por ele
(349/349). A conferência de verdade é o dono jogando.

### Decisões

**James 2–3 campanhas mais cedo. → ACEITO, sem baixar o Legado da Escolinha e do Kit.**
- O dono disse que o jogo estava enxuto e pediu mais compra. Andar mais rápido no meio é a consequência esperada disso, não um desvio.
- O que precisava ficar parado ficou: o Apagão continua na 8 e o teto em 9,7%.
- Baixar o Legado (15 → 10, 25 → 15) deixaria a aula e o kit com cara de compra inútil, que é o problema que o P1d veio resolver.
- **Alavanca registrada:** se a remedição da 8b1 mostrar o meio do jogo comprimido demais (James e Ringue colados), mexer primeiro no
  Legado da aula/kit, nessa ordem. Não antes.

**B3 (save editado: Metrônomo 8 na garagem, aulas/material absurdos). → ANOTAR, não corrigir agora.**
- Só acontece editando o save à mão, num jogo para um jogador só. Não tem caminho no jogo normal (os nós são permanentes, então o
  limite nunca cai depois da compra).
- Os valores já têm teto (1.000.000) e nada quebra nem fica negativo.
- Entra na próxima vez que alguém mexer em `save_validacao.gd` (versão nova do save ou Polimento 2): limitar o Metrônomo carregado
  por `metronomo_cap()`. Se o Programador quiser fazer agora porque é uma linha, pode, mas isso não segura a integração.

**Nomes de última hora.**
- **"Coletes da rua": aceito.** Curto e no tom. O efeito escrito ("VIZINHO RENDE x2") já diz de quem é.
- **"Kit da escolinha" no lugar de "Material da escolinha": aceito** (o Roteirista já tinha deixado como plano B por largura).
- **"Pêndulo lunar": aceito o nome**, segue o "Pêndulo ___" e sobe para o absurdo. **Mas a descrição tem de mudar (condição 1):**
  "Está em dois tempos ao mesmo tempo" era piada do "quântico" e não combina com "lunar". O Roteirista escreve uma linha nova ligada à Lua,
  sem prometer nada do Ringue da Lua (8b).
- **"PARCEIRO SPARRING" no cartão: não aceito (condição 2).** Sem o "de" lê como erro de português. Ordem de preferência:
  (1) "PARCEIRO DE SPARRING" inteiro, se couber ajustando o cartão; (2) se não couber, só "SPARRING". O nome da descrição/janela continua
  "Parceiro de sparring".

### Condições para integrar
1. Descrição nova do "Pêndulo lunar" (Roteirista), em `data/shop.json` e no `polimento1-p1d-textos.md`.
2. Cartão do Parceiro: "PARCEIRO DE SPARRING" ou "SPARRING", nunca "PARCEIRO SPARRING".
3. `ui_audit` dos estados do P1d de novo com as duas mudanças: 0 problemas.

### Para depois (não segura o P1d)
- B3: limitar o Metrônomo carregado por `metronomo_cap()` (próxima mexida no save).
- Mapa: capturas de oeste e sul **com a árvore cheia do P1d** (hoje só leste e norte; os cantos do P1c usam outro save). A árvore agora vai
  de x −11 a 18 e y −10 a 10. Fazer quando o UI/UX mexer no mapa de novo.
- Metrônomo/equipe na **média** da estadia no centro é 1,09 (no fim, 0,76). Aceito: o Grito é a equipe e a mão continua forte. Se o dono
  sentir que o Metrônomo manda no centro, a alavanca é baratear a "Turma da manhã" (500M → 200M), medindo o D1.
- Remedir a curva da 8b1 com o P1d (já estava no escopo).
- Documento de design ainda chama o item de "Material da escolinha"; alinhar quando for mexido.

### Ao mostrar ao dono
Pedir que ele jogue uma campanha até a academia e compre aulas e kits (ver o pote crescer na tela de fim). Se tiver save no centro,
comprar o Relojoeiro e o Metrônomo 6 e sentir se clicar ainda vale. Perguntar se a aula a 500 mil de Treino e o kit a $2.000 parecem
na medida.

## Resumo para o Produtor (P1d)
- P1d aprovado com condições: atende ao pedido do dono (mais nós e mais fundos, loja, equipe, auto-clique só no centro) e a todas as minhas condições do P1c.
- Antes de integrar: descrição nova do "Pêndulo lunar" e o cartão "PARCEIRO SPARRING" vira "PARCEIRO DE SPARRING" (ou "SPARRING"); `ui_audit` 0.
- James 2–3 campanhas mais cedo: aceito; o Apagão ficou na 8 e o teto em 9,7%. Se a 8b1 apertar, mexer no Legado da aula/kit.
- B3 (save editado) fica anotado para a próxima mexida no save; não segura nada.
