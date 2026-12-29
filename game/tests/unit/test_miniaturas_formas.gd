extends GutTest
## C-007 (Consolidação 2): as 245 formas (regionais, Mega, Gigantamax...) têm célula própria em
## assets/pokedex/miniaturas_formas.png, achada pelo slug no índice miniaturas_formas.json;
## IndicePokedex.miniatura_id(slug) usa essa célula e, sem ela, cai na célula do número (base).


func after_each() -> void:
	IndicePokedex.definir_indice_formas_para_teste({})


func test_indice_cobre_todas_as_formas_do_catalogo() -> void:
	var celulas := IndicePokedex.celulas_formas()
	var formas := IndicePokedex.ids_formas()
	assert_eq(formas.size(), 245, "1270 entradas - 1025 números")
	var faltam: Array[String] = []
	for id: String in formas:
		if not celulas.has(id):
			faltam.append(id)
	assert_eq(faltam, [] as Array[String], "formas sem célula")
	var usadas: Dictionary = {}
	for id: String in celulas:
		usadas[int(celulas[id])] = true
	assert_eq(usadas.size(), celulas.size(), "uma célula por forma")


func test_forma_usa_a_propria_celula_da_folha_de_formas() -> void:
	var tex := IndicePokedex.miniatura_id("raichu_alola")
	assert_not_null(tex)
	assert_eq(tex.atlas.resource_path, IndicePokedex.MINIATURAS_FORMAS)
	var i := int(IndicePokedex.celulas_formas()["raichu_alola"])
	var lado := IndicePokedex.MINIATURA_LADO
	var esperado := Rect2(
		(i % IndicePokedex.MINIATURA_COLUNAS) * lado,
		(i / IndicePokedex.MINIATURA_COLUNAS) * lado,
		lado,
		lado
	)
	assert_eq(tex.region, esperado)


func test_base_e_forma_sem_celula_caem_na_celula_do_numero() -> void:
	var base := IndicePokedex.miniatura_id("raichu")
	var numero := IndicePokedex.miniatura(26)
	assert_eq(base.atlas, numero.atlas)
	assert_eq(base.region, numero.region)
	IndicePokedex.definir_indice_formas_para_teste({"celulas": {}})
	var sem := IndicePokedex.miniatura_id("raichu_alola")
	assert_eq(sem.region, numero.region, "queda para a base")
	assert_null(IndicePokedex.miniatura_id("nao_existe"))
