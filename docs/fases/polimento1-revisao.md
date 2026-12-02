# Polimento 1: revisão do Diretor (P1a e P1b)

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
