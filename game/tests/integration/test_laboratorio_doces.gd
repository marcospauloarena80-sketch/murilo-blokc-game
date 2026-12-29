extends GutTest
## Laboratório com doces (E-005): saldo na ficha, usos com confirmação, soltar
## mostrando o que se recebe e registro dos movimentos.

const LaboratorioScreenScene := preload("res://ui/laboratorio_screen/laboratorio_screen.tscn")


func before_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []


func after_each() -> void:
	GameState.campanha = Campanha.new()
	GameState.equipe_cubelins = []
	GameState.deposito_cubelins = []
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela() -> LaboratorioScreen:
	var tela := LaboratorioScreenScene.instantiate() as LaboratorioScreen
	add_child_autofree(tela)
	tela._abrir()
	return tela


func _botao(tela: LaboratorioScreen, nome: String) -> Button:
	return tela.find_child(nome, true, false) as Button


func test_ficha_mostra_saldo_da_linha() -> void:
	var c := CreatureInstance.new("charmeleon", 12)
	GameState.equipe_cubelins = [c]
	Doces.adicionar("charmander", 12)
	var tela := _tela()
	tela.selecionar(c)
	assert_true(tela._detalhe.text.contains("Doces de Charmander: 12"))


func test_ficha_mostra_registro() -> void:
	var c := CreatureInstance.new("charmander", 12)
	GameState.equipe_cubelins = [c]
	EventBus.creature_captured.emit("charmander")
	var tela := _tela()
	tela.selecionar(c)
	assert_true(tela._detalhe.text.contains("Registro de doces"))
	assert_true(tela._detalhe.text.contains("Captura de Charmander"))


func test_subir_nivel_pede_confirmacao_e_gasta() -> void:
	var c := CreatureInstance.new("charmander", 12)
	GameState.equipe_cubelins = [c]
	Doces.adicionar("charmander", 10)
	var tela := _tela()
	tela.selecionar(c)
	var botao := _botao(tela, "BotaoDoceNivel")
	assert_not_null(botao)
	assert_false(botao.disabled)
	botao.pressed.emit()
	assert_eq(c.nivel, 12, "ainda não gastou")
	var confirmacao := tela.find_child("ConfirmacaoAcao", true, false) as Control
	assert_true(confirmacao.visible)
	assert_true(tela._texto_confirmacao.text.contains("4 doces"))
	tela.confirmar_acao()
	assert_eq(c.nivel, 13)
	assert_eq(Doces.saldo("charmander"), 6)


func test_cancelar_nao_gasta() -> void:
	var c := CreatureInstance.new("charmander", 12)
	GameState.equipe_cubelins = [c]
	Doces.adicionar("charmander", 10)
	var tela := _tela()
	tela.selecionar(c)
	_botao(tela, "BotaoDoceNivel").pressed.emit()
	tela.cancelar_acao()
	assert_eq(c.nivel, 12)
	assert_eq(Doces.saldo("charmander"), 10)


func test_botao_desabilitado_sem_saldo() -> void:
	var c := CreatureInstance.new("charmander", 12)
	GameState.equipe_cubelins = [c]
	var tela := _tela()
	tela.selecionar(c)
	assert_true(_botao(tela, "BotaoDoceNivel").disabled)
	assert_true(_botao(tela, "BotaoDoceBatalha").disabled)


func test_doce_de_batalha_soma_um_ao_contador() -> void:
	var c := CreatureInstance.new("charmander", 5)
	GameState.equipe_cubelins = [c]
	Doces.adicionar("charmander", 7)
	var tela := _tela()
	tela.selecionar(c)
	_botao(tela, "BotaoDoceBatalha").pressed.emit()
	assert_true(tela._texto_confirmacao.text.contains("1/10"))
	tela.confirmar_acao()
	assert_eq(c.batalhas_selvagens, 1)
	assert_eq(Doces.saldo("charmander"), 2)


func test_sem_evolucao_nao_tem_botao_de_batalha() -> void:
	var c := CreatureInstance.new("charizard", 40)
	GameState.equipe_cubelins = [c]
	var tela := _tela()
	tela.selecionar(c)
	assert_null(_botao(tela, "BotaoDoceBatalha"))
	assert_not_null(_botao(tela, "BotaoDoceNivel"))


func test_soltar_mostra_o_que_recebe_e_confirma() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 5)]
	var c := CreatureInstance.new("charmeleon", 5)
	GameState.deposito_cubelins = [c]
	var tela := _tela()
	tela.pedir_soltar(0)
	var pergunta := (tela.find_child("ConfirmacaoSoltar", true, false) as Control).get_child(0)
	assert_true((pergunta as Label).text.contains("2 Doces de Charmander"))
	tela.confirmar_soltar()
	assert_eq(Doces.saldo("charmander"), 2)
	assert_true(tela._mensagem.text.contains("+2"))


func test_soltar_desabilitado_para_favorito_e_lendario() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 5)]
	var fav := CreatureInstance.new("charmander", 5)
	fav.favorito = true
	GameState.deposito_cubelins = [fav, CreatureInstance.new("mewtwo", 50)]
	var tela := _tela()
	var botoes := tela.find_children("BotaoSoltar", "Button", true, false)
	assert_eq(botoes.size(), 2)
	for botao: Button in botoes:
		assert_true(botao.disabled)


func test_textos_longos_quebram_linha() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("eevee", 5)]
	GameState.deposito_cubelins = [CreatureInstance.new("charizard", 5)]
	var tela := _tela()
	tela.pedir_soltar(0)
	var pergunta := (tela.find_child("ConfirmacaoSoltar", true, false) as Control).get_child(0)
	assert_ne((pergunta as Label).autowrap_mode, TextServer.AUTOWRAP_OFF)
	assert_eq((pergunta as Label).size_flags_horizontal, Control.SIZE_EXPAND_FILL)
