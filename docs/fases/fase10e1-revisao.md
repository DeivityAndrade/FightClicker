# Fase 10e1 — O VIGIA (O Mestre e a Sombra): revisão do Diretor

Diretor de Jogo, 2026-12-15. Worktree `fase-10e`, commit 74b1d0a0 (B1–B3 do QA corrigidos; reteste do QA em andamento).
Li: `fase10e-escopo.md`, `fase10e1-medicao.md`, `fase10e1-design.md`, `fase10e1-textos.md`, `fase10e1-qa.md`; capturas `cap3`, `cap5`,
`cap6`, `cap7` (cartão, vinheta, lanterna, eco, janela, janela no clinch, prêmio com fecho). Conferi no código que as correções B1
(`_banner.visible` antes do BATA!) e B2 (faixa da sombra por estado) estão lá.

## Veredito
**APROVADA COM RESSALVAS**, condicionada ao reteste do QA confirmar B1–B3 sem regressão (`run_tests.ps1` verde e `ui_audit` com 0 problemas).
Se o reteste achar algo novo de "luta clara", volta para correção antes do merge.

## O que ficou bom
- **Bate com a visão.** "Treinou 40 anos contra a sombra até ela aprender" lê em 2 s: vigia sério, quepe, lanterna, sombra lilás
  pontilhada atrás dele. Absurdo tratado como sério; a graça fica no detalhe (juíza: "FICHA: UM INSCRITO. NO LOCAL: DOIS. ANOTADO.").
- **Luta clara (regra do dono): passa.** Uma regra, um sinal, um ritmo: lanterna acende → forte em 0,3 s → eco em 0,8 s → sombra deita = bata.
  O jogador vê a regra 3 vezes antes de levar o 1º eco: tirinha de 3 quadros na prévia (LANTERNA / ECO / BATA!), vinheta que demonstra a
  regra antes do sino, aviso "A SOMBRA REPETE!" na 1ª lanterna.
  - Na captura da lanterna, a sombra de pé atrás dele é o maior sinal da tela, com contorno lilás. Não tem como não ver.
  - O número do eco sai em lilás e grande; os números do jogador na janela saem em dourado. As duas cores contam a história.
  - O jab não acende nada e não levanta a sombra (0 jab com lanterna em 3.024 lutas). É a prova de que só a lanterna avisa.
  - Medido: lanterna → eco ≥ 0,800 s em 100% dos ecos; eco em 98,9% das lutas; 0 lanterna sob letreiro; tela 5–16 s.
- **Sombra x alma (risco da 10e2) já separada:** a sombra é preta-lilás, fria, sai do chão. Deixa o dourado e o peito livres para o demônio.
- **Ritmo:** mediana do mestre na mesma ida da PRENSA em 5 de 6 combinações (Canela +1 ida, D7 aceita pelo dono); "nunca" não piora;
  diferença de tempo 24% (≤ 28%); templo sem tempo morto (p90 ≈ 4 min). Contra-ataque é a lição (melhor em 11 de 12), e a escada
  das táticas fecha bonita: urso = aguentar, PRENSA = bater na hora, vigia = esquivar e responder.
- **Nada anuncia o dono do torneio. Confirmado.**
  - Fecho: "LISTA CONFERIDA. NINGUÉM MAIS CONSTA." Prêmio, prévia e vitória da PRENSA estão limpos.
  - Sem chapéu, cartaz, silhueta, cadeado ou "em breve".
  - Grep em `data/`, `ui/`, `scripts/` e `scenes/` por caçador/sobretudo/procura-se/demônio: 0.
- **Anti-incremental:** nada sai da luta (`foto.gd` igual), save v13 só com opcionais, saves sujos e cópia do save do dono abrem sem erro.
- **Acabamento:** troféu (lanterna dourada) no padrão dos melhores, sons próprios sem estourar e sem copiar urso/PRENSA, 0 problemas no
  `ui_audit` (112 estados, ignore 4).

## O que desvia (ressalvas)
1. **Lanterna através do pano não existe** (`lantern_through_sheet` no dado, ninguém lê). O design prometia "o sinal nunca some" (§3.6).
   - Caso (b) do QA: a lanterna acende sob o pano e o forte sai quando o pano sai. O 1º sinal visível vira o próprio forte, só 0,5 s antes do eco.
   - É o único buraco no critério 15 visto do lado do jogador. O número passa (a lanterna existe no tempo certo), mas o jogador não a vê.
   - Não é golpe de surpresa: coberto, ele não ataca. Por isso **não bloqueia**. Decisão abaixo.
2. **BATA! mais apagado que os outros avisos** (capturas `cap5`/`cap7` `f10e1_luta_janela`): sai cinza, translúcido e alto na tela,
   enquanto "A SOMBRA REPETE!" sai dourado e cheio.
   - Pode ser só o quadro de fade da captura. **Pedido ao QA no reteste:** conferir que o BATA!, no auge, tem o mesmo peso e cor do aviso
     da lanterna.
   - Se não tiver, UI/UX corrige antes do merge. É ajuste de 1 cor/opacidade, não muda regra.
3. **Tirinha da prévia (R2 do QA):** o rótulo "LANTERNA" encosta nas bordas do quadro. Só estética: vai para o Polimento (13), salvo se a UI/UX
   já estiver mexendo na prévia na 10e2.
4. **Desafio raro "NEM ELE NEM A SOMBRA" ≈ 0% no JJ** e 24–27% no Contragolpista e na Canela. D5 foi aceita pelo dono, então fica.
   Registro para o Polimento olhar junto com o C3 da PRENSA.
5. **O LENÇOL em 56%** (D6 aceita). Agrava a ressalva 1, porque mais da metade dos jogadores de Por cima/Clinch lutam com o pano.

## Decisão: lanterna através do pano → **entra na 10e2, como 1º item, obrigatório**
- **Por que não agora:** o QA confirmou que ninguém leva golpe sem aviso prévio, e a 10e1 fecha jogável. Segurar o merge por isso
  atrasaria a 10e2 sem ganho para o dono, que só testa no fim.
- **Por que não no Polimento:**
  - A regra "luta clara" é do dono e é permanente, e O LENÇOL é a escolha de 56% nas travas.
  - O demônio da 10e2 tem o mesmo problema em dobro: "mão no coldre" e "mão em brasa" precisam ler com o pano em cima, ou o saque e a
    alma viram surpresa.
  - Resolver uma vez, do jeito geral ("o sinal do chefe aparece por cima do pano"), serve aos dois. Deixar para depois seria
    construir a 10e2 em cima de um buraco conhecido.
- **Como (para o Designer/UI na 10e2, sem mudar regra):**
  - Quando a lanterna acende com o pano em cima, a luz dela aparece através do pano, no lugar do cinto: brilho quente atravessando o
    tecido, + o som `mestre_lantern_on`.
  - A sombra se ergue atrás do volume do pano, como o design já pedia.
  - O mesmo vale, na 10e2, para os 2 sinais do demônio.
  - Critério: com O LENÇOL, sinal visível ≥ 0,8 s antes do eco/saque/agarrão em 100% dos casos.
  - Estado próprio no `ui_audit` (`f10e1_lanterna_pano`).

## O que vai para a 10e2
- **Lanterna (e sinais do demônio) através do pano**: 1º item, obrigatório (acima).
- **Regra do orçamento:** o dono do torneio tem de ser vencível no VERDE **na mesma ida** do mestre. Senão JJ Finalização e Boxe
  Contragolpista estouram 6 campanhas (design §8.1, medição §5).
- **Separação de sinais:** a sombra é fria, no chão e lilás. A alma é dourada, no peito e na horizontal. O QA confere em movimento
  as duas lutas seguidas.
- **Régua de avisos e letreiro:** a regra corrigida no B1 (nada sobre o letreiro, inclusive ataque empurrado pelo pano) vale desde o
  início para o saque, o agarrão e a troca de fase.
- **Fecho da escada:** a regra "só no último da liga" cala o fecho do vigia quando o dono entrar. Conferir que "NINGUÉM MAIS CONSTA" some
  e que o cartaz de PROCURA-SE chega pela janela de vitória do vigia.

## Fica para o Polimento (13)
- R2: largura do rótulo "LANTERNA" na tirinha.
- D5: desafio raro ≈ 0% no JJ, revisto junto com o C3 da PRENSA.
- D3: chegada irregular ao templo (JJ Finalização, Boxe Contragolpista), já aprovada pelo dono para o Polimento.
- Som `mestre_tap` (o desistir usa o som de sempre; aceitável).

## Resumo para o Produtor
- **10e1 aprovada com ressalvas**, desde que o reteste do QA confirme B1–B3. A luta do Vigia lê: lanterna acende, ele bate, a sombra repete,
  a sombra deita = bata. A regra aparece 3 vezes antes do 1º golpe, e ritmo e números estão dentro das metas.
- **O dono do torneio continua sem anúncio nenhum:** o fecho é "LISTA CONFERIDA. NINGUÉM MAIS CONSTA.", e não há nada de caçador no código.
- **Lanterna através do pano: entra na 10e2, como 1º item obrigatório.** O demônio precisa da mesma solução para o saque e a alma, e
  O LENÇOL é a escolha de 56%.
- Pedido ao QA no reteste: conferir que o "BATA!" no auge sai tão forte quanto "A SOMBRA REPETE!" (na captura saiu apagado).
- Para o Polimento: rótulo da tirinha, desafio raro do JJ e chegada irregular ao templo.
