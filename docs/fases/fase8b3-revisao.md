# Fase 8b3 (Ringue da Lua: a chave): revisão do Diretor

Diretor de Jogo, 2026-12-04. Branch `fase-8b`. Li: `fase8b-escopo.md` §3.3 e critérios 11–17, `fase8b3-design.md` (D1–D6
aprovados), `fase8b3-textos.md`, `fase8b3-api.md`, `fase8b3-qa.md` (APROVADO) e as capturas `r3_*`.

## Veredito: APROVADO COM RESSALVAS (R1–R3, nenhuma bloqueia; R4 vai para a abertura da 8b4)

## O que ficou bom
- **Escopo certo:** 2 degraus jogáveis, o 3º é "???" e não deixa lutar. Nada do campeão foi adiantado.
- **Regras da Ronda 2a intactas:** opcional, relógio parado, perder só gasta o capuz, degrau nunca volta. Foto sem capuz idêntica à
  `origin/main` (critério 11); quem vai ao Ringue = quem só faz SUSTO (12); teto pior trecho 8,1% (13).
- **Destrave:** as 3 travas aparecem uma por vez, com texto claro (14, parte da 8b3). Tentativas de pular degrau por código recusadas.
- **Tom:** é exatamente a escada que o PROMPT pede. Telhado, caixa-d'água, lua enorme, plateia de vultos; o Lobo de crachá
  ("agora eu estou de folga") é absurdo e engraçado sem perder o pé no chão. Transformação só visual, sem salto de tamanho.
- **Originalidade:** "morcego/batman/gotham" = 0 no que o jogador vê; o letreiro novo do Vampiro é melhor que o antigo.
- **Osmar (16):** a fala 6 desconfia e não conclui. Aprovada como está (não precisa da alternativa).

## Ressalvas (antes de mostrar ao dono)
| # | O que | Quem | Quando |
|---|---|---|---|
| R1 | Silhuetas dos cartões/fichas do Esconderijo quase pretas (BUG-1): a cabeça tem que ser reconhecível, sem mostrar rosto | UI/UX (+ Arte se for a folha) | já em curso; antes do PR |
| R2 | Dourado só no degrau atual (BUG-3) | UI/UX | já em curso; antes do PR |
| R3 | Conferir o texto do 3º degrau com os dois vencidos: "ALGO DESCE QUANDO A LUZ APAGA. AINDA NÃO É ESTA LUA" no cartão **e** na 3ª ficha; e rodar `ui_audit --estrito` de novo nos `r3_*` (0 problemas) depois de R1–R2 | QA | depois de R1–R2, antes do PR |

## O ponto de atenção: o Vampiro é lento demais?
**Decisão: aceitável na 8b3. Não mexo na escala do Vampiro (D3 fica 0,7).**
- **O "43% nunca até a 14ª" é corte, não força.** Na tabela do Designer (§5.1) o "nunca até a 17ª" do Vampiro é 6% com escala 0,5,
  0,6 **e** 0,7: baixar a escala não mexe nesse número. Quem "nunca vence" é quem abriu o Ringue tarde (lenda 6 em N+3/N+4, linhas
  lentas como Boxe Contragolpista) e ainda não teve campanhas. Com 14 campanhas e 47 jogadores, o corte pega essas linhas no meio.
  A medida comparável é a do Designer (6 × 17): 6%, dentro da meta ≤ 10%.
- **Desafio 0% para o jogador igual a ele é de propósito.** "Vença com 70% da vida" é o prêmio de quem volta mais forte: 54% em x1,5,
  100% em x2,0, e ~30% por tentativa com o robô (meta 20–40%). A prévia mostra a chance honesta (0% aparece), então ninguém é
  enganado. O desafio é só visual (estilo), não trava a chave.
- **Por que não é alavanca agora:** baixar a escala deixa o Vampiro fácil (desafio 56–69%) e não resolve o "nunca". A alavanca do
  "nunca" é o limiar da lenda 6 (D1), não a força.

### R4 — levar para a abertura da 8b4 (Diretor no escopo, Designer no design)
1. **Medir a chave inteira com uma régua só:** `fase8b3_sim.py chave` com 6 jogadores × **20 campanhas**, cortes "nunca até a 17ª" e
   "até a 20ª" para Lobo, Vampiro **e campeão**. Meta: Vampiro ≤ 10% até a 17ª; campeão ≤ 15% até a 20ª.
2. **Gatilho de ajuste:** se o Vampiro passar de 10% até a 17ª na régua nova, o primeiro botão é o **limiar da lenda 6** (120 → 110),
   não a escala do Vampiro. Se o tempo Lobo → Vampiro passar de 3 campanhas (mediana), aí sim a escala (0,7 → 0,6).
3. **Campeão do Ringue:** critério 14 (30–50% na prévia para quem acabou de chegar; raro ≤ 20% por tentativa) medido **no motor real**,
   como o QA fez aqui (`qa_f8b3_chances.gd`), e não só no robô. O desafio raro tem que ter chance > 0 em algum ponto alcançável da
   carreira (x1,5 ou x2,0), igual ao Vampiro.
4. **Prévia do desafio:** quando a chance do desafio for 0%, a prévia pode dizer "VOLTE MAIS FORTE" em vez de só "0%" (Roteirista +
   UI/UX, 1 texto). Pequeno, entra na 8b4 se couber.

## Resumo para o Produtor
- 8b3 aprovada com ressalvas: só as 3 correções miúdas já em curso (silhuetas, dourado, texto do 3º degrau) e uma rodada nova do
  verificador antes do PR.
- O Ringue está no tom certo e não mexe em número de quem não usa o capuz (foto idêntica, teto 8,1%).
- O "Vampiro lento" do QA é efeito de medir com menos campanhas; a força dele fica como o dono aprovou (D3).
- Na abertura da 8b4, medir a chave inteira (até o campeão) com 20 campanhas; se precisar acelerar, mexe-se no limiar da lenda 6.
