# Fase 10c2 — O LENÇOL: revisão do Diretor

Diretor de Jogo, 2026-12-12. Branch `fase-10c2`, commit `9e294334`.
Li: `fase10c2-escopo.md`, `fase10c2-design.md` (E6–E9 aprovadas), `fase10c2-storyboard.md`, `fase10c2-qa.md`, e olhei as capturas
(`cap_reg1b`, `cap_bento`, `cap_noite2`, `audit/f10c2_*`, `audit/f10c1_premio_raro`).

## Veredito: APROVADA COM RESSALVAS
Pode ir ao dono **assim que o reteste do QA confirmar B1, B2 e B3 corrigidos** (o commit `9e294334` já passou em testes, foto e `ui_audit` 0).
Nenhuma ressalva impede o dono de jogar; nenhuma pede mudança de design.

## O que ficou bom
- **O pano lê na hora.** Na luta do dia (Zé Bigorna) o pano escuro cai sobre o adversário e sobra só um volume com a borda clara e o letreiro
  DEBAIXO DO PANO! em cima. Não parece o lençol do Magno nem confunde com o vulto. É a regra "luta clara" cumprida.
- **K.O. sempre à vista:** o pano sai antes e o adversário cai no chão com o K.O.! padrão (`f10c2_ko_coberto`, `cap_ko2`). O erro do Naufrágio
  não se repetiu.
- **Nada muda para quem não tem a arte:** foto idêntica, 765 lutas sem plano B iguais, Soberano/Açougueiro/Magno 18 de 18 idênticas.
- **Equilíbrio no lugar:** é uma peça pequena, que só aparece quando travam o seu jeito, como o escopo pediu. Raros ≤ 15%, teto 7,5%.
- FPS sem queda (60 fps no voo, na cobertura e na saída).

## Critérios (resumo)
| # | Critério | Situação |
|---|---|---|
| 1 | Nada muda antes do Visitante | OK |
| 2 | Cartão na fileira 2ª ARTE só com Visitante + `lin_mentor` | OK, com ressalva R1 (cartão diz "O CAPUZ", sem "ENSINA:") |
| 3 | Aviso único, 1 vez, não volta depois de fechar o jogo | OK |
| 4 | Save sujo e save antigo | OK |
| 5 | Escolha em ≤ 30 s, fileira alinhada | OK (1 clique; 3 cartões alinhados) |
| 6 | Prévia "PLANO B: O LENÇOL" / "ELE TRAVA OS DOIS JEITOS" | OK |
| 7 | Sem trava = luta igual | OK |
| 8 | Prévia honesta ±5 | OK com ressalva: pontos do design dentro de 0,3; casos fora da grade 6,1 e 7,4 (Bento), a "maldição do vencedor" já conhecida da 9a (design §8.5). Não é erro do motor |
| 9 | Pontinhos se leem sem zoom | OK (3 pontinhos, E7) |
| 10 | Cobre inteiro em ≤ 0,3 s, qualquer tamanho | OK (0,15 s; P, M e G sem nada de fora). Ressalva R3: o Bento usa o pano M; cobre inteiro, então fica |
| 11 | 1 aviso por vez, ≥ 1,2 s | Corrigido em `9e294334` (B2 BOING! duplo, B3 pano junto com "2º ROUND"); depende do reteste |
| 12 | K.O. à vista | OK |
| 13 | O pano cai em ≥ 90% das lutas com plano B | OK (92–100%) |
| 14 | Pergunta-régua ao dono | Pendente (Produtor pergunta) |
| 15 | Mais fraca que uma principal | OK na média (−9,8 pontos); acima só contra o Bento livre, que é justamente quem enche o pano. Aceito: no jogo ela entra ×0,6 e só como plano B |
| 16 | Critério 9 | OK (melhor em 3 de 6, sempre por ≤ 2 pontos; maior fatia 39%) |
| 17 | Raros ≤ 20% | OK (Visitante 8%, Cornélio 15%; Ringue e chave iguais) |
| 18 | Teto ≤ 10% | OK (7,5%). R1 do CENTRO vazio 10,4% informado, como pedido |
| 19 | Minigames e meta da 7b2 | OK |
| 20 | Amostra aprovada pelo dono | OK |
| 21 | Testes, save de teste, 2º monitor | OK (soak falhou só sob carga; sozinho 7/7) |
| 22 | `ui_audit` 0 problemas, ignore ≤ 15 | Corrigido em `9e294334` (B1 FIM DA LENDA); ignore = 15 |
| 23 | Originalidade | OK |

Decisões E1–E9: todas cumpridas como aprovadas (vale de dia e de noite; mesmo pano; K.O. com o pano fora; Visitante sem trava; D1/D3/D4;
Magno trava; 3 pontinhos; dano −20%; James estuda o pano).

## Ressalvas (não bloqueiam)
- **R1 — cartão "O CAPUZ" sem "ENSINA:".** Desvia do texto do escopo, mas lê bem e até combina com o mistério do vulto. Se couber, UI/UX
  troca para "ENSINA: O CAPUZ" no Polimento; se não couber, fica como está. Não vale abrir rodada só por isso.
- **R3 — Bento no pano M.** Na captura o pano cobre o Bento inteiro, sem pé nem cabeça de fora. Fica. Se o Diretor de Arte quiser o pano G
  nele, é 1 número em `data/` no Polimento.
- **Prévia 6,1–7,4 contra o Bento:** caso conhecido da regra da 9a, fora dos pontos de calibre. Anotar para o Polimento (mais sementes na
  prévia do plano B), sem mexer agora.
- **B3 no Visitante grande:** nas capturas de antes da correção o pano G cobre o Visitante bem, mas é um bloco alto. Lê; só registro para o
  dono comentar se achar pesado.

## O que fica para depois
| Item | Onde |
|---|---|
| R1 "ENSINA: O CAPUZ", R3 pano G no Bento, prévia com mais sementes | Polimento |
| R1 do teto (CENTRO vazio 10,4%) | Polimento (já estava lá) |
| P6/P7 da 10c1 (placa BREJO, vulto grogue) | Polimento / próxima mexida na arena |
| `test_soak_jogo` sensível a carga (R5) | Programador, quando sobrar tempo (não é da 10c2) |
| Torneios secretos medidos com a arte | 10d |

## Como o dono testa (precisa ter vencido o Visitante e ter o nó `lin_mentor`)
1. Comece uma campanha nova e, na escolha da academia, procure a 3ª linha da 2ª ARTE: **GATO PRETO — O CAPUZ**. Escolha.
2. Se você já tinha vencido o Visitante antes desta versão: ao abrir o Esconderijo aparece 1 vez "O CAPUZ APRENDEU UM JEITO". Feche e abra
   o jogo: ele não volta.
3. Lute contra alguém que trava o seu jeito (a prévia mostra **PLANO B: O LENÇOL**). Na luta, olhe os 3 pontinhos ao lado da sua vida: cada
   golpe que você leva acende um.
4. Com os 3 acesos, o pano escuro voa e cobre o adversário por pouco mais de 1 segundo; ele não bate e você bate livre. Se ele cair, o pano sai
   antes e você vê o corpo no chão.
5. Responda à pergunta-régua: **"deu para entender o que o pano faz na 1ª vez que você viu?"**

## Resumo para o Produtor
- 10c2 **aprovada com ressalvas**, condicionada ao reteste do QA confirmar B1–B3.
- O pano lê na hora, cobre P/M/G sem nada de fora e o K.O. fica sempre à vista; quem não tem a arte joga exatamente igual.
- Números dentro das metas (raros ≤ 15%, teto 7,5%, melhor em 3 de 6).
- Ressalvas pequenas (cartão sem "ENSINA:", Bento no pano M, prévia 6–7 pts no Bento) vão para o Polimento; nenhuma impede o teste do dono.
