# Fase 9c1 (Chegar ao templo): revisão do Diretor

Diretor de Jogo, 2026-12-08. Branch `fase-9c1`, ponta `d46bd57c`. Base: `fase9c-escopo.md`, `fase9c1-design.md` (com as decisões do dono),
`fase9c1-qa.md` (APROVADO, ressalva R1), `ui/painel_loja.gd`, `ui/menu_principal.gd`. O jogo não foi rodado por mim; me apoio nos números e nas capturas do QA.

## Veredito: APROVADO, com 1 ajuste curto antes do PR (R1)
A fase cumpre a visão: o templo chega depois do Bento, o treino dá o salto, a gente da serra vira a maior equipe do jogo e os objetos dizem
"o velho não estava mentindo". O único desvio é a R1, que toca no critério 3 e na sensação da chegada. A correção é pequena e não muda número.

## O que ficou bom
- **Nada muda antes:** `foto.gd` idêntica à main; no simulador, 66 de 66 jogadores iguais até o 1º cinturão mundial. O templo é só ganho.
- **Renda visível:** 1º gerador novo p90 0:27; renda ×18–39 em 15 min; clique 91–299% da renda/s. Clique e passiva crescem juntos.
- **Teto:** 9,3% a 3 e a 4 cliques/s nas 6 combinações; o corte do reforço mundial não foi preciso.
- **Arco 5:** 4 objetos com fala de origem que já existe, hover de 1 linha sem corte. Nada de mestre, animal ou luta (Fase 10 protegida).
- **Dica contra o Bento:** só texto, nenhum número mudou, honesta com o JJ ("o que pesa é o treino"). Fecha a armadilha MT Canela + Boxe da 9b.
- **Save:** só campos opcionais na v13; o QA tentou quebrar (templo sem cinturão, dinheiro NaN, valores lixo, 7ª fora do templo) e nada quebrou.
- **Ciclo do dia** só visual, sem saltos, como o dono pediu.
- **Decisão de última hora do dono, conferida:**
  - Os itens de parede saíram do templo; o **quadro de avisos de madeira em pé** abre o pop-up com recortes, cartazes e cinturões. Combina com o tom
    (a escola levou a parede velha para a serra num quadro só) e deixa a vista limpa, que é a prioridade de arte da 9c1. Capturas sem corte.
  - **Menu principal com a vista do templo** só depois da chegada (`permanent.temple_reached`). Quem não chegou vê o menu de sempre: não estraga a surpresa.
- `run_tests` verde; `ui_audit` 948 estados, 0 problemas, ignore 12 (meta ≤ 15).

## O que desvia da visão
### R1: o gerador novo não aparece na 1ª tela (decisão: CORRIGIR)
- O critério 3 pede multiplicador, aparelhos e **gerador novo** visíveis na 1ª tela do templo. Hoje a aba EQUIPE abre no topo (VIZINHO, COLETES, TIO,
  SPARRING...) e o cartão **SUBIDORES** só aparece rolando.
- Não aceito como está: é a compra nova mais importante do local e sai no 1º minuto. Se o jogador não vê, perde o "chegou coisa nova" da mudança.
- **Correção pedida (UI/UX, só em `ui/painel_loja.gd`):**
  1. No templo, enquanto `temple_climbers` tiver **0 unidades**, ao montar ou abrir a aba EQUIPE, rolar a lista até o cartão SUBIDORES com o
     `_rolar_para(cartao)` que já existe (o cartão vai para o topo da janela; as setas de rolagem mostram que há mais em cima).
  2. Depois da 1ª unidade comprada, volta ao comportamento de sempre (a rolagem do jogador manda).
  3. Não mexer na ordem dos geradores nem em número nenhum.
- **Prova:** a captura `f9c1_templo_chegada` (ou `f9c1_templo_1_unidade` sem unidade) mostra o cartão SUBIDORES inteiro sem rolar; `ui_audit` do
  estado 9c1 com 0 problemas. Não precisa nova rodada completa do QA: basta o QA conferir essa captura e o `run_tests`.

### Itens menores (não bloqueiam)
- **Placeholders** (caixote, mural, foto antiga, recorte do gato = do complexo): aceitos nesta fase. Pedir folhas próprias ao Artista no
  Polimento ou junto da 9c2, nesta ordem: mural e foto (aparecem no quadro de avisos), caixote, recorte do gato (só aparece na Ronda, que não existe no templo).
- **R2** (texto velho `_nota` no manifest): limpar quando os dublês forem trocados.
- Reforço 3 comprável sem o 1 e o 2: é a regra da Comissão; aceito.

## O que fica para a 9c2
- **Região TEMPLO** da árvore (3–4 nós), aberta depois da 1ª mudança; destino do Legado por mais 4–7 campanhas.
- **Começar mais à frente, em degraus** (decisão do dono): academia, depois centro, complexo...; cada degrau mais caro e aberto só depois de a
  linhagem chegar ao local seguinte. O Designer define custo, % que fica, itens e o limite.
- **Vigia 3/s** do Boxe Contragolpista e do JJ Finalização com tudo junto; `teto` final com templo + região TEMPLO + degraus ≤ 10%.
- `permanent.temple_campaign` já está gravado para a 9c2 usar.

## Resumo para o dono
- A 9c1 está **aprovada**: o templo chega depois do Bento, o treino dobra, a gente da serra cresce rápido e os objetos do Osmar estão lá.
- O quadro de avisos de madeira e o menu com a vista do templo (só depois de chegar) entraram como você pediu.
- Falta 1 ajuste pequeno antes de juntar na main: ao chegar ao templo, a aba EQUIPE tem de abrir já mostrando o gerador novo (hoje precisa rolar).
- Alguns objetos ainda usam a arte do complexo provisoriamente; trocamos no polimento.
- Próximo passo: 9c2, com a região TEMPLO da árvore e o começo da campanha em degraus (academia, centro, complexo).
