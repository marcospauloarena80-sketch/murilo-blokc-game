extends GutTest
## HUD (pedidos 4 e 6): faixa das 18 insígnias com o próximo desafio e o
## ícone de tela cheia, sem cobrir minimapa, hotbar, vida, fome, objetivo,
## botões e joystick de toque; em tela pequena a faixa recolhe para N/18.

const HudScene := preload("res://ui/hud/hud.tscn")
const TouchControlsScene := preload("res://ui/touch_controls/touch_controls.tscn")

var _janela: Dictionary = {"cheia": false}


func before_each() -> void:
	await get_tree().process_frame
	if get_tree().current_scene != null:
		get_tree().unload_current_scene()
	_janela = {"cheia": false}
	var tela := TelaCheia.new()
	tela.suportada = true
	tela.aplicar_nativo = func(cheia: bool) -> void: _janela["cheia"] = cheia
	tela.ler_nativo = func() -> bool: return bool(_janela["cheia"])
	TelaCheia.substituir(tela)
	ControlesToque.restaurar_padrao()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	TelaCheia.substituir(null)
	ControlesToque.restaurar_padrao()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func _hud(tamanho: Vector2i, toque: bool = false) -> Hud:
	var janela := SubViewport.new()
	janela.size = tamanho
	add_child_autofree(janela)
	var hud: Hud = HudScene.instantiate()
	hud.forcar_toque = toque
	janela.add_child(hud)
	return hud


func _vencer(tipo: String) -> void:
	GameState.campanha.registrar_vitoria(Campanha.PREFIXO_GINASIO + tipo, false)
	GameState.conquistar_insignia(Campanha.PREFIXO_GINASIO + tipo)


func test_zero_insignias_primeira_ranhura_desbloqueada() -> void:
	var faixa := _hud(Vector2i(1280, 720))._faixa_insignias
	assert_false(faixa.compacta)
	assert_eq(faixa.texto_contagem(), "Insígnias 0/18")
	assert_eq(faixa.tipo_da_ranhura(0), "normal")
	assert_eq(faixa.estado_da_ranhura(0), ProgressoCampanha.DESBLOQUEADA)
	for i in range(1, 18):
		assert_eq(faixa.estado_da_ranhura(i), ProgressoCampanha.BLOQUEADA, "ranhura %d" % i)
	assert_string_contains(faixa.texto_proximo(), "Próximo desafio: Ginásio Normal")
	assert_string_contains(faixa.texto_proximo(), "(1º de 18)")


func test_ganhar_insignia_atualiza_na_hora() -> void:
	var faixa := _hud(Vector2i(1280, 720))._faixa_insignias
	_vencer("normal")
	## Sem esperar quadro: o sinal insignia_conquistada já refez a faixa.
	assert_eq(faixa.texto_contagem(), "Insígnias 1/18")
	assert_eq(faixa.estado_da_ranhura(0), ProgressoCampanha.CONQUISTADA)
	assert_eq(faixa.estado_da_ranhura(1), ProgressoCampanha.DESBLOQUEADA)
	assert_eq(faixa.estado_da_ranhura(2), ProgressoCampanha.BLOQUEADA)
	var icone: TextureRect = faixa.get_node("Coluna/Ranhuras/Ranhura0/Icone")
	assert_eq(icone.modulate, Color.WHITE, "conquistada em cores")
	assert_string_contains(faixa.texto_proximo(), "Ginásio Pedra — Colinas de Pedra (2º de 18)")


func test_dezoito_insignias_campanha_concluida() -> void:
	var faixa := _hud(Vector2i(1280, 720))._faixa_insignias
	for tipo: String in GameState.campanha.sequencia.duplicate():
		_vencer(tipo)
	assert_eq(faixa.texto_contagem(), "Insígnias 18/18")
	for i in range(18):
		assert_eq(faixa.estado_da_ranhura(i), ProgressoCampanha.CONQUISTADA)
	assert_string_contains(faixa.texto_proximo(), "concluída")


func test_save_carregado_atualiza_sem_sinal() -> void:
	var faixa := _hud(Vector2i(1280, 720))._faixa_insignias
	GameState.insignias_conquistadas.append("ginasio_normal")
	await wait_seconds(FaixaInsignias.INTERVALO_SEG + 0.2)
	assert_eq(faixa.texto_contagem(), "Insígnias 1/18")


func _assert_sem_cobrir(hud: Hud, tamanho: Vector2i, extras: Dictionary = {}) -> void:
	var tela := Rect2(Vector2.ZERO, tamanho)
	var painel := (hud.find_child("PainelProgresso", true, false) as Control).get_global_rect()
	assert_true(hud._painel_progresso.visible, "painel visível jogando %s" % tamanho)
	assert_true(tela.encloses(painel), "painel na tela %s: %s" % [tamanho, painel])
	var pecas := extras.duplicate()
	for nome: String in [
		"HotbarContainer", "Coracoes", "Fome", "Moedas", "Minimapa", "CartaoObjetivo"
	]:
		var no := hud.find_child(nome, true, false) as Control
		if no != null and no.is_visible_in_tree():
			pecas[nome] = no.get_global_rect()
	for nome: String in pecas:
		assert_false(painel.intersects(pecas[nome]), "painel cobre %s em %s" % [nome, tamanho])


func test_desktop_fica_abaixo_do_minimapa_sem_cobrir() -> void:
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(1152, 648), Vector2i(1920, 1080)]:
		var hud := _hud(tamanho)
		await get_tree().process_frame
		await get_tree().process_frame
		assert_false(hud._faixa_insignias.compacta, "18 ranhuras em %s" % tamanho)
		_assert_sem_cobrir(hud, tamanho)
		hud.alternar_mapa()
		await get_tree().process_frame
		await get_tree().process_frame
		_assert_sem_cobrir(hud, tamanho)
		hud.get_parent().free()


func test_tela_estreita_recolhe_para_contagem() -> void:
	var hud := _hud(Vector2i(800, 600))
	await get_tree().process_frame
	var faixa := hud._faixa_insignias
	assert_true(faixa.compacta)
	assert_false(faixa.get_node("Coluna/Ranhuras").visible)
	assert_eq(faixa.texto_contagem(), "Insígnias 0/18")
	assert_eq(faixa.texto_proximo(), "Próximo: Ginásio Normal")


func test_toque_cabe_sem_cobrir_botoes_nem_joystick() -> void:
	for tamanho: Vector2i in [
		Vector2i(375, 812),
		Vector2i(412, 839),
		Vector2i(844, 390),
		Vector2i(812, 375),
		Vector2i(932, 430),
		Vector2i(768, 1024),
		Vector2i(1024, 768)
	]:
		var hud := _hud(tamanho, true)
		var controles := TouchControlsScene.instantiate() as TouchControls
		controles.forcar_toque = true
		hud.get_parent().add_child(controles)
		await get_tree().process_frame
		await get_tree().process_frame
		var extras := {}
		for botao: Button in controles.botoes():
			extras[botao.name] = botao.get_global_rect()
		extras["Joystick"] = controles.layout()["joystick"]
		_assert_sem_cobrir(hud, tamanho, extras)
		assert_gte(hud._botao_tela_cheia.size.x, 44.0, "alvo de toque %s" % tamanho)
		hud.get_parent().free()


func test_icone_de_tela_cheia_no_hud_chama_o_modulo() -> void:
	var hud := _hud(Vector2i(412, 839), true)
	await get_tree().process_frame
	await get_tree().process_frame
	var botao := hud._botao_tela_cheia
	assert_true(botao.is_visible_in_tree())
	assert_true(botao.compacto)
	assert_eq(botao.tooltip_text, "Tela cheia")
	assert_true(hud.tocar(botao.get_global_rect().get_center()), "o toque é do HUD")
	assert_true(_janela["cheia"])
	assert_eq(botao.tooltip_text, "Sair da tela cheia")
	assert_true(hud.tocar(botao.get_global_rect().get_center()))
	assert_false(_janela["cheia"])
