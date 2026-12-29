extends GutTest
## Lojas de roupas por ginásio (D16, W15): abas da Loja, compra com
## confirmação, bloqueio por insígnia, ginásio atual da campanha, conjunto
## "em produção" e a tela cabendo no celular em pé (375 × 812).

var _salvamentos: int = 0


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)
	_salvamentos = 0


func after_each() -> void:
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _tela(aba: int) -> LojaScreen:
	var tela := LojaScreen.new()
	tela.salvador = func() -> void: _salvamentos += 1
	add_child_autofree(tela)
	tela.abrir()
	(tela.find_child("Abas", true, false) as TabBar).current_tab = aba
	return tela


func _vencer_normal() -> void:
	GameState.campanha.ginasios_vencidos.append("normal")
	GameState.conquistar_insignia("ginasio_normal")


func test_abas_aparecem_e_listam_as_pecas_do_ginasio() -> void:
	var tela := _tela(0)
	var abas := tela.find_child("Abas", true, false) as TabBar
	assert_eq(abas.tab_count, 3)
	assert_eq(abas.get_tab_title(1), "Roupas")
	assert_not_null(tela.find_child("Produto_poke_bola", true, false), "Itens como antes")
	abas.current_tab = 1
	for id: String in ["bone_treinador", "colete_treinador", "tenis_corrida"]:
		assert_not_null(tela.find_child("Peca_" + id, true, false), id)
	assert_null(tela.find_child("Produto_poke_bola", true, false))
	assert_null(tela.find_child("Peca_mochila_treinador", true, false), "mochila é acessório")
	abas.current_tab = 2
	assert_not_null(tela.find_child("Peca_mochila_treinador", true, false))


func test_comprar_peca_pede_confirmacao_e_vai_para_o_guarda_roupa() -> void:
	GameState.moedas = 500
	var tela := _tela(1)
	tela.pedir_compra_peca("bone_treinador")
	assert_eq(GameState.moedas, 500)
	tela.confirmar_compra()
	tela.confirmar_compra()
	assert_eq(GameState.moedas, 350, "150 moedas, uma vez só")
	assert_true(GameState.aparencia_atual.guarda_roupa.possui("bone_treinador"))
	assert_eq(_salvamentos, 1)
	var botao: Button = tela.find_child("Peca_bone_treinador", true, false).find_child(
		"Comprar", true, false
	)
	assert_true(botao.disabled, "já é sua")


func test_mochila_exige_a_insignia_do_ginasio() -> void:
	GameState.moedas = 1000
	assert_eq(
		LojaRoupas.motivo_recusa("normal", "mochila_treinador"), "Precisa da Insígnia Normal."
	)
	_vencer_normal()
	assert_eq(LojaRoupas.comprar("normal", "mochila_treinador"), "")
	assert_eq(GameState.moedas, 700)


func test_ginasio_atual_avanca_e_os_anteriores_continuam() -> void:
	assert_eq(LojaRoupas.ginasio_atual(), "normal")
	assert_ne(LojaRoupas.motivo_recusa("rock", "capacete_mineiro"), "", "Pedra ainda não liberado")
	_vencer_normal()
	assert_eq(LojaRoupas.ginasio_atual(), GameState.campanha.sequencia[1])
	assert_eq(LojaRoupas.ginasio_atual(), "rock", "jornada linear: Pedra é o 2º")
	assert_eq(LojaRoupas.ginasios_liberados(), ["normal", "rock"])
	GameState.moedas = 1000
	assert_eq(LojaRoupas.comprar("rock", "capacete_mineiro"), "")
	var tela := _tela(1)
	assert_not_null(tela.find_child("Peca_capacete_mineiro", true, false), "abre no ginásio atual")
	var seletor := tela.find_child("Ginasio", true, false) as OptionButton
	assert_eq(seletor.item_count, 2)
	seletor.select(0)
	seletor.item_selected.emit(0)
	assert_not_null(tela.find_child("Peca_bone_treinador", true, false))


func test_loja_de_ginasio_ainda_trancado_recusa_com_motivo() -> void:
	## Consolidação 08/nov: as 18 lojas têm geometria; a do Fogo só abre quando
	## o jogador chega ao ginásio dele.
	var tela := _tela(1)
	tela._tipo_roupas = "fire"
	tela.atualizar()
	assert_true(LojaRoupas.jogavel("fire"))
	assert_ne(LojaRoupas.motivo_recusa("fire", "bandana_chamas"), "")


func test_criativo_nao_vende_roupas() -> void:
	GameState.moedas = 1000
	GameState.modo = GameState.MODO_CRIATIVO
	assert_string_starts_with(LojaRoupas.motivo_recusa("normal", "bone_treinador"), "No Criativo")


func test_cabe_em_375_por_812() -> void:
	GameState.moedas = 500
	var tamanho := Vector2i(375, 812)
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var tela := LojaScreen.new()
	tela.salvador = func() -> void: _salvamentos += 1
	janela.add_child(tela)
	tela.abrir()
	(tela.find_child("Abas", true, false) as TabBar).current_tab = 1
	tela.pedir_compra_peca("bone_treinador")
	await get_tree().process_frame
	await get_tree().process_frame
	var area := Rect2(Vector2.ZERO, tamanho)
	for nome: String in [
		"Painel", "Abas", "Ginasio", "BotaoConfirmar", "BotaoFechar", "Peca_bone_treinador"
	]:
		var no: Control = tela.find_child(nome, true, false)
		assert_true(area.encloses(no.get_global_rect()), "%s visível em 375×812" % nome)
	var linha: Control = tela.find_child("Peca_bone_treinador", true, false)
	var texto: Label = linha.find_children("", "Label", true, false)[0]
	assert_gte(texto.size.x, 200.0, "texto da peça legível")
	tela.fechar_tela()
	janela.free()


func test_painel_guarda_roupa_lista_o_que_tem_e_veste() -> void:
	var painel := PainelGuardaRoupa.new()
	add_child_autofree(painel)
	assert_true((painel.find_child("Aviso", true, false) as Label).visible, "sem peças: aviso")
	GameState.aparencia_atual.guarda_roupa.ganhar("tenis_corrida")
	painel.atualizar()
	var seletor := painel.find_child("Slot_tenis", true, false) as OptionButton
	assert_eq(seletor.item_count, 2)
	assert_false(seletor.disabled)
	assert_true((painel.find_child("Slot_chapeu", true, false) as OptionButton).disabled)
	watch_signals(painel)
	seletor.select(1)
	seletor.item_selected.emit(1)
	assert_signal_emitted(painel, "mudou")
	assert_eq(GameState.aparencia_atual.guarda_roupa.no_slot("tenis"), "tenis_corrida")
	painel.escolher("tenis", "")
	assert_eq(GameState.aparencia_atual.guarda_roupa.no_slot("tenis"), "")


func test_laboratorio_abre_o_guarda_roupa_com_previa() -> void:
	var lab := LaboratorioScreen.new()
	add_child_autofree(lab)
	EventBus.laboratorio_requested.emit()
	(lab.find_child("BotaoGuardaRoupa", true, false) as Button).pressed.emit()
	var sobre := lab.find_child("SobreGuardaRoupa", true, false)
	assert_not_null(sobre)
	assert_not_null(sobre.find_child("Previa", true, false), "prévia 3D do Murilo")
	(lab.find_child("BotaoVoltarGuardaRoupa", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	assert_null(lab.find_child("SobreGuardaRoupa", true, false))
	lab._fechar()
