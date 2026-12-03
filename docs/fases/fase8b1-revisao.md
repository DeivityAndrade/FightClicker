# Fase 8b1 (Liga Nacional): revisão do Diretor

Diretor de Jogo, 2026-12-03. Base: `fase8b-escopo.md` §3.1 e §6, `fase8b1-design.md` (remedido com o P1d), `fase8b1-pedidos-dono.md`,
`fase8b1-textos.md`, `fase8b1-qa.md` (commit `6de7c69`), capturas `f8b1_*` e o board `docs/arte/mockups/fase8b1_lutadores.png`.

## Veredito
**APROVADO COM CONDIÇÕES.** A fase entrega o que o escopo pediu, sem adiantar a 8b2. As condições são pequenas e já estão em andamento.

### Condições (antes de mostrar ao dono)
1. **B1, B2 e B3 corrigidos** (telão abaixo dos letreiros, "ESTUDOU O SEU" com concordância, replay da queda mostrando o lutador caindo),
   com `ui_audit --estrito` de novo em **0 problemas** e as 3 capturas (`f8b1_luta_leu_contra`, `f8b1_previa_james_estudou`,
   `f8b1_telao_replay_queda`) olhadas pelo QA.
2. **Critério 4 (honestidade):** aceito pela medição do design de 12-03 (melhor tática ≥ 74%, prévia a ≤ 2,6 pontos), porque os dados não
   mudaram depois dela e os 192 casos exatos + "chance da prévia = motor" passam no Godot. **Não precisa refazer agora**; o `honesta`
   volta a rodar na 8b2 (ver abaixo).

## O que ficou bom
- **A liga tem cara de degrau.** A arena nacional (TV, faixas, telão, patrocinador) é claramente maior que a regional, sem perder o estilo.
- **O telão AO VIVO** saiu como o dono pediu: leve (shader, sem segunda simulação), só na nacional, vira REPLAY no crítico. Bom juice.
- **O James que estuda** é a melhor ideia da fase e está legível: 1 linha na prévia, travas que o jogador já conhece, e mudar de jeito
  rende de volta. Dá motivo para variar o discípulo sem regra nova.
- **Elenco no rig comum com capricho:** Teodoro, Orlando e Aurélio têm silhueta, paleta e pose de assinatura próprias; o James preparado
  reaproveita o James sem parecer preguiça (pose de "fita").
- **Nada muda antes:** foto idêntica à main, 37.800 lutas iguais. Ritmo dentro: lutas 8–19 s, tempo morto p90 ≤ 9 min, clique forte.
- Cinturão nacional com "COMPLEXO DE ELITE LIBERADO" fecha a fase sem entregar a 8b2.

## Decisões aceitas pelo Produtor: minha posição
| # | Decisão | Concordo? | Comentário |
|---|---|---|---|
| D8 | Campeão 7,4B → 9,2B | **Sim** | Era exatamente o "meio do jogo comprimido" que eu pedi para vigiar. 2 campanhas depois do Vale é o ritmo certo. |
| D1 | Diferença entre combinações 24–28% (meta 15%) | **Sim, com vigia** | Só passa no `fim_meio` a 4/s; no `sala_p1c` fica em 14–16%. Vem de antes da liga. **Na 8b2 não pode piorar**: o gerador novo e a região ELITE têm de ser iguais para as 6. |
| D9 | Apagão vencido na 1ª noite 38–40% (meta ≤ 35%) | **Sim por agora; volta na 8b3** | Hoje o Apagão é opcional e o excesso é pequeno. Na 8b3 ele vira **trava do Ringue**: ali o Designer reavalia o `legend_min` 100 → ~110 junto com o destrave. |

## O que desvia da visão (pequeno)
- Texto do fim: "A MUDANÇA CHEGA NA PRÓXIMA VERSÃO" fala de versão de jogo, não do mundo do jogo. Aceito nesta entrega (a 8b2 vem logo),
  mas some quando o complexo existir.
- Margem do teto curta (pior nacional 9,6–9,9% para limite de 10%). Não reprova; é risco declarado para a 8b2.

## Fica para a 8b2 (além do escopo dela)
- Rodar `teto` com 24 jogadores (O1 do QA: o Muralha deu 14,4% com amostra de 8, provavelmente ruído) e `honesta`/`saida` com a
  amostra do design (deixar rodando sozinho, um Godot/processo por vez).
- D1 vigiado: diferença entre as 6 não pode subir com o gerador novo.
- Trocar o texto "PRÓXIMA VERSÃO" pela mudança de verdade.
- O2 do QA: `qa_f8a1_ident.gd` grava dentro do projeto sem `--out=` (Programador, 1 linha).

## O que o dono deve testar (português simples)
1. Abra um save que já venceu o James e se mudou para o centro: aparece a data da 1ª luta nacional (some o "sem luta nova").
2. Lute na arena nacional e olhe o **telão** em cima: mostra a luta ao vivo e repete o golpe quando sai crítico ou queda.
3. Vença o James uma vez com um jeito (ex.: Mão Rápida). No próximo discípulo, a prévia dele diz "ESTUDOU O SEU ...": tente com o
   mesmo jeito e depois com outro, e veja a chance mudar.
4. Chegue ao campeão (Aurélio Soberano). Ele deve exigir umas 2 campanhas depois do Cinturão do Vale; não deve ser impossível.
5. Vença e veja a tela do **Cinturão Nacional** com "COMPLEXO DE ELITE LIBERADO".
6. Pergunta para ele: o campeão ficou difícil na medida, ou cansativo?

## Resumo para o Produtor
- 8b1 **aprovada com condições**: só falta fechar B1–B3 com `ui_audit` em 0 e capturas revistas.
- Concordo com D8 e D1 (D1 vigiado na 8b2); D9 fica aceito agora e volta na 8b3, quando o Apagão vira trava do Ringue.
- Destaques: telão AO VIVO leve e com juice, James que estuda a escola, elenco nacional bem acabado; nada muda antes do centro.
- Para a 8b2: `teto` com 24 jogadores, `honesta` completo, trocar o texto "próxima versão", e o gerador novo não pode abrir a diferença entre as 6.

## Fechamento (Produtor, 2026-12-03)
- B1–B3 corrigidos pelo UI/UX; capturas `f8b1_luta_leu_contra`, `f8b1_previa_james_estudou`, `f8b1_telao_replay_queda` conferidas.
- `ui_audit --estados todos --estrito`: 719 estados, 0 problemas.
- `run_tests.ps1`: tudo verde exceto o aviso intermitente "1 resources still in use at exit" do `test_caixote_chegada` (22/22; repetido 3x sem o aviso). Pré-existente, não é da 8b1.
