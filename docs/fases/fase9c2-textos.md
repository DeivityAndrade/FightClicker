# 9c2 Região TEMPLO e começar mais à frente: textos (Roteirista)

Base: `fase9c2-design.md`, `fase9c1-textos.md`. Só texto: nenhum número mudou. Limites: nome até 18 letras, descrição até 45 (a maior que já existe é "Quem tem endereço marca a luta quando quer.", 43).

## 1. Ideia
- **Degraus (CENTRO e ELITE):** a graça é a campanha nova que já nasce "em casa". Os dois remetem ao que o jogador já viu: a garagem vira saudade e a foto torta do centro (fala `cl_primeiro_centro`) já está pendurada.
- **TEMPLO:** só objetos e gente que já existem no templo (900 degraus da placa, Dona Neusa que espera, joelho). Nada de mestre. Corrigido: o rascunho dizia "mil degraus", agora "novecentos", igual à placa.
- Tirei o "Seu Zé" do rascunho: personagem que não existe no jogo.

## 2. Nós (texto já gravado em `data/temple.json`)
| id | Nome | Descrição | effect_text |
|---|---|---|---|
| `ctr_start_gym` | Chave da academia (17) | Já acorda na academia. Garagem é saudade. (41) | A CAMPANHA COMEÇA NA ACADEMIA |
| `elt_start_center` | Crachá do centro (16) | O armário já tem seu nome. A foto, torta. (42) | A CAMPANHA COMEÇA NO CENTRO |
| `tpl_gate` | Portão destrancado (18) | A Dona Neusa abriu. E esperou você. (35) | +{pct}% TREINO/S DA EQUIPE |
| `tpl_steps` | Degrau por degrau (17) | Novecentos degraus. A mão aprende junto. (40) | +{pct}% TREINO POR CLIQUE |
| `tpl_bell` | Sino velho (10) | Toca uma vez por dia. Ninguém fica na cama. (43) | TREINO FORA DA GARAGEM +{pct}% |

Os `effect_text` não mudaram (já cabiam).

## 3. Chaves novas em `data/ui_texts.json`
| Chave | Texto |
|---|---|
| `map_region_temple` | TEMPLO |
| `start_ahead_card_gym` | COMEÇA NA ACADEMIA |
| `start_ahead_card_center` | COMEÇA NO CENTRO |

O cartão de início usa `start_ahead_card_<local>`.

## 4. Falas de começo de campanha (`data/dialogos.json`, puláveis, 1 balão, `repeat: once`)
| id | gatilho | Texto | Letras |
|---|---|---|---|
| `cl_comeco_academia` | `start_ahead_first_gym` | a garagem tá de férias.\nvem, a academia abre cedo. | 23 / 26 |
| `cl_comeco_centro` | `start_ahead_first_center` | armário com seu nome.\nfoto torta já pendurada. | 21 / 24 |

Falante: Osmar (`coach`). Condição: `location` igual ao local. **Para o Programador:** o gatilho é disparado uma vez na 1ª campanha que nasce naquele local (grupo opcional do design §1.2); se preferir outro nome de gatilho, é só ajustar. Não repete a cena da 1ª chegada, e as falas de "volta" já existentes não mudam.
