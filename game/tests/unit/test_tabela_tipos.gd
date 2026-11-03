extends GutTest
## Tabela oficial de 18 tipos (D1/D21): imunidades, tipos duplos e a cadeia de
## vantagens aprovada para a progressão de ginásios.


func test_tem_18_tipos_e_todos_tem_nome_cor_e_linha() -> void:
	assert_eq(TabelaTipos.TIPOS.size(), 18)
	for tipo: String in TabelaTipos.TIPOS:
		assert_true(TabelaTipos.NOMES.has(tipo), "sem nome: %s" % tipo)
		assert_true(TabelaTipos.CORES.has(tipo), "sem cor: %s" % tipo)
		assert_true(TabelaTipos.EFETIVIDADE.has(tipo), "sem linha: %s" % tipo)


func test_so_valores_oficiais_na_tabela() -> void:
	for atacante: String in TabelaTipos.EFETIVIDADE:
		var linha: Dictionary = TabelaTipos.EFETIVIDADE[atacante]
		for defensor: String in linha:
			assert_true(TabelaTipos.eh_tipo(defensor), "%s → %s" % [atacante, defensor])
			assert_true(
				[0.0, 0.5, 2.0].has(float(linha[defensor])), "%s → %s" % [atacante, defensor]
			)


func test_contagem_oficial_de_entradas() -> void:
	## A tabela oficial tem 51 super efetivos, 61 pouco efetivos e 8 imunidades.
	var contagem := {0.0: 0, 0.5: 0, 2.0: 0}
	for atacante: String in TabelaTipos.EFETIVIDADE:
		for valor: float in TabelaTipos.EFETIVIDADE[atacante].values():
			contagem[valor] += 1
	assert_eq(contagem[2.0], 51, "super efetivos")
	assert_eq(contagem[0.5], 61, "pouco efetivos")
	assert_eq(contagem[0.0], 8, "imunidades")


func test_imunidades_oficiais() -> void:
	var imunes: Array = [
		["normal", "ghost"],
		["fighting", "ghost"],
		["ghost", "normal"],
		["electric", "ground"],
		["ground", "flying"],
		["psychic", "dark"],
		["poison", "steel"],
		["dragon", "fairy"],
	]
	for par: Array in imunes:
		assert_eq(TabelaTipos.contra(par[0], par[1]), 0.0, "%s → %s" % par)


func test_cadeia_de_vantagens_aprovada_para_ginasios() -> void:
	var cadeia: Array[String] = [
		"electric",
		"water",
		"fire",
		"grass",
		"ground",
		"poison",
		"fairy",
		"fighting",
		"ice",
		"flying",
		"bug",
		"dark",
		"psychic",
	]
	for i in range(cadeia.size() - 1):
		assert_eq(
			TabelaTipos.contra(cadeia[i], cadeia[i + 1]), 2.0, cadeia[i] + " → " + cadeia[i + 1]
		)


func test_tipo_duplo_multiplica() -> void:
	assert_eq(TabelaTipos.multiplicador("electric", ["water", "flying"] as Array[String]), 4.0)
	assert_eq(TabelaTipos.multiplicador("ice", ["dragon", "ground"] as Array[String]), 4.0)
	assert_eq(TabelaTipos.multiplicador("fighting", ["steel", "fairy"] as Array[String]), 1.0)
	assert_eq(TabelaTipos.multiplicador("ground", ["electric", "flying"] as Array[String]), 0.0)
	assert_eq(TabelaTipos.multiplicador("fire", ["water", "rock"] as Array[String]), 0.25)


func test_tipo_desconhecido_vale_neutro() -> void:
	## Corrige o defeito antigo em que elemento vazio contra alvo vazio dava 1,5.
	assert_eq(TabelaTipos.contra("", ""), 1.0)
	assert_eq(TabelaTipos.contra("normal", ""), 1.0)
	assert_eq(TabelaTipos.contra("xyz", "normal"), 1.0)
	assert_eq(TabelaTipos.multiplicador("normal", ["normal"] as Array[String]), 1.0)


func test_texto_de_efetividade() -> void:
	assert_eq(TabelaTipos.texto_efetividade(0.0), "Não teve efeito...")
	assert_eq(TabelaTipos.texto_efetividade(4.0), "É super efetivo!")
	assert_eq(TabelaTipos.texto_efetividade(0.5), "Não é muito efetivo...")
	assert_eq(TabelaTipos.texto_efetividade(1.0), "")
