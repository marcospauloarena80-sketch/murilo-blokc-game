extends GutTest
## ADR-051: preferências do toque em arquivo próprio, separado de opcoes.cfg e
## do save. Os testes usam um caminho próprio e voltam ao padrão no fim.

var _caminho_teste: String = PastaUsuario.caminho("controles_toque_teste.cfg")


func before_each() -> void:
	ControlesToque.restaurar_padrao()
	_remover_se_existir(_caminho_teste)


func after_each() -> void:
	ControlesToque.restaurar_padrao()
	_remover_se_existir(_caminho_teste)


func _remover_se_existir(caminho: String) -> void:
	if FileAccess.file_exists(caminho):
		DirAccess.remove_absolute(caminho)


func test_padrao_e_joystick_flutuante_com_ajudas_e_vibracao() -> void:
	assert_eq(ControlesToque.modo, "flutuante")
	assert_eq(ControlesToque.sensibilidade, ControlesToque.SENSIBILIDADE_PADRAO)
	assert_eq(ControlesToque.tamanho, 1.0)
	assert_false(ControlesToque.inverter_y)
	assert_false(ControlesToque.mao_esquerda)
	assert_true(ControlesToque.vibracao)
	assert_true(ControlesToque.ajudas)


func test_salvar_e_carregar_preserva_tudo() -> void:
	ControlesToque.definir("modo", "dpad")
	ControlesToque.definir("sensibilidade", 0.01)
	ControlesToque.definir("tamanho", 1.2)
	ControlesToque.definir("opacidade", 0.5)
	ControlesToque.definir("inverter_y", true)
	ControlesToque.definir("mao_esquerda", true)
	ControlesToque.definir("vibracao", false)
	ControlesToque.definir("ajudas", false)
	ControlesToque.salvar(_caminho_teste)
	ControlesToque.restaurar_padrao()

	ControlesToque.carregar(_caminho_teste)

	assert_eq(ControlesToque.modo, "dpad")
	assert_almost_eq(ControlesToque.sensibilidade, 0.01, 0.0001)
	assert_almost_eq(ControlesToque.tamanho, 1.2, 0.0001)
	assert_almost_eq(ControlesToque.opacidade, 0.5, 0.0001)
	assert_true(ControlesToque.inverter_y)
	assert_true(ControlesToque.mao_esquerda)
	assert_false(ControlesToque.vibracao)
	assert_false(ControlesToque.ajudas)


func test_valores_fora_da_faixa_sao_limitados() -> void:
	ControlesToque.definir("sensibilidade", 5.0)
	ControlesToque.definir("tamanho", 0.1)
	ControlesToque.definir("opacidade", 0.0)
	ControlesToque.definir("modo", "inexistente")

	assert_eq(ControlesToque.sensibilidade, ControlesToque.SENSIBILIDADE_MAX)
	assert_eq(ControlesToque.tamanho, ControlesToque.TAMANHO_MIN)
	assert_eq(ControlesToque.opacidade, ControlesToque.OPACIDADE_MIN)
	assert_eq(ControlesToque.modo, "flutuante")


func test_arquivo_ausente_usa_padrao() -> void:
	ControlesToque.definir("modo", "fixo")
	ControlesToque.carregar(PastaUsuario.caminho("nao_existe_controles.cfg"))
	assert_eq(ControlesToque.modo, "flutuante")


func test_restaurar_padrao_desfaz_mudancas_e_avisa_versao() -> void:
	ControlesToque.definir("mao_esquerda", true)
	var versao := ControlesToque.versao
	ControlesToque.restaurar_padrao()
	assert_false(ControlesToque.mao_esquerda)
	assert_gt(ControlesToque.versao, versao)


func test_nao_mexe_no_arquivo_de_opcoes() -> void:
	## Opcoes.salvar regrava opcoes.cfg inteiro: as preferências do toque não podem
	## morar lá.
	assert_ne(ControlesToque.CAMINHO_PADRAO, Opcoes.CAMINHO_PADRAO)
