extends GutTest
## Modo Criativo (D5, D9, D13): save próprio, blocos sem fim, voo sem carga,
## ginásios só os liberados na Aventura (o Normal desde o começo), sem prêmios.


func after_each() -> void:
	SaveManager.modo_criativo = false
	GameState.reiniciar_para_novo_jogo()


func test_criativo_comeca_com_estoque_de_cada_bloco_colocavel() -> void:
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, 1)
	ModoCriativo.iniciar(campanha)
	assert_true(ModoCriativo.ativo())
	for item_id: String in ItemRegistry.todos_os_ids():
		var def := ItemRegistry.get_item(item_id)
		if def.bloco_id == BlockRegistry.AR_ID:
			continue
		var total := (
			GameState.inventario_mochila.contar(item_id)
			+ GameState.inventario_hotbar.contar(item_id)
		)
		assert_gt(total, 0, "falta o bloco %s" % item_id)


func test_novo_jogo_volta_para_a_aventura() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.reiniciar_para_novo_jogo(Campanha.MEDIA)
	assert_false(ModoCriativo.ativo())
	assert_eq(GameState.campanha.dificuldade, Campanha.MEDIA)
	assert_eq(GameState.moedas, 0)


func test_voo_no_criativo_nao_gasta_carga() -> void:
	var poderes := Poderes.new()
	poderes.infinito = true
	poderes.voando = true
	poderes.atualizar(60.0)
	assert_true(poderes.voando)
	assert_eq(poderes.carga, Poderes.CARGA_MAXIMA)


func test_save_do_criativo_usa_arquivo_proprio() -> void:
	SaveManager.modo_criativo = true
	assert_eq(SaveManager._principal(), SaveManager.CRIATIVO_PATH)
	assert_eq(SaveManager._backup(), SaveManager.CRIATIVO_BACKUP_PATH)
	SaveManager.modo_criativo = false
	assert_eq(SaveManager._principal(), SaveManager.SAVE_PATH)


func test_validador_aceita_campos_novos_e_recusa_tipos_errados() -> void:
	var versao := SaveManager.SCHEMA_VERSION
	var bom := {"seed": 1, "modo": "criativo", "moedas": 10, "campanha": {}}
	assert_eq(ValidadorSave.avaliar(bom, versao), ValidadorSave.Resultado.VALIDO)
	var moedas_texto := {"seed": 1, "moedas": "dez"}
	assert_eq(
		ValidadorSave.avaliar(moedas_texto, versao), ValidadorSave.Resultado.ESTRUTURA_INVALIDA
	)
	var campanha_lista := {"seed": 1, "campanha": []}
	assert_eq(
		ValidadorSave.avaliar(campanha_lista, versao), ValidadorSave.Resultado.ESTRUTURA_INVALIDA
	)


func test_no_criativo_o_normal_fica_liberado_desde_o_comeco() -> void:
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, 3)
	ModoCriativo.iniciar(campanha)
	assert_true(GinasiosScreen.pode_desafiar_lider("normal"))
	assert_false(GinasiosScreen.pode_desafiar_lider(campanha.sequencia[1]))


func test_na_aventura_o_normal_exige_os_treinadores() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	assert_false(GinasiosScreen.pode_desafiar_lider("normal"))


func test_hud_mostra_moedas_na_aventura_e_criativo_no_criativo() -> void:
	var hud_script: GDScript = load("res://ui/hud/hud.gd")
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.moedas += 250
	assert_eq(hud_script.texto_moedas(), "250 moedas")
	GameState.moedas += -9999
	assert_eq(GameState.moedas, 0)
	GameState.modo = GameState.MODO_CRIATIVO
	assert_eq(hud_script.texto_moedas(), "Criativo")


func test_ultra_bola_e_bola_mestra_existem_e_capturam_melhor() -> void:
	for bola: String in ["ultra_bola", "bola_mestra"]:
		assert_not_null(ItemRegistry.get_item(bola), bola)
		assert_true(CaptureService.eh_bola(bola), bola)
	var alvo := CreatureInstance.new("snorlax", 40)
	var comum := CaptureService.chance_de_captura(alvo, CaptureService.bonus_da_bola("poke_bola"))
	var ultra := CaptureService.chance_de_captura(alvo, CaptureService.bonus_da_bola("ultra_bola"))
	assert_gt(ultra, comum)
	assert_almost_eq(
		CaptureService.chance_de_captura(alvo, CaptureService.bonus_da_bola("bola_mestra")),
		1.0,
		0.0001
	)


func test_criativo_libera_o_que_a_aventura_liberou() -> void:
	var campanha := Campanha.new()
	campanha.iniciar(Campanha.FACIL, 3)
	## O 2º é sempre o Pedra (ADR-060), com treinadores antes do líder.
	campanha.intermediarios_vencidos.assign(
		["theo", "marina", "rafael_normal", "helena", "rock_mineira", "rock_alpinista"]
	)
	campanha.registrar_vitoria("ginasio_normal", false)
	ModoCriativo.iniciar(campanha)
	assert_true(GinasiosScreen.pode_desafiar_lider(campanha.sequencia[1]))
	assert_false(GinasiosScreen.pode_desafiar_lider(campanha.sequencia[2]))
