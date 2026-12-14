# Fase 10d2 — Revisão do Diretor (A PRENSA, 2º degrau do Torneio do Não Consta) e fechamento da 10d

Diretor de Jogo, 2026-12-14. Branch `fase-10d2` (worktree `fase-10d2`, com a 10d1 da main/PR #93). Base: `fase10d-escopo.md`,
`fase10d2-design.md` (C1–C7), `fase10d2-textos.md`, `fase10d2-qa.md` (veredito do QA: pronto para revisar; B1 médio, B2–B5 baixos) e
`fase10-escopo.md` (§4.5, critério 12). Não rodei o jogo: julgo pelo relatório, pelas medições e pelas capturas descritas pelo QA.

## Veredito
**Aprovada com ressalvas.** A PRENSA cumpre a visão: uma regra (tique de máquina que não cansa → o braço emperra → 1 s de janela), um
sinal que lê sem texto (o gesto em 100% das lutas, o 1º emperra sempre em 1,8–1,9 s, a janela começa no mesmo quadro do gesto). Nada muda
antes do templo (`foto.gd` idêntica), os 100 casos do urso batem, `run_tests` e `ui_audit` estão verdes, o save aguenta 12 formas de dado
corrompido. Antes do PR entram 6 itens pequenos (lista abaixo); **nenhum mexe em número do jogo**.

## O que ficou bom
- **Luta clara (regra do dono): passa.** Para o soco no meio, fica vermelho, faísca, EMPERROU!, 2 tapas no cotovelo, "plim". O "tss" só no
  contato (C6) deixa um ritmo só na tela. É o contrário do Naufrágio: dá para dizer em 1 s o que ele vai fazer.
- **A ideia do dono virou regra de luta**, não só vinheta: o tapa no cotovelo é a janela. A vinheta completa (cai do teto, trava, 3 tapas)
  conta a mesma coisa antes do sino.
- **Emperra igual no chão e no clinch (C1):** o defeito é da máquina, não depende de onde a luta está. Bom para a leitura.
- **O LENÇOL respeitado:** o pano tapa o emperra e o emperra sai inteiro quando o pano sai. Nenhum sinal perdido por baixo do pano.
- **Tom certo:** "PROFISSÃO: PRENSISTA", "BRAÇO EMPERRADO. NÃO É FALTA. ANOTADO.", "PARAFUSO ASSINADO". Humor no detalhe, sério na luta.
- **Travas (critério 18):** urso e prensa não repetem jeito; cada arte encontra 1 trava; Por cima e Clinch livres; ninguém trava os 6.
- **Nada da 10e vazou:** sem mestre, dono, silhueta, "em breve" ou cadeado (busca do QA: 0).

## Decisões pedidas
### Ritmo (critério 16): **aprovado pela leitura de visitas; JJ Finalização registrado, não corrigido aqui**
- O critério 16 existe para medir **se a prensa é dura demais**. Isso se mede em **idas ao templo**: 1–2 visitas em todas as 6 combinações,
  o mesmo robô que vence o urso em 1. A prensa não segura ninguém.
- O 4 da Finalização em campanhas de calendário vem de **campanhas em que o jogador nem chega ao templo**, não da prensa. É um traço
  do caminho até o templo (antes da 10d), e mexer na prensa não corrige isso.
- **Mas o número é real e importa para a 10e:** o critério 12 da Fase 10 ("título secreto 2–4 campanhas depois do 1º cinturão mundial")
  conta campanhas. Se a Finalização já está em 4 no 2º degrau, a 10e não cabe nessa conta para ela. Fica como **1º risco do escopo da 10e**
  (abaixo). Também ficam registrados os "nunca em 18 campanhas" (Boxe Contragolpista 2, Finalização 1, Clinch 1), com p90 = 99 nessas três.
- Ação agora: o Designer deixa no design (§8.1) **as duas leituras lado a lado** como desvio conhecido. Sem rodar o simulador de novo.

### Teto (critério 10): **aprovado**
- Pior trecho **8,0%** com CENTRO normal. O **10,2%** é só no R1 (CENTRO vazio), num trecho regional **anterior ao templo**, e o escopo
  manda informar o R1 sem corrigir. A prensa não dá bônus; o trecho do urso fica em 5,5%. A 10d não empurrou o teto.

### Desafio raro: 39% na prévia (O3): **aceito; confirmar 1 linha**
- A régua do raro (≤ 20%) vale **no ponto da luta** (treino mediano, ×1,0), onde está em 8–29% (aceito na C3). Quem chega mais forte vê
  chance maior: é a recompensa incremental, a mesma decisão da 10d1. A prévia mostra a chance honesta e o prêmio é só visual.
- **Única condição:** o Designer confirma em 1 linha qual vetor o estado da captura usa. Se for o mediano ×1,0 e der 39%, a prévia
  discorda do simulador (máximo 30,8% mesmo em ×1,15) e vira bug de honestidade (volta para o Programador). Se for jogador forte, fecha.

### B1 — NÃO DOBRA! / TRAVOU! suprimidos: **corrigir antes do PR, com régua**
- A lição "metal trava chave e contragolpe" é metade da luta para quem joga JJ Finalização ou Contragolpista. Hoje só sai na prévia e na
  derrota: o jogador perde sem ter visto o porquê. Isso fere a "luta clara".
- Decisão de sinal (o QA pediu Designer; decido aqui para não abrir outra rodada): **o sinal da trava ganha do espaçamento** quando o
  emperra está a mais de 0,9 s; **EMPERROU! continua sendo o sinal principal** e nunca é coberto. Se os dois caírem juntos, o da trava sai
  no lado do jogador e o EMPERROU! no lado da prensa, sem se cobrirem. Nada de sinal atrasado (aviso fora de hora engana).
- **Régua de aceite:** em lutas com jeito travado, **≥ 80% das lutas mostram pelo menos 1 NÃO DOBRA!/TRAVOU!** (`qa_10d2_bloqueio.gd`), e
  nenhum cobre EMPERROU!. Um estado `f10d2_trava_*` no `ui_audit` mostrando **o sinal da trava** de verdade.

### Outros pontos
- **B2 (EMPERROU! some com banner do jogador, ~5%):** corrigir junto do B1: EMPERROU! passa por cima do banner do jogador. O gesto já
  garante o critério 17, mas o aviso principal não pode falhar por causa do próprio jogador.
- **B3 (nome vazando na derrota):** corrigido nos textos ("O TIQUE PEGOU VOCÊ NO FIM"). Conferir que chegou aos dados.
- **B4 (fala do fecho):** o Osmar como falante está certo. **Mas a fala nova ("acabou o torneio secreto. / um urso e um braço. só.")
  fecha a porta da 10e**, que é o mesmo torneio (mestre impossível e dono do torneio). Reescrever sem "acabou" e sem "só": o Osmar
  comenta o que viu, ligado à história da mala, e não afirma que o torneio terminou. Exemplo de tom (o Roteirista escolhe):
  "o urso da mala eu contei. / o braço eu não sabia." A linha "LISTA CONFERIDA. NÃO CONSTA MAIS NADA." **fica**: ela é a piada do
  torneio e pode virar gancho na 10e (o que não consta na lista), sem anunciar nada agora.
- **B5 (estado `tap_out` no `ui_audit`):** entra. É previsto no design §12 e trava automática barata.
- **O1 (luz-piloto pequena) e O2 (dourado sutil):** aceitos. Quem lê é o corpo vermelho, a faísca e o EMPERROU!; o dourado segue o mesmo
  mecanismo já corrigido no urso (10d1 B4). Se o dono reclamar ao jogar, volta no Polimento.
- **R2 (tática pesa menos em 4 de 12 pontos)** e **R3 (O LENÇOL 56%, C7):** aceitos, mesmas réguas da 10d1 (D4) e do dono.
- **Ficha da PRENSA no Dossiê:** entra agora, no padrão decidido na 10d1 (só depois da 1ª vitória; antes, nada).

## Antes do PR (obrigatório)
1. **B1** com a régua acima (UI/UX). Já em correção.
2. **B2** EMPERROU! acima do banner do jogador (UI/UX). Já em correção.
3. **B3** conferido nos dados (Roteirista).
4. **B4** fala do fecho do Osmar **sem fechar o torneio** (Roteirista; ajuste em cima da correção que já está em curso).
5. **B5** estado `tap_out` no `ui_audit` e **ficha da PRENSA no Dossiê** (UI/UX, com a `alinhamento-ui`). Já em correção.
6. **O3** confirmação de 1 linha do vetor da captura de 39% (Designer). Sem simulador.
- Depois: `tools/run_tests.ps1` verde (rodado **sozinho**), `ui_audit --estados todos --estrito` com 0 problemas e `ignore` ≤ 15, e o QA
  revê **só** B1 (com a medida de ≥ 80%), B2, B4, B5 e a ficha em captura. Não precisa refazer a fase.

## Fica para depois
| Item | Onde |
|---|---|
| JJ Finalização: campanhas sem chegar ao templo (4 em calendário) e os "nunca em 18" | escopo da 10e (1º risco, medir antes de desenhar) |
| Luz-piloto da ombreira maior, dourado mais separado | Polimento (13), só se o dono reclamar |
| Lutas curtas com jogador forte, desafio raro "fácil" para quem chega forte | Polimento (13), só se o dono reclamar |
| Prévia com mais sementes (pior caso 8,0 é ruído de 200) | Polimento (13), junto da ressalva da 10c2 |
| Pergunta-régua ao dono: "deu para entender o urso e a prensa na 1ª luta?" | quando o dono jogar o jogo finalizado |

## Fechamento da 10d
A 10d fez o que prometeu: transformou uma história do Osmar num torneio que não existe oficialmente e pôs o discípulo contra **um urso
inscrito que assina a ficha** e **uma prensa de usina com o braço que emperra**, as duas ideias do próprio dono, tratadas com seriedade.
Os dois leem na 1ª luta com 1 regra e 1 sinal cada (EM PÉ → patada; tique → emperra), o que mostra que a lição do Naufrágio foi
aprendida. As travas não se repetem, O LENÇOL entrou como plano B sem virar a resposta certa (com o desvio de 56% aceito pelo dono), o
teto ficou em 8,0% e nada mudou para quem não chega ao templo. O que a 10d deixa para a 10e é uma conta de ritmo: o torneio já usa
0–2 campanhas depois da 1ª chegada, e a Finalização chega ao templo de forma irregular. A 10e precisa caber no que sobra.

## Próxima fase: 10e — Torneios secretos: o topo
- **Pelo plano** (`fase10-escopo.md` §4.5): o **mestre impossível** (um método de treino que não pode existir, tratado como normal) e o
  **dono do torneio** (chefe da escada, com passiva e momento); no fim, **título secreto** na linhagem e **"DOJO NO FIM DA REALIDADE
  LIBERADO"**. O dono do torneio não é o John e não insinua o John. Arena: a mesma, pode ganhar camada.
- **Provável divisão** em 10e1 (mestre) e 10e2 (dono do torneio + título), no molde da 10d, decidida no escopo.
- **1º risco:** critério 12 da Fase 10 (título 2–4 campanhas depois do 1º cinturão). O escopo da 10e começa com uma medição do Designer
  (visitas e campanhas de calendário, mediana e p90, por combinação) antes de qualquer número novo.
- **Ideia guardada do dono para avaliar lá:** chefe com várias fases na mesma luta, se couber no dono do torneio, com a régua de "luta clara".

## O que precisa do dono
- **Para fechar a 10d: nada agora.** C1–C7 já decididas; o dono responde à pergunta-régua quando jogar o jogo finalizado.
- **Para abrir a 10e** (mesmo sem jogar, são decisões de visão e de arte):
  1. Quem é o **mestre impossível** e quem é o **dono do torneio** (vou propor 2–3 conceitos de cada no escopo).
  2. Se quer o **chefe com várias fases** no dono do torneio.
  3. **Amostra de arte** de cada personagem antes da folha completa (regra da Fase 10, critério 18).
  4. Se aceita que o critério 12 da Fase 10 seja medido em **idas ao templo** (como a 10d) ou se quer manter **campanhas de calendário**.

## Resumo para o Produtor
- 10d2 **aprovada com ressalvas**: a PRENSA lê em 100% das lutas (gesto + janela no mesmo quadro), tom certo, nada muda antes do templo, teto 8,0%.
- Antes do PR: B1 com régua (≥ 80% das lutas travadas mostram NÃO DOBRA!/TRAVOU!), B2, B3, B5 e ficha no Dossiê; **B4: a fala do Osmar não
  pode dizer que o torneio acabou** (a 10e é o mesmo torneio); o Designer confirma em 1 linha o vetor do 39%.
- Ritmo: critério 16 aprovado por idas ao templo (1–2); o 4 da Finalização em campanhas vem de não chegar ao templo e vira o 1º risco da 10e.
- Teto (10,2% só no R1) e desafio raro (quem chega forte vê mais chance) aceitos.
- Próxima: **10e (mestre impossível + dono do torneio + título secreto)**; o dono precisa escolher os 2 conceitos, ver amostras e dizer se o
  ritmo conta em idas ao templo ou em campanhas.
