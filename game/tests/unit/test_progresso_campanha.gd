extends GutTest
## Ranhuras das 18 insígnias e "próximo desafio" (HUD e Estojo).

var _sequencia: Array[String] = []


func before_each() -> void:
	_sequencia = Campanha.gerar_sequencia(1234)


func _insignias(tipos: Array[String]) -> Array[String]:
	var lista: Array[String] = []
	for tipo: String in tipos:
		lista.append(Insignias.PREFIXO_GINASIO + tipo)
	return lista


func _estados(ranhuras: Array[Dictionary]) -> Array[String]:
	var lista: Array[String] = []
	for r: Dictionary in ranhuras:
		lista.append(String(r["estado"]))
	return lista


func test_zero_insignias_so_o_primeiro_desbloqueado() -> void:
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, [], [])
	assert_eq(ranhuras.size(), 18)
	assert_eq(ranhuras[0]["tipo"], "normal")
	assert_eq(ranhuras[0]["estado"], ProgressoCampanha.DESBLOQUEADA)
	assert_eq(_estados(ranhuras).count(ProgressoCampanha.BLOQUEADA), 17)
	assert_eq(ProgressoCampanha.conquistadas(ranhuras), 0)


func test_uma_insignia_libera_a_seguinte() -> void:
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, [], _insignias(["normal"]))
	assert_eq(ranhuras[0]["estado"], ProgressoCampanha.CONQUISTADA)
	assert_eq(ranhuras[1]["tipo"], "rock")
	assert_eq(ranhuras[1]["estado"], ProgressoCampanha.DESBLOQUEADA)
	assert_eq(_estados(ranhuras).count(ProgressoCampanha.BLOQUEADA), 16)
	assert_eq(ProgressoCampanha.conquistadas(ranhuras), 1)


func test_ginasio_vencido_conta_como_conquistado() -> void:
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, ["normal"], [])
	assert_eq(ranhuras[0]["estado"], ProgressoCampanha.CONQUISTADA)
	assert_eq(ranhuras[1]["estado"], ProgressoCampanha.DESBLOQUEADA)


func test_dezoito_insignias_todas_conquistadas_sem_proximo() -> void:
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, [], _insignias(_sequencia))
	assert_eq(ProgressoCampanha.conquistadas(ranhuras), 18)
	assert_eq(ProgressoCampanha.proximo_desafio(ranhuras), {})
	assert_string_contains(ProgressoCampanha.texto_proximo({}), "concluída")


func test_proximo_desafio_e_o_primeiro_desbloqueado_nao_vencido() -> void:
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, [], _insignias(["normal"]))
	var proximo := ProgressoCampanha.proximo_desafio(ranhuras)
	assert_eq(proximo["tipo"], "rock")
	assert_eq(proximo["posicao"], 2)
	assert_eq(proximo["total"], 18)
	assert_eq(proximo["lider"], CatalogoGinasios.nome_do_lider("rock"))
	assert_eq(proximo["local"], "Colinas de Pedra")
	assert_eq(
		ProgressoCampanha.texto_proximo(proximo),
		"Próximo desafio: Ginásio Pedra — Colinas de Pedra (2º de 18)"
	)
	assert_eq(ProgressoCampanha.texto_proximo(proximo, true), "Próximo: Ginásio Pedra")


func test_proximo_no_comeco_e_o_normal() -> void:
	var proximo := ProgressoCampanha.proximo_desafio(ProgressoCampanha.ranhuras(_sequencia, [], []))
	assert_eq(proximo["tipo"], "normal")
	assert_eq(proximo["posicao"], 1)
	assert_eq(proximo["local"], "Campos do Vilarejo")


func test_insignia_fora_de_ordem_nao_desbloqueia_o_vizinho_sem_conquista() -> void:
	## Save antigo com a Pedra mas sem o Normal: Pedra conquistada, Normal
	## continua o próximo desafio, o 3º fica liberado pela Pedra.
	var ranhuras := ProgressoCampanha.ranhuras(_sequencia, [], _insignias(["rock"]))
	assert_eq(ranhuras[0]["estado"], ProgressoCampanha.DESBLOQUEADA)
	assert_eq(ranhuras[1]["estado"], ProgressoCampanha.CONQUISTADA)
	assert_eq(ranhuras[2]["estado"], ProgressoCampanha.DESBLOQUEADA)
	assert_eq(ProgressoCampanha.proximo_desafio(ranhuras)["tipo"], "normal")


func test_sem_campanha_usa_a_ordem_do_estojo() -> void:
	var ranhuras := ProgressoCampanha.ranhuras([], [], [])
	assert_eq(ranhuras.size(), 18)
	assert_eq(ranhuras[0]["tipo"], Insignias.tipos()[0])
