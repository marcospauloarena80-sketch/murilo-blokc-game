extends GutTest
## ADR-051: na área da câmera, toque curto usa/coloca, segurar parado quebra e
## arrastar antes do tempo é só câmera.


func test_toque_curto_e_parado_e_toque() -> void:
	var gesto := GestoMundo.new()
	gesto.comecar(Vector2(300, 200), 1.0)
	gesto.mover(Vector2(304, 202))
	assert_false(gesto.atualizar(1.1))
	assert_true(gesto.terminar(1.15))


func test_segurar_parado_vira_quebrar_uma_vez() -> void:
	var gesto := GestoMundo.new()
	gesto.comecar(Vector2(300, 200), 1.0)
	assert_false(gesto.atualizar(1.2))
	assert_true(gesto.atualizar(1.31), "passou do tempo de segurar")
	assert_false(gesto.atualizar(1.5), "só avisa no quadro em que começa")
	assert_true(gesto.segurando)
	assert_false(gesto.terminar(2.0), "soltar depois de segurar não é toque")
	assert_false(gesto.segurando)


func test_arrastar_cedo_nunca_quebra_nem_e_toque() -> void:
	var gesto := GestoMundo.new()
	gesto.comecar(Vector2(300, 200), 1.0)
	gesto.mover(Vector2(330, 200))
	assert_false(gesto.atualizar(1.5))
	assert_false(gesto.segurando)
	assert_false(gesto.terminar(1.6))


func test_segurando_continua_mesmo_mirando_com_o_dedo() -> void:
	var gesto := GestoMundo.new()
	gesto.comecar(Vector2(300, 200), 1.0)
	gesto.atualizar(1.4)
	gesto.mover(Vector2(380, 260))
	assert_true(gesto.segurando)


func test_toque_demorado_sem_segurar_nao_e_toque() -> void:
	## Entre 0,25 s e 0,3 s: nem toque nem quebra (evita colocar bloco sem querer).
	var gesto := GestoMundo.new()
	gesto.comecar(Vector2(300, 200), 1.0)
	assert_false(gesto.terminar(1.28))
