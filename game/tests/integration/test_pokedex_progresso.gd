extends GutTest
## Pokédex como progressão (ADR-043): estados, busca, ficha e prêmios únicos.

const CadernoScreenScene := preload("res://ui/caderno_screen/caderno_screen.tscn")


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _capturar_n(n: int) -> void:
	var ids := CadernoScreen.ids_em_ordem()
	for i in range(n):
		CadernoRegistro.registrar_capturada(ids[i])


func test_quatro_estados() -> void:
	assert_eq(CadernoRegistro.estado("eevee"), "desconhecido")
	CadernoRegistro.registrar_vista("eevee")
	assert_eq(CadernoRegistro.estado("eevee"), "avistado")
	CadernoRegistro.registrar_capturada("eevee")
	assert_eq(CadernoRegistro.estado("eevee"), "capturado")
	var eevee := CreatureInstance.new("eevee", 10)
	eevee.evoluir_para("glaceon")
	assert_eq(CadernoRegistro.estado("glaceon"), "evoluido")


func test_busca_so_entre_vistas() -> void:
	assert_false(CadernoScreen.passa_na_busca("snorlax", "snor"), "não revela quem não viu")
	CadernoRegistro.registrar_vista("snorlax")
	assert_true(CadernoScreen.passa_na_busca("snorlax", "snor"))
	assert_true(CadernoScreen.passa_na_busca("snorlax", "143"))
	assert_false(CadernoScreen.passa_na_busca("snorlax", "eevee"))


func test_filtros_novos() -> void:
	CadernoRegistro.registrar_vista("snorlax")
	assert_true(CadernoScreen.passa_no_filtro("eevee", "nao_encontradas"))
	assert_false(CadernoScreen.passa_no_filtro("snorlax", "nao_encontradas"))
	assert_false(CadernoScreen.passa_no_filtro("snorlax", "evoluidas"))


func test_ficha_tem_habitat_cadeia_base_e_golpes() -> void:
	CadernoRegistro.registrar_vista("charmander")
	var texto := CadernoScreen.texto_detalhe("charmander")
	for trecho: String in ["Onde vive:", "Cadeia: Charmander → ???", "Base: PS 39", "Golpes:"]:
		assert_string_contains(texto, trecho)


func test_cadeia_ramificada_do_eevee() -> void:
	for id: String in ["eevee", "espeon", "umbreon", "sylveon", "glaceon"]:
		CadernoRegistro.registrar_vista(id)
	var cadeia := CadernoScreen.cadeia_evolutiva("glaceon")
	assert_eq(cadeia[0], "Eevee")
	assert_string_contains(cadeia[1], "Glaceon")
	assert_string_contains(cadeia[1], "Umbreon")


func test_marco_de_10_paga_uma_vez_so() -> void:
	_capturar_n(9)
	assert_eq(GameState.moedas, 0)
	_capturar_n(10)
	assert_eq(GameState.moedas, 200)
	assert_eq(Bolsa.contar("grande_bola"), 5)
	assert_true(GameState.campanha.recompensas_recebidas.has("pokedex_10"))
	assert_eq(RecompensasPokedex.verificar(), [] as Array[String], "não paga de novo")
	assert_eq(GameState.moedas, 200)


func test_marco_sobrevive_ao_save_da_campanha() -> void:
	_capturar_n(10)
	var volta := Campanha.carregar_serializado(GameState.campanha.serializar())
	GameState.campanha = volta
	assert_eq(RecompensasPokedex.verificar(), [] as Array[String])


func test_bola_mestra_so_no_marco_de_50() -> void:
	_capturar_n(49)
	assert_eq(Bolsa.contar("bola_mestra"), 0)
	_capturar_n(50)
	assert_eq(Bolsa.contar("bola_mestra"), 1)
	RecompensasPokedex.verificar()
	assert_eq(Bolsa.contar("bola_mestra"), 1)


func test_criativo_nao_ganha_premio() -> void:
	ModoCriativo.iniciar(Campanha.new())
	_capturar_n(10)
	assert_eq(GameState.moedas, 0)
	assert_false(GameState.campanha.recompensas_recebidas.has("pokedex_10"))


func test_tela_mostra_selo_evoluido_e_busca_filtra() -> void:
	CadernoRegistro.registrar_capturada("eevee")
	CreatureInstance.new("eevee", 10).evoluir_para("glaceon")
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	tela._abrir()
	var grade: GridContainer = tela.get_node("Control/Painel/Margem/VBox/Rolagem/Grade")
	assert_string_contains((grade.get_node("glaceon") as Button).text, "Evoluído")
	(tela.find_child("Busca", true, false) as LineEdit).text = "glac"
	tela._atualizar()
	assert_true((grade.get_node("glaceon") as Button).visible)
	assert_false((grade.get_node("eevee") as Button).visible)
