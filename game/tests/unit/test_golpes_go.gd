extends GutTest
## Golpes no estilo Pokémon GO (consolidação 08/nov/2026, frente MOTOR): 1 ataque
## rápido (gera energia) e 1 super ataque (gasta energia) por Pokémon, do
## learnset real; escolha automática, persistência, save antigo, energia,
## recarga, IA e convivência com as ações antigas e os escudos.

const RAPIDO: Dictionary = {"tipo": "rapido"}
const SUPER: Dictionary = {"tipo": "super"}
const NADA: Dictionary = {"tipo": "nada"}


func _rng(semente: int = 7) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	return rng


func _batalha(jogador: CreatureInstance, oponente: CreatureInstance) -> BattleService:
	var equipe: Array[CreatureInstance] = [jogador]
	return BattleService.new(equipe, oponente, _rng())


func test_classificacao_go_e_deterministica_e_esta_no_json() -> void:
	var dados: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/pokemon/golpes.json")
	)
	for golpe_id: String in [
		"tackle", "flamethrower", "hyper_beam", "growl", "seismic_toss", "fake_out"
	]:
		var g: Dictionary = dados[golpe_id]
		var regra := AttackDef.regra_go(
			String(g["categoria"]), int(g["poder"]), String(g["efeito"]), int(g["chance"])
		)
		assert_eq(String(g["categoria_go"]), String(regra["categoria_go"]), golpe_id)
		assert_eq(int(g["energia"]), int(regra["energia"]), golpe_id)
	var tackle := AttackRegistry.get_ataque("tackle")
	assert_true(tackle.eh_rapido())
	assert_eq(tackle.energia, 10)
	assert_eq(AttackRegistry.get_ataque("flamethrower").energia, 50)
	assert_true(AttackRegistry.get_ataque("growl").eh_super())
	var hyper := AttackRegistry.get_ataque("hyper_beam")
	assert_eq([hyper.categoria_go, hyper.energia, hyper.recarga], ["super", 80, 1])
	assert_true(AttackRegistry.get_ataque("seismic_toss").eh_super())
	assert_true(AttackRegistry.get_ataque("fake_out").eh_super(), "recuo garantido não é rápido")


func test_escolha_automatica_pega_os_melhores_do_learnset() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	## Ember (40 com STAB = 60) empata com Dragon Breath (60) e gera mais energia.
	assert_eq(charmander.golpe_rapido, "ember")
	assert_eq(charmander.golpe_super, "fire_fang")
	assert_true(charmander.golpes_rapidos_possiveis().has("scratch"))
	assert_false(charmander.golpes_super_possiveis().has("flamethrower"), "só aprende no 24")


func test_super_de_reserva_da_lugar_ao_primeiro_super_de_dano() -> void:
	var charmander := CreatureInstance.new("charmander", 5)
	assert_ne(charmander.golpe_super, "growl", "status nunca ocupa a vaga (C2)")
	assert_true(AttackRegistry.get_ataque(charmander.golpe_super).eh_dano())
	charmander.ganhar_xp(50000)
	assert_eq(charmander.golpe_super, "fire_fang")


func test_mantem_os_equipados_validos_ao_subir_e_evoluir() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	assert_true(charmander.equipar_golpe("dragon_breath"))
	assert_true(charmander.equipar_golpe("slash"))
	charmander.ganhar_xp(CreatureInstance.experiencia_total("medio_lento", 26))
	assert_gt(charmander.nivel, 24)
	assert_eq(charmander.golpe_rapido, "dragon_breath")
	assert_eq(charmander.golpe_super, "slash", "Flamethrower não substitui sozinho")
	charmander.evoluir_para("charmeleon")
	assert_eq([charmander.golpe_rapido, charmander.golpe_super], ["dragon_breath", "slash"])


func test_nao_equipa_golpe_fora_do_learnset() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	assert_false(charmander.equipar_golpe("hydro_pump"), "não é da espécie")
	assert_false(charmander.equipar_golpe("flamethrower"), "ainda não chegou ao nível")
	assert_false(charmander.equipar_golpe("golpe_que_nao_existe"))


func test_save_antigo_escolhe_os_melhores_no_nivel() -> void:
	var dados := {"especie_id": "charmander", "nivel": 20, "golpes": ["scratch", "growl"]}
	var carregado := CreatureInstance.carregar_serializado(dados)
	assert_eq(carregado.golpe_rapido, "ember")
	assert_eq(carregado.golpe_super, "fire_fang")


func test_golpe_salvo_invalido_e_trocado_pelo_melhor() -> void:
	var dados := {
		"especie_id": "charmander",
		"nivel": 20,
		"golpe_rapido": "flamethrower",
		"golpe_super": "nao_existe",
	}
	var carregado := CreatureInstance.carregar_serializado(dados)
	assert_eq(carregado.golpe_rapido, "ember")
	assert_eq(carregado.golpe_super, "fire_fang")


func test_persistencia_ida_e_volta() -> void:
	var original := CreatureInstance.new("charmander", 20)
	original.equipar_golpe("scratch")
	original.equipar_golpe("slash")
	original.item_segurado = "sobras"
	original.natureza = "firme"
	original.somar_treino("atk", 40)
	var dados: Dictionary = JSON.parse_string(JSON.stringify(original.serializar()))
	var copia := CreatureInstance.carregar_serializado(dados)
	assert_eq([copia.golpe_rapido, copia.golpe_super], ["scratch", "slash"])
	assert_eq(copia.item_segurado, "sobras")
	assert_eq(copia.natureza, "firme")
	assert_eq(copia.treino_de("atk"), 40)
	assert_eq(copia.stat("atk"), original.stat("atk"))


func test_rapido_gera_energia_e_nao_gasta_pp() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var batalha := _batalha(charmander, CreatureInstance.new("snorlax", 90))
	var pp := charmander.pp_de("ember")
	batalha.executar_turno(RAPIDO, NADA)
	assert_true(batalha.mensagens.has("Charmander usou Ember!"))
	assert_eq(batalha.energia_de(charmander), 10)
	assert_eq(charmander.pp_de("ember"), pp)


func test_super_sem_energia_vira_rapido() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var batalha := _batalha(charmander, CreatureInstance.new("snorlax", 90))
	assert_false(batalha.pode_usar_super(0))
	batalha.executar_turno(SUPER, NADA)
	assert_true(batalha.mensagens.has("Charmander não tem energia para o super ataque!"))
	assert_true(batalha.mensagens.has("Charmander usou Ember!"))
	assert_eq(batalha.energia_de(charmander), 10)


func test_super_gasta_energia_e_energia_tem_teto() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var batalha := _batalha(charmander, CreatureInstance.new("snorlax", 90))
	for _i in range(4):
		batalha.executar_turno(RAPIDO, NADA)
	assert_eq(batalha.custo_do_super(0), 35)
	assert_true(batalha.pode_usar_super(0))
	batalha.executar_turno(SUPER, NADA)
	assert_true(batalha.mensagens.has("Charmander usou Fire Fang!"))
	assert_eq(batalha.energia_de(charmander), 5)
	for _i in range(15):
		batalha.executar_turno(RAPIDO, NADA)
	assert_eq(batalha.energia_de(charmander), BattleService.ENERGIA_MAXIMA)


func test_super_com_recarga_descansa_o_turno_seguinte() -> void:
	var snorlax := CreatureInstance.new("snorlax", 60)
	snorlax.ataques_conhecidos.append("hyper_beam")
	assert_true(snorlax.equipar_golpe("hyper_beam"))
	var alvo := CreatureInstance.new("snorlax", 100)
	var batalha := _batalha(snorlax, alvo)
	while batalha.energia_de(snorlax) < 80:
		batalha.executar_turno(RAPIDO, NADA)
		alvo.curar_tudo()
	batalha.executar_turno(SUPER, NADA)
	assert_true(batalha.mensagens.has("Snorlax usou Hyper Beam!"))
	assert_true(batalha.esta_recarregando(0))
	batalha.executar_turno(RAPIDO, NADA)
	assert_true(batalha.mensagens.has("Snorlax precisa descansar!"))
	assert_false(batalha.esta_recarregando(0))


func test_especie_sem_rapido_usa_struggle() -> void:
	var ditto := CreatureInstance.new("ditto", 10)
	assert_eq(ditto.golpe_rapido, "")
	assert_eq(ditto.golpe_super, "", "Transform é status: a vaga do super fica vazia (C2)")
	var batalha := _batalha(ditto, CreatureInstance.new("snorlax", 50))
	batalha.executar_turno(RAPIDO, NADA)
	assert_true(batalha.mensagens.has("Ditto usou Struggle!"))


func test_ia_usa_os_mesmos_dois_golpes_com_energia() -> void:
	var batalha := _batalha(
		CreatureInstance.new("snorlax", 90), CreatureInstance.new("charmander", 20)
	)
	assert_eq(IaBatalha.escolher_acao(batalha, IaBatalha.MEDIA), RAPIDO)
	for _i in range(4):
		batalha.executar_turno(NADA, IaBatalha.escolher_acao(batalha, IaBatalha.MEDIA))
	assert_true(batalha.pode_usar_super(1))
	assert_eq(IaBatalha.escolher_acao(batalha, IaBatalha.MEDIA), SUPER)


func test_ia_dificil_finaliza_com_o_rapido_e_guarda_energia() -> void:
	var alvo := CreatureInstance.new("bulbasaur", 5)
	alvo.vida_atual = 1
	var batalha := _batalha(alvo, CreatureInstance.new("charmander", 30))
	assert_eq(IaBatalha.escolher_acao(batalha, IaBatalha.DIFICIL), RAPIDO)


func test_acao_antiga_de_golpe_continua_gastando_pp() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var batalha := _batalha(charmander, CreatureInstance.new("snorlax", 90))
	var golpe: String = charmander.ataques_conhecidos[0]
	var pp := charmander.pp_de(golpe)
	batalha.executar_turno({"tipo": "golpe", "golpe": golpe}, NADA)
	assert_eq(charmander.pp_de(golpe), pp - 1)
	assert_eq(batalha.energia_de(charmander), 0, "golpe clássico não mexe na energia")


func test_escudo_continua_zerando_o_dano_no_estilo_go() -> void:
	var charmander := CreatureInstance.new("charmander", 20)
	var oponente := CreatureInstance.new("bulbasaur", 20)
	var batalha := _batalha(charmander, oponente)
	var vida := charmander.vida_atual
	batalha.executar_turno({"tipo": "escudo"}, RAPIDO)
	assert_eq(charmander.vida_atual, vida)
	assert_eq(batalha.escudos_restantes(), BattleService.ESCUDOS_TOTAIS - 1)
	var ganho := AttackRegistry.get_ataque(oponente.golpe_rapido).energia
	assert_eq(batalha.energia_do_lado(1), ganho, "o oponente ganha energia mesmo sem dano")
