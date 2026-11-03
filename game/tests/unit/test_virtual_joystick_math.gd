extends GutTest
## Ver docs/07-DECISOES.md ADR-025.


func test_direcao_dentro_do_raio_fica_proporcional() -> void:
	var direcao := VirtualJoystickMath.direcao_normalizada(Vector2(30, 0), 60.0)
	assert_almost_eq(direcao.x, 0.5, 0.001)
	assert_almost_eq(direcao.y, 0.0, 0.001)


func test_direcao_fora_do_raio_fica_limitada_a_1() -> void:
	var direcao := VirtualJoystickMath.direcao_normalizada(Vector2(200, 0), 60.0)
	assert_almost_eq(direcao.length(), 1.0, 0.001)


func test_direcao_zero_fica_zero() -> void:
	var direcao := VirtualJoystickMath.direcao_normalizada(Vector2.ZERO, 60.0)
	assert_eq(direcao, Vector2.ZERO)


func test_raio_maximo_zero_nao_gera_divisao_por_zero() -> void:
	var direcao := VirtualJoystickMath.direcao_normalizada(Vector2(10, 10), 0.0)
	assert_eq(direcao, Vector2.ZERO)


func test_forcas_pra_frente() -> void:
	var forcas := VirtualJoystickMath.forcas_dos_eixos(Vector2(0, -1))
	assert_eq(forcas["mover_frente"], 1.0)
	assert_eq(forcas["mover_tras"], 0.0)
	assert_eq(forcas["mover_esquerda"], 0.0)
	assert_eq(forcas["mover_direita"], 0.0)


func test_forcas_diagonal() -> void:
	var forcas := VirtualJoystickMath.forcas_dos_eixos(Vector2(0.7, -0.7))
	assert_almost_eq(forcas["mover_direita"], 0.7, 0.001)
	assert_almost_eq(forcas["mover_frente"], 0.7, 0.001)
	assert_eq(forcas["mover_esquerda"], 0.0)
	assert_eq(forcas["mover_tras"], 0.0)


## ADR-051: zona morta e intensidade progressiva.
func test_dentro_da_zona_morta_nao_anda() -> void:
	assert_eq(VirtualJoystickMath.com_zona_morta(Vector2(0.1, 0.0), 0.15), Vector2.ZERO)


func test_fora_da_zona_morta_cresce_de_zero_a_um_sem_salto() -> void:
	var logo_depois := VirtualJoystickMath.com_zona_morta(Vector2(0.0, -0.16), 0.15)
	assert_lt(logo_depois.length(), 0.05, "sem salto ao sair da zona morta")
	var meio := VirtualJoystickMath.com_zona_morta(Vector2(0.0, -0.575), 0.15)
	assert_almost_eq(meio.length(), 0.5, 0.001)
	var borda := VirtualJoystickMath.com_zona_morta(Vector2(0.0, -1.0), 0.15)
	assert_almost_eq(borda.y, -1.0, 0.001)


func test_dpad_arredonda_para_oito_direcoes_normalizadas() -> void:
	assert_eq(VirtualJoystickMath.para_dpad(Vector2(0.9, -0.2)), Vector2(1, 0))
	assert_eq(VirtualJoystickMath.para_dpad(Vector2(0.1, -0.8)), Vector2(0, -1))
	var diagonal := VirtualJoystickMath.para_dpad(Vector2(0.5, 0.45))
	assert_almost_eq(diagonal.length(), 1.0, 0.001)
	assert_almost_eq(diagonal.x, diagonal.y, 0.001)
	assert_eq(VirtualJoystickMath.para_dpad(Vector2.ZERO), Vector2.ZERO)
