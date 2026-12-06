# Polimento 2e: revisão do Diretor (Na Medida, Boxe)

Diretor de Jogo, 2026-12-06. Branch `polimento-2e` (worktree `fase-8b`), commit `60e954a`.
Li: `polimento2-escopo.md` (P2e), `polimento2e-design.md` (com §14, decisões do dono D1–D8), `polimento2e-textos.md`, `polimento2e-arte.md`,
`polimento2e-api.md`, `polimento2e-qa.md` (APROVADO, B1–B4 baixos). Vi a prancha `polimento2e_prancha.png` e as capturas `p2e_*`
(`ui_audit_p2e` e `ui_audit_todos`). Conferi no código/dados que os retoques B1–B4 do `60e954a` estão lá.

## Veredito
**Aprovado para a main**, com uma condição de fechamento (não é ajuste de design): rodar de novo o `ui_audit --estados todos --estrito`
**depois do `60e954a`** e o QA olhar 2 capturas (abaixo). As capturas que vi ainda são de antes dos retoques: o prêmio mostra o título
antigo "NA MEDIDA" e "NA MEDIDA 19", mas o `ui_texts.json` já tem "PONTEIRO DOMADO" e "PONTOS {n}, CERTEIROS {v}, DIRETOS {d}".
Não precisa de nova revisão minha.

## O que ficou bom
- **Verbo próprio e honesto:** tempo, não mira. A barra é a única coisa que importa, e o resultado depende só do ponteiro (clique em
  qualquer lugar). É o Boxe "de ritmo", diferente do Aparador (mirar) e do Choque.
- **Juice do DIRETO:** 3 luvinhas acendem, o cartão esquenta, "DIRETO!" grande, "+8", parceiro sentado de olhos girando, Osmar agachado
  contando "um... dois..." com os dedos. É o momento-assinatura da tela e lê de longe.
- **Erro cômico e curto (D5 do dono):** vermelho = tapinha na testa, lutador bufando, "-1" pequeno em cinza (piso 0). Finta = verde
  listrado piscando, "FINTA!", e o parceiro ri. Dói pouco, ensina muito. Nada que trave.
- **Cena ensina antes do texto:** na contagem, a barra já está com a aula larga parada e o ponteiro na ponta.
- **Fundo próprio x2** (ringuezinho depois do expediente: lona gasta, balde, toalha, lâmpada): nosso, pé no chão, e os dois corpos
  inteiros + o knockdown cabem sem cortar.
- **Economia intocada:** mesma vaga do treino, 14,90 convites/h, `foto.gd` idêntica, teto 6,4% no Boxe (pior geral 8,4%), AQUECIDO um `bool` só.
  D8 cumprido ("AQUECIDO JÁ GUARDADO" também no Choque).

## Critérios de aceite
| # | Critério | Resultado |
|---|---|---|
| 1 | Entende em ≤ 5 s; robô médio ≥ 10 acertos na 1ª partida | **Cumpre.** Médio 18–22 acertos, 100% ≥ 10, aula 100%, 1º golpe ~2,9 s depois de abrir a tela |
| 2 | Convites/h iguais à main; nada novo fora do Boxe | **Cumpre.** 14,90/h, instantes idênticos, sequência não-Boxe byte a byte igual, nunca 3 iguais |
| 3 | Quem ignora: `foto.gd` idêntica | **Cumpre** (md5 igual à main) |
| 4 | Teto ≤ 10%; AQUECIDO não acumula | **Cumpre** (6,4% Boxe; 8,4% pior geral, folga para a P2f) |
| 5 | `ui_audit --estrito` = 0, sem `ignore` novo | **Cumpre** (836 estados, 0, ignore 12). **Refazer após `60e954a`** |
| + | Finta ≤ 1 a cada 3 trocas na 1ª vez | **Cumpre** (máx. 1 por partida, 0 partidas com mais) |
| + | Clicar sempre no meio não tira nota máxima | **Cumpre** (média 0,7–2,6 pontos, máx. 13, META 0%) |

## Regras do estúdio (da revisão P2d)
| Regra | Situação |
|---|---|
| Uma escala de pixel por tela | **OK.** Tudo x2 (fundo 320×180 nativo, folhas x2). Plano fechado não foi usado porque o verbo não mira o corpo: decisão certa |
| Frase de instrução no centro, em placa | **OK.** Placa de 2 linhas logo abaixo do PREPARAR. Detalhe: a ponta direita da placa quase encosta no braço do Osmar (retoque R2, baixo) |
| 1º momento fixo e fácil | **OK.** Aula verde 0,45–0,75 parada, sem finta, 1ª partida 25% mais lenta |
| Golpe novo apaga textos anteriores | **OK.** Fila na API; letreiro e balões do DIRETO somem com a brecha seguinte. Nada sobre os rostos |
| Capturas no quadro do contato | **OK** nas de acerto/bloqueio/direto. B4 ganhou checagem da pose `laugh` no verificador |
| Anti-"clica em tudo" medido | **OK.** ~25.000 partidas de robôs sem olhar: nenhuma META, pico 40 pontos (afobado, 1ª vez). Martelar fica perto do piso |

## Retoques (nenhum bloqueia)
| # | Quem | O quê |
|---|---|---|
| F1 | UI/UX + QA | **Fechamento:** `ui_audit --estrito` = 0 depois do `60e954a`; QA confere `p2e_premio_aquecido` ("PONTEIRO DOMADO", "CERTEIROS") e `p2e_caiu_finta` (parceiro rindo, não no tapinha) |
| R1 | UI/UX (baixo) | Em `p2e_direto` o cartão segue "DIRETO CARREGADO" com as 3 luvinhas já apagadas (o DIRETO gastou a carga). Apagar o selo no instante do golpe, junto com as luvinhas |
| R2 | UI/UX (baixo) | Placa da instrução: afastar uns pixels do braço do Osmar (ou estreitar a placa) para não parecer que ele segura o texto |
| R3 | Designer (baixo, só medir) | Robô médio nas partidas **seguintes** (o QA mediu só a 1ª vida e o robô atento). Confirmar o 64% → 21% do design §2.6 |

## Lições para a P2f (Pegada, Jiu-jitsu)
1. **Escala x2 e fundo próprio desde o início** (dois corpos inteiros no chão). Nada de recortar fundo de outra tela.
2. **Aula:** 1ª posição com marcador parado alguns segundos e a faixa já sobre ele na contagem; a cena ensina "segurar sobe, soltar desce".
3. **Frase no centro em placa**, com margem medida contra os personagens (lição R2), não só contra o letreiro.
4. **Anti-afobado próprio, medido antes da arte:** "segurar sempre", "soltar sempre" e "pisca-pisca em ritmo fixo" não vencem rodada.
   Mais os critérios extras: médio vence ≥ 1 rodada em 2 de 3 partidas e partida ≤ 45 s.
5. **Erro cômico e curto:** esvaziou = ele raspa, com pose engraçada; nunca trava nem tira mais que o pouco combinado.
6. **Verificador com estado para cada pose que vem depois** do momento (risada, raspagem, finalização) já no primeiro PR, não como retoque.
7. **Ritmo da arte vem do manifest** (`hit_frame` e afins), nunca constante solta na tela.
8. **Nome do minigame aparece uma vez no prêmio**; contadores com palavra própria (lição B1).
9. **Indicador só aparece quando vale** (lição B3/R1): nada de texto "aceso" escrito apagado.
10. **Depois de qualquer retoque, refazer as capturas** antes de mandar para revisão (esta revisão viu capturas de antes do `60e954a`).
11. Vaga do sorteio igual: `slot: "train"`, sem peso extra. Folga do teto: 1,6 ponto; se passar, corta treino por partida, não o AQUECIDO.

## Fica para depois
- Teclas no lugar do clique (acessibilidade): **tela de configurações**, junto com o som.
- Parceiros por local e absurdos: **Fase 10** (D3 manteve um só).
- Golpes novos de Boxe na luta: **Fase 9**, se vier.
- Martelar rende um tiquinho acima do piso só na 1ª partida da vida: fica; se o dono sentir, a alavanca é a pausa do vermelho (0,6 s), não a meta.

## Resumo para o Produtor (repassar ao dono)
- O Na Medida do Boxe está **aprovado para a main**: entende-se sozinho, o DIRETO com o Osmar contando é o ponto alto, e clicar sem olhar não paga.
- O vermelho tirando 1 ponto (sua escolha) ficou cômico e não trava: tapinha na testa, lutador bufando, nunca abaixo de zero.
- Antes do merge, só falta rodar o verificador de telas de novo (os 4 retoques do QA já estão no código) e 2 retoques pequenos de UI.
- **Para testar:** save de Boxe, esperar o Osmar chamar "na medida", jogar inteira (tentar 3 verdes seguidos para o DIRETO e cair numa finta),
  depois clicar a esmo numa segunda partida e ver que não rende; conferir o AQUECIDO na luta seguinte.
