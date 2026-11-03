extends GutTest
## ADR-033: cobertura determinística de "desmaiado não age, não ganha XP e não
## reaparece vivo por level-up", sem hook de depuração no jogo ou na sonda.
## Desde o ADR-040 subir de nível nunca cura: nem o caminho direto revive.


func _batalha_com_ativo_desmaiado() -> BattleService:
	var equipe: Array[CreatureInstance] = [
		CreatureInstance.new("budew", 1), CreatureInstance.new("rookidee", 1)
	]
	var oponente := CreatureInstance.new("geodude", 1)
	oponente.vida_atual = 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var batalha := BattleService.new(equipe, oponente, rng)
	equipe[0].vida_atual = 0  ## derrubado pelo golpe do oponente, ainda marcado como ativo
	return batalha


func _golpe(id: String) -> Dictionary:
	return {"tipo": "golpe", "golpe": id}


func test_desmaiado_com_xp_a_um_ponto_do_proximo_nivel_nao_sobe_nem_revive() -> void:
	var batalha := _batalha_com_ativo_desmaiado()
	var desmaiado := batalha.jogador_ativo()
	desmaiado.xp = desmaiado.xp_para_proximo_nivel() - 1
	var nivel_antes := desmaiado.nivel

	batalha.executar_turno(_golpe(desmaiado.ataques_conhecidos[0]), {"tipo": "nada"})

	assert_eq(desmaiado.nivel, nivel_antes, "sem golpe não há XP, logo não há level-up")
	assert_eq(desmaiado.vida_atual, 0, "o level-up não pode reviver")
	assert_true(desmaiado.esta_desmaiado())
	assert_eq(batalha.xp_ganho, 0)
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_true(batalha.precisa_trocar())


func test_desmaiado_nao_gasta_pp_nem_machuca_o_oponente() -> void:
	var batalha := _batalha_com_ativo_desmaiado()
	var desmaiado := batalha.jogador_ativo()
	var golpe_id: String = desmaiado.ataques_conhecidos[0]
	var pp := desmaiado.pp_de(golpe_id)

	batalha.executar_turno(_golpe(golpe_id), {"tipo": "nada"})

	assert_eq(desmaiado.pp_de(golpe_id), pp)
	assert_eq(batalha.selvagem.vida_atual, 1)
	for linha: String in batalha.mensagens:
		assert_false(linha.begins_with("Budew usou"), "desmaiado não age: " + linha)


func test_golpe_desconhecido_de_desmaiado_tambem_e_ignorado() -> void:
	var batalha := _batalha_com_ativo_desmaiado()

	batalha.executar_turno(_golpe("ataque_que_nao_existe"), {"tipo": "nada"})

	assert_eq(batalha.selvagem.vida_atual, 1)
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)


func test_troca_para_um_vivo_volta_a_permitir_atacar_e_dar_xp() -> void:
	var batalha := _batalha_com_ativo_desmaiado()
	assert_true(batalha.trocar_ativo(1))
	var vivo := batalha.jogador_ativo()
	var xp_antes := vivo.xp
	var nivel_antes := vivo.nivel

	batalha.executar_turno(_golpe(vivo.ataques_conhecidos[0]), {"tipo": "nada"})

	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)
	assert_gt(batalha.xp_ganho, 0)
	assert_true(vivo.xp > xp_antes or vivo.nivel > nivel_antes, "quem lutou ganha o XP")
	assert_eq(batalha.equipe[0].xp, 0, "o desmaiado no banco não ganha XP")


func test_ganhar_xp_direto_tambem_nao_revive_no_level_up() -> void:
	## Documenta CreatureInstance (ADR-040): o level-up aumenta a vida máxima
	## mas não cura, e desmaiado continua desmaiado.
	var instancia := CreatureInstance.new("budew", 1)
	instancia.vida_atual = 0

	instancia.ganhar_xp(instancia.xp_para_proximo_nivel())

	assert_eq(instancia.nivel, 2)
	assert_eq(instancia.vida_atual, 0)
	assert_true(instancia.esta_desmaiado())
