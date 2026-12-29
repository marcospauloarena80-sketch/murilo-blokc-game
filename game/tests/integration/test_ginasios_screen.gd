extends GutTest
## Tela de Ginásios (ADR-041): lista a sequência, bloqueia o que não foi
## liberado e só abre batalha com Pokémon de pé; o aviso aparece na própria tela.
## Ginásio com prédio (ADR-044) só se enfrenta lá dentro na Aventura.

var _arena_pedida: String = ""


func before_each() -> void:
	GameState.reiniciar_para_novo_jogo(Campanha.FACIL)
	GameState.mudar_estado(GameState.State.PLAYING)
	_arena_pedida = ""
	EventBus.arena_challenge_started.connect(_ao_desafiar)


func after_each() -> void:
	GameState.modo = GameState.MODO_AVENTURA
	EventBus.arena_challenge_started.disconnect(_ao_desafiar)
	GameState.telas_abertas.clear()
	GameState.reiniciar_para_novo_jogo()


func _ao_desafiar(arena_id: String) -> void:
	_arena_pedida = arena_id


func _tela() -> GinasiosScreen:
	var tela := GinasiosScreen.new()
	add_child_autofree(tela)
	tela.abrir()
	return tela


func test_lista_os_18_ginasios_e_os_treinadores() -> void:
	var tela := _tela()
	var linhas := tela._lista.get_child_count()
	var treinadores := 0
	var lendarios := 0  ## Desafio Lendário: uma linha por lendário do mundo
	for tipo: String in CatalogoGinasios.tipos():
		treinadores += CatalogoGinasios.intermediarios(tipo).size()
		lendarios += Lendarios.do_mundo(tipo, GameState.campanha.dificuldade).size()
	assert_eq(linhas, 18 + treinadores + lendarios)
	assert_string_contains(tela._titulo.text, "0/18")


func test_sem_pokemon_avisa_na_tela_e_nao_abre_batalha() -> void:
	## ADR-061: os 18 ginásios têm prédio; pela lista, só no Criativo.
	GameState.modo = GameState.MODO_CRIATIVO
	var tela := _tela()
	tela.desafiar_arena("ginasio_water")
	assert_eq(_arena_pedida, "")
	assert_true(tela.esta_aberta())
	assert_string_contains(tela._detalhe.text, "Lina")


func test_com_pokemon_desmaiado_pede_descanso() -> void:
	## ADR-061: os 18 ginásios têm prédio; pela lista, só no Criativo.
	GameState.modo = GameState.MODO_CRIATIVO
	var membro := CreatureInstance.new("charmander", 5)
	membro.vida_atual = 0
	GameState.equipe_cubelins = [membro]
	var tela := _tela()
	tela.desafiar_arena("ginasio_water")
	assert_eq(_arena_pedida, "")
	assert_string_contains(tela._detalhe.text, "descansar")


func test_com_pokemon_de_pe_abre_a_batalha_e_fecha_a_tela() -> void:
	## ADR-061: os 18 ginásios têm prédio; pela lista, só no Criativo.
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.equipe_cubelins = [CreatureInstance.new("charmander", 5)]
	var tela := _tela()
	tela.desafiar_arena("ginasio_water")
	assert_eq(_arena_pedida, "ginasio_water")
	assert_false(tela.esta_aberta())


func test_ginasio_com_predio_so_se_enfrenta_la_dentro() -> void:
	GameState.equipe_cubelins = [CreatureInstance.new("charmander", 5)]
	var tela := _tela()
	for arena_id: String in ["intermediario_theo", "ginasio_normal", "intermediario_rock_mineira"]:
		tela.desafiar_arena(arena_id)
		assert_eq(_arena_pedida, "", arena_id)
		assert_string_contains(tela._detalhe.text, "prédio")
	var linha := tela._lista.get_node("Treinador_theo") as HBoxContainer
	var botao := linha.get_node("Desafiar") as Button
	assert_true(botao.disabled)
	assert_eq(botao.text, "No prédio")


func test_criativo_segue_livre_pela_lista() -> void:
	GameState.modo = GameState.MODO_CRIATIVO
	GameState.equipe_cubelins = [CreatureInstance.new("charmander", 5)]
	var tela := _tela()
	tela.desafiar_arena("ginasio_normal")
	assert_eq(_arena_pedida, "ginasio_normal")
	GameState.modo = GameState.MODO_AVENTURA


func test_desafio_lendario_abre_depois_do_lider() -> void:
	var especie := String(
		Lendarios.do_mundo("normal", GameState.campanha.dificuldade)[0]["especie"]
	)
	var tela := _tela()
	var linha := tela._lista.get_node("Lendario_" + especie)
	assert_true((linha.get_node("DesafiarLendario") as Button).disabled, "líder ainda invicto")
	GameState.campanha.ginasios_vencidos.append("normal")
	tela.atualizar()
	linha = tela._lista.get_node("Lendario_" + especie)
	assert_false((linha.get_node("DesafiarLendario") as Button).disabled)
	assert_string_contains((linha.get_child(0) as Label).text, "Desafio aberto")
