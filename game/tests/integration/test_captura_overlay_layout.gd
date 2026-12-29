extends GutTest
## Playtest Web (08/nov): a mira de lançamento aparecia encolhida no canto
## superior esquerdo, sem anel nem botões visíveis.


func test_mira_ocupa_a_tela_e_botoes_ficam_dentro() -> void:
	var pai := Control.new()
	pai.size = Vector2(800, 600)
	add_child_autofree(pai)
	var mira := CapturaOverlay.new()
	pai.add_child(mira)
	await wait_process_frames(2)
	assert_eq(mira.size, pai.size, "mira do tamanho da tela")
	var lancar := mira.find_child("BotaoLancar", true, false) as Button
	var area := Rect2(Vector2.ZERO, pai.size)
	assert_true(
		area.encloses(lancar.get_global_rect()), "Lançar! visível: %s" % lancar.get_global_rect()
	)
	assert_gt(lancar.get_global_rect().position.y, 300.0, "botões embaixo")


func test_cartao_de_registro_fica_no_centro() -> void:
	var pai := Control.new()
	pai.size = Vector2(800, 600)
	add_child_autofree(pai)
	var cartao := RegistroPokedex.mostrar(pai, CreatureRegistry.get_creature("bulbasaur"))
	await wait_process_frames(2)
	var centro := cartao.position + cartao.size / 2.0
	assert_almost_eq(centro, Vector2(400, 300), Vector2(2, 2), "centro: %s" % centro)
