extends GutTest
## W16 (plano §10.9): quem dá para montar, quando cada modo libera (zona e
## insígnias, data/campanha/montarias.json), física do voo com teto e a divisa
## fechada como parede infinita para cima.

const ZONA_1: int = 1
const ZONA_2: int = 2


func _def(id: String) -> CreatureDef:
	return CreatureInstance.new(id, 20).especie_def()


func test_catalogo_traz_montaria_com_modos() -> void:
	assert_eq(Montaria.modos_da(_def("bulbasaur")), [], "sem montaria no catálogo")
	assert_true(Montaria.modos_da(_def("charizard")).has(Montaria.AR))
	assert_true(Montaria.modos_da(_def("seaking")).has(Montaria.AGUA))


func test_zona_1_so_terrestres_pequenas_zona_2_todas() -> void:
	assert_true(Montaria.modo_liberado(_def("tauros"), Montaria.TERRA, ZONA_1, 0), "1,4 m")
	assert_false(Montaria.modo_liberado(_def("rapidash"), Montaria.TERRA, ZONA_1, 0), "1,7 m")
	assert_true(Montaria.modo_liberado(_def("rapidash"), Montaria.TERRA, ZONA_2, 0))
	assert_false(Montaria.modo_liberado(_def("bulbasaur"), Montaria.TERRA, ZONA_2, 8))


func test_voar_com_3_insignias_e_nadar_com_2() -> void:
	var charizard := _def("charizard")
	assert_false(Montaria.modo_liberado(charizard, Montaria.AR, ZONA_2, 2))
	assert_true(Montaria.modo_liberado(charizard, Montaria.AR, ZONA_2, 3))
	var seaking := _def("seaking")
	assert_false(Montaria.modo_liberado(seaking, Montaria.AGUA, ZONA_1, 1))
	assert_true(Montaria.modo_liberado(seaking, Montaria.AGUA, ZONA_1, 2))


func test_modo_inicial_e_escolha_na_equipe() -> void:
	assert_eq(Montaria.modo_inicial(_def("charizard"), ZONA_2, 3, false), Montaria.TERRA)
	assert_eq(
		Montaria.modo_inicial(_def("charizard"), ZONA_1, 3, false),
		Montaria.AR,
		"grande demais pra andar na zona 1"
	)
	assert_eq(Montaria.modo_inicial(_def("charizard"), ZONA_1, 0, false), "")
	assert_eq(
		Montaria.modo_inicial(_def("seaking"), ZONA_1, 2, false), "", "em terra o peixe não monta"
	)
	assert_eq(Montaria.modo_inicial(_def("seaking"), ZONA_1, 2, true), Montaria.AGUA)
	var equipe: Array[CreatureInstance] = [
		CreatureInstance.new("bulbasaur", 10),
		CreatureInstance.new("rapidash", 30),
		CreatureInstance.new("tauros", 30),
	]
	assert_eq(Montaria.escolher(equipe, ZONA_1, 0, false), equipe[2])
	assert_eq(Montaria.escolher(equipe, ZONA_2, 0, false), equipe[1], "primeiro elegível")
	equipe[1].vida_atual = 0
	assert_eq(Montaria.escolher(equipe, ZONA_2, 0, false), equipe[2], "desmaiado não carrega")


func test_velocidade_vem_do_catalogo_com_limites() -> void:
	var cfg: Dictionary = Montaria.config()["velocidade"]
	var base := float(cfg["base"])
	var rapidash := Montaria.velocidade_de(_def("rapidash"))
	assert_gt(rapidash, base * 1.5, "rápido")
	assert_lte(rapidash, base * float(cfg["fator_max"]))
	assert_almost_eq(
		Montaria.velocidade_de(_def("golem")),
		base * float(cfg["fator_min"]),
		0.01,
		"lento ainda > a pé"
	)


func test_voo_sobe_ate_o_teto_e_desce() -> void:
	var voo: Dictionary = Montaria.config()["voo"]
	var teto := float(voo["teto_acima_do_chao"])
	assert_gt(Montaria.vertical_voo(40.0, 30.0, true, false), 0.0)
	assert_eq(Montaria.vertical_voo(40.0, 30.0, false, false), 0.0, "paira")
	assert_lt(Montaria.vertical_voo(40.0, 30.0, false, true), 0.0)
	assert_almost_eq(Montaria.vertical_voo(30.0 + teto, 30.0, true, false), 0.0, 0.001, "no teto")
	assert_lt(
		Montaria.vertical_voo(30.0 + teto + 2.0, 30.0, true, false), 0.0, "acima do teto desce"
	)
	assert_lt(Montaria.vertical_voo(92.0, 80.0, true, false), 0.0, "teto absoluto")


func test_divisa_fechada_nao_se_atravessa_e_aberta_sim() -> void:
	var z_min := Montaria.z_minimo(false)
	assert_gt(z_min, float(Zonas.z_divisa()) + 1.0)
	var vz := Montaria.conter_z(z_min + 0.05, -20.0, 1.0 / 60.0, z_min)
	assert_gte(z_min + 0.05 + vz / 60.0, z_min - 0.0001, "para na linha")
	assert_eq(Montaria.conter_z(z_min + 5.0, -10.0, 1.0 / 60.0, z_min), -10.0, "longe, livre")
	assert_eq(Montaria.z_minimo(true), -INF)
	assert_eq(Montaria.conter_z(z_min, -10.0, 1.0 / 60.0, Montaria.z_minimo(true)), -10.0)


func test_regras_em_dados() -> void:
	var c := Montaria.config()
	assert_eq(int(c["ar"]["insignias"]), 3)
	assert_eq(int(c["agua"]["insignias"]), 2)
	assert_true(c["terra"]["altura_max_m_por_zona"].has("1"))


## Consolidação 08/nov: aviso amigável com o nome, motivo a motivo.
func test_motivo_da_recusa_com_nome_da_especie() -> void:
	var bulba := CreatureInstance.new("bulbasaur", 10)
	assert_eq(Montaria.motivo_recusa(bulba, ZONA_2, 8, false), "Bulbasaur não aguenta te carregar.")
	var peixe := CreatureInstance.new("seaking", 30)
	assert_string_contains(Montaria.motivo_recusa(peixe, ZONA_1, 2, false), "nadando")
	assert_eq(Montaria.motivo_recusa(peixe, ZONA_1, 2, true), "", "na água monta")
	assert_string_contains(Montaria.motivo_recusa(peixe, ZONA_1, 1, true), "depois de 2 insígnias")
	var zard := CreatureInstance.new("charizard", 40)
	assert_string_contains(Montaria.motivo_recusa(zard, ZONA_1, 0, false), "grande demais")
	assert_eq(Montaria.motivo_recusa(zard, ZONA_2, 0, false), "")
	var voador := CreatureInstance.new("pidgeotto", 30)
	assert_string_contains(Montaria.motivo_recusa(voador, ZONA_2, 2, false), "voa com você")
	assert_eq(Montaria.motivo_recusa(voador, ZONA_2, 3, false), "")
	var tauros := CreatureInstance.new("tauros", 30)
	assert_string_contains(Montaria.motivo_recusa(tauros, ZONA_1, 0, true), "não nada")
	tauros.vida_atual = 0
	assert_string_contains(Montaria.motivo_recusa(tauros, ZONA_1, 0, false), "desmaiado")


## Toda espécie com montaria tem modos válidos; formas têm entrada própria
## (por espécie e forma, nunca por tipo).
func test_montaria_por_especie_e_forma() -> void:
	var validos := [Montaria.TERRA, Montaria.AR, Montaria.AGUA]
	var com_montaria := 0
	for id: String in CreatureRegistry.todos_os_ids():
		var def := CreatureRegistry.get_creature(id)
		if def == null or def.montaria.is_empty():
			continue
		com_montaria += 1
		for modo: Variant in Montaria.modos_da(def):
			assert_true(validos.has(modo), "%s: modo %s" % [id, modo])
		assert_gt(Montaria.velocidade_de(def), 0.0, id)
	assert_gt(com_montaria, 100)
	var base := _def("rapidash")
	var galar := _def("rapidash_galar")
	assert_false(galar.montaria.is_empty(), "forma de Galar tem entrada própria")
	assert_ne(base.tipos, galar.tipos, "tipos diferentes, montaria igual por espécie")


func test_assento_padrao_e_por_especie() -> void:
	var padrao := float(Montaria.config()["visual"]["fracao_assento"])
	assert_eq(Montaria.fracao_assento_de(_def("tauros")), padrao)
	var antes: Dictionary = Montaria.config().get("assento_por_especie", {}).duplicate()
	Montaria.config()["assento_por_especie"] = {"rapidash": 0.7}
	assert_eq(Montaria.fracao_assento_de(_def("rapidash_galar")), 0.7, "forma herda da base")
	Montaria.config()["assento_por_especie"] = {"rapidash": 0.7, "rapidash_galar": 0.65}
	assert_eq(Montaria.fracao_assento_de(_def("rapidash_galar")), 0.65, "a da forma vence")
	Montaria.config()["assento_por_especie"] = antes
