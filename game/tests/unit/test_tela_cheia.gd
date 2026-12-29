extends GutTest
## Tela cheia (pedido 6): alternância no nativo com o modo da janela
## injetado (headless não tem janela), rótulos e objeto compartilhado.

var _janela: Dictionary = {"cheia": false}


func before_each() -> void:
	_janela = {"cheia": false}


func after_each() -> void:
	TelaCheia.substituir(null)


func _falsa() -> TelaCheia:
	var tela := TelaCheia.new()
	tela.suportada = true
	tela.aplicar_nativo = func(cheia: bool) -> void: _janela["cheia"] = cheia
	tela.ler_nativo = func() -> bool: return bool(_janela["cheia"])
	return tela


func test_alternar_no_nativo_entra_e_sai() -> void:
	var tela := _falsa()
	watch_signals(tela)
	assert_false(tela.esta_em_tela_cheia())
	tela.alternar()
	assert_true(_janela["cheia"], "pediu FULLSCREEN à janela")
	assert_true(tela.esta_em_tela_cheia())
	assert_signal_emitted_with_parameters(tela, "mudou", [true])
	tela.alternar()
	assert_false(tela.esta_em_tela_cheia())
	assert_signal_emitted_with_parameters(tela, "mudou", [false])
	assert_signal_emit_count(tela, "mudou", 2)


func test_rotulo_conforme_o_estado() -> void:
	assert_eq(TelaCheia.rotulo(false), "Tela cheia")
	assert_eq(TelaCheia.rotulo(true), "Sair da tela cheia")


func test_padrao_fora_do_navegador_usa_o_display_server() -> void:
	var tela := TelaCheia.new()
	assert_false(tela.web, "headless não é o build Web")
	if DisplayServer.get_name() != "headless":
		pending("só roda headless (não muda a janela de quem testa)")
		return
	assert_false(tela.suportada, "headless não tem janela: botão some")
	tela.alternar()  ## não quebra sem janela
	assert_false(tela.esta_em_tela_cheia())


func test_instancia_e_compartilhada_e_substituivel() -> void:
	var a := TelaCheia.instancia()
	assert_same(TelaCheia.instancia(), a)
	var falsa := _falsa()
	TelaCheia.substituir(falsa)
	assert_same(TelaCheia.instancia(), falsa)
