# Fase 10f1 (Dojo no fim da realidade): revisão do Diretor

Diretor de Jogo, 2026-12-16. Worktree `fase-10f`, commit `ea4747f4` (correções B1–B7 e R1 do QA; `run_tests` verde depois delas).
Li: `fase10f-escopo.md`, `fase10f1-design.md`, `fase10f1-textos.md`, `fase10f1-qa.md`; capturas do `ui_audit` (`f10f1_*`), a prévia
`docs/arte/mockups/fase10f_dojo_icones.png`, a amostra aprovada `fase10f_dojo_rasgo_critico.png`, o sprite `dojo_sign.png` e a captura real do hover do QA.

## Veredito
**APROVADO.** A 10f1 entrega o que o escopo pediu: o jogador muda, mora no dojo, tem o que comprar, o crítico mexe no cenário, o Osmar fecha
o Arco 5 e o sinal diz "tem alguém aqui" sem dizer quem. Os bugs do QA foram corrigidos. O que sobra é acabamento e vai para a 10f2 ou a 13
(lista no fim). Pode seguir para a 10f2 sem esperar o dono (regra "testar no fim").

## O que ficou bom
- **A sensação de chegada funciona.** A sala de madeira de pé na página em branco, com as bordas em esboço, lê na hora como "fim da realidade"
  e é diferente de tudo antes. "O CHÃO É PAPEL. PISE LEVE." é o tom certo: calmo, com humor só no detalhe.
- **Fundo parado.** O único movimento do cenário é o rasgo do crítico. A lição do Naufrágio foi respeitada.
- **O COMPASSO** é absurdo e original, fora da lista proibida, e as rodas a lápis no chão mostram o crescimento. O cartão aparece com NOVO no
  topo da aba EQUIPE, sem rolar.
- **A volta da vitória dá motivo para ficar e tem fim.** Ganho que cai pela metade a cada 5 min, teto de 75%, aviso aos 10 min com o
  "SEM PRESSA". Não é fazenda nem sala morta. O relógio não conta o jogo fechado e agora para durante as falas (B2) e não pula com o computador
  travado (R1, `dt` de até 1 s).
- **Nada muda antes do dono:** `foto.gd` igual à main, MUDAR travado do índice 0 ao 21, o save do dono abre sem nada novo.
- **O Osmar** fecha o Arco 5 sem despedida e sem falar de quem treina ali. Três balões em 12,6 s, pulável.

## Conferência do sinal (critério 8, que cabe ao Diretor)
- **Arte** (`dojo_sign`: esteirinha de palha com os pés marcados + poste com a amarração gasta e a lasca nova): conferida contra o que é do
  1º lutador (luva velha, faixas de mão com a etiqueta JB, luva na boca, os dois toques, cores da escola). **Nada bate.** A amarração do poste é
  corda e palha, sem etiqueta e sem as cores da escola, e não é faixa de mão. **Aprovado.** Pedido para a arte final da 13: a amarração não pode
  ganhar cor de faixa (branco ou bege de esparadrapo) nem uma etiqueta.
- **Texto:** "ALGUÉM TREINA AQUI. A LASCA É RECENTE." Sem nome, sem gênero e sem pista. Agora cabe em 1 linha (B1). Troca o "CHEGA SEMPRE
  ANTES" do rascunho por uma imagem concreta, e a sensação "tem alguém aqui antes de mim" continua. **Aprovado.**
- Sem clique, sem marco, igual em toda campanha. Não vira investigação.

## Os pontos que o Produtor pediu para julgar
### Rasgo (`dojo_tear`): levar ao dono agora ou no Polimento?
**Recomendo deixar para o Polimento (13). Não levar agora.**
- Na tela, o rasgo é **o mesmo desenho da amostra que o dono aprovou** (`fase10f_dojo_rasgo_critico.png`, que já se chamava "RACHADURA DO
  CRÍTICO"). O jogo não se afastou do que ele aprovou. Quem lê o rasgo como "raio ou rachadura" é a arte aprovada, não a execução.
- O escopo pede "**soco que racha o cenário**" e "o vazio trinca". Uma rachadura cumpre a visão. A leitura de "papel rasgado" foi um
  refinamento do design, não uma exigência.
- Regra do dono: arte aprovada não muda sem ele pedir. Ele também só testa com o jogo pronto. Levar agora um "antes e depois" de um efeito de
  0,8 s gasta uma aprovação com algo que não está quebrado.
- **Para a 13:** o Diretor de Arte prepara o antes e depois da `tear_frame()` (curva com fiapos, aba levantada, vão escuro, começo na borda) e
  entra no pacote de pedidos de arte do Polimento, junto com o som de papel (já previsto para a 13). Se o dono escolher o novo, troca só essa
  função.
- **Pode ir já na 10f2 (não é arte aprovada, é posição):** tirar dos 6 pontos do rasgo os que ficam colados no "R" azul da parede (pontos 1, 3
  e 6, nota B8 do QA). Hoje o raio passa em cima do símbolo da escola e briga com ele.

### Falta da parede de itens (mural) no dojo
**Aceito como decisão de design. Não é bug.**
- A "página em branco" com o sinal como único objeto é a ideia do lugar. Um quadro cheio de recortes ali dividiria o olho com o sinal, e o
  sinal tem de ser o único objeto que conta uma história.
- O MURAL continua acessível na tela de fim (o botão MURAL está lá). A estadia no dojo dura cerca de 10 min. Ninguém perde nada.
- **Avisar o dono** na apresentação: "no dojo não tem mural na parede; ele aparece na tela de passar o posto". Se ele quiser, entra na 13.

### Balanço provado só pelo simulador
**Aceito para a 10f1**, com uma prova barata na 10f2.
- Os números (1º COMPASSO p90 0:23, tempo morto p90 1:02, clique de 91% a 300% da renda/s) vêm do mesmo robô que mediu todas as fases. Os
  preços e a produção do jogo batem com os casos exatos, ponto a ponto.
- Ponto fraco: os estados do verificador são montados à mão (renda de 14 bilhões/s, +43/clique) e **não servem de prova**. Nas capturas, o clique
  parece nada perto da renda. É só a montagem, mas ninguém viu ainda o número real dentro do jogo.
- **Pedido para a 10f2 (QA/Programador):** 1 teste headless que leva uma campanha real (save de teste) até a chegada ao dojo e mede, no motor
  do jogo, a renda/s na chegada, o tempo até o 1º COMPASSO a essa renda e o clique ÷ renda. Tolerância: dentro de 2× do simulador. É a mesma
  medição que a 10f2 já faz para o `teto` final.

## Desvios da visão e ajustes
Nenhum desvio grave. Ajustes pequenos:
| # | O quê | Para onde |
|---|---|---|
| A1 | **Botão LUTAR! apagado é o maior botão da tela no dojo**, onde não existe luta. A amostra aprovada mostrava PASSAR O POSTO naquele lugar, e o que o aviso dos 10 min pede é exatamente passar o posto (hoje ele "respira" no ícone pequeno do canto). No dojo, trocar o LUTAR! apagado por PASSAR O POSTO, que é a ação do lugar ("luta clara": botão morto confunde) | **10f2** (UI/UX, com `alinhamento-ui`) |
| A2 | Pontos do rasgo colados no "R" da parede (B8a) | **10f2** (só o manifest) |
| A3 | Linha "VOLTA DA VITÓRIA" ainda a ~6 px da linha de HONRA na tela de fim | **10f2**, se a UI/UX mexer na tela de fim; senão 13 |
| A4 | Teste real do balanço (acima) | **10f2** |
| A5 | `ui_move_card_dojo` feito, mas **nenhuma tela lê o `move_card`** (nem a do templo). Arte pronta sem uso. Ligar os cartões de mudança de todos os locais de uma vez | **13** (acabamento visual; não vale abrir agora para um local só) |
| A6 | Rasgo novo (antes e depois ao dono) + som de papel | **13** |
| A7 | COMPASSO disputa espaço com a TV e os funcionários (B8b). Lê bem, mas está apertado | **13** (arte final; não mexe na amostra aprovada) |
| A8 | Mural no dojo, se o dono pedir | **13** |

Nada disso impede jogar ou muda a visão. A1 é o único ajuste que pede atenção: é a primeira coisa que o jogador vê no lugar onde a pergunta é
"fico ou passo o posto?".

## Para a 10f2 (lembretes de escopo)
- A1, A2, A4 acima, além do que o escopo já prevê (3–4 nós da região DOJO, medição F5, `teto` com 24 jogadores ≤ 10%).
- **O dojo já rende cerca de 15% mais Legado por campanha** (design §7.2). A região DOJO tem de ser cobrada sabendo disso, para durar de 4 a 7
  campanhas.
- Não adiantar nada da Fase 11: a região DOJO não pode ter nó com nome, ícone ou efeito que aponte para quem treina na esteirinha.

## Resumo para o Produtor
- **10f1 aprovada.** O dojo na página em branco ficou bonito e diferente de tudo. A volta da vitória dá motivo para ficar cerca de 10 min sem
  virar fazenda. O sinal ("ALGUÉM TREINA AQUI. A LASCA É RECENTE.") passou na conferência contra o 1º lutador, no texto e na arte.
- **Rasgo:** não levar ao dono agora. O jogo mostra exatamente a amostra que ele aprovou, e "racha o cenário" é o que o escopo pede. O antes e
  depois do Diretor de Arte vai para o Polimento (13). Na 10f2 só tiramos os pontos que ficam em cima do "R".
- **Sem mural no dojo:** é decisão de design. Avisar o dono que o mural fica na tela de passar o posto.
- **Para a 10f2:** trocar o LUTAR! apagado do dojo por PASSAR O POSTO e fazer 1 teste do balanço no motor do jogo, além da região DOJO e do `teto`.
