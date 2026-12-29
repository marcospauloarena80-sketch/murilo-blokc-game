extends GutTest
## Escolha do Pokémon inicial (consolidação 08/nov): a TelaInicial abre sozinha
## no jogo novo, a escolha entra na equipe (companheiro), na Pokédex e no save,
## não dá para escolher de novo, o presente de inicial da missão de mineração
## não vem em dobro, saves antigos com Pokémon não veem a tela e o companheiro
## pode ser trocado no Laboratório.

const MenuScene := preload("res://scenes/menu.tscn")

var _tinha_save: bool = false
var _conteudo_save: String = ""


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	_tinha_save = FileAccess.file_exists(SaveManager.SAVE_PATH)
	if _tinha_save:
		_conteudo_save = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.READ).get_as_text()


func after_each() -> void:
	if FileAccess.file_exists(SaveManager.SAVE_PATH):
		DirAccess.remove_absolute(SaveManager.SAVE_PATH)
	if _tinha_save:
		FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE).store_string(_conteudo_save)
	GameState.veio_de_continuar = false
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.BOOT)


func _tela() -> TelaInicial:
	var tela := TelaInicial.new()
	add_child_autofree(tela)
	return tela


func test_jogo_novo_abre_a_tela_com_os_tres_iniciais() -> void:
	var tela := _tela()
	await wait_process_frames(3)
	assert_true(tela.aberta, "abre sozinha em PLAYING")
	assert_true(tela.visible)
	assert_eq(GameState.current_state, GameState.State.PAUSED, "pausa o jogo por baixo")
	assert_eq(tela.visores.keys().size(), 3)
	for id: String in ["bulbasaur", "charmander", "squirtle"]:
		var visor := tela.visores[id] as VisorPokemon
		assert_not_null(visor.corpo, "%s em 3D (CorpoPokemon)" % id)
	tela.selecionar("squirtle")
	assert_string_contains(tela._descricao.text, "Squirtle")
	assert_string_contains(tela._descricao.text, "Água")
	assert_string_contains(tela._descricao.text, "casco", "descrição PT-BR do catálogo")


func test_escolher_entra_na_equipe_pokedex_e_fecha() -> void:
	var tela := _tela()
	await wait_process_frames(3)
	watch_signals(tela)
	tela.selecionar("bulbasaur")
	tela.pedir_confirmacao()
	assert_true(tela._confirmacao.visible, "pede confirmação antes")
	assert_eq(GameState.equipe_cubelins.size(), 0, "nada muda antes de confirmar")
	tela.confirmar()
	assert_signal_emitted_with_parameters(tela, "escolhido", ["bulbasaur"])
	assert_false(tela.aberta)
	assert_eq(GameState.equipe_cubelins.size(), 1)
	assert_eq(GameState.equipe_cubelins[0].especie_id, "bulbasaur", "é o companheiro ([0])")
	assert_eq(GameState.equipe_cubelins[0].nivel, EscolhaInicial.NIVEL)
	assert_true(GameState.especies_capturadas.has("bulbasaur"), "registrado na Pokédex")
	assert_eq(GameState.inicial_escolhido, "bulbasaur")
	assert_eq(GameState.current_state, GameState.State.PLAYING, "jogo volta")


func test_nao_escolhe_de_novo_reabrindo() -> void:
	assert_true(EscolhaInicial.escolher("charmander"))
	assert_false(EscolhaInicial.escolher("squirtle"), "segunda escolha recusada")
	assert_false(EscolhaInicial.escolher("pikachu"), "fora das opções")
	var tela := _tela()
	await wait_process_frames(3)
	assert_false(tela.aberta, "não abre depois de escolher")
	tela.abrir()
	assert_false(tela.aberta, "nem chamando abrir()")
	assert_eq(GameState.equipe_cubelins.size(), 1)
	## Mesmo soltando todos, o campo gravado segura a tela fechada.
	GameState.equipe_cubelins = []
	assert_false(EscolhaInicial.precisa_escolher())


func test_criativo_nao_ve_a_tela() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	assert_false(EscolhaInicial.precisa_escolher())


func test_escolha_persiste_no_save_e_volta_ao_carregar() -> void:
	var dados := {
		"schema_version": 1,
		"seed": 4242,
		"equipe_cubelins": [CreatureInstance.new("squirtle", 4).serializar()],
		"inicial_escolhido": "squirtle",
	}
	assert_true(SaveManager.salvar(dados))
	GameState.reiniciar_para_novo_jogo()
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	assert_true(menu._carregar_save())
	assert_eq(GameState.inicial_escolhido, "squirtle")
	assert_false(EscolhaInicial.precisa_escolher())


func test_save_antigo_com_pokemon_nao_ve_a_tela_e_sem_pokemon_ve() -> void:
	var menu := MenuScene.instantiate()
	add_child_autofree(menu)
	var antigo := {
		"schema_version": 1,
		"seed": 5,
		"equipe_cubelins": [CreatureInstance.new("charmander", 9).serializar()],
	}
	assert_true(SaveManager.salvar(antigo))
	assert_true(menu._carregar_save())
	assert_eq(GameState.inicial_escolhido, EscolhaInicial.LEGADO)
	assert_false(EscolhaInicial.precisa_escolher())
	assert_true(SaveManager.salvar({"schema_version": 1, "seed": 6}))
	assert_true(menu._carregar_save())
	assert_eq(GameState.inicial_escolhido, "")
	assert_true(EscolhaInicial.precisa_escolher(), "save antigo sem Pokémon escolhe também")


func test_missao_de_mineracao_nao_da_charmander_em_dobro() -> void:
	EscolhaInicial.escolher("squirtle")
	var tracker := QuestTracker.new()
	add_child_autofree(tracker)
	GameState.iniciar_quest("quest_04_mineracao")
	tracker._ao_coletar_item("pedra", 5)
	assert_eq(GameState.equipe_cubelins.size(), 1, "só o inicial escolhido")
	assert_eq(GameState.inventario_mochila.contar("poke_bola"), 3, "o resto do prêmio vem")
	assert_eq(GameState.quest_atual_id, "quest_06_primeira_captura")


func test_qualquer_inicial_nao_derruba_o_alvo_da_captura_num_golpe() -> void:
	var alvo_id := QuestRegistry.get_quest("quest_06_primeira_captura").alvo_id
	for id: String in EscolhaInicial.OPCOES:
		var meu := CreatureInstance.new(id, EscolhaInicial.NIVEL)
		var alvo := CreatureInstance.new(alvo_id, BattleScreen.NIVEL_SELVAGEM_PADRAO)
		for ataque_id: String in meu.ataques_conhecidos:
			var ataque := AttackRegistry.get_ataque(ataque_id)
			var dano := BattleService.calcular_dano(meu, alvo, ataque, 1.0, 1.0, "", true, 1.0)
			assert_lt(dano, alvo.vida_maxima_efetiva(), "%s/%s" % [id, ataque_id])


func test_trocar_companheiro_no_laboratorio() -> void:
	EscolhaInicial.escolher("charmander")
	var capturado := CreatureInstance.new("budew", 5)
	GameState.adicionar_cubelin(capturado)
	assert_eq(Armazenamento.tornar_companheiro(capturado), "")
	assert_eq(GameState.equipe_cubelins[0], capturado, "novo companheiro na frente")
	assert_eq(GameState.equipe_cubelins.size(), 2, "ninguém sumiu")
	assert_ne(Armazenamento.tornar_companheiro(capturado), "", "já é o companheiro")
	## Do depósito com a equipe cheia: troca de lugar com o companheiro atual.
	while GameState.equipe_cubelins.size() < GameState.MAX_EQUIPE:
		GameState.equipe_cubelins.append(CreatureInstance.new("rattata", 3))
	var guardado := CreatureInstance.new("pidgey", 3)
	GameState.deposito_cubelins.append(guardado)
	assert_eq(Armazenamento.tornar_companheiro(guardado), "")
	assert_eq(GameState.equipe_cubelins[0], guardado)
	assert_true(GameState.deposito_cubelins.has(capturado), "antigo companheiro vai ao depósito")
	assert_eq(GameState.equipe_cubelins.size(), GameState.MAX_EQUIPE)


## Consolidação 2 (achado no B-009): placa encolhida + rótulo com quebra de linha
## virava uma letra por linha ("E/s/c/o/l/h/a..."). No GUT o viewport é 64x64,
## então só dá para medir que o rótulo tem largura de palavras, não de 1 letra.
func test_titulo_da_placa_nao_vira_uma_letra_por_linha() -> void:
	var tela := _tela()
	await wait_process_frames(3)
	assert_gt(tela._titulo.size.x, 100.0, "rótulo do título com largura de palavras")
