extends GutTest
## Pokédex visual (W17, plano §4.5/§10.4): construção preguiçosa, um cartão por número,
## paginação, abas por geração e zona, filtros que não revelam, detalhe com visor 3D,
## evolução com "10 batalhas", exemplares n/10 e layout em 375×812, 812×375 e 1280×720.

const CadernoScreenScene := preload("res://ui/caderno_screen/caderno_screen.tscn")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela() -> CadernoScreen:
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	return tela


func _num(id: String) -> int:
	return CreatureRegistry.get_creature(id).numero_dex


func test_um_numero_por_entrada_e_formas_juntas() -> void:
	var nums := IndicePokedex.numeros()
	assert_eq(nums.size(), 1025)
	assert_eq(nums[0], 1)
	assert_eq(nums[-1], 1025)
	var total := 0
	for g in range(1, 10):
		total += IndicePokedex.numeros_da_geracao(g).size()
		assert_lte(
			IndicePokedex.numeros_da_geracao(g).size(),
			CadernoScreen.PAGINA,
			"geração %d numa página" % g
		)
	assert_eq(total, 1025)
	var charizard := IndicePokedex.ids_do_numero(6)
	assert_eq(charizard[0], "charizard", "forma-base primeiro")
	assert_has(charizard, "charizard_mega_x")
	assert_eq(IndicePokedex.ids_do_numero(194)[0], "wooper", "Wooper de Paldea fica como forma")


func test_construcao_preguicosa_e_abertura_rapida() -> void:
	CatalogoPokemon.especies()  ## no jogo o catálogo já está carregado ao abrir
	var tela := _tela()
	assert_eq(tela.get_child_count(), 0, "nada é montado antes de abrir")
	var inicio := Time.get_ticks_msec()
	tela.mostrar_aba("todas")
	tela._abrir()
	var gasto := Time.get_ticks_msec() - inicio
	var grade: GridContainer = tela.find_child("Grade", true, false)
	assert_lte(grade.get_child_count(), CadernoScreen.PAGINA, "no máximo uma página de cartões")
	assert_lt(gasto, 2500, "abrir com 1270 entradas leva %d ms" % gasto)
	inicio = Time.get_ticks_msec()
	tela.mostrar_aba("g5")
	assert_lt(Time.get_ticks_msec() - inicio, 1500, "trocar de aba reaproveita os cartões")
	assert_eq(grade.get_child_count(), CadernoScreen.PAGINA, "nenhum cartão novo além da página")


func test_paginacao_da_aba_todas() -> void:
	var tela := _tela()
	tela._abrir()
	tela.mostrar_aba("todas")
	assert_eq(tela.total_paginas(), 7)
	assert_eq(tela.numeros_exibidos().size(), CadernoScreen.PAGINA)
	assert_eq(tela.numeros_exibidos()[0], 1)
	tela.ir_para_pagina(6)
	assert_eq(tela.numeros_exibidos().size(), 1025 - 6 * CadernoScreen.PAGINA)
	assert_eq(tela.numeros_exibidos()[0], 6 * CadernoScreen.PAGINA + 1)
	tela.ir_para_pagina(99)
	assert_eq(tela.pagina, 6, "não passa da última")
	tela.mostrar_aba("g1")
	assert_eq(tela.total_paginas(), 1)
	assert_false((tela.find_child("Paginador", true, false) as Control).visible)


func test_aba_de_zona_mostra_os_selvagens_do_ginasio() -> void:
	var tela := _tela()
	tela._abrir()
	var tipo := IndicePokedex.zonas()[0]
	tela.mostrar_aba("z:" + tipo)
	var esperados := IndicePokedex.numeros_da_zona(tipo)
	assert_gt(esperados.size(), 0)
	assert_eq(tela.numeros_exibidos(), esperados)
	assert_string_contains((tela.find_child("Resumo", true, false) as Label).text, "Zona 1")


func test_estados_e_contadores() -> void:
	CadernoRegistro.registrar_vista("charizard_mega_x")  ## só a forma: o número conta como visto
	CadernoRegistro.registrar_capturada("bulbasaur")
	assert_eq(IndicePokedex.estado(6), "encontrado")
	assert_eq(IndicePokedex.id_exibido(6), "charizard_mega_x")
	assert_eq(IndicePokedex.estado(1), "capturado")
	assert_eq(IndicePokedex.estado(2), "nao_descoberto")
	var c := IndicePokedex.contagem(IndicePokedex.numeros_da_geracao(1))
	assert_eq(c, {"vistos": 2, "capturados": 1, "total": 151})
	var tela := _tela()
	tela._abrir()
	var contadores := (tela.find_child("Contadores", true, false) as Label).text
	assert_string_contains(contadores, "Vistos 2 · Capturados 1/1025")


func test_filtros_de_estado_tipo_forma_e_busca() -> void:
	CadernoRegistro.registrar_vista("charizard")
	CadernoRegistro.registrar_vista("pikachu")
	CadernoRegistro.registrar_capturada("squirtle")
	var tela := _tela()
	tela._abrir()
	tela.mostrar_aba("g1")
	tela.filtrar("descoberto")
	assert_eq(tela.numeros_exibidos(), [6, 7, 25] as Array[int])
	tela.filtrar("encontrado")
	assert_eq(tela.numeros_exibidos(), [6, 25] as Array[int])
	tela.filtrar("nao_descoberto")
	assert_eq(tela.numeros_exibidos().size(), 148)
	tela.filtrar("todos")
	tela.filtrar_tipo("fire")
	assert_eq(tela.numeros_exibidos(), [6] as Array[int], "Charmander não visto não aparece")
	tela.filtrar_tipo("")
	tela.filtrar_forma("mega")
	assert_eq(tela.numeros_exibidos(), [6] as Array[int], "Venusaur tem Mega mas não foi visto")
	tela.filtrar_forma("todas")
	tela.buscar("pika")
	assert_eq(tela.numeros_exibidos(), [25] as Array[int])
	tela.buscar("raichu")
	assert_eq(tela.numeros_exibidos(), [] as Array[int], "busca não revela quem não foi visto")


func test_disponivel_para_captura_segue_as_zonas_abertas() -> void:
	IndicePokedex.recalcular()
	var selvagens := CreatureRegistry.ids_selvagens()
	assert_gt(selvagens.size(), 0)
	var num := _num(selvagens[0])
	assert_true(IndicePokedex.passa_no_estado(num, "disponivel"))
	assert_false(IndicePokedex.passa_no_estado(num, "indisponivel"))
	assert_false(IndicePokedex.disponivel(150), "Mewtwo nunca nasce solto")


func test_cartao_oculto_nao_revela_nada() -> void:
	var tela := _tela()
	tela._abrir()
	tela.mostrar_aba("g1")
	var cartao := tela.cartao(25)
	assert_eq(cartao.resumo(), "#025\n???")
	assert_false(cartao.tooltip_text.contains("Pikachu"))
	assert_false(tela.abrir_detalhe(25), "não visto não abre detalhe")
	assert_false(tela.detalhe_aberto())


func test_detalhe_abre_com_visor_formas_e_fecha_com_esc() -> void:
	CadernoRegistro.registrar_capturada("charizard")
	var tela := _tela()
	GameState.mudar_estado(GameState.State.PLAYING)
	tela._abrir()
	tela.mostrar_aba("g1")
	tela.cartao(6).pressed.emit()
	assert_true(tela.detalhe_aberto())
	var detalhe := tela.detalhe()
	assert_eq(detalhe.especie_id, "charizard")
	assert_not_null(detalhe.visor().corpo, "visor 3D com o corpo")
	var abas := detalhe.find_child("AbasFormas", true, false) as HFlowContainer
	assert_eq(abas.get_child_count(), IndicePokedex.ids_do_numero(6).size())
	assert_true((abas.get_node("charizard_mega_x") as Button).disabled, "forma não vista travada")
	assert_eq((abas.get_node("charizard_mega_x") as Button).text, "???")
	var esc := InputEventAction.new()
	esc.action = "pausar"
	esc.pressed = true
	get_viewport().push_input(esc)
	assert_false(tela.detalhe_aberto(), "1º Esc volta para a grade")
	assert_true(tela.visible)
	get_viewport().push_input(esc)
	assert_false(tela.visible, "2º Esc fecha a Pokédex")


func test_trocar_forma_e_animar_no_visor() -> void:
	CadernoRegistro.registrar_vista("charizard")
	CadernoRegistro.registrar_vista("charizard_mega_x")
	var tela := _tela()
	tela._abrir()
	tela.abrir_detalhe(6)
	var detalhe := tela.detalhe()
	var abas := detalhe.find_child("AbasFormas", true, false) as HFlowContainer
	(abas.get_node("charizard_mega_x") as Button).pressed.emit()
	assert_eq(detalhe.especie_id, "charizard_mega_x")
	var visor := detalhe.visor()
	assert_eq(visor.corpo.def.especie_id, "charizard_mega_x")
	for nome: String in ["idle", "walk", "feliz", "grito"]:
		(detalhe.find_child(nome, true, false) as Button).pressed.emit()
	var antes := (visor.find_child("Pivo", true, false) as Node3D).rotation.y
	visor.girar(0.5)
	assert_almost_eq(
		(visor.find_child("Pivo", true, false) as Node3D).rotation.y, antes + 0.5, 0.001
	)
	visor.aproximar(100.0)
	assert_eq(visor.zoom, VisorPokemon.ZOOM_MAX)
	visor.aproximar(0.0001)
	assert_eq(visor.zoom, VisorPokemon.ZOOM_MIN)


func test_evolucao_em_linha_com_metodo_e_10_batalhas() -> void:
	CadernoRegistro.registrar_vista("ivysaur")
	var passos := DetalhePokedex.passos_da_cadeia("ivysaur")
	assert_eq(passos.size(), 2)
	assert_eq(passos[0]["de"], "bulbasaur")
	assert_eq(passos[0]["para"], "ivysaur")
	assert_eq(passos[0]["metodo"], "nível 16")
	var eevee := DetalhePokedex.passos_da_cadeia("eevee")
	assert_gt(eevee.size(), 1, "Eevee ramifica")
	for passo: Dictionary in eevee:
		assert_eq(passo["de"], "eevee")
	var tela := _tela()
	tela._abrir()
	tela.abrir_detalhe(2)
	var evolucao := tela.detalhe().find_child("Evolucao", true, false) as VBoxContainer
	assert_eq(evolucao.get_child_count(), 2)
	var textos := ""
	for label: Node in evolucao.find_children("*", "Label", true, false):
		textos += (label as Label).text + "|"
	assert_string_contains(textos, "10 batalhas selvagens")
	assert_string_contains(textos, "Ivysaur")
	assert_string_contains(textos, "???", "Venusaur não visto")


func test_exemplares_com_n_de_10_e_elegivel() -> void:
	var novo := CreatureInstance.new("bulbasaur", 5)
	novo.batalhas_selvagens = 7
	var pronto := CreatureInstance.new("bulbasaur", 16)
	pronto.batalhas_selvagens = 10
	var final := CreatureInstance.new("venusaur", 40)
	GameState.equipe_cubelins = [novo, pronto] as Array[CreatureInstance]
	GameState.deposito_cubelins = [final] as Array[CreatureInstance]
	var linhas := DetalhePokedex.linhas_exemplares("bulbasaur")
	assert_eq(linhas.size(), 2)
	assert_string_contains(linhas[0], "7/10 batalhas")
	assert_false(linhas[0].contains("Elegível"))
	assert_string_contains(linhas[1], "10/10 batalhas · Elegível")
	assert_false(DetalhePokedex.linhas_exemplares("venusaur")[0].contains("Elegível"), "não evolui")


func _tela_na_janela(tamanho: Vector2i) -> CadernoScreen:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	janela.add_child(tela)
	return tela


func _assert_cabe(tamanho: Vector2i) -> void:
	CadernoRegistro.registrar_capturada("charizard")
	var tela := _tela_na_janela(tamanho)
	tela._abrir()
	tela.mostrar_aba("g1")
	await get_tree().process_frame
	await get_tree().process_frame
	var area := Rect2(Vector2.ZERO, Vector2(tamanho))
	var painel := (tela.find_child("Painel", true, false) as Control).get_global_rect()
	assert_true(area.encloses(painel), "%s: painel %s" % [tamanho, painel])
	var fechar: Button = tela.find_child("BotaoFechar", true, false)
	assert_true(area.encloses(fechar.get_global_rect()), "%s: Fechar visível" % tamanho)
	assert_gte(fechar.size.y, 44.0, "alvo de toque")
	var grade: GridContainer = tela.find_child("Grade", true, false)
	assert_gte(grade.columns, 3, "%s: ao menos 3 colunas" % tamanho)
	assert_lte(grade.get_global_rect().end.x, painel.end.x, "%s: grade sem corte" % tamanho)
	var rolagem: Control = tela.find_child("Rolagem", true, false)
	assert_gte(rolagem.size.y, 120.0, "%s: sobra espaço para os cartões" % tamanho)
	tela.abrir_detalhe(6)
	await get_tree().process_frame
	await get_tree().process_frame
	var voltar: Button = tela.detalhe().find_child("BotaoVoltar", true, false)
	assert_true(area.encloses(voltar.get_global_rect()), "%s: Voltar visível" % tamanho)
	assert_lte(
		tela.detalhe().get_global_rect().end.x, painel.end.x, "%s: detalhe sem corte" % tamanho
	)


func test_cabe_no_celular_em_pe() -> void:
	await _assert_cabe(Vector2i(375, 812))


func test_cabe_no_celular_deitado() -> void:
	await _assert_cabe(Vector2i(812, 375))


func test_cabe_em_paisagem_1280() -> void:
	await _assert_cabe(Vector2i(1280, 720))
