extends GutTest
## Insígnias dos 18 ginásios e medalhas de progresso (10.7/10.8).


func after_each() -> void:
	GameState.reiniciar_para_novo_jogo()


func test_dados_tem_as_18_insignias_completas() -> void:
	var tipos := Insignias.tipos()
	assert_eq(tipos.size(), 18)
	var esperados := CatalogoGinasios.tipos()
	esperados.sort()
	var ordenados := tipos.duplicate()
	ordenados.sort()
	assert_eq(ordenados, esperados, "uma insígnia por ginásio")
	var formas := {}
	var emblemas := {}
	for tipo: String in tipos:
		var d := Insignias.insignia(tipo)
		for campo: String in [
			"nome", "lema", "forma", "emblema", "cor", "cor_escura", "cor_emblema"
		]:
			assert_ne(String(d.get(campo, "")), "", "%s sem %s" % [tipo, campo])
		for campo: String in ["cor", "cor_escura", "cor_emblema"]:
			assert_true(Color.html_is_valid(String(d[campo])), "%s.%s" % [tipo, campo])
		formas[d["forma"]] = true
		emblemas[d["emblema"]] = true
		## Auditoria QA-014: o mesmo nome no log, nas falas e no estojo.
		assert_eq(Insignias.nome(tipo), CatalogoGinasios.nome_da_insignia(tipo))
	assert_eq(formas.size(), 18, "silhuetas distintas")
	assert_eq(emblemas.size(), 18, "emblemas distintos")


func test_textura_e_um_recorte_32_nao_vazio_da_folha() -> void:
	var folha: Image = (load(Insignias.FOLHA) as Texture2D).get_image()
	for tipo: String in Insignias.tipos():
		var tex := Insignias.textura(tipo)
		assert_eq(tex.region.size, Vector2(32, 32))
		assert_same(Insignias.textura(tipo), tex, "cache")
		var centro := Vector2i(tex.region.position) + Vector2i(16, 16)
		assert_gt(folha.get_pixelv(centro).a, 0.5, "%s desenhada" % tipo)


func test_conquistadas_so_conta_ginasios() -> void:
	var lista: Array[String] = ["pedra", "ginasio_rock", "ginasio_normal", "rafael_normal"]
	assert_eq(Insignias.conquistadas(lista), ["normal", "rock"] as Array[String])
	assert_eq(Insignias.tipo_da_arena("ginasio_fire"), "fire")
	assert_eq(Insignias.tipo_da_arena("pedra"), "")


func test_medalha_sobe_de_bronze_a_ouro() -> void:
	var contadores := {}
	assert_eq(Insignias.nivel(0, [10, 50, 200]), 0)
	for i in 10:
		Insignias.registrar(contadores, Insignias.CAPTURAS)
	var geral: Dictionary = Insignias.medalhas(contadores)[0]
	assert_eq(geral["nivel"], 1, "bronze")
	assert_eq(geral["proximo"], 50)
	Insignias.registrar(contadores, Insignias.CAPTURAS, 40)
	assert_eq(Insignias.medalhas(contadores)[0]["nivel"], 2, "prata")
	Insignias.registrar(contadores, Insignias.CAPTURAS, 150)
	assert_eq(Insignias.medalhas(contadores)[0]["nivel"], 3, "ouro")
	assert_eq(Insignias.medalhas(contadores)[0]["proximo"], 0)


func test_captura_conta_no_total_e_em_cada_tipo() -> void:
	var contadores := {}
	Insignias.registrar_captura(contadores, ["rock", "ground"] as Array[String])
	assert_eq(contadores, {"capturas": 1, "capturas_rock": 1, "capturas_ground": 1})
	var medalhas := Insignias.medalhas(contadores)
	assert_eq(medalhas.size(), 3 + 18)


func test_game_state_conta_capturas_vitorias_e_evolucoes() -> void:
	GameState.reiniciar_para_novo_jogo()
	EventBus.creature_captured.emit("geodude")
	EventBus.creature_defeated.emit("budew")
	EventBus.pokemon_evoluiu.emit(null, "geodude", "graveler")
	assert_eq(int(GameState.medalhas.get(Insignias.CAPTURAS, 0)), 1)
	assert_eq(int(GameState.medalhas.get("capturas_rock", 0)), 1)
	assert_eq(
		int(GameState.medalhas.get(Insignias.SELVAGENS, 0)),
		0,
		"derrota no mundo, fora de batalha, não conta"
	)
	assert_eq(int(GameState.medalhas.get(Insignias.EVOLUCOES, 0)), 1)
	GameState.reiniciar_para_novo_jogo()
	assert_true(GameState.medalhas.is_empty(), "novo jogo zera")


func test_conquistar_insignia_avisa_uma_vez() -> void:
	watch_signals(EventBus)
	GameState.conquistar_insignia("ginasio_rock")
	GameState.conquistar_insignia("ginasio_rock")
	assert_signal_emit_count(EventBus, "insignia_conquistada", 1)


func test_save_aceita_medalhas_e_save_antigo_sem_elas() -> void:
	var versao := 99
	assert_eq(
		ValidadorSave.avaliar({"seed": 1, "medalhas": {"capturas": 3}}, versao),
		ValidadorSave.Resultado.VALIDO
	)
	assert_eq(ValidadorSave.avaliar({"seed": 1}, versao), ValidadorSave.Resultado.VALIDO)
	assert_eq(
		ValidadorSave.avaliar({"seed": 1, "medalhas": [1]}, versao),
		ValidadorSave.Resultado.ESTRUTURA_INVALIDA
	)
