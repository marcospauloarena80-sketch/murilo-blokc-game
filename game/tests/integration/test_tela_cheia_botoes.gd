extends GutTest
## Botão "Tela cheia" (pedido 6) no menu de pausa e nas opções: o rótulo
## acompanha o estado, inclusive quando o navegador sai sozinho (ESC ->
## fullscreenchange -> TelaCheia.mudou).

const PauseScreenScene := preload("res://ui/pause_screen/pause_screen.tscn")
const OptionsScreenScene := preload("res://ui/options_screen/options_screen.tscn")

var _janela: Dictionary = {"cheia": false}
var _tela: TelaCheia


func before_each() -> void:
	_janela = {"cheia": false}
	_tela = TelaCheia.new()
	_tela.suportada = true
	_tela.aplicar_nativo = func(cheia: bool) -> void: _janela["cheia"] = cheia
	_tela.ler_nativo = func() -> bool: return bool(_janela["cheia"])
	TelaCheia.substituir(_tela)
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	TelaCheia.substituir(null)
	GameState.telas_abertas.clear()
	GameState.mudar_estado(GameState.State.PLAYING)


func _verificar_botao(botao: BotaoTelaCheia) -> void:
	assert_not_null(botao)
	assert_true(botao.visible)
	assert_eq(botao.text, "Tela cheia")
	botao.pressed.emit()
	assert_true(_janela["cheia"])
	assert_eq(botao.text, "Sair da tela cheia")
	## Navegador saiu com ESC: só o aviso chega, o botão volta ao rótulo.
	_janela["cheia"] = false
	_tela.mudou.emit(false)
	assert_eq(botao.text, "Tela cheia")


func test_botao_no_menu_de_pausa() -> void:
	var pausa: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(pausa)
	var botao := pausa.find_child("BotaoTelaCheia", true, false) as BotaoTelaCheia
	_verificar_botao(botao)
	assert_eq(botao.get_index(), pausa._botao_opcoes.get_index() + 1, "logo abaixo de Opções")


func test_botao_nas_opcoes() -> void:
	var opcoes: OptionsScreen = OptionsScreenScene.instantiate()
	add_child_autofree(opcoes)
	var botao := opcoes.find_child("BotaoTelaCheia", true, false) as BotaoTelaCheia
	_verificar_botao(botao)
	assert_eq(botao.get_index() + 1, opcoes._botao_voltar.get_index(), "antes do Voltar")


func test_sem_suporte_o_botao_some() -> void:
	_tela.suportada = false
	var pausa: PauseScreen = PauseScreenScene.instantiate()
	add_child_autofree(pausa)
	var botao := pausa.find_child("BotaoTelaCheia", true, false) as BotaoTelaCheia
	assert_false(botao.visible)
