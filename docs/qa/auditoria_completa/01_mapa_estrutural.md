# Nível 1: mapa estrutural (o que existe no código e nos dados)

Levantamento feito em 03/nov/2026 lendo código e dados, sem jogar. Serve só para classificar cada item pedido na auditoria como implementado, parcial ou não implementado. O que funciona de verdade está na matriz de testes (`02_matriz_cobertura.md`). Caminhos relativos a `game/`.

## Menu e primeiro acesso

| Item | Situação | Onde |
|---|---|---|
| Botões | Novo Jogo, Continuar, Modo Criativo, Opções; engrenagem (abre Opções) e "?" (Ajuda) | `scenes/menu.tscn:127-140`, `scenes/menu.gd:22-25,80-85` |
| Continuar | desativado sem save da Aventura | `menu.gd:79` |
| Substituir save | confirmação; o save anterior vai para `legado/aventura_anterior.json` | `menu.gd:343-350`, `autoload/save_manager.gd:56-59` |
| Dificuldade | Fácil sempre; Médio exige Fácil concluído (18 ginásios); Difícil exige Médio | `ui/tela_dificuldade/tela_dificuldade.gd:32-35,115-127`, `core/campanha/desbloqueio_dificuldade.gd:11-15,56-60` |
| Criador | 4 paletas (pele, cabelo, camisa, calça) e Jogar; não aparece ao Continuar | `ui/character_creator/character_creator.gd:14-27` |

## Save

- Aventura: `user://saves/slot1.json` e `slot1.bak.json`.
- Criativo: `criativo.json` e `criativo.bak.json`.
- Cópias antigas: `user://saves/legado/`.
- Desbloqueio de dificuldade: `user://saves/dificuldades.json`.
- Schema 2, com migração v1→v2 (`core/save/migracao_save.gd`) e validador (`core/save/validador_save.gd`).
- Autosave a cada 60 s; também salvam a pausa, a loja e o fim de batalha.

## Controles

**Teclado:**

| Ação | Tecla |
|---|---|
| Mover | W A S D |
| Pular | Espaço |
| Correr | Shift |
| Agachar | Ctrl |
| Pausa | Esc |
| Comer | R |
| Quebrar | Q ou botão esquerdo |
| Colocar | C ou botão direito |
| Interagir | E |
| Mapa | M |
| Caderno | J |
| Ginásios | G |
| Voar (só Criativo) | F |
| Mochila | I |
| Hotbar | 1 a 8 |

**Toque:**
- Joystick flutuante, fixo ou setas.
- Corrida: dois empurrões para a frente.
- Voo: dois toques em Pular, só no Criativo.
- Menu radial: Equipe, Caderno, Mochila, Ginásios, Mapa, Controles, Voar/Turbo.
- Câmera: segurar quebra; toque curto usa ou coloca.

**Perda de foco:** só o toque solta as próprias ações (`ui/touch_controls/touch_controls.gd:588-594`). Não há tratamento para teclado físico.

## Blocos

- 60 definições em `data/blocks/`.
- Tier mínimo e ferramenta ideal por bloco (`core/inventory/ferramentas.gd`).
- Proteção: paredes do prédio do ginásio, só na Aventura (`systems/chunk_manager.gd:197-202`).
- Colocar exige ar ou água, nunca dentro do corpo.

## Inventário

| Item | Valor |
|---|---|
| Hotbar / mochila / baú | 8 / 24 / 24 |
| Pilhas | 64, 16, 8 ou 1 |
| Itens | 62 |
| Equipe | máximo 6 |
| Depósito | sem limite |
| Caixas | 8, com favoritos, busca, filtros e ordenação (Laboratório) |

- A mochila não tem busca nem filtro, só "Organizar por categoria".

## Pokémon

- 214 espécies (86 selvagens, 121 com tipo duplo) e 18 tipos.
- Evoluções por método: nível 91, pedra/item 14, troca 11, amizade 5, especial 4 (tratada como nível).
- Captura pela fórmula da Geração V; bolas poke, grande, ultra e mestra.
- Caderno (Pokédex): vistas, capturadas, evoluídas, raras e filtro por tipo; busca; ficha; marcos de recompensa.

## Batalha

**Existe:**
- 309 golpes com precisão, prioridade e PP; até 4 por Pokémon.
- STAB, crítico e imunidades.
- 6 status e confusão; estágios de atributo.
- Clima de 5 turnos; proteção; troca; Struggle.
- Fuga, proibida contra treinador.
- Item em batalha: só `pocao_cura`.

**Não existe:** habilidades e terreno.

**IA** (`core/battle/ia_batalha.gd`):
- Fácil: golpe sorteado.
- Média: maior dano esperado, com 25% de sorteio.
- Difícil: finaliza quando pode, pesa tipo e HP, troca em desvantagem.
- A IA nunca usa item.

## Ginásios

- 18 tipos em `data/campanha/ginasios.json`.
- 10 líderes têm nome; 8 têm `"lider": ""`.
- O Normal é sempre o primeiro; a ordem dos outros sai da semente.
- Prédio físico só para o Normal e o Pedra. Os outros 16 são desafiados pela tela G (sem prédio).

**Ginásio Normal, intermediários no Fácil:**

| Treinador | Equipe | Prêmio |
|---|---|---|
| Theo | sentret 3, hoothoot 4 | 100 moedas e 3 Poké Bolas |
| Marina | meowth 5, eevee 6, furret 7 | 200 e 2 poções |
| Rafael | porygon 8, lickitung 9, tauros 10 | 300 e 1 poção maior |
| Helena | porygon2 10, kangaskhan 11, snorlax 12 | 400 |

- Médio soma +4 e Difícil +9 aos intermediários.
- André: sentret, eevee, porygon2, ursaring, kangaskhan, snorlax.
  - Fácil: níveis 5, 7, 10, 12, 14, 16.
  - Médio: 10 a 25.
  - Difícil: 15 a 38.
- Ordem obrigatória dos intermediários; líder só depois dos quatro.
- Prêmio do líder:
  - Insígnia.
  - Moedas: 500, 1000 ou 2000 × (1 + 0,25 × posição).
  - Troféu: Amuleto do Treinador, Medalhão da Maestria ou Cristal do Mestre, conforme a dificuldade.
- Prêmio cheio uma vez (`recompensas_recebidas`); revanche paga 10% uma vez por dia de jogo.

## Missões

São 13:
- 8 da cadeia principal: 01 a 08, incluindo 06_primeira_captura e 05_tutorial_de_combate.
- 07_primeiro_treinador (Tico).
- 4 repetíveis: r1 a r4.

Prêmios de 20 a 60 moedas, pagos só na primeira conclusão e nunca no Criativo.

## Economia

- Saldo inicial de 0 moedas.
- 23 produtos em `data/loja/catalogo.json`, com preço, insígnias exigidas e limite.
- A loja recusa a compra:
  - no Criativo;
  - sem as insígnias exigidas;
  - quando o item único já foi comprado;
  - sem saldo;
  - sem espaço. O espaço é simulado antes do débito.
- Prêmio com bolsa cheia cai no chão.

## Modos

- Criativo: todos os blocos, voo, sem fome nem dano, quebra instantânea, sem proteção.
- O Criativo tem save próprio e só lê a campanha.
- Bloqueios no Criativo: prêmios, loja, baús, moedas de missão e marcos da Pokédex.

## Sonda de teste (build de depuração Web)

**Só observam:** muriloEstado, muriloBloco, muriloProcurar, muriloEspecies, muriloMedir, muriloAudio.

**Mexem só na câmera:** muriloMirar, muriloGirar, muriloCamera.

**Alteram o jogo:**
- muriloTeleportar, muriloDar, muriloDarCubelin, muriloMatar.
- muriloHora, muriloSpawnar, muriloLimparCriaturas, muriloAcelerarCrescimento.
- muriloClicar.
- muriloConcluirCampanha.

Na auditoria, os ganchos que alteram o jogo só entram em cenários marcados como **ACELERADO**, e nunca para declarar vitória, prêmio ou conclusão.

## Testes

- GUT: 87 arquivos unitários e 84 de integração.
- Não havia Playwright no repositório; o kit `tools/kit_navegador.js` é de console.
