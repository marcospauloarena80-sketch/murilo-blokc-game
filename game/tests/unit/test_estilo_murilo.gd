extends GutTest
## UI-DETALHE (08/nov): peças de acabamento compartilhadas pelas telas.


func test_icones_de_cabecalho_existem_e_tem_24px() -> void:
	for nome: String in EstiloMurilo.ICONES:
		var tex := EstiloMurilo.icone(nome)
		assert_not_null(tex, nome)
		assert_eq(tex.get_size(), Vector2(24, 24), nome)
		for linha: String in EstiloMurilo.ICONES[nome]:
			assert_eq(linha.length(), 12, "%s: linha de 12 pixels" % nome)
	assert_null(EstiloMurilo.icone("nao_existe"))


func test_etiqueta_de_tipo_usa_a_cor_oficial_e_o_nome() -> void:
	var etiqueta := EstiloMurilo.etiqueta_tipo("fire")
	add_child_autofree(etiqueta)
	var estilo := etiqueta.get_theme_stylebox("panel") as StyleBoxTexture
	assert_not_null(estilo)
	assert_eq(estilo.modulate_color, TabelaTipos.cor("fire"))
	assert_eq((etiqueta.get_node("Texto") as Label).text, "FOGO")


func test_barra_pinta_o_preenchimento() -> void:
	var b := EstiloMurilo.barra(12, 30, EstiloMurilo.cor_vida(12.0 / 30.0))
	add_child_autofree(b)
	assert_eq(b.max_value, 30.0)
	assert_eq(b.value, 12.0)
	var fill := b.get_theme_stylebox("fill") as StyleBoxTexture
	assert_eq(fill.modulate_color, EstiloMurilo.COR_VIDA_MEDIA)
	assert_eq(EstiloMurilo.cor_vida(0.9), EstiloMurilo.COR_VIDA_ALTA)
	assert_eq(EstiloMurilo.cor_vida(0.1), EstiloMurilo.COR_VIDA_BAIXA)


func test_cabecalho_tem_placa_de_madeira_icone_e_titulo() -> void:
	var placa := EstiloMurilo.cabecalho("Mochila", "mochila")
	add_child_autofree(placa)
	assert_eq(placa.theme_type_variation, &"Cabecalho")
	assert_eq((placa.get_node("Linha/Texto") as Label).text, "Mochila")
	assert_not_null(placa.get_node_or_null("Linha/Icone"))


func test_fundo_desfocado_e_entrada() -> void:
	var rect := ColorRect.new()
	add_child_autofree(rect)
	EstiloMurilo.desfocar_fundo(rect, 0.5)
	assert_true(rect.material is ShaderMaterial)
	assert_almost_eq(rect.color.a, 0.5, 0.001)
	EstiloMurilo.entrar(rect, 0.05)
	assert_almost_eq(rect.modulate.a, 0.0, 0.001)
	await wait_seconds(0.15)
	assert_almost_eq(rect.modulate.a, 1.0, 0.001)
