extends GutTest
## Ver docs/01-GDD.md §9/§11 e docs/07-DECISOES.md ADR-040: golpes oficiais
## carregados de data/pokemon/golpes.json.

const CATEGORIAS: Array[String] = ["fisico", "especial", "status"]


func test_catalogo_tem_pelo_menos_200_golpes() -> void:
	assert_gte(AttackRegistry.todos_os_ids().size(), 200)


func test_todo_golpe_tem_dados_validos() -> void:
	for id: String in AttackRegistry.todos_os_ids():
		var golpe := AttackRegistry.get_ataque(id)
		assert_eq(golpe.ataque_id, id)
		assert_ne(golpe.nome, "", id)
		assert_true(TabelaTipos.eh_tipo(golpe.tipo), "%s tem tipo inválido" % id)
		assert_true(CATEGORIAS.has(golpe.categoria), "%s tem categoria inválida" % id)
		assert_gt(golpe.pp, 0, "%s sem PP" % id)
		assert_between(golpe.precisao, 0, 100, id)
		if golpe.eh_dano():
			assert_true(golpe.poder > 0 or golpe.efeito.contains("dano_nivel"), "%s sem poder" % id)
		else:
			assert_eq(golpe.poder, 0, "golpe de status %s não tem poder" % id)


func test_cada_tipo_tem_golpe_de_dano() -> void:
	var tipos_com_dano: Dictionary = {}
	for id: String in AttackRegistry.todos_os_ids():
		var golpe := AttackRegistry.get_ataque(id)
		if golpe.eh_dano():
			tipos_com_dano[golpe.tipo] = true
	for tipo: String in TabelaTipos.TIPOS:
		assert_true(tipos_com_dano.has(tipo), "tipo %s deveria ter golpe de dano" % tipo)


func test_ataque_inexistente_retorna_null() -> void:
	assert_null(AttackRegistry.get_ataque("nao_existe"))


func test_golpe_mais_forte_tem_menos_pp_que_o_basico() -> void:
	## O custo do golpe pesado agora é PP (antes era energia).
	var basico := AttackRegistry.get_ataque("tackle")
	var pesado := AttackRegistry.get_ataque("double_edge")
	assert_gt(pesado.poder, basico.poder)
	assert_lt(pesado.pp, basico.pp)
