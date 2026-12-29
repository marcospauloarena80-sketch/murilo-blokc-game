extends GutTest
## Tela da Loja (ADR-043): confirmação, clique repetido e salvamento.

var _salvamentos: int = 0


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	_salvamentos = 0


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela() -> LojaScreen:
	var tela := LojaScreen.new()
	tela.salvador = func() -> void: _salvamentos += 1
	add_child_autofree(tela)
	tela.abrir()
	return tela


func test_abre_pelo_sinal_e_entra_na_pilha() -> void:
	var tela := LojaScreen.new()
	add_child_autofree(tela)
	EventBus.loja_requested.emit()
	assert_true(tela.esta_aberta())
	assert_eq(GameState.telas_abertas, ["loja"])
	tela.fechar_tela()
	assert_eq(GameState.current_state, GameState.State.PLAYING)


func test_titulo_vem_de_quem_abre_a_loja() -> void:
	var tela := LojaScreen.new()
	add_child_autofree(tela)
	EventBus.loja_requested.emit("Loja do Ginásio")
	assert_string_starts_with(tela._titulo.text, "Loja do Ginásio — ", "Bento no ginásio")
	tela.fechar_tela()
	EventBus.loja_requested.emit("")
	assert_string_starts_with(tela._titulo.text, "Loja do Comerciante — ", "vilarejo")
	tela.fechar_tela()


func test_pedir_nao_compra_ate_confirmar() -> void:
	GameState.moedas = 100
	var tela := _tela()
	tela.pedir_compra("poke_bola", 1)
	assert_eq(GameState.moedas, 100)
	assert_true((tela.find_child("Confirmacao", true, false) as Control).visible)
	tela.confirmar_compra()
	assert_eq(GameState.moedas, 80)
	assert_eq(Bolsa.contar("poke_bola"), 1)
	assert_eq(_salvamentos, 1)


func test_confirmar_duas_vezes_compra_uma_so() -> void:
	GameState.moedas = 100
	var tela := _tela()
	tela.pedir_compra("poke_bola", 1)
	tela.confirmar_compra()
	tela.confirmar_compra()
	assert_eq(Bolsa.contar("poke_bola"), 1)
	assert_eq(GameState.moedas, 80)


func test_cancelar_nao_muda_nada() -> void:
	GameState.moedas = 100
	var tela := _tela()
	tela.pedir_compra("poke_bola", 5)
	tela.cancelar_compra()
	tela.confirmar_compra()
	assert_eq(GameState.moedas, 100)
	assert_eq(_salvamentos, 0)


func test_sem_saldo_mostra_motivo_e_botao_desligado() -> void:
	GameState.moedas = 0
	var tela := _tela()
	tela.pedir_compra("poke_bola", 1)
	assert_eq((tela.find_child("Mensagem", true, false) as Label).text, "Moedas insuficientes.")
	var linha := tela.find_child("Produto_poke_bola", true, false)
	assert_true((linha.find_child("Comprar1", true, false) as Button).disabled)


func test_comerciante_mostra_botao_loja() -> void:
	var dialogo := (
		preload("res://ui/dialogue_screen/dialogue_screen.tscn").instantiate() as DialogueScreen
	)
	add_child_autofree(dialogo)
	var npc := preload("res://entities/npcs/npc.tscn").instantiate() as Npc
	npc.npc_id_inicial = "comerciante"
	add_child_autofree(npc)
	dialogo._abrir(npc)
	for i in range(NpcRegistry.get_npc("comerciante").linhas_dialogo.size()):
		dialogo._ao_avancar()
	assert_true((dialogo.find_child("BotaoLoja", true, false) as Button).visible)


## Auditoria do Ginásio Normal GN-01 (05/nov/2026): no celular em pé o título e
## a pergunta de confirmação não quebravam linha, o painel passava da tela e o
## Confirmar ficava fora dela — não dava para comprar. O desktop não muda.
func test_loja_cabe_na_tela_e_o_confirmar_aparece() -> void:
	GameState.moedas = 500
	for tamanho: Vector2i in [Vector2i(412, 915), Vector2i(915, 412), Vector2i(1920, 1080)]:
		var janela := SubViewport.new()
		janela.size = tamanho
		add_child_autofree(janela)
		var tela := LojaScreen.new()
		tela.salvador = func() -> void: _salvamentos += 1
		janela.add_child(tela)
		tela.abrir()
		tela.pedir_compra("poke_bola", 1)
		await get_tree().process_frame
		await get_tree().process_frame
		var area := Rect2(Vector2.ZERO, tamanho)
		var painel: Control = tela.find_child("Painel", true, false)
		assert_true(area.encloses(painel.get_global_rect()), "painel cabe em %s" % tamanho)
		for nome: String in ["BotaoConfirmar", "BotaoFechar", "Produto_poke_bola"]:
			var no: Control = tela.find_child(nome, true, false)
			assert_true(area.encloses(no.get_global_rect()), "%s visível em %s" % [nome, tamanho])
		var linha: Control = tela.find_child("Produto_poke_bola", true, false)
		var texto: Label = linha.find_children("", "Label", true, false)[0]
		assert_gte(texto.size.x, 200.0, "texto do produto legível em %s" % tamanho)
		if tamanho == Vector2i(1920, 1080):
			assert_eq(painel.get_global_rect(), Rect2(60, 30, 1800, 1020), "margens do desktop")
		tela.fechar_tela()
		janela.free()
