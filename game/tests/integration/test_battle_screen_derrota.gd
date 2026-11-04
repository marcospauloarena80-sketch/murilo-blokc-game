extends GutTest
## Auditoria QA-013: derrota numa batalha começada dentro de um prédio de
## ginásio com enfermeira volta para o lado dela, curado; as outras derrotas
## continuam indo pro Refúgio do vilarejo (F9, ADR-022). Mesmo padrão de
## test_battle_screen.gd.

const BattleScreenScene := preload("res://ui/battle_screen/battle_screen.tscn")
const CreatureScene := preload("res://entities/creatures/creature.tscn")
const PlayerScene := preload("res://entities/player/player.tscn")


func before_each() -> void:
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.equipe_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


## Perde a batalha contra um Geodude com o jogador em "pos" e fecha a tela.
func _perder_com_o_jogador_em(pos: Vector3) -> Player:
	var equipe := CreatureInstance.new("budew", 1)
	GameState.equipe_cubelins = [equipe]
	var tela := BattleScreenScene.instantiate() as BattleScreen
	add_child_autofree(tela)
	var gerador := RandomNumberGenerator.new()
	gerador.seed = 7
	tela.gerador = gerador
	var criatura := CreatureScene.instantiate() as Creature
	add_child_autofree(criatura)
	criatura.configurar(CreatureRegistry.get_creature("geodude"))
	tela._abrir(criatura)
	equipe.vida_atual = 1  # qualquer golpe (dano mínimo 1) derruba
	tela._batalha.executar_turno({"tipo": "nada"}, {"tipo": "golpe", "golpe": "tackle"})
	assert_eq(tela._batalha.resultado, BattleService.Resultado.DERROTA)
	var jogador := PlayerScene.instantiate() as Player
	add_child_autofree(jogador)
	jogador.global_position = pos

	tela._fechar()

	assert_false(equipe.esta_desmaiado(), "a derrota cura a equipe")
	return jogador


func _npc(ginasio: GinasioFisico, npc_id: String) -> Npc:
	for npc: Npc in ginasio.npcs():
		if npc.def.npc_id == npc_id:
			return npc
	return null


func test_derrota_dentro_do_ginasio_volta_para_o_lado_da_enfermeira() -> void:
	## Perder no Ginásio Normal (aqui, perto do André) mandava para o Refúgio,
	## a mais de 100 blocos; o prédio tem o Centro Pokémon da Dora.
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var dora := _npc(ginasio, "normal_enfermeira")
	var andre := _npc(ginasio, "normal_andre")

	var jogador := _perder_com_o_jogador_em(andre.global_position + Vector3(1, 0.95, 0))

	var pos := jogador.global_position
	var ate_a_dora := Vector2(pos.x - dora.global_position.x, pos.z - dora.global_position.z)
	assert_lte(ate_a_dora.length(), 1.5, "ao lado da enfermeira")
	assert_almost_eq(pos.y, dora.global_position.y + 0.95, 0.01, "no piso dela")


func test_derrota_no_ginasio_pedra_volta_para_a_enfermeira_dele() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)
	var enfermeira := _npc(ginasio, "rock_enfermeira")
	var lider := _npc(ginasio, "rock_lider")

	var jogador := _perder_com_o_jogador_em(lider.global_position + Vector3(0, 0.95, 1))

	var pos := jogador.global_position
	var ate_ela := Vector2(
		pos.x - enfermeira.global_position.x, pos.z - enfermeira.global_position.z
	)
	assert_lte(ate_ela.length(), 1.5, "ao lado da enfermeira do Pedra")


func test_derrota_fora_dos_ginasios_continua_indo_pro_refugio() -> void:
	var ginasio := GinasioFisico.new()
	add_child_autofree(ginasio)

	var jogador := _perder_com_o_jogador_em(Vector3(1, 50, 1))

	assert_eq(jogador.global_position, GameState.PONTO_REFUGIO)
