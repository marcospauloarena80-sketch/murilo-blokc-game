extends GutTest
## Motor de batalha oficial (ADR-040, D21): fórmula de dano, tipos, prioridade,
## estados, estágios, clima, proteção, equipes e determinismo por semente.
## Fuga contra treinador fica em test_battle_fuga_item_captura.gd (limite do gdlint).


func _rng(semente: int = 7) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	return rng


func _pokemon(especie: String, nivel: int, golpes: Array[String]) -> CreatureInstance:
	var inst := CreatureInstance.new(especie, nivel)
	inst.ataques_conhecidos.clear()
	inst.pp.clear()
	for golpe_id: String in golpes:
		inst.ataques_conhecidos.append(golpe_id)
		inst.pp[golpe_id] = AttackRegistry.get_ataque(golpe_id).pp
	return inst


func _batalha(jogador: CreatureInstance, oponente: Variant, semente: int = 7) -> BattleService:
	var equipe: Array[CreatureInstance] = [jogador]
	return BattleService.new(equipe, oponente, _rng(semente))


func _golpe(id: String) -> Dictionary:
	return {"tipo": "golpe", "golpe": id}


func test_dano_segue_a_formula_oficial_com_stab_e_super_efetivo() -> void:
	## Charmander nv50 (Atq. Esp. 72) usa Ember (40) em Bulbasaur nv50 (Def. Esp. 77):
	## floor(floor(22*40*72/77)/50)+2 = 18; x1,5 STAB = 27; x2 Fogo>Planta = 54.
	var atacante := _pokemon("charmander", 50, ["ember"])
	var alvo := _pokemon("bulbasaur", 50, ["tackle"])
	assert_eq(atacante.stat("spa"), 72)
	assert_eq(alvo.stat("spd"), 77)
	var dano := BattleService.calcular_dano(atacante, alvo, AttackRegistry.get_ataque("ember"))
	assert_eq(dano, 54)


func test_imunidade_de_tipo_zera_o_dano() -> void:
	var pikachu := _pokemon("pikachu", 20, ["thunder_shock"])
	var geodude := _pokemon("geodude", 20, ["tackle"])
	var golpe := AttackRegistry.get_ataque("thunder_shock")
	assert_eq(BattleService.calcular_dano(pikachu, geodude, golpe), 0)
	var batalha := _batalha(pikachu, geodude)
	var vida := geodude.vida_atual
	batalha.executar_turno(_golpe("thunder_shock"), _golpe("tackle"))
	assert_eq(geodude.vida_atual, vida)
	assert_true(batalha.mensagens.has("Não afetou Geodude selvagem..."))


func test_queimadura_reduz_dano_fisico_pela_metade() -> void:
	var atacante := _pokemon("charmander", 30, ["scratch"])
	var alvo := _pokemon("bulbasaur", 30, ["tackle"])
	var golpe := AttackRegistry.get_ataque("tackle")
	var normal := BattleService.calcular_dano(atacante, alvo, golpe)
	atacante.status = "queimado"
	var queimado := BattleService.calcular_dano(atacante, alvo, golpe)
	assert_almost_eq(float(queimado), normal / 2.0, 1.0)


func test_sol_fortalece_fogo_e_enfraquece_agua() -> void:
	var atacante := _pokemon("charmander", 30, ["ember"])
	var alvo := _pokemon("geodude", 30, ["tackle"])
	var ember := AttackRegistry.get_ataque("ember")
	var normal := BattleService.calcular_dano(atacante, alvo, ember)
	var com_sol := BattleService.calcular_dano(atacante, alvo, ember, 1.0, 1.0, "sol")
	assert_gt(com_sol, normal)


func test_prioridade_age_antes_da_velocidade() -> void:
	## Geodude (lento) com Quick Attack age antes do Pikachu (rápido).
	var pikachu := _pokemon("pikachu", 10, ["tackle"])
	var geodude := _pokemon("geodude", 10, ["quick_attack"])
	var batalha := _batalha(pikachu, geodude)
	batalha.executar_turno(_golpe("tackle"), _golpe("quick_attack"))
	assert_eq(batalha.mensagens[0], "Geodude selvagem usou Quick Attack!")


func test_mais_rapido_age_primeiro_sem_prioridade() -> void:
	var pikachu := _pokemon("pikachu", 10, ["tackle"])
	var geodude := _pokemon("geodude", 10, ["tackle"])
	var batalha := _batalha(pikachu, geodude)
	batalha.executar_turno(_golpe("tackle"), _golpe("tackle"))
	assert_eq(batalha.mensagens[0], "Pikachu usou Tackle!")


func test_paralisia_corta_velocidade_pela_metade() -> void:
	var pikachu := _pokemon("pikachu", 30, ["tackle"])
	var batalha := _batalha(pikachu, _pokemon("geodude", 30, ["tackle"]))
	var antes := batalha.velocidade_efetiva(0)
	pikachu.status = "paralisado"
	assert_almost_eq(batalha.velocidade_efetiva(0), antes / 2.0, 0.01)


func test_mesma_semente_repete_a_batalha() -> void:
	var registros: Array = []
	for _i in range(2):
		var jogador := _pokemon("charmander", 15, ["ember", "scratch"])
		var oponente := _pokemon("bulbasaur", 15, ["vine_whip", "tackle"])
		var batalha := _batalha(jogador, oponente, 99)
		var linhas: Array[String] = []
		for _t in range(4):
			batalha.executar_turno(_golpe("ember"), _golpe("vine_whip"))
			linhas.append_array(batalha.mensagens)
		registros.append(linhas)
	assert_eq(registros[0], registros[1])


func test_golpe_gasta_pp_e_sem_pp_usa_struggle() -> void:
	var jogador := _pokemon("charmander", 20, ["scratch"])
	var batalha := _batalha(jogador, _pokemon("snorlax", 50, ["tackle"]))
	var pp_antes := jogador.pp_de("scratch")
	batalha.executar_turno(_golpe("scratch"), {"tipo": "nada"})
	assert_eq(jogador.pp_de("scratch"), pp_antes - 1)
	jogador.pp["scratch"] = 0
	batalha.executar_turno(_golpe("scratch"), {"tipo": "nada"})
	assert_true(batalha.mensagens.has("Charmander usou Struggle!"))


func test_protect_bloqueia_o_golpe_do_oponente() -> void:
	var jogador := _pokemon("snorlax", 30, ["protect"])
	var oponente := _pokemon("charmander", 30, ["scratch"])
	var batalha := _batalha(jogador, oponente)
	var vida := jogador.vida_atual
	batalha.executar_turno(_golpe("protect"), _golpe("scratch"))
	assert_eq(jogador.vida_atual, vida)
	assert_true(batalha.mensagens.has("Snorlax se protegeu do golpe!"))


func test_dormindo_nao_age() -> void:
	var jogador := _pokemon("charmander", 20, ["scratch"])
	var oponente := _pokemon("bulbasaur", 20, ["tackle"])
	var batalha := _batalha(jogador, oponente)
	jogador.status = "dormindo"
	jogador.turnos_sono = 3
	var vida := oponente.vida_atual
	batalha.executar_turno(_golpe("scratch"), {"tipo": "nada"})
	assert_eq(oponente.vida_atual, vida)
	assert_true(batalha.mensagens.has("Charmander está dormindo."))


func test_estagios_de_atributo_mudam_e_respeitam_o_limite() -> void:
	var jogador := _pokemon("charmander", 20, ["swords_dance"])
	var batalha := _batalha(jogador, _pokemon("snorlax", 20, ["tackle"]))
	batalha.executar_turno(_golpe("swords_dance"), {"tipo": "nada"})
	assert_eq(batalha.estagio(0, "atk"), 2)
	for _i in range(4):
		batalha.executar_turno(_golpe("swords_dance"), {"tipo": "nada"})
	assert_eq(batalha.estagio(0, "atk"), 6)
	assert_eq(BattleService.multiplicador_estagio(2), 2.0)
	assert_eq(BattleService.multiplicador_estagio(-2), 0.5)


func test_veneno_grave_aumenta_a_cada_turno() -> void:
	var jogador := _pokemon("snorlax", 50, ["tackle"])
	var batalha := _batalha(jogador, _pokemon("geodude", 50, ["tackle"]))
	batalha.aplicar_status(0, "envenenado_grave")
	var maximo := jogador.vida_maxima_efetiva()
	var vida := jogador.vida_atual
	batalha.executar_turno({"tipo": "nada"}, {"tipo": "nada"})
	var primeira := vida - jogador.vida_atual
	vida = jogador.vida_atual
	batalha.executar_turno({"tipo": "nada"}, {"tipo": "nada"})
	var segunda := vida - jogador.vida_atual
	assert_eq(primeira, int(maximo / 16.0))
	assert_eq(segunda, int(maximo * 2 / 16.0))


func test_imunidades_de_status_por_tipo() -> void:
	var batalha := _batalha(
		_pokemon("pikachu", 20, ["tackle"]), _pokemon("charmander", 20, ["ember"])
	)
	assert_false(batalha.aplicar_status(0, "paralisado"), "Elétrico não paralisa")
	assert_false(batalha.aplicar_status(1, "queimado"), "Fogo não queima")
	assert_true(batalha.aplicar_status(1, "envenenado"))
	assert_false(batalha.aplicar_status(1, "dormindo"), "já tem uma condição")


func test_thunder_wave_nao_afeta_terrestre() -> void:
	var pikachu := _pokemon("pikachu", 20, ["thunder_wave"])
	var geodude := _pokemon("geodude", 20, ["tackle"])
	var batalha := _batalha(pikachu, geodude)
	batalha.executar_turno(_golpe("thunder_wave"), {"tipo": "nada"})
	assert_eq(geodude.status, "")


func test_equipe_do_treinador_envia_substituto_no_fim_do_turno() -> void:
	var jogador := _pokemon("snorlax", 60, ["body_slam"])
	var membros: Array[CreatureInstance] = [
		_pokemon("magikarp", 5, ["tackle"]), _pokemon("magikarp", 5, ["tackle"])
	]
	var batalha := _batalha(jogador, membros)
	batalha.de_treinador = true
	batalha.executar_turno(_golpe("body_slam"), _golpe("tackle"))
	assert_eq(batalha.resultado, BattleService.Resultado.EM_ANDAMENTO)
	assert_eq(batalha.indice_oponente, 1)
	assert_true(batalha.mensagens.has("O treinador enviou Magikarp!"))
	batalha.executar_turno(_golpe("body_slam"), _golpe("tackle"))
	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)


func test_quem_desmaia_antes_de_agir_perde_a_vez() -> void:
	## Snorlax nv60 (mais rápido) derruba o Geodude antes de ele agir: o
	## substituto que entra no fim do turno não golpeia.
	var jogador := _pokemon("snorlax", 60, ["body_slam"])
	var membros: Array[CreatureInstance] = [
		_pokemon("geodude", 5, ["tackle"]), _pokemon("geodude", 5, ["tackle"])
	]
	var batalha := _batalha(jogador, membros)
	batalha.de_treinador = true
	var vida := jogador.vida_atual
	batalha.executar_turno(_golpe("body_slam"), _golpe("tackle"))
	assert_eq(jogador.vida_atual, vida)


func test_xp_e_concedido_uma_vez_por_desmaio() -> void:
	var jogador := _pokemon("charmander", 20, ["scratch"])
	var oponente := _pokemon("magikarp", 2, ["tackle"])
	var batalha := _batalha(jogador, oponente)
	batalha.executar_turno(_golpe("scratch"), _golpe("tackle"))
	assert_eq(batalha.resultado, BattleService.Resultado.VITORIA)
	assert_eq(batalha.xp_ganho, oponente.xp_ao_ser_derrotado(false))


func test_ativo_desmaiado_pede_troca_e_derrota_sem_capazes() -> void:
	var fraco := _pokemon("magikarp", 2, ["tackle"])
	var reserva := _pokemon("magikarp", 2, ["tackle"])
	var equipe: Array[CreatureInstance] = [fraco, reserva]
	var batalha := BattleService.new(equipe, _pokemon("snorlax", 60, ["body_slam"]), _rng())
	batalha.executar_turno(_golpe("tackle"), _golpe("body_slam"))
	assert_true(batalha.precisa_trocar())
	assert_true(batalha.trocar_ativo(1))
	batalha.executar_turno(_golpe("tackle"), _golpe("body_slam"))
	assert_eq(batalha.resultado, BattleService.Resultado.DERROTA)


func test_troca_voluntaria_gasta_o_turno_e_zera_estagios() -> void:
	var primeiro := _pokemon("charmander", 20, ["swords_dance"])
	var segundo := _pokemon("snorlax", 20, ["tackle"])
	var equipe: Array[CreatureInstance] = [primeiro, segundo]
	var batalha := BattleService.new(equipe, _pokemon("magikarp", 20, ["tackle"]), _rng())
	batalha.executar_turno(_golpe("swords_dance"), {"tipo": "nada"})
	assert_eq(batalha.estagio(0, "atk"), 2)
	batalha.executar_turno({"tipo": "troca", "indice": 1}, _golpe("tackle"))
	assert_eq(batalha.indice_ativo, 1)
	assert_eq(batalha.estagio(0, "atk"), 0)
