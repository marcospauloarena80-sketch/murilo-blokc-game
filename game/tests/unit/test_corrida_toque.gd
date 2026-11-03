extends GutTest
## ADR-051: dois empurrões rápidos para a frente no joystick correm.


func test_duplo_empurrao_rapido_corre_e_para_ao_soltar() -> void:
	var corrida := CorridaToque.new()
	assert_false(corrida.atualizar(1.0, 0.0))
	assert_false(corrida.atualizar(0.0, 0.15))
	assert_true(corrida.atualizar(1.0, 0.3), "segundo empurrão dentro da janela")
	assert_true(corrida.atualizar(0.9, 1.5), "continua correndo para a frente")
	assert_false(corrida.atualizar(0.1, 1.6), "soltar para de correr")


func test_um_empurrao_so_nao_corre() -> void:
	var corrida := CorridaToque.new()
	for i in range(20):
		assert_false(corrida.atualizar(1.0, i * 0.1))


func test_segundo_empurrao_tarde_nao_corre() -> void:
	var corrida := CorridaToque.new()
	corrida.atualizar(1.0, 0.0)
	corrida.atualizar(0.0, 0.1)
	assert_false(corrida.atualizar(1.0, 0.6))


func test_primeiro_empurrao_longo_nao_arma_a_corrida() -> void:
	## Andar normalmente, soltar e voltar a andar não pode virar corrida.
	var corrida := CorridaToque.new()
	corrida.atualizar(1.0, 0.0)
	corrida.atualizar(0.0, 2.0)
	assert_false(corrida.atualizar(1.0, 2.1))


func test_diagonal_fraca_nao_conta_como_empurrao() -> void:
	var corrida := CorridaToque.new()
	corrida.atualizar(0.7, 0.0)
	corrida.atualizar(0.0, 0.1)
	assert_false(corrida.atualizar(0.7, 0.2))


func test_zerar_esquece_tudo() -> void:
	var corrida := CorridaToque.new()
	corrida.atualizar(1.0, 0.0)
	corrida.atualizar(0.0, 0.1)
	corrida.atualizar(1.0, 0.2)
	corrida.zerar()
	assert_false(corrida.correndo)
	assert_false(corrida.atualizar(1.0, 0.3))
