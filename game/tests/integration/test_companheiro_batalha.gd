extends GutTest
## Consolidação 2, B-006: um só Pokémon visível. O companheiro que segue o
## jogador (Companheiro, systems/companheiro.gd) some durante a batalha
## selvagem, de treinador, de líder e de lendário, e volta no fim (vitória,
## fuga, captura e derrota). Refazer o companheiro no meio da batalha
## (team_changed) não o reexibe. Entrada: o corpo da arena nasce onde o
## companheiro estava e vai ao posto. BattleScreen e Companheiro de verdade.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")
const ARENA_TREINADOR: String = "treinador_tico"
const ARENA_LIDER: String = "ginasio_normal"

var _comp: Companheiro
var _tela: BattleScreen


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	var snorlax := CreatureInstance.new("snorlax", 60)
	snorlax.golpe_rapido = "tackle"
	GameState.equipe_cubelins = [snorlax]
	_comp = Companheiro.new()
	_comp.name = "Companheiro"
	add_child_autofree(_comp)
	_comp.criatura.global_position = Vector3(3.0, 0.0, 2.0)
	_tela = BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(_tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	_tela.gerador = gerador


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _selvagem(especie: String = "budew") -> Creature:
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature(especie))
	return criatura


func _visivel() -> bool:
	return is_instance_valid(_comp.criatura) and _comp.criatura.visible


func _vencer() -> void:
	var guarda := 0
	while _tela._batalha.resultado == BattleService.Resultado.EM_ANDAMENTO and guarda < 40:
		_tela._batalha.selvagem.vida_atual = 1
		var jogador := _tela._batalha.jogador_ativo()
		jogador.vida_atual = jogador.vida_maxima_efetiva()
		_tela._ao_atacar(0)
		guarda += 1
	assert_eq(_tela._batalha.resultado, BattleService.Resultado.VITORIA)


func _fechar_ate_o_fim() -> void:
	if _tela._tela_recompensa != null:
		_tela._ao_continuar_recompensa()
	if _tela._aberto:
		_tela._fechar()
	assert_false(_tela._aberto, "batalha encerrada")


func test_selvagem_some_e_volta_na_vitoria() -> void:
	assert_true(_visivel())
	EventBus.battle_started.emit(_selvagem())
	assert_false(_visivel(), "escondido durante a batalha selvagem")
	assert_true(_comp.oculto_em_batalha)
	_vencer()
	_fechar_ate_o_fim()
	assert_true(_visivel(), "volta depois da vitória")


func test_selvagem_volta_na_fuga() -> void:
	EventBus.battle_started.emit(_selvagem())
	assert_false(_visivel())
	_tela._fugir_com_sorteio(0.0)
	assert_eq(_tela._batalha.resultado, BattleService.Resultado.FUGIU)
	_fechar_ate_o_fim()
	assert_true(_visivel())


func test_selvagem_volta_na_captura_e_novo_companheiro_nao_aparece_antes() -> void:
	GameState.inventario_hotbar.adicionar("poke_bola", 1)
	EventBus.battle_started.emit(_selvagem())
	_tela._usar_bola_com_sorteio("poke_bola", 0.0)
	assert_eq(_tela._batalha.resultado, BattleService.Resultado.CAPTUROU)
	## A captura muda a equipe (team_changed): o companheiro refeito fica oculto.
	EventBus.team_changed.emit()
	assert_false(_visivel(), "atualizar() não reexibe durante a batalha")
	_fechar_ate_o_fim()
	assert_true(_visivel())


func test_selvagem_volta_na_derrota() -> void:
	EventBus.battle_started.emit(_selvagem("geodude"))
	var jogador := _tela._batalha.jogador_ativo()
	jogador.vida_atual = 1
	_tela._batalha.executar_turno({"tipo": "nada"}, {"tipo": "golpe", "golpe": "tackle"})
	assert_eq(_tela._batalha.resultado, BattleService.Resultado.DERROTA)
	assert_false(_visivel())
	_fechar_ate_o_fim()
	assert_true(_visivel())


func test_treinador_lider_e_lendario() -> void:
	var especie := String(Lendarios.do_mundo("normal", Campanha.FACIL)[0]["especie"])
	GameState.campanha.ginasios_vencidos.append("normal")
	for arena_id: String in [ARENA_TREINADOR, ARENA_LIDER, Lendarios.id_da_arena(especie)]:
		EventBus.arena_challenge_started.emit(arena_id)
		assert_true(_tela._aberto, arena_id)
		assert_false(_visivel(), arena_id + ": escondido")
		if _tela._intro_ativa:
			_tela._ao_concluir_intro()
		_vencer()
		_fechar_ate_o_fim()
		assert_true(_visivel(), arena_id + ": volta no fim")


func test_entrada_nasce_no_companheiro_e_vai_ao_posto() -> void:
	_tela._arena_3d.animacoes_ligadas = true
	var origem := _comp.criatura.global_position
	EventBus.battle_started.emit(_selvagem())
	var corpo := _tela._arena_3d.corpo_do_lado(Arena3D.Lado.JOGADOR)
	assert_almost_eq(corpo.global_position.x, origem.x, 0.05, "nasce onde o companheiro estava")
	assert_almost_eq(corpo.global_position.z, origem.z, 0.05)
	await wait_seconds(Arena3D.DURACAO_ENTRADA_S + 0.3)
	var posto := _tela._arena_3d.to_global(_tela._arena_3d._posicao_base(Arena3D.Lado.JOGADOR))
	assert_almost_eq(corpo.global_position.distance_to(posto), 0.0, 0.05, "chegou ao posto")


func test_sem_companheiro_na_equipe_nada_quebra() -> void:
	GameState.equipe_cubelins.clear()
	EventBus.team_changed.emit()
	await wait_frames(2)
	GameState.equipe_cubelins = [CreatureInstance.new("pikachu", 20)]
	EventBus.battle_started.emit(_selvagem())
	assert_true(_tela._aberto)
