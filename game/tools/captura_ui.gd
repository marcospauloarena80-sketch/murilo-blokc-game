extends GutTest
## Capturas das telas de menu (frente UI-DETALHE, 08/nov). Não é teste: abre
## cada tela numa SubViewport de 1280x720 e de 812x375, com uma foto do mundo
## por trás, e grava o PNG em docs/qa/consolidacao/capturas/ui/<pasta>/.
## Precisa de renderizador de verdade (sem --headless):
##   CAPTURA_UI_PASTA=depois godot --path . --rendering-driver opengl3 \
##     -s addons/gut/gut_cmdln.gd -gtest=res://tools/captura_ui.gd -gexit

const FUNDO: Texture2D = preload("res://assets/ui/menu_inicial_fundo.jpg")
const NPC: PackedScene = preload("res://entities/npcs/npc.tscn")
const DIALOGO: PackedScene = preload("res://ui/dialogue_screen/dialogue_screen.tscn")
const CADERNO: PackedScene = preload("res://ui/caderno_screen/caderno_screen.tscn")
const TAMANHOS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(812, 375)]

var _pasta: String = ""


func before_all() -> void:
	var sub := OS.get_environment("CAPTURA_UI_PASTA")
	if sub == "":
		sub = "antes"
	_pasta = ProjectSettings.globalize_path("res://").path_join(
		"../docs/qa/consolidacao/capturas/ui/" + sub
	)
	DirAccess.make_dir_recursive_absolute(_pasta)


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	GameState.moedas = 1250
	GameState.equipe_cubelins = [
		CreatureInstance.new("charmander", 14),
		CreatureInstance.new("pikachu", 11),
		CreatureInstance.new("bulbasaur", 9),
	]
	(GameState.equipe_cubelins[1] as CreatureInstance).vida_atual = 12
	GameState.deposito_cubelins = [CreatureInstance.new("eevee", 7)]
	GameState.especies_vistas = ["bulbasaur", "charmander", "squirtle", "pikachu", "eevee"]
	GameState.especies_capturadas = ["charmander", "pikachu", "bulbasaur", "eevee"]
	GameState.inventario_hotbar = InventoryModel.new(8)
	GameState.inventario_mochila = InventoryModel.new(24)
	for par: Array in [["poke_bola", 12], ["pocao_cura", 3], ["tocha", 16], ["picareta_pedra", 1]]:
		GameState.inventario_hotbar.adicionar(par[0], par[1])
	for par: Array in [["tronco", 23], ["pedra", 40], ["maca", 5], ["carvao", 9], ["tabua", 8]]:
		GameState.inventario_mochila.adicionar(par[0], par[1])


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _janela(tamanho: Vector2i) -> SubViewport:
	var janela := SubViewport.new()
	janela.size = tamanho
	janela.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child_autofree(janela)
	var mundo := TextureRect.new()
	mundo.texture = FUNDO
	mundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mundo.size = Vector2(tamanho)
	janela.add_child(mundo)
	return janela


func _gravar(janela: SubViewport, nome: String) -> void:
	for _i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := janela.get_texture().get_image()
	var arquivo := "%s/%s_%dx%d.png" % [_pasta, nome, janela.size.x, janela.size.y]
	img.save_png(arquivo)
	gut.p("CAPTURA " + arquivo)


func _capturar(nome: String, montar: Callable) -> void:
	for tamanho: Vector2i in TAMANHOS:
		var janela := _janela(tamanho)
		await montar.call(janela)
		await _gravar(janela, nome)
		janela.queue_free()
		GameState.telas_abertas.clear()
		GameState.mudar_estado(GameState.State.PLAYING)
		await get_tree().process_frame
	assert_true(true)


func test_tela_inicial() -> void:
	await _capturar(
		"tela_inicial",
		func(j: SubViewport) -> void:
			GameState.equipe_cubelins = []
			GameState.deposito_cubelins = []
			var tela := TelaInicial.new()
			j.add_child(tela)
			tela.abrir()
			tela.selecionar("charmander")
	)


func test_criador() -> void:
	await _capturar(
		"criador",
		func(j: SubViewport) -> void:
			GameState.mudar_estado(GameState.State.CHARACTER_CREATION)
			j.add_child(preload("res://ui/character_creator/character_creator.tscn").instantiate())
	)


func test_laboratorio() -> void:
	await _capturar(
		"laboratorio",
		func(j: SubViewport) -> void:
			var tela := (
				preload("res://ui/laboratorio_screen/laboratorio_screen.tscn").instantiate()
				as LaboratorioScreen
			)
			j.add_child(tela)
			tela._abrir()
	)


func test_mochila() -> void:
	await _capturar(
		"mochila",
		func(j: SubViewport) -> void:
			var tela := (
				preload("res://ui/inventory_screen/inventory_screen.tscn").instantiate()
				as InventoryScreen
			)
			j.add_child(tela)
			tela._abrir()
	)


func test_loja() -> void:
	await _capturar(
		"loja",
		func(j: SubViewport) -> void:
			var tela := LojaScreen.new()
			j.add_child(tela)
			tela.abrir()
	)


func test_caderno() -> void:
	await _capturar(
		"caderno",
		func(j: SubViewport) -> void:
			var tela := CADERNO.instantiate() as CadernoScreen
			j.add_child(tela)
			tela._abrir()
	)


func test_caderno_detalhe() -> void:
	await _capturar(
		"caderno_detalhe",
		func(j: SubViewport) -> void:
			var tela := CADERNO.instantiate() as CadernoScreen
			j.add_child(tela)
			tela._abrir()
			tela.abrir_detalhe(4)
	)


func test_pausa() -> void:
	await _capturar(
		"pausa",
		func(j: SubViewport) -> void:
			var tela := (
				preload("res://ui/pause_screen/pause_screen.tscn").instantiate() as PauseScreen
			)
			j.add_child(tela)
			tela._abrir()
	)


func test_opcoes() -> void:
	await _capturar(
		"opcoes",
		func(j: SubViewport) -> void:
			var tela := (
				preload("res://ui/options_screen/options_screen.tscn").instantiate()
				as OptionsScreen
			)
			tela.caminho_cfg = "user://captura_opcoes.cfg"
			j.add_child(tela)
			tela.abrir()
	)


func test_dialogo() -> void:
	await _capturar(
		"dialogo",
		func(j: SubViewport) -> void:
			var def := NpcDef.new()
			def.nome = "Professora Lina"
			def.linhas_dialogo = [
				"Olá, Murilo! Que bom te ver no laboratório. Seu parceiro parece animado hoje!",
				"Tudo bem?",
			]
			var npc := NPC.instantiate() as Npc
			j.add_child(npc)
			npc.configurar(def)
			var tela := DIALOGO.instantiate() as DialogueScreen
			j.add_child(tela)
			tela._abrir(npc)
	)


func test_insignias() -> void:
	await _capturar(
		"insignias",
		func(j: SubViewport) -> void:
			GameState.campanha.registrar_vitoria(Campanha.PREFIXO_GINASIO + "normal", false)
			var tela := InsigniasScreen.new()
			j.add_child(tela)
			tela.abrir()
	)


func test_hud() -> void:
	await _capturar(
		"hud",
		func(j: SubViewport) -> void:
			var hud: Hud = preload("res://ui/hud/hud.tscn").instantiate()
			j.add_child(hud)
			GameState.hotbar_selecionado = 1
	)


func test_menu_titulo() -> void:
	await _capturar(
		"menu_titulo",
		func(j: SubViewport) -> void:
			GameState.mudar_estado(GameState.State.MENU)
			j.add_child(preload("res://scenes/menu.tscn").instantiate())
	)


func test_dificuldade() -> void:
	await _capturar(
		"dificuldade",
		func(j: SubViewport) -> void:
			var tela := TelaDificuldade.new()
			tela.set_anchors_preset(Control.PRESET_FULL_RECT)
			j.add_child(tela)
	)


func test_dialogo_escolha() -> void:
	await _capturar(
		"dialogo_escolha",
		func(j: SubViewport) -> void:
			var def := NpcDef.new()
			def.nome = "Professora Lina"
			def.linhas_dialogo = ["Quer conhecer o laboratório?"]
			def.abre_laboratorio = true
			var npc := NPC.instantiate() as Npc
			j.add_child(npc)
			npc.configurar(def)
			var tela := DIALOGO.instantiate() as DialogueScreen
			j.add_child(tela)
			tela._abrir(npc)
	)
