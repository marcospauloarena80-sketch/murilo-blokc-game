extends GutTest
## Consolidação 2, D-006: dicas completas no HUD (Ctrl corre, Shift agacha,
## B monta...), painel "Controles" nas Opções e aviso do F fora do Criativo.
## Teclas e comportamento não mudam (R2.8). Também o pedido do agente H: a
## ficha do minimapa não fica coberta pela faixa de insígnias.

const CENA_HUD := preload("res://ui/hud/hud.tscn")
const CENA_OPCOES := preload("res://ui/options_screen/options_screen.tscn")

var _acoes: Array[String] = []


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.PLAYING)


func after_each() -> void:
	for acao: String in _acoes:
		Input.action_release(acao)
	_acoes.clear()
	GameState.reiniciar_para_novo_jogo()
	GameState.mudar_estado(GameState.State.MENU)


func test_dicas_do_hud_incluem_correr_agachar_montar_e_voo() -> void:
	var hud: Hud = CENA_HUD.instantiate()
	add_child_autofree(hud)
	GameState.tempo_de_jogo_seg = 0.0
	hud._process(0.0)
	var texto := hud._label_dicas.text
	for trecho: String in ["Ctrl corre", "Shift agacha", "B monta", "M mapa", "F voa"]:
		assert_string_contains(texto, trecho)
	assert_string_contains(texto, "WASD anda", "as dicas antigas continuam")


func test_dica_de_correr_some_ao_correr() -> void:
	var hud: Hud = CENA_HUD.instantiate()
	add_child_autofree(hud)
	GameState.tempo_de_jogo_seg = 0.0
	hud.forcar_toque = false
	## I-001: o just_pressed real depende do quadro do motor; o HUD aceita a
	## ação declarada por teste, o que torna a verificação determinística.
	hud.acoes_novas_teste = PackedStringArray(["correr"])
	hud._atualizar_dicas()
	assert_false(hud._label_dicas.text.contains("Ctrl corre"))
	assert_string_contains(hud._label_dicas.text, "Shift agacha")


func test_opcoes_tem_painel_de_controles() -> void:
	GameState.mudar_estado(GameState.State.MENU)
	var opcoes: OptionsScreen = CENA_OPCOES.instantiate()
	add_child_autofree(opcoes)
	var botao := opcoes.find_child("BotaoControles", true, false) as Button
	assert_not_null(botao, "botão Controles nas Opções")
	var painel := opcoes.find_child("PainelControles", true, false) as Control
	assert_not_null(painel)
	assert_false(painel.visible, "fechado até apertar")
	botao.pressed.emit()
	assert_true(painel.visible)
	var texto := OptionsScreen.texto_controles()
	for trecho: String in ["Ctrl", "Shift", "B", "F", "Esc", "Criativo", "insígnias"]:
		assert_string_contains(texto, trecho)
	botao.pressed.emit()
	assert_false(painel.visible, "aperta de novo e fecha")


func test_rotulos_de_volume_sem_db() -> void:
	var opcoes: OptionsScreen = CENA_OPCOES.instantiate()
	add_child_autofree(opcoes)
	var musica := opcoes.find_child("RotuloMusica", true, false) as Label
	var sfx := opcoes.find_child("RotuloSFX", true, false) as Label
	assert_eq(musica.text, "Volume da música")
	assert_eq(sfx.text, "Volume dos efeitos")


func test_texto_do_f_fora_do_criativo() -> void:
	var nenhuma := ControlesTexto.aviso_voo(0)
	assert_string_contains(nenhuma, "Criativo")
	assert_string_contains(nenhuma, "(B)")
	assert_string_contains(nenhuma, "3 insígnias")
	assert_string_contains(nenhuma, "0 de 3")
	var todas := ControlesTexto.aviso_voo(5)
	assert_string_contains(todas, "já tem")
	assert_false(todas.contains("5 de 3"))


func test_f_fora_do_criativo_avisa_no_hud() -> void:
	GameState.modo = GameState.MODO_AVENTURA
	var hud: Hud = CENA_HUD.instantiate()
	add_child_autofree(hud)
	hud.acoes_novas_teste = PackedStringArray(["voar"])
	hud._process(0.0)
	assert_true(hud._painel_aviso.visible)
	assert_string_contains(hud._label_aviso.text, "Modo Criativo")


func test_ficha_do_minimapa_nao_fica_sob_a_faixa() -> void:
	var janela := SubViewport.new()
	janela.size = Vector2i(1280, 720)
	add_child_autofree(janela)
	var hud: Hud = CENA_HUD.instantiate()
	janela.add_child(hud)
	await get_tree().process_frame
	await get_tree().process_frame
	hud._minimapa.mostrar_ficha("Centro Pokémon\nCura a equipe de graça.\nLoja ao lado.")
	await get_tree().process_frame
	await get_tree().process_frame
	var painel := hud._painel_progresso.get_global_rect()
	var ficha := hud._minimapa.ficha.get_global_rect()
	assert_true(hud._minimapa.ficha.visible)
	assert_false(painel.intersects(ficha), "faixa %s cobre a ficha %s" % [painel, ficha])
