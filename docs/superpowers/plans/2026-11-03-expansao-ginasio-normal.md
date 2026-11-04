# Expansão monumental do Ginásio Normal — plano

Goal: trocar o prédio 44×31 (pé-direito 9) por um complexo de 119×182 com Hall, Recepção, Centro Pokémon, Loja, corredor, Percurso de Desafios, Vestiário e área do Portal, sem construir a arena nova.

## Fatos que mandam no projeto (auditoria)

- O mundo é finito: 8×8 chunks de 16 (128×128) e 64 de altura. O ginásio atual (origem 24,85; 81×43) já encosta na borda sul (z 127).
- O piso do vilarejo (`nivel`) varia de 22 a 38 com a semente. Com o prédio 2 acima (embasamento), sobram 25 blocos de altura (`ALTURA_MAXIMA`).
- O terreno tem amplitude de ±8 em qualquer bioma. Além do raio 65 do centro (64,64), o bioma é Picos Gelados (só a superfície muda).
- Todos os chunks carregam no início e nenhum descarrega: 136 chunks custam 2,1 vezes o tempo de fundo e a memória de hoje.
- Delta salvo dentro do retângulo do ginásio, do piso para cima, é descartado ao carregar (`chunk_manager.gd:275`).

## Decisões

1. O mundo cresce só no eixo z: `WORLD_CHUNKS_Z` passa de 8 para 17 (z 0..271). As coordenadas antigas e os saves continuam iguais. O centro padrão do `ChunkManager` passa a ser `WorldGenerator.CENTRO_MUNDO`.
2. A largura (eixo x) fica em 128. O complexo tem 119 de largura (x 5..123), centrado no eixo do vilarejo (x 64), com a fachada de frente para ele, como hoje.
3. Fica fixada uma altura por ambiente (ar livre acima do piso do prédio):

   | Ambiente | Altura |
   |---|---|
   | Hall | 20 |
   | Recepção | 16 |
   | Percurso | 18 |
   | Área do Portal | 18 |
   | Centro e Loja | 13 |
   | Vestiário | 13 |
   | Corredor | 12 |

   O hall chega no topo absoluto de 25 (2 do embasamento + 20 + forro e telha).
4. Os 4 treinadores e os portões se redistribuem pela nova rota:
   - Theo, no corredor, abre o Percurso.
   - Marina, no meio do Percurso, abre a 2ª metade.
   - Rafael, no alto do Percurso, abre a passarela para o Vestiário.
   - Helena, no Vestiário, abre o Portal.

   Ids, falas, equipes e baús continuam os mesmos.
5. A arena nova não entra, e a arena antiga sai (a missão manda construir só o Portal e a área de acesso). O André fica provisoriamente na área do Portal, na frente da grade fechada, para a campanha continuar terminável; o baú da arena vai junto. A área atrás do Portal ("reserva") fica com piso pronto para a arena da próxima missão.
6. Terreno: margem de 8 colunas com rampa até o `nivel` nos lados e no fundo do ginásio, para não abrir penhasco. A frente fica como está.

## Planta (coordenadas relativas, x 0..118, z 0..181; volumes incluem as paredes)

| Ambiente | Volume x | Volume z | Interior | Altura |
|---|---|---|---|---|
| Praça e escadaria | 0..118 | 0..9 | — | ao ar livre |
| Pátios-jardim | 2..33 e 85..116 | 10..50 | — | ao ar livre, sobre o embasamento |
| Hall | 34..84 | 10..51 | 49×40 | 20 |
| Recepção | 37..81 | 51..86 | 43×34 | 16 |
| Loja (à direita de quem entra) | 2..37 | 51..86 | 34×34 | 13 |
| Centro Pokémon (à esquerda) | 81..116 | 51..86 | 34×34 | 13 |
| Corredor principal | 2..116 | 86..96 | 113×9 | 12 |
| Percurso | 2..67 | 96..147 | 64×50 | 18 |
| Vestiário | 67..116 | 96..127 | 48×30 | 13 |
| Área do Portal | 76..106 | 127..152 | 29×24 | 18 |
| Reserva da arena (próxima missão) | 2..116 | 128..179 | — | ao ar livre, só piso |

Quem entra olha para +z, então a direita é −x: a Loja fica a oeste e o Centro a leste.

Rota dos portões: corredor (Theo, portão x 6..10 na parede z 96) → Percurso 1ª etapa (Marina na ilha, h 6) → portão da 2ª etapa (x 34, z 101..104, na divisória de vidro) → 2ª etapa (Rafael no alto, h 8) → portão do vestiário (x 67, z 112..115) → vestiário (Helena) → portão do Portal (x 88..94, z 127, altura 5) → área do Portal (André).

## Tarefas

1. Mundo: `WORLD_CHUNKS_Z` = 17, `_chunk_central` usa `CENTRO_MUNDO`, e os testes que fixam 128 passam a ler o tamanho do mundo.
2. Terreno: margem em rampa (`margem_terreno` no JSON) em `_aplicar_ginasios`.
3. `PlantaGinasio.portoes`: altura opcional por portão (o portão do Portal é uma grade alta).
4. Gerador: `_volume` (casca de cada ambiente com janelas, pilastras, forro de vigas, claraboias e telhado com beiral só nas faces de fora). Ambientes em `SalasNormal`.
5. Blocos novos de mobiliário (armário vermelho, espelho, pia, toalha, prateleira de bolas), com atlas.
6. JSON novo do Ginásio Normal (ambientes, NPCs, baús, portões, placas e sinalização).
7. Testes: dimensões mínimas, alturas, Centro à esquerda e Loja à direita, rota alcançável na ordem dos portões, teto, NPCs, portal, reserva da arena, mundo e proteção.
8. Validação: suíte completa, build Web, agent-browser em desktop e celular (em pé e deitado), dia e noite, fps, ADR-053, relatório e commit local.
