extends GutTest
## Ver docs/04-ROADMAP.md F5 — critério "fechar e voltar: mundo/posição/
## inventário intactos". Exercita o código real do menu.gd (não atalhos),
## ponta a ponta: Novo Jogo -> joga -> Salva -> Sair -> Continuar.

const MainScene := preload("res://scenes/main.tscn")
const MenuScene := preload("res://scenes/menu.tscn")

var _tinha_save: bool = false
var _conteudo_save: String = ""
var _tinha_backup: bool = false
var _conteudo_backup: String = ""


func before_each() -> void:
	DesbloqueioDificuldade.caminho = PastaUsuario.caminho("dificuldades_teste.json")
	_tinha_save = FileAccess.file_exists(SaveManager.SAVE_PATH)
	if _tinha_save:
		_conteudo_save = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.READ).get_as_text()
	_tinha_backup = FileAccess.file_exists(SaveManager.BACKUP_PATH)
	if _tinha_backup:
		_conteudo_backup = FileAccess.open(SaveManager.BACKUP_PATH, FileAccess.READ).get_as_text()
	_remover_se_existir(SaveManager.SAVE_PATH)
	_remover_se_existir(SaveManager.BACKUP_PATH)


func after_each() -> void:
	_remover_se_existir(SaveManager.SAVE_PATH)
	_remover_se_existir(SaveManager.BACKUP_PATH)
	if _tinha_save:
		FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE).store_string(_conteudo_save)
	if _tinha_backup:
		FileAccess.open(SaveManager.BACKUP_PATH, FileAccess.WRITE).store_string(_conteudo_backup)
	## A troca de cena real (change_scene_to_file) acontece no fim do quadro;
	## sem descartar a cena que sobra, ela fica na árvore até o fim da suíte e
	## recebe input/muda o GameState no meio dos testes seguintes.
	await get_tree().process_frame
	await get_tree().process_frame
	if get_tree().current_scene != null:
		get_tree().unload_current_scene()
	GameState.veio_de_continuar = false
	GameState.delta_blocos_carregado = {}
	if FileAccess.file_exists(DesbloqueioDificuldade.caminho):
		DirAccess.remove_absolute(DesbloqueioDificuldade.caminho)
	DesbloqueioDificuldade.caminho = DesbloqueioDificuldade.CAMINHO_PADRAO


func _remover_se_existir(caminho: String) -> void:
	if FileAccess.file_exists(caminho):
		DirAccess.remove_absolute(caminho)


func _drenar_fila(main_instance: Node3D) -> void:
	var cm: ChunkManager = main_instance.get_node("ChunkManager")
	while cm.tem_chunks_pendentes():
		cm._process(0.0)


func test_ciclo_completo_novo_jogo_salvar_sair_continuar() -> void:
	# 1) Menu real: "Novo Jogo" (código de verdade do menu.gd)
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	assert_true(
		menu.get_node("VBox/BotaoContinuar").disabled, "sem save, Continuar começa desabilitado"
	)
	menu._ao_novo_jogo()
	menu.iniciar_aventura(Campanha.FACIL)
	remove_child(menu)
	menu.free()

	var seed_da_partida: int = GameState.seed_atual

	# 2) Joga: mundo instanciado de verdade, edita bloco, ganha item
	var main1 := MainScene.instantiate()
	add_child_autofree(main1)
	_drenar_fila(main1)
	var cm1: ChunkManager = main1.get_node("ChunkManager")
	cm1.set_block(Vector3i(7, 40, 7), 3)
	GameState.inventario_mochila.adicionar("tronco", 5)
	## A semente é sorteada: em ~19% delas (70, 35, 70) fica dentro do terreno e
	## o Player.desencalhar() do carregamento (QA-021) sobe o jogador. A posição
	## salva é a primeira livre (pés e cabeça no ar) a partir de y 35.
	var pes := 34
	while (
		BlockRegistry.e_solido(cm1.get_block(Vector3i(70, pes, 70)))
		or BlockRegistry.e_solido(cm1.get_block(Vector3i(70, pes + 1, 70)))
	):
		pes += 1
	var posicao_jogador := Vector3(70.0, float(pes) + 1.0, 70.0)
	main1.get_node("Player").global_position = posicao_jogador

	# 3) Salva de verdade (SaveManager real)
	main1.call("salvar_jogo")
	remove_child(main1)
	main1.free()

	# 4) "Sai pro menu": zera tudo em memória (simula reiniciar o processo)
	GameState.reiniciar_para_novo_jogo()
	assert_ne(
		GameState.seed_atual, seed_da_partida, "seed deveria ter mudado (simulando estado limpo)"
	)

	# 5) Menu de novo: agora "Continuar" deve estar disponível e usar o código real
	var menu2 := MenuScene.instantiate()
	add_child_autofree(menu2)
	assert_false(
		menu2.get_node("VBox/BotaoContinuar").disabled, "com save, Continuar deveria habilitar"
	)
	menu2._ao_continuar()
	remove_child(menu2)
	menu2.free()

	assert_eq(GameState.seed_atual, seed_da_partida, "seed deveria voltar a ser a da partida salva")
	assert_true(GameState.veio_de_continuar)

	# 6) Novo main.tscn "reaberto": delta e posição devem vir do save
	var main2 := MainScene.instantiate()
	add_child_autofree(main2)
	## Geração de chunk é time-sliced (ADR-026) — drenar a fila dispara
	## mundo_gerado -> main.gd aplica o delta salvo e Player reposiciona pra
	## GameState.posicao_salva. Nada disso existe antes de drenar.
	_drenar_fila(main2)
	var cm2: ChunkManager = main2.get_node("ChunkManager")
	assert_eq(cm2.get_block(Vector3i(7, 40, 7)), 3, "edição salva deveria estar de volta")
	assert_eq(GameState.inventario_mochila.contar("tronco"), 5, "inventário deveria estar intacto")

	var player2: Player = main2.get_node("Player")
	assert_eq(player2.global_position, posicao_jogador, "player deveria voltar pra posição salva")


func test_bau_com_itens_sobrevive_a_salvar_sair_continuar() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	menu._ao_novo_jogo()
	menu.iniciar_aventura(Campanha.FACIL)
	remove_child(menu)
	menu.free()

	var main1 := MainScene.instantiate()
	add_child_autofree(main1)
	_drenar_fila(main1)
	var chave := GameState.chave_posicao(Vector3i(9, 40, 9))
	GameState.obter_bau(chave).adicionar("carvao", 6)

	main1.call("salvar_jogo")
	remove_child(main1)
	main1.free()

	GameState.reiniciar_para_novo_jogo()

	var menu2 := MenuScene.instantiate()
	add_child_autofree(menu2)
	menu2._ao_continuar()
	remove_child(menu2)
	menu2.free()

	assert_eq(
		GameState.obter_bau(chave).contar("carvao"),
		6,
		"conteúdo do baú deveria sobreviver ao save/continue"
	)


func test_tocha_colocada_reacende_ao_continuar() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	menu._ao_novo_jogo()
	menu.iniciar_aventura(Campanha.FACIL)
	remove_child(menu)
	menu.free()

	var main1 := MainScene.instantiate()
	add_child_autofree(main1)
	_drenar_fila(main1)
	var cm1: ChunkManager = main1.get_node("ChunkManager")
	cm1.set_block(Vector3i(8, 40, 8), 9)  # tocha

	main1.call("salvar_jogo")
	remove_child(main1)
	main1.free()

	GameState.reiniciar_para_novo_jogo()

	var menu2 := MenuScene.instantiate()
	add_child_autofree(menu2)
	menu2._ao_continuar()
	remove_child(menu2)
	menu2.free()

	var main2 := MainScene.instantiate()
	add_child_autofree(main2)
	_drenar_fila(main2)

	## Não conta filhos totais: o mundo real pode ter tochas naturais de
	## caverna (F11) além da que este teste colocou — checa só a nossa.
	var gerenciador: TorchLightManager = main2.get_node("TorchLightManager")
	var chave := GameState.chave_posicao(Vector3i(8, 40, 8))
	assert_true(gerenciador._luzes.has(chave), "tocha salva deveria reacender ao continuar")


func test_equipe_e_deposito_de_cubelins_sobrevivem_a_salvar_sair_continuar() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	menu._ao_novo_jogo()
	menu.iniciar_aventura(Campanha.FACIL)
	remove_child(menu)
	menu.free()

	var main1 := MainScene.instantiate()
	add_child_autofree(main1)
	_drenar_fila(main1)

	var pedrolim := CreatureInstance.new("geodude", 7)
	pedrolim.xp = 42
	pedrolim.vida_atual = 3
	GameState.adicionar_cubelin(pedrolim)
	for i in range(GameState.MAX_EQUIPE):
		GameState.adicionar_cubelin(CreatureInstance.new("budew", 1))

	main1.call("salvar_jogo")
	remove_child(main1)
	main1.free()

	GameState.reiniciar_para_novo_jogo()

	var menu2 := MenuScene.instantiate()
	add_child_autofree(menu2)
	menu2._ao_continuar()
	remove_child(menu2)
	menu2.free()

	assert_eq(GameState.equipe_cubelins.size(), GameState.MAX_EQUIPE)
	assert_eq(GameState.deposito_cubelins.size(), 1)

	var restaurado: CreatureInstance = GameState.equipe_cubelins[0]
	assert_eq(restaurado.especie_id, "geodude")
	assert_eq(restaurado.nivel, 7)
	assert_eq(restaurado.xp, 42)
	assert_eq(restaurado.vida_atual, 3)


func test_novo_jogo_pede_dificuldade_e_confirma_antes_de_substituir() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	menu._ao_novo_jogo()
	var tela: Node = menu.get_node("TelaDificuldade")
	assert_not_null(tela, "sem save, Novo Jogo abre a escolha de dificuldade")
	assert_true(tela is TelaDificuldade, "a arte do Modo Aventura (ADR-047)")
	assert_eq([(tela as Control).anchor_right, (tela as Control).anchor_bottom], [1.0, 1.0])
	menu.iniciar_aventura(Campanha.DIFICIL)
	assert_eq(GameState.campanha.dificuldade, Campanha.DIFICIL)
	assert_eq(GameState.campanha.sequencia[0], "normal")
	remove_child(menu)
	menu.free()
	await get_tree().process_frame
	SaveManager.salvar({"seed": GameState.seed_atual, "schema_version": SaveManager.SCHEMA_VERSION})
	var semente_salva := GameState.seed_atual
	var menu2 := MenuScene.instantiate()
	add_child_autofree(menu2)
	menu2._ao_novo_jogo()
	assert_eq(GameState.seed_atual, semente_salva, "só pergunta; nada é substituído ainda")
	var painel2: CenterContainer = menu2.get_node("PainelEscolhas")
	var pergunta: Label = painel2.get_child(0).get_child(0).get_child(0)
	assert_string_contains(pergunta.text, "Tem certeza")


## ADR-047: Médio bloqueado não inicia nada; Voltar fecha a tela sem tocar no
## save; com o Fácil concluído o Médio inicia pela mesma tela.
func test_tela_de_dificuldade_respeita_desbloqueio_e_voltar_preserva_o_save() -> void:
	SaveManager.salvar({"seed": 99, "schema_version": SaveManager.SCHEMA_VERSION})
	var antes := FileAccess.get_file_as_string(SaveManager.SAVE_PATH)
	GameState.campanha = Campanha.new()
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	menu._escolher_dificuldade()
	var tela: TelaDificuldade = menu.get_node("TelaDificuldade")
	(tela.find_child("Area_" + Campanha.MEDIA, true, false) as Button).pressed.emit()
	assert_false(GameState.campanha.ativa(), "Médio bloqueado não inicia campanha")
	assert_string_contains(tela.aviso_visivel(), "modo Fácil")
	(tela.find_child("Area_voltar", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_false(is_instance_valid(tela), "Voltar fecha a tela")
	assert_eq(FileAccess.get_file_as_string(SaveManager.SAVE_PATH), antes, "save intacto")
	## Sem save, iniciar não arquiva nada em user://saves/legado.
	_remover_se_existir(SaveManager.SAVE_PATH)
	DesbloqueioDificuldade.registrar(Campanha.FACIL)
	menu._escolher_dificuldade()
	var tela2: TelaDificuldade = menu.get_node("TelaDificuldade")
	(tela2.find_child("Area_" + Campanha.MEDIA, true, false) as Button).pressed.emit()
	assert_eq(GameState.campanha.dificuldade, Campanha.MEDIA, "liberado, o Médio inicia")
