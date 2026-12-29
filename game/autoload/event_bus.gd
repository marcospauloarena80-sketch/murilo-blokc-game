extends Node
## Catálogo central de sinais do jogo. Não guarda estado — só declara e emite.
## Regra: um sinal só entra aqui quando ≥2 sistemas precisam dele.
## Ver docs/02-ARQUITETURA.md §4.11.

signal block_broken(pos: Vector3i, block_id: int)
signal block_placed(pos: Vector3i, block_id: int)
## Bloco que emite luz surgiu por geração ou por save carregado — não é ação do
## jogador, então não toca som, não dropa item e não conta pra missão (ADR-026).
signal light_block_loaded(pos: Vector3i, block_id: int)
signal item_collected(item_id: String, amount: int)
signal chest_requested(chave: String)
signal recipe_crafted(recipe_id: String)
signal player_died
## Jogador tocou o chão depois de cair mais de 1,5 bloco (Ciclo 5): pos é a
## posição dos pés; só cosmético (poeira), o dano de queda fica no Player.
signal player_landed(pos: Vector3, altura_queda: float)
## Jogador deitou numa cama à noite (Ciclo 6): o main.gd amanhece o dia, cura
## e faz o fade preto.
signal player_slept
## Texto curto pro toast do HUD, vindo de quem não enxerga o HUD (Player,
## main.gd). O HUD liga este sinal ao _mostrar_aviso.
signal aviso(texto: String)
signal day_started
signal night_started
signal battle_started(criatura: Creature)
signal battle_ended
## Equipe de Cubelins mudou (adicionar, trocar, soltar): o Companheiro do mundo
## se refaz com o primeiro da equipe (Ciclo 9, 9C).
signal team_changed
signal creature_captured(species_id: String)
signal pacote_modelos_carregado(geracao: int)
## Evolução pela regra das 10 batalhas selvagens ou por poção (ADR-060).
signal pokemon_evoluiu(instancia: RefCounted, de: String, para: String)
## Pokémon pode evoluir por nível/amizade: o aviso pergunta ao jogador (Evoluir /
## Ainda não); a evolução nunca é automática.
signal evolucao_oferecida(instancia: RefCounted, destino: String)
signal creature_defeated(species_id: String)
signal quest_completed(quest_id: String)
## Treinador de mundo (Ciclo 9, 9E) vencido; arena_id é o da ArenaDef sem insígnia.
signal treinador_vencido(arena_id: String)
## Insígnia nova no GameState (10.7): dispara a animação de conquista.
signal insignia_conquistada(arena_id: String)
signal dialogue_started(npc: Npc)
## Diálogo fechado (ADR-059): o NPC volta à expressão de repouso.
signal dialogue_ended
signal laboratorio_requested
signal caderno_requested
## Comerciante abriu a loja (diálogo -> LojaScreen, ADR-043); o título vem do
## NPC (ADR-054: o Bento abre a "Loja do Ginásio"; "" = Loja do Comerciante).
signal loja_requested(nome_da_loja: String)
signal arena_challenge_started(arena_id: String)
signal game_completed
signal game_saved
