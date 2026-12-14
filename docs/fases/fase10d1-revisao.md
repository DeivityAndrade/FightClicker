# Fase 10d1 — Revisão do Diretor (convite secreto, arena do hangar e o urso ARMANDO PARDO)

Diretor de Jogo, 2026-12-14. Branch `fase-10d` (worktree `fase-8b`). Base: `fase10d-escopo.md`, `fase10d1-design.md`,
`fase10d1-storyboard.md`, `fase10d1-textos.md`, `fase10d1-qa.md` (veredito do QA: pronto para revisar, sem bloqueante).
Não rodei o jogo: julgo pelo relatório e pelas capturas descritas pelo QA.

## Veredito
**Aprovada com ressalvas.** O urso cumpre a visão: uma regra (EM PÉ → patada → desce aberto), um sinal que dobra a altura e aviso de
exatamente 1,0 s em 1105 de 1105 patadas. O fluxo inteiro funciona, nada muda antes do templo (`foto.gd` idêntica) e os verificadores
estão verdes. Faltam 5 itens pequenos antes do PR (lista abaixo); nenhum mexe em número.

## O que ficou bom
- **Luta clara (regra do dono): passa.** Pelas folhas do QA: o EM PÉ lê na hora (66 → 118 px, texto fixo acima da cabeça, longe do HUD);
  a patada é sempre avisada; derrubado e preso nunca levantam; K.O. só com o corpo no chão; a derrota diz o motivo na 1ª linha
  ("A PATADA PEGOU: ELE AVISOU EM PÉ"). É o oposto do Naufrágio: dá para dizer o que ele vai fazer 1 s antes.
- **A lição é a tática**, como pedido: Contra-ataque vence fraco, Defensiva vence forte. Não há finta; o aviso nunca mente.
- **Tom certo:** absurdo tratado como sério. Prévia anônima "PROFISSÃO: URSO. PESO: NÃO CONSTA.", o juiz anotando o banco,
  a perna de banco assinada. Humor no detalhe, nunca no grito.
- **Convite** no ponto certo, no molde das ligas, 1 fala do Osmar 1 vez na linhagem; nada aparece fora do templo nem em templo velho.
- **Urso no templo** só visual, sem número, reage ao crítico.
- **Nada da 10d2/10e vazou:** sem silhueta, sem "em breve", a escada termina no urso.
- Save robusto (10 formas de dado corrompido, sem vitória fantasma) e sair no meio da luta dá a mesma luta.

## Decisões
### B2 — Dossiê do urso: **entra agora**
- É promessa do escopo (§3.6) e todo chefe desde a Ronda 2a tem ficha. Os 4 textos já existem; a tela de ficha também
  (`entrada_dossie`). Deixar para o Polimento deixaria o urso como o único vencido sem ficha.
- E a 10d2 vai precisar do mesmo para o ciborgue: fazer agora define o padrão uma vez só.
- **Tamanho mínimo:** a ficha do urso no Dossiê de sempre (retrato, nome, `secret_urso_rap`, manchete, testemunha, recorte, carimbo
  "VENCIDO NA Nª CAMPANHA"), **só depois da 1ª vitória**. Antes de vencer: nada (nem ficha "???", nem vaga vazia: não anunciar o torneio
  nem o ciborgue). Retrato: usar o que a folha já tem; sem arte nova.
- Quem faz: UI/UX (com a `alinhamento-ui`, 0 problemas). Se o Programador precisar expor a ficha, 1 função no módulo do assunto + repasse.

### B5 — Lutas de 5 a 7,9 s com jogador forte: **aceito, sem ajuste**
- O critério 8–20 s foi pensado para o jogador mediano. Ficar forte e acabar mais rápido é recompensa incremental, não defeito.
- O que importa para a luta clara está garantido: o mínimo medido (5,0 s) é maior que o fim da 1ª janela (patada ~2,8 s + 1,0 s de janela
  = ~3,8 s). Toda luta mostra **um ciclo inteiro** (EM PÉ, patada, janela). O sinal segue em 100%.
- Segurar o K.O. no 1º round seria regra escondida para esticar tempo: anti-incremental. Não fazer.
- Registro: o Designer anota no design "lutas < 8 s só acima do mediano (×1,00: 7/40; ×1,15: até 16/40); mínimo 5,0 s, sempre depois
  da 1ª janela". Se o dono reclamar de luta curta, volta no Polimento.

### Desafio raro com Mão rápida (24,3% remedido): **aceito, sem mexer em número**
- O prêmio é só visual (troféu raro): não toca a economia nem o teto.
- O 24,3% é **sem plano B** (o caso travado); o Designer mediu 19,5% com a pilha inteira. Os dois estão perto do teto do escopo (≤ 20%)
  e muito longe de "garantido". No ponto da 1ª data (×0,85) fica em 8%: raro de verdade.
- As alavancas que corrigiriam (93% de vida, esquiva da patada) já foram testadas pelo Designer e pioram outra coisa (zera o JJ ou mata a
  lição do Contra-ataque). Não vale a troca.
- A prévia mostra a chance honesta, então o jogador nunca é enganado.
- Registro: o Designer anota os dois números (com e sem plano B) como desvio aceito no design. **Não rodar o simulador só por isso.**

### Pontos menores
- "CHANCE DO DESAFIO: 0%" para jogador fraco: **fica.** É honesto e diz "volte mais forte".
- Letreiro do K.O. cobrindo o nome da arena por 1 s, calendário no molde curto, "SUPER!" 5 px acima: **aceitos** (concordo com o QA).
- Critérios 6, 10 e 13 não remedidos pelo QA (o simulador não roda na máquina dele): **aceito para a 10d1**, porque o T1 prova que o
  motor Godot bate os 100 casos exatos do Designer. O `teto` completo da 10d é obrigatório no fechamento da 10d2.

## Antes do PR (obrigatório)
1. **B1** dica da derrota pelo motivo (dica 1 para `paw`/`down`/`claws`; dica 2 só para `fur`). Já em correção.
2. **B3** "DE 4 ELE SE GUARDA" → texto que não prometa guarda (ex.: "DE 4 ELE ARRANHA"). Já em correção.
3. **B4** número dourado da janela legível (contorno escuro e/ou posição sobre o urso), **sem** virar tamanho de crítico (regra do
   Polimento 1). É o 2º sinal da janela prometido no storyboard (U4/D3): conta para a luta clara. Já em correção.
4. **B6** urso do templo afastado dos pés do parceiro; destroços do banco que não pareçam um corpo verde deitado. Já em correção.
5. **B2** ficha do urso no Dossiê (acima).
- Depois dos 5: `tools/run_tests.ps1` verde (rodado **sozinho**, sem outro Godot aberto), `ui_audit --estados todos --estrito` com 0 problemas
  e `ignore` ≤ 15, e o QA revê **só** B1, B2, B4 e B6 em captura (não precisa refazer a fase).
- Atenção na integração: o erro de importação visto com arquivos `*ciborgue*` em edição. O PR da 10d1 não leva arte da 10d2.

## Fica para depois
| Item | Onde |
|---|---|
| Lutas curtas com jogador forte, se o dono reclamar | Polimento (13) |
| Desafio raro da Mão rápida, se o dono achar fácil | Polimento (13) |
| `teto`, ritmo do urso e O LENÇOL remedidos com a pilha inteira | fechamento da 10d2 (obrigatório) |
| Urso parceiro em outros locais | Polimento (13), como no escopo |

## Pergunta para o dono (a régua da fase)
- "Deu para entender o urso na 1ª luta?" Jogue uma luta com qualquer tática e diga se o EM PÉ e a janela dourada leram sem ler texto.

## Resumo para o Produtor
- 10d1 **aprovada com ressalvas**: o urso lê bem em movimento (aviso de 1 s em 100% das patadas), tom certo, nada muda antes do templo.
- Antes do PR: B1, B3, B4, B6 (já em correção) **e B2: a ficha do urso entra no Dossiê agora**, só depois da 1ª vitória, sem arte nova.
- B5 (lutas de 5–7,9 s com jogador forte) **aceito**: toda luta ainda mostra um ciclo inteiro EM PÉ → patada → janela.
- Desafio raro da Mão rápida (24,3% sem plano B) **aceito**: só visual, a prévia mostra a chance, e corrigir estragaria outra coisa.
- Depois das correções: bateria e `ui_audit` verdes, o QA confere só as capturas dos itens corrigidos; o `teto` completo fica para o fim da 10d2.
