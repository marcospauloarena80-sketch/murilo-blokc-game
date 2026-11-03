extends GutTest
## Migração do save v1 (Cubelins) para v2 (Pokémon), ADR-040: nada se perde,
## o original não é alterado e o resultado carrega no jogo novo.


func _save_v1() -> Dictionary:
	return {
		"seed": 123,
		"equipe_cubelins":
		[
			{"especie_id": "brasita", "nivel": 7, "xp": 30, "vida_atual": 12, "energia_atual": 5},
			{"especie_id": "pedrolim", "nivel": 9, "xp": 2, "vida_atual": 0, "apelido": "Pedrinho"},
		],
		"deposito_cubelins": [{"especie_id": "maruja", "nivel": 3, "xp": 0, "vida_atual": 8}],
		"especies_vistas": ["brasita", "pedrolim", "pedrargo"],
		"especies_capturadas": ["brasita", "pedrolim"],
		"hotbar": [{"item_id": "cubo_captura", "quantidade": 4}, {}],
		"mochila":
		[
			{"item_id": "cubo_captura_avancado", "quantidade": 1},
			{"item_id": "pedra", "quantidade": 9}
		],
		"baus": {"1,2,3": [{"item_id": "cubo_captura", "quantidade": 2}, {}]},
	}


func test_cada_cubelin_vira_o_pokemon_correspondente_no_mesmo_nivel() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	assert_eq(novo["schema_version"], 2)
	var equipe: Array = novo["equipe_cubelins"]
	assert_eq(equipe[0]["especie_id"], "charmander")
	assert_eq(equipe[0]["nivel"], 7)
	assert_eq(equipe[1]["especie_id"], "geodude")
	assert_eq(equipe[1]["apelido"], "Pedrinho")
	assert_eq((novo["deposito_cubelins"] as Array)[0]["especie_id"], "magikarp")


func test_vida_cheia_para_quem_estava_de_pe_e_desmaiado_continua_desmaiado() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	var de_pe := CreatureInstance.carregar_serializado(novo["equipe_cubelins"][0])
	var desmaiado := CreatureInstance.carregar_serializado(novo["equipe_cubelins"][1])
	assert_eq(de_pe.vida_atual, de_pe.vida_maxima_efetiva())
	assert_true(desmaiado.esta_desmaiado())
	assert_false((novo["equipe_cubelins"][0] as Dictionary).has("energia_atual"))


func test_pokemon_migrado_carrega_com_golpes_do_nivel() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	var inst := CreatureInstance.carregar_serializado(novo["equipe_cubelins"][0])
	assert_not_null(inst)
	assert_false(inst.ataques_conhecidos.is_empty())
	assert_eq(inst.xp, 0)


func test_caderno_e_convertido_sem_repetir() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	assert_eq(novo["especies_vistas"], ["charmander", "geodude", "graveler"])
	assert_eq(novo["especies_capturadas"], ["charmander", "geodude"])


func test_cubos_viram_poke_bolas_em_hotbar_mochila_e_baus() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	assert_eq(novo["hotbar"][0], {"item_id": "poke_bola", "quantidade": 4})
	assert_eq(novo["hotbar"][1], {})
	assert_eq(novo["mochila"][0]["item_id"], "grande_bola")
	assert_eq(novo["mochila"][1]["item_id"], "pedra")
	assert_eq(novo["baus"]["1,2,3"][0]["item_id"], "poke_bola")


func test_original_nao_e_alterado() -> void:
	var original := _save_v1()
	var copia := original.duplicate(true)
	MigracaoSave.v1_para_v2(original)
	assert_eq(original, copia)


func test_save_migrado_passa_na_validacao() -> void:
	var novo := MigracaoSave.v1_para_v2(_save_v1())
	assert_eq(
		ValidadorSave.avaliar(novo, SaveManager.SCHEMA_VERSION), ValidadorSave.Resultado.VALIDO
	)


func test_especie_desconhecida_no_save_e_ignorada_sem_travar() -> void:
	assert_null(CreatureInstance.carregar_serializado({"especie_id": "nao_existe", "nivel": 5}))
	assert_null(CreatureInstance.carregar_serializado({"especie_id": "lanugo", "nivel": 5}))


func test_migrar_leva_v1_para_a_versao_atual() -> void:
	var dados := SaveManager.migrar(_save_v1())
	assert_eq(dados["schema_version"], SaveManager.SCHEMA_VERSION)
	assert_eq(dados["equipe_cubelins"][0]["especie_id"], "charmander")
