extends GutTest
## Caderno de Cubelins (Ciclo 9, 9D): registro de espécies e tela.

const CadernoScreenScene := preload("res://ui/caderno_screen/caderno_screen.tscn")
const PauseScreenScene := preload("res://ui/pause_screen/pause_screen.tscn")


func before_each() -> void:
	GameState.especies_vistas = []
	GameState.especies_capturadas = []
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.especies_vistas = []
	GameState.especies_capturadas = []
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func test_acao_caderno_existe_com_tecla_j() -> void:
	var tem_j := false
	for evento in InputMap.action_get_events("caderno"):
		if evento is InputEventKey and evento.physical_keycode == KEY_J:
			tem_j = true
	assert_true(tem_j)


func test_todas_as_especies_do_catalogo_tem_descricao_e_numero() -> void:
	var ids := CreatureRegistry.todos_os_ids()
	assert_gte(ids.size(), 200)
	var numeros: Dictionary = {}
	for especie_id: String in ids:
		var def := CreatureRegistry.get_creature(especie_id)
		assert_ne(def.descricao, "", especie_id)
		assert_gt(def.numero_dex, 0, especie_id)
		numeros[def.numero_dex] = true
	assert_gte(numeros.size(), 200, "números da Pokédex distintos")


func test_batalha_iniciada_registra_vista() -> void:
	var criatura := Creature.new()
	criatura.especie = CreatureRegistry.get_creature("geodude")
	EventBus.battle_started.emit(criatura)
	criatura.free()
	assert_true(GameState.especies_vistas.has("geodude"))
	assert_false(GameState.especies_capturadas.has("geodude"))


func test_batalha_com_null_nao_quebra() -> void:
	EventBus.battle_started.emit(null)
	assert_eq(GameState.especies_vistas.size(), 0)


func test_captura_registra_vista_e_capturada_sem_duplicar() -> void:
	EventBus.creature_captured.emit("budew")
	EventBus.creature_captured.emit("budew")
	assert_eq(GameState.especies_vistas, ["budew"])
	assert_eq(GameState.especies_capturadas, ["budew"])


func test_presente_de_missao_registra_capturada() -> void:
	GameState.adicionar_cubelin(CreatureInstance.new("charmander", 4))
	assert_true(GameState.especies_capturadas.has("charmander"))
	assert_true(GameState.especies_vistas.has("charmander"))


func test_abrir_tela_entra_na_pilha_como_caderno() -> void:
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	tela._abrir()
	assert_true(tela.visible)
	assert_eq(GameState.telas_abertas, ["caderno"])
	tela._fechar()
	assert_eq(GameState.current_state, GameState.State.PLAYING)


## Auditoria QA-023: só J e o Fechar fechavam; diálogo e pausa fecham com Esc.
func test_esc_fecha_a_pokedex_e_nao_abre_a_pausa() -> void:
	## Mesma ordem do main.tscn: a pausa vem antes, o Esc chega primeiro na Pokédex.
	var pausa := PauseScreenScene.instantiate() as PauseScreen
	add_child_autofree(pausa)
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	GameState.mudar_estado(GameState.State.PLAYING)
	tela._abrir()
	var esc := InputEventAction.new()
	esc.action = "pausar"
	esc.pressed = true
	get_viewport().push_input(esc)
	assert_false(tela.visible, "Esc fecha a Pokédex")
	assert_false(pausa.visible, "o mesmo Esc não abre a pausa")
	assert_eq(GameState.telas_abertas, [] as Array[String])
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_grade_mostra_silhueta_vista_e_capturada() -> void:
	CadernoRegistro.registrar_vista("rookidee")
	CadernoRegistro.registrar_capturada("budew")
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	tela._abrir()
	tela.mostrar_aba("g1")
	## W17: um cartão por número, só a página exibida (a geração I inteira cabe numa).
	assert_eq(tela.numeros_exibidos(), IndicePokedex.numeros_da_geracao(1))
	var grade: GridContainer = tela.find_child("Grade", true, false)
	assert_string_contains((grade.get_node("geodude") as CartaoPokedex).resumo(), "???")
	tela.mostrar_aba("g8")
	var num_rookidee := CreatureRegistry.get_creature("rookidee").numero_dex
	var rookidee := (grade.get_node("rookidee") as CartaoPokedex).resumo()
	assert_string_contains(rookidee, "Rookidee")
	assert_string_contains(rookidee, "#%03d" % num_rookidee)
	tela.mostrar_aba("g4")
	assert_string_contains((grade.get_node("budew") as CartaoPokedex).resumo(), "Capturado")


func test_detalhe_mostra_descricao_e_evolucao_so_para_vista() -> void:
	assert_eq(CadernoScreen.texto_detalhe("geodude"), "Ainda não visto.")
	CadernoRegistro.registrar_vista("geodude")
	var texto := CadernoScreen.texto_detalhe("geodude")
	assert_string_contains(texto, "#074 Geodude")
	assert_string_contains(
		texto, "Tipo: %s/%s" % [TabelaTipos.nome("rock"), TabelaTipos.nome("ground")]
	)
	assert_string_contains(texto, CreatureRegistry.get_creature("geodude").descricao)
	assert_string_contains(texto, "Evolui para Graveler (nível 25).")
	assert_false(texto.contains("Capturado"))


func test_detalhe_de_forma_final_diz_que_nao_evolui() -> void:
	CadernoRegistro.registrar_capturada("gyarados")
	var texto := CadernoScreen.texto_detalhe("gyarados")
	assert_string_contains(texto, "Não evolui mais.")
	assert_string_contains(texto, "Capturado")


func test_migracao_save_sem_campos_novos_usa_padrao() -> void:
	var dados: Dictionary = {"especie_id": "budew", "nivel": 3}
	var instancia := CreatureInstance.carregar_serializado(dados)
	assert_eq(instancia.apelido, "")
	assert_eq(instancia.nome_exibido(), "Budew")
	assert_false(instancia.serializar().has("apelido"))


func test_pokedex_em_ordem_de_numero_e_rolavel() -> void:
	var ids := CadernoScreen.ids_em_ordem()
	assert_eq(ids.size(), CreatureRegistry.todos_os_ids().size())
	for i in range(1, ids.size()):
		assert_true(
			(
				CreatureRegistry.get_creature(ids[i - 1]).numero_dex
				<= CreatureRegistry.get_creature(ids[i]).numero_dex
			)
		)  ## <=: formas regionais repetem o número (Wooper de Paldea)
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	tela._abrir()
	assert_true(tela.find_child("Rolagem", true, false) is ScrollContainer)


func test_filtros_nao_revelam_quem_nao_foi_visto() -> void:
	CadernoRegistro.registrar_vista("rookidee")
	CadernoRegistro.registrar_capturada("budew")
	var geodude := CreatureRegistry.get_creature("geodude").numero_dex
	var rookidee := CreatureRegistry.get_creature("rookidee").numero_dex
	var budew := CreatureRegistry.get_creature("budew").numero_dex
	assert_true(IndicePokedex.passa_no_estado(geodude, "todos"))
	assert_false(IndicePokedex.passa_no_estado(geodude, "descoberto"))
	assert_false(IndicePokedex.passa_no_tipo(geodude, "rock"), "tipo de não visto fica oculto")
	assert_true(IndicePokedex.passa_no_tipo(rookidee, "flying"))
	assert_false(IndicePokedex.passa_no_estado(rookidee, "capturado"))
	assert_true(IndicePokedex.passa_no_estado(budew, "capturado"))
	var tela := CadernoScreenScene.instantiate() as CadernoScreen
	add_child_autofree(tela)
	tela._abrir()
	tela.mostrar_aba("todas")
	tela.filtrar("capturado")
	assert_eq(tela.numeros_exibidos(), [budew] as Array[int])
