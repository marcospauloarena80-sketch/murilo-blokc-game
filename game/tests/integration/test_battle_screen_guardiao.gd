extends GutTest
## Ver docs/01-GDD.md §13 e docs/07-DECISOES.md ADR-023/ADR-040 — batalha de
## Guardião reaproveita o BattleScreen (mesmo padrão de test_battle_screen.gd),
## sem captura/fuga; o BattleService leva a equipe inteira do Guardião e o
## substituto entra no fim do turno.
##
## O jogador usa um Snorlax nv60 com Swift (nunca erra) e mais rápido que
## todos os membros das arenas usadas aqui: cada golpe resolve sem sorteio.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")


func _pokemon(especie: String, nivel: int, golpes: Array[String]) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.clear()
	inst.pp.clear()
	for golpe_id: String in golpes:
		inst.ataques_conhecidos.append(golpe_id)
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _tela() -> BattleScreen:
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	return tela


func before_each() -> void:
	GameState.equipe_cubelins = [_pokemon("snorlax", 60, ["swift"])]
	GameState.deposito_cubelins = []
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	GameState.insignias_conquistadas = []


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.insignias_conquistadas = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_abrir_arena_cria_batalha_de_treinador_contra_o_primeiro_membro() -> void:
	var tela := _tela()

	tela._abrir_arena("pedra")

	assert_true(tela.visible)
	assert_true(tela._batalha.de_treinador)
	assert_eq(tela._batalha.equipe_oponente.size(), 2)
	assert_eq(tela._batalha.selvagem.especie_id, "geodude")
	assert_eq(tela._linhas_log[0], "Renato quer batalhar!")


func test_bola_e_fugir_ficam_escondidos_contra_guardiao() -> void:
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela()

	tela._abrir_arena("pedra")

	assert_false(tela._botao_cubo.visible)
	assert_false(tela._botao_fugir.visible)


func test_bola_nao_faz_nada_contra_guardiao_mesmo_chamado_direto() -> void:
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	var tela := _tela()
	tela._abrir_arena("pedra")

	tela._usar_bola_com_sorteio("poke_bola", 0.0)

	assert_eq(GameState.inventario_hotbar.contar("poke_bola"), 1, "bola não deveria ser gasta")
	assert_eq(GameState.equipe_cubelins.size(), 1, "ninguém deveria ser capturado")
	assert_eq(tela._batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)


func test_fugir_nao_faz_nada_contra_guardiao_mesmo_chamado_direto() -> void:
	var tela := _tela()
	tela._abrir_arena("pedra")

	tela._fugir_com_sorteio(0.0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)


func test_vencer_o_primeiro_membro_avanca_pro_proximo_sem_fechar() -> void:
	var tela := _tela()
	tela._abrir_arena("pedra")  # geodude nv8, onix nv10

	var guarda := 0
	while tela._batalha.indice_oponente == 0 and guarda < 20:
		tela._ao_atacar(0)
		guarda += 1

	assert_true(tela.visible, "não deveria fechar sozinho ao vencer só o primeiro membro")
	assert_eq(tela._batalha.indice_oponente, 1)
	assert_eq(tela._batalha.selvagem.especie_id, "onix")
	assert_eq(tela._batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_true(tela._linhas_log.has("O treinador enviou Onix!"))
	assert_false(GameState.tem_insignia("pedra"), "insígnia só depois do último membro")


func test_vencer_o_guardiao_inteiro_concede_a_insignia() -> void:
	var tela := _tela()
	tela._abrir_arena("pedra")

	var guarda := 0
	while not GameState.tem_insignia("pedra") and guarda < 100:
		tela._ao_atacar(0)
		guarda += 1

	assert_true(GameState.tem_insignia("pedra"))
	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)


func test_lider_da_campanha_da_a_insignia_com_o_nome_do_ginasio() -> void:
	## Auditoria QA-014: o log dizia "insígnia do André"; o diálogo e os dados
	## do ginásio, "Insígnia Normal".
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.equipe_cubelins = [_pokemon("snorlax", 60, ["swift"])]
	var tela := _tela()
	tela._abrir_arena("ginasio_normal")

	for i in range(tela._batalha.equipe_oponente.size()):
		tela._batalha.selvagem.vida_atual = 1
		tela._ao_atacar(0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)
	assert_true(GameState.tem_insignia("ginasio_normal"))
	assert_has(tela._linhas_log, "Você conquistou a Insígnia Normal!")
	GameState.reiniciar_para_novo_jogo()


func test_guardiao_antigo_da_a_insignia_com_o_nome_da_arena() -> void:
	## Auditoria QA-029: as arenas antigas diziam "insígnia de Renato"; os
	## ginásios, "Insígnia Normal" (QA-014). Um nome só, o do lugar.
	var tela := _tela()
	tela._abrir_arena("pedra")

	for i in range(tela._batalha.equipe_oponente.size()):
		tela._batalha.selvagem.vida_atual = 1
		tela._ao_atacar(0)

	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)
	assert_true(GameState.tem_insignia("pedra"))
	assert_has(tela._linhas_log, "Você conquistou a Insígnia da Arena de Pedra!")


func _vencer_o_final(tela: BattleScreen) -> void:
	tela._abrir_arena("coracao_dourado")
	# Deixar cada adversário com 1 HP garante 1 golpe por membro, sem depender
	# de vantagem de tipo; o substituto entra no fim de cada turno.
	for i in range(3):
		tela._batalha.selvagem.vida_atual = 1
		tela._ao_atacar(0)
	assert_eq(tela._batalha.resultado, BattleService.Resultado.VITORIA)


func test_vencer_o_coracao_dourado_emite_game_completed_ao_fechar() -> void:
	var tela := _tela()
	tela.salvador = func() -> bool: return true
	_vencer_o_final(tela)
	assert_false(
		GameState.tem_insignia("coracao_dourado"), "o desafio final não é uma insígnia (E0-3)"
	)

	var recebido: Array = [false]
	var callback := func() -> void: recebido[0] = true
	EventBus.game_completed.connect(callback)

	tela._fechar()

	EventBus.game_completed.disconnect(callback)
	assert_true(recebido[0])


func test_derrota_contra_guardiao_manda_pro_refugio_como_selvagem() -> void:
	var equipe := CreatureInstance.new("budew", 1)
	equipe.vida_atual = 1  # qualquer golpe (dano mínimo 1) derruba
	GameState.equipe_cubelins = [equipe]
	var tela := _tela()
	tela._abrir_arena("pedra")  # primeiro membro: geodude nv8 (conhece Tackle)
	tela._batalha.executar_turno({"tipo": "nada"}, {"tipo": "golpe", "golpe": "tackle"})
	assert_eq(tela._batalha.resultado, BattleService.Resultado.DERROTA)

	GameState.vida_atual = 1

	tela._fechar()

	assert_eq(GameState.vida_atual, GameState.vida_maxima)
	assert_false(equipe.esta_desmaiado())


func test_revanche_no_coracao_dourado_nao_repete_game_completed() -> void:
	## Defeito E0-3: cada nova vitória reabria os créditos.
	GameState.treinadores_vencidos = {}
	var tela := _tela()
	tela.salvador = func() -> bool: return true
	var vezes: Array = [0]
	var callback := func() -> void: vezes[0] += 1
	EventBus.game_completed.connect(callback)

	_vencer_o_final(tela)
	tela._fechar()
	_vencer_o_final(tela)
	tela._fechar()

	EventBus.game_completed.disconnect(callback)
	GameState.treinadores_vencidos = {}
	assert_eq(vezes[0], 1)


func test_abrir_arena_marca_a_equipe_do_guardiao_como_vista_no_caderno() -> void:
	## Defeito E0-5: batalhas de arena não passavam por battle_started.
	GameState.especies_vistas = []
	var tela := _tela()

	tela._abrir_arena("pedra")

	assert_true(GameState.especies_vistas.has("geodude"))
	assert_true(GameState.especies_vistas.has("onix"))
	GameState.especies_vistas = []
